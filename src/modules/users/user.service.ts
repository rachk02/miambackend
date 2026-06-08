import { prisma } from '../../shared/config/database'
import { ProfileType } from '@prisma/client'
import bcrypt from 'bcrypt'
import { notifierMotDePasseChange } from '../../shared/services/notification.service'

// ─── Types internes ───────────────────────────────────────────────────────────

type ValidationEntry = { date: string; statut: 'CONSOMME' | 'NON_CONSOMME' | 'REPORT' }

// ─── Helpers suivi abonnement ─────────────────────────────────────────────────

function calculerSuivi(repasValidations: unknown[], joursTotal: number) {
  const validations = (repasValidations as ValidationEntry[])
    .filter(v => v.statut !== 'REPORT')
    .sort((a, b) => a.date.localeCompare(b.date))

  const consommes = validations.filter(v => v.statut === 'CONSOMME').length
  const totalValidees = validations.length
  const progression = Math.round((consommes / joursTotal) * 100)
  const consistance = totalValidees > 0 ? Math.round((consommes / totalValidees) * 100) : 0

  // Streak : jours consécutifs CONSOMME depuis aujourd'hui en remontant
  const sorted = [...(repasValidations as ValidationEntry[])]
    .filter(v => v.statut !== 'REPORT')
    .sort((a, b) => b.date.localeCompare(a.date))

  let streak = 0
  for (const v of sorted) {
    if (v.statut === 'CONSOMME') streak++
    else break
  }

  // Jalons atteints
  const jalons = [7, 14, 21, 30].filter(j => consommes >= j)

  return { consommes, totalValidees, progression, consistance, streak, jalons }
}

function getMessageEncouragement(
  streak: number,
  consistance: number,
  progression: number,
  profil?: ProfileType | null
): string {
  // Jalons spéciaux
  if (streak >= 21) return "Incroyable ! 21 jours consécutifs — tu es un exemple de discipline ! 🏆"
  if (streak >= 14) return "14 jours sans faillir ! Tu es sur la bonne voie, continue comme ça ! 💪"
  if (streak >= 7)  return "7 jours d'affilée ! Tu as trouvé ton rythme — ne t'arrête pas ! 🔥"

  // Selon consistance
  if (consistance >= 90) return "Excellente régularité ! Ton corps te remercie chaque jour. 🌟"
  if (consistance >= 75) return "Tu es très régulier(e) ! Quelques efforts supplémentaires et tu atteins la perfection. 💚"
  if (consistance >= 50) return "Bonne progression ! Chaque repas validé est un pas vers ton objectif. 🍀"

  // Selon progression globale
  if (progression >= 75) return "Presque au bout ! La ligne d'arrivée est proche, tiens bon ! 🎯"
  if (progression >= 50) return "La moitié du chemin est faite — tu as prouvé que tu en es capable ! ✨"

  // Selon profil nutritionnel
  if (profil === 'MINCEUR')       return "Chaque repas sain te rapproche de ta silhouette idéale. Un pas à la fois ! 🥗"
  if (profil === 'SANTE')         return "Prendre soin de ta santé, c'est le meilleur investissement. Continue ! 💚"
  if (profil === 'MOTIVATION')    return "La motivation se construit jour après jour. Tu es plus fort(e) que tu ne le penses ! 🌱"
  if (profil === 'RE_EQUILIBRAGE') return "Rééquilibrer son alimentation, c'est transformer sa vie. Tu y es ! 🍊"

  // Message par défaut
  return "Chaque jour est une nouvelle opportunité. Lance-toi ! 😊"
}

export async function getProfil(userId: string) {
  const user = await prisma.user.findUnique({
    where: { id: userId },
    select: {
      id: true, email: true, nom: true, telephone: true, photoUrl: true, createdAt: true,
      Role: { select: { nom: true, couleur: true } },
      ProfilNutritionnel: true,
      Poids: { orderBy: { date: 'asc' } },
    },
  })
  if (!user) throw new Error('NOT_FOUND')
  const { ProfilNutritionnel, Poids, ...rest } = user
  return { ...rest, role: user.Role?.nom ?? 'UTILISATEUR', profilNutritionnel: ProfilNutritionnel, poids: Poids }
}

export async function updateProfil(userId: string, data: { nom?: string; telephone?: string }) {
  const user = await prisma.user.update({
    where: { id: userId },
    data,
    select: { id: true, email: true, nom: true, telephone: true, photoUrl: true, Role: { select: { nom: true } } },
  })
  return { ...user, role: user.Role?.nom ?? 'UTILISATEUR' }
}

