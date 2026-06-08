import crypto from 'crypto'
import { prisma } from '../../shared/config/database'
import { questions } from './questions.data'
import { Reponse, calculerProfil } from './diagnosticEngine'
import { getRecommendations, RecommendationResult } from './recommendationEngine'
import { notifierDiagnosticTermine, notifierLeadContact } from '../../shared/services/notification.service'

export const QUESTIONNAIRE_VERSION = crypto
  .createHash('md5')
  .update(JSON.stringify(questions))
  .digest('hex')
  .slice(0, 8)

const VALID_QUESTION_KEYS = new Set(questions.map(q => q.key))

function sanitizeInput(input: string): string {
  return input.trim().slice(0, 500).replace(/<[^>]*>/g, '').replace(/[<>"'&;]/g, '')
}

function validerReponse(key: string, reponse: string): string {
  const q = questions.find(q => q.key === key)
  if (!q) throw new Error(`QUESTION_INCONNUE:${key}`)

  const sanitized = q.type === 'text' ? sanitizeInput(reponse) : reponse.trim()

  if (q.type === 'select' && q.options) {
    if (!q.options.includes(sanitized)) throw new Error(`REPONSE_INVALIDE:${key}`)
  }

  if (q.type === 'number') {
    const n = Number(sanitized)
    if (isNaN(n) || n < 0 || n > 999) throw new Error(`REPONSE_INVALIDE:${key}`)
  }

  return sanitized
}

export function getQuestions() {
  return { questions, questionnaireVersion: QUESTIONNAIRE_VERSION }
}

function getRequiredKeysFromObjective(submittedKeys: string[]): Set<string> {
  const objectifAnswer = submittedKeys.find(k => k.startsWith('objectif:'))
  const objectifValue = objectifAnswer ? objectifAnswer.replace('objectif:', '') : ''

  const pathologieAnswer = submittedKeys.find(k => k.startsWith('pathologie:'))
  const pathologieValue = pathologieAnswer ? pathologieAnswer.replace('pathologie:', '') : ''

  const hasPathologie = pathologieValue && pathologieValue !== 'aucun'

  const required = new Set<string>()

  for (const q of questions) {
    if (!q.required) continue

    const dependsOn = q.dependsOn
    if (!dependsOn || dependsOn.length === 0) {
      required.add(q.key)
    } else {
      const allConditionsMet = dependsOn.every(dep => {
        if (dep.key === 'objectif') {
          const value = dep.value
          return Array.isArray(value) ? value.includes(objectifValue) : value === objectifValue
        }
        if (dep.key === 'pathologie') {
          return hasPathologie
        }
        return true
      })
      if (allConditionsMet) required.add(q.key)
    }
  }

  return required
}

export async function soumettreDiagnostic(
  reponses: Reponse[],
  userId?: string,
  opts: { questionnaireVersion?: string; forceReevaluation?: boolean } = {}
) {
  if (opts.questionnaireVersion && opts.questionnaireVersion !== QUESTIONNAIRE_VERSION) {
    throw new Error('VERSION_OBSOLETE')
  }

  const submittedKeys = reponses.map(r => r.questionKey)
  const uniqueKeys = new Set(submittedKeys)

  if (uniqueKeys.size !== submittedKeys.length) {
    throw new Error('REPONSES_DUPLIQUEES')
  }

  const unknownKeys = submittedKeys.filter(key => !VALID_QUESTION_KEYS.has(key))
  if (unknownKeys.length > 0) {
    throw new Error(`QUESTION_INCONNUE:${unknownKeys.join(',')}`)
  }

  const requiredKeys = getRequiredKeysFromObjective(submittedKeys.flatMap(k => {
    const answer = reponses.find(r => r.questionKey === k)?.reponse
    return answer ? [`${k}:${answer}`] : []
  }))

  const missingRequired = [...requiredKeys].filter(key => !uniqueKeys.has(key))
  if (missingRequired.length > 0) {
    throw new Error(`REPONSES_INCOMPLETES:${missingRequired.join(',')}`)
  }

  const reponsesValidees: Reponse[] = reponses.map(r => ({
    questionKey: r.questionKey,
    reponse: validerReponse(r.questionKey, r.reponse),
  }))


  let result: ReturnType<typeof calculerProfil>
  let recommendations: RecommendationResult
  try {
    result = calculerProfil(reponsesValidees)
    recommendations = getRecommendations(result)
  } catch (err) {
    if (err instanceof Error && err.message === 'SCORE_NUL') throw err
    throw new Error('MOTEUR_CALCUL_ERREUR', { cause: err })
  }

  const produits = await prisma.produit.findMany({
    where: {
      disponible: true,
      tags: { hasSome: recommendations.produitTags },
    },
    select: { id: true, nom: true, categorie: true, tags: true, prix: true, image: true },
    take: 6,
  })

  const recettes = await prisma.recette.findMany({
    where: {
      statut: 'PUBLISHED',
      tags: { hasSome: recommendations.recetteTags },
    },
    select: { id: true, slug: true, titre: true, intro: true, image: true, emoji: true, typeRepas: true, tempsPrepa: true, difficulte: true, tags: true },
    take: 6,
  })

  const objectif      = reponsesValidees.find(r => r.questionKey === 'objectif')?.reponse ?? null
  const pathologie    = reponsesValidees.find(r => r.questionKey === 'pathologie')?.reponse ?? null
  const tailleRaw     = reponsesValidees.find(r => r.questionKey === 'taille')?.reponse
  const tempsCuisine  = reponsesValidees.find(r => r.questionKey === 'tempsCuisine')?.reponse ?? null
  const taille        = tailleRaw ? parseFloat(tailleRaw) || null : null

  let leadId: string | undefined

  if (userId) {
    const profilData = {
      profil: result.profil,
      objectif: objectif || null,
      pathologie: pathologie && pathologie !== 'aucun' ? pathologie : null,
      taille,
      tempsCuisine,
    }

    const profilRecord = await prisma.profilNutritionnel.upsert({
      where: { userId },
      update: profilData,
      create: { userId, ...profilData },
    })

    // Remplace toutes les réponses au questionnaire
    await prisma.reponseQuestion.deleteMany({ where: { profilId: profilRecord.id } })
    await prisma.reponseQuestion.createMany({
      data: reponsesValidees.map(r => ({
        profilId: profilRecord.id,
        questionKey: r.questionKey,
        reponse: r.reponse,
      })),
    })

    // Crée une entrée poids initiale depuis la réponse Q4 si aucune n'existe
    const poidsAnswer = reponsesValidees.find(r => r.questionKey === 'poids')?.reponse
    if (poidsAnswer) {
      const poidsVal = parseFloat(poidsAnswer)
      if (!isNaN(poidsVal) && poidsVal > 0) {
        const existingPoids = await prisma.poids.count({ where: { userId } })
        if (existingPoids === 0) {
          await prisma.poids.create({ data: { userId, valeur: poidsVal } })
        }
      }
    }

    const user = await prisma.user.findUnique({
      where: { id: userId },
      select: { nom: true, email: true, telephone: true },
    })
    if (user) {
      const packStr = recommendations.packs[0] ?? 'DETOX_MINCEUR'
      notifierDiagnosticTermine(userId, user.nom ?? '', user.email, user.telephone, result.profil, packStr).catch(() => null)
    }
  } else {
    const lead = await prisma.lead.create({
      data: {
        profil: result.profil,
        objectif: objectif || undefined,
        pathologie: pathologie && pathologie !== 'aucun' ? pathologie : undefined,
      },
    })
    leadId = lead.id
  }

  return {
    profil: result.profil,
    modifier: result.modifier,
    packRecommande: result.packRecommande,
    optionRepas: result.optionRepas,
    consultationRequise: result.consultationRequise,
    services: result.services,
    produitsTags: result.produits,
    leadId,
    recommendations: {
      packs: recommendations.packs,
      produits,
      recettes,
      consultationRequise: result.consultationRequise,
    },
  }
}

export async function ajouterContactLead(id: string, contact: string) {
  const sanitized = contact.trim().slice(0, 200).replace(/[<>"'&;]/g, '')
  if (!sanitized) throw new Error('CONTACT_INVALIDE')

  const lead = await prisma.lead.update({
    where: { id },
    data: { contact: sanitized },
    select: { id: true, contact: true, profil: true },
  })

  // Déclencher la notification après sauvegarde — ne pas bloquer la réponse HTTP
  notifierLeadContact(sanitized, lead.profil).catch(() => null)

  return { id: lead.id, contact: lead.contact }
}