export async function updatePhoto(userId: string, photoUrl: string | null) {
  return prisma.user.update({
    where: { id: userId },
    data: { photoUrl },
    select: { id: true, photoUrl: true },
  })
}

export async function getHistorique(userId: string) {
  const [profil, commandes, poids] = await Promise.all([
    prisma.profilNutritionnel.findUnique({
      where: { userId },
      include: { ReponseQuestion: { orderBy: { createdAt: 'asc' } } },
    }),
    prisma.commande.findMany({
      where: { userId },
      orderBy: { createdAt: 'desc' },
      take: 50,
      include: { Menu: { select: { nom: true, prix: true, image: true } } },
    }),
    prisma.poids.findMany({
      where: { userId },
      orderBy: { date: 'asc' },
    }),
  ])
  return { profil, commandes, poids }
}

export async function getPoids(userId: string) {
  return prisma.poids.findMany({
    where: { userId },
    orderBy: { date: 'asc' },
  })
}

export async function ajouterPoids(userId: string, valeur: number, date?: Date) {
  return prisma.poids.create({
    data: { userId, valeur, date: date ?? new Date() },
  })
}

export async function getDashboard(userId: string) {
  const [commandes, abonnementActif, poids, profil] = await Promise.all([
    prisma.commande.count({ where: { userId } }),
    prisma.abonnement.findFirst({ 
      where: { userId, statut: 'ACTIF' },
      include: { Programme: true }
    }),
    prisma.poids.findMany({ where: { userId }, orderBy: { date: 'asc' }, take: 30 }),
    prisma.profilNutritionnel.findUnique({ where: { userId } }),
  ])

  const dernierPoids = poids.at(-1)
  const premierPoids = poids.at(0)
  const deltaPoids = dernierPoids && premierPoids ? +(dernierPoids.valeur - premierPoids.valeur).toFixed(1) : null

  // Suivi abonnement enrichi
  let suiviAbonnement = null
  let messageEncouragement = null

  if (abonnementActif) {
    const joursTotal = Math.round(
      (new Date(abonnementActif.dateFin).getTime() - new Date(abonnementActif.dateDebut).getTime())
      / (1000 * 60 * 60 * 24)
    )
    const validations = Array.isArray(abonnementActif.repasValidations)
      ? abonnementActif.repasValidations
      : []

    const suivi = calculerSuivi(validations, joursTotal)
    const packLabel = abonnementActif.Programme?.nom ?? abonnementActif.mode
    suiviAbonnement = {
      pack: packLabel,
      programmeNom: abonnementActif.Programme?.nom,
      dateDebut: abonnementActif.dateDebut,
      dateFin: abonnementActif.dateFin,
      joursTotal,
      joursRestants: abonnementActif.joursRestants,
      ...suivi,
    }

    messageEncouragement = getMessageEncouragement(
      suivi.streak,
      suivi.consistance,
      suivi.progression,
      profil?.profil
    )
  }

  const abonnementFormatted = abonnementActif ? {
    id: abonnementActif.id,
    pack: abonnementActif.Programme?.nom ?? abonnementActif.mode,
    dateDebut: abonnementActif.dateDebut,
    dateFin: abonnementActif.dateFin,
    statut: abonnementActif.statut,
  } : null

  const profilNormalise = profil ? { profil: profil.profil } : null

  return { commandes, abonnementActif: abonnementFormatted, poids, deltaPoids, profil: profilNormalise, suiviAbonnement, messageEncouragement }
}

export async function supprimerCompte(userId: string) {
  await prisma.user.delete({ where: { id: userId } })
}

export async function getNotifications(userId: string, page = 1, limit = 20) {
  const skip = (page - 1) * limit
  const [notifications, total, nonLues] = await Promise.all([
    prisma.notification.findMany({
      where: { userId },
      orderBy: { createdAt: 'desc' },
      skip,
      take: limit,
    }),
    prisma.notification.count({ where: { userId } }),
    prisma.notification.count({ where: { userId, lu: false } }),
  ])
  return { notifications, nonLues, pagination: { page, limit, total, totalPages: Math.ceil(total / limit) } }
}

export async function marquerNotificationLue(notifId: string, userId: string) {
  const notif = await prisma.notification.findFirst({ where: { id: notifId, userId } })
  if (!notif) throw new Error('NOT_FOUND')
  return prisma.notification.update({ where: { id: notifId }, data: { lu: true } })
}

export async function exporterDonnees(userId: string) {
  const [user, profil, commandes, abonnements, avis, poids, notifications] = await Promise.all([
    prisma.user.findUnique({ where: { id: userId }, select: { id: true, email: true, nom: true, telephone: true, createdAt: true } }),
    prisma.profilNutritionnel.findUnique({ where: { userId }, select: { profil: true, objectif: true, pathologie: true, taille: true, createdAt: true } }),
    prisma.commande.findMany({ where: { userId }, select: { id: true, type: true, statut: true, montant: true, createdAt: true } }),
    prisma.abonnement.findMany({ 
      where: { userId }, 
      select: { id: true, mode: true, statut: true, dateDebut: true, dateFin: true, Programme: { select: { nom: true } } } 
    }),
    prisma.avis.findMany({ where: { userId }, select: { produitId: true, note: true, commentaire: true, createdAt: true } }),
    prisma.poids.findMany({ where: { userId }, select: { valeur: true, date: true }, orderBy: { date: 'asc' } }),
    prisma.notification.findMany({ where: { userId }, select: { type: true, titre: true, createdAt: true }, orderBy: { createdAt: 'desc' } }),
  ])
  return { user, profil, commandes, abonnements, avis, poids, notifications }
}

// ─── Préférences utilisateur ──────────────────────────────────────────────────

export async function getPreferences(userId: string) {
  return prisma.userPreferences.upsert({
    where: { userId },
    create: { userId },
    update: {},
  })
}

export async function updatePreferences(userId: string, data: Partial<{
  theme: string
  unitesMesure: string
  langue: string
  emailActif: boolean
  whatsappActif: boolean
  inAppActif: boolean
  notifCommandes: boolean
  notifAbonnement: boolean
  notifRappelRepas: boolean
  notifNouveaux: boolean
  newsletterActif: boolean
  consentAnalytics: boolean
  consentMarketing: boolean
}>) {
  // Synchro NewsletterSubscriber si le toggle newsletter change
  if (data.newsletterActif !== undefined) {
    const user = await prisma.user.findUnique({ where: { id: userId }, select: { email: true, nom: true } })
    if (user && !user.email.includes('@')) { /* skip if no valid email */ }
    if (user) {
      const existing = await prisma.newsletterSubscriber.findFirst({ where: { userId } })
      if (data.newsletterActif && (!existing || !existing.actif)) {
        // Réactiver ou créer
        const { subscribe } = await import('../../modules/newsletter/newsletter.service')
        subscribe(user.email, user.nom ?? undefined, userId, 'INSCRIPTION').catch(() => null)
      } else if (!data.newsletterActif && existing?.actif) {
        // Désabonner dans la table newsletter
        await prisma.newsletterSubscriber.update({
          where: { id: existing.id },
          data: { actif: false, desabonneLe: new Date() },
        })
      }
    }
  }

  return prisma.userPreferences.upsert({
    where: { userId },
    create: { userId, ...data },
    update: data,
  })
}

export async function changerMotDePasse(userId: string, currentPassword: string, newPassword: string) {
  const user = await prisma.user.findUnique({ where: { id: userId }, select: { password: true, email: true, nom: true } })
  if (!user) throw new Error('NOT_FOUND')
  const valid = await bcrypt.compare(currentPassword, user.password)
  if (!valid) throw new Error('MOT_DE_PASSE_INCORRECT')
  const hash = await bcrypt.hash(newPassword, 10)
  await prisma.user.update({
    where: { id: userId },
    data: { password: hash, tokenVersion: { increment: 1 } },
  })
  notifierMotDePasseChange(userId, user.nom ?? '', user.email).catch(() => null)
}

export async function updateProfilNutritionnel(userId: string, data: Partial<{
  objectif: string
  pathologie: string
  tempsCuisine: string
  taille: number
}>) {
  const profil = await prisma.profilNutritionnel.findUnique({ where: { userId } })
  if (!profil) throw new Error('PROFIL_INTROUVABLE')
  return prisma.profilNutritionnel.update({ where: { userId }, data })
}

export async function marquerToutesNotificationsLues(userId: string) {
  return prisma.notification.updateMany({ where: { userId, lu: false }, data: { lu: true } })
}

export async function supprimerToutesNotifications(userId: string) {
  return prisma.notification.deleteMany({ where: { userId } })
}
