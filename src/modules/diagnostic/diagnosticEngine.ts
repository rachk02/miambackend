import { ProfileType } from '@prisma/client'

export interface Reponse {
  questionKey: string
  reponse: string
}

export type PackType =
  | 'MINCEUR'
  | 'SANTE'
  | 'MAINTIEN'
  | 'RE_EQUILIBRAGE'
  | 'PRATICITE'
  | 'MOTIVATION'
  | 'APPRENTISSAGE'

export type OptionRepas = 'cuisiner' | 'livre' | 'les_deux'

export interface DiagnosticResult {
  profil: ProfileType
  modifier?: ProfileType
  packRecommande: PackType
  optionRepas: OptionRepas
  consultationRequise: boolean
  services: string[]
  produits: string[]
}

/* ─── Helpers ──────────────────────────────────────────────────────────────── */

function get(reponses: Reponse[], key: string): string {
  return reponses.find(r => r.questionKey === key)?.reponse ?? ''
}

function getObjectifs(reponses: Reponse[]): string[] {
  const raw = get(reponses, 'objectif')
  try {
    const parsed = JSON.parse(raw)
    if (Array.isArray(parsed)) return parsed as string[]
  } catch { /* single value legacy */ }
  return raw ? [raw] : []
}

function calcIMC(poids: string, taille: string): number {
  const p = parseFloat(poids)
  const t = parseFloat(taille)
  if (!p || !t || p <= 0 || t <= 0) return 0
  return p / ((t / 100) ** 2)
}

function getOptionRepas(prefCuisine: string, tempsCuisine: string): OptionRepas {
  const veutLivraison = prefCuisine === 'recevoir des repas livrés'
  const pasDeTemps   = tempsCuisine === 'presque pas'
  const peuDeTemps   = tempsCuisine === 'peu'
  const veutCuisiner = prefCuisine === 'cuisiner vous-même'

  if (veutLivraison || pasDeTemps) return 'livre'
  if (veutCuisiner && !peuDeTemps) return 'cuisiner'
  return 'les_deux'
}

/* ─── Arbre de décision ────────────────────────────────────────────────────── */

export function calculerProfil(reponses: Reponse[]): DiagnosticResult {
  const objectifs    = getObjectifs(reponses)
  const pathologie   = get(reponses, 'pathologie')
  const poids        = get(reponses, 'poids')
  const taille       = get(reponses, 'taille')
  const tempsCuisine = get(reponses, 'tempsCuisine')
  const prefCuisine  = get(reponses, 'prefCuisine')
  const motivation   = get(reponses, 'motivation')
  const accompagnement = get(reponses, 'accompagnement')
  const fruits       = get(reponses, 'fruits')
  const legumes      = get(reponses, 'legumes')

  const imc = calcIMC(poids, taille)
  const optionRepas = getOptionRepas(prefCuisine, tempsCuisine)
  const tempsFaible = tempsCuisine === 'peu' || tempsCuisine === 'presque pas'

  /* ÉTAPE 1 — SANTÉ (priorité absolue) */
  const pathologiesGraves = ['diabète', 'hypertension', 'cholestérol']
  if (pathologiesGraves.includes(pathologie)) {
    return {
      profil: ProfileType.SANTE,
      modifier: tempsFaible ? ProfileType.PRATICITE : undefined,
      packRecommande: 'SANTE',
      optionRepas,
      consultationRequise: true,
      services: ['consultation_nutritionnelle', 'menu_therapeutique', 'suivi_nutritionnel'],
      produits: ['fonio', 'farine-patate-douce', 'infusion-bio', 'jus-sans-sucre'],
    }
  }

  /* ÉTAPE 2 — MINCEUR */
  const veutMaigrir = objectifs.includes('Perdre du poids')
  const surpoids    = pathologie === 'surpoids'
  if (veutMaigrir || surpoids || imc >= 25) {
    return {
      profil: ProfileType.MINCEUR,
      modifier: tempsFaible ? ProfileType.PRATICITE : undefined,
      packRecommande: 'MINCEUR',
      optionRepas,
      consultationRequise: false,
      services: ['consultation_nutritionnelle', 'programme_minceur', 'menu_personnalise'],
      produits: ['vinaigre-ail', 'infusion-bio', 'jus-sans-sucre', 'salade-fruits'],
    }
  }

  /* ÉTAPE 3 — PRATICITÉ (objectif explicite ou aucun temps) */
  const veutGagnerTemps = objectifs.includes('Gagner du temps pour manger')
  if (veutGagnerTemps || tempsCuisine === 'presque pas') {
    return {
      profil: ProfileType.PRATICITE,
      packRecommande: 'PRATICITE',
      optionRepas: 'livre',
      consultationRequise: false,
      services: ['abonnement_livraison', 'menu_personnalise'],
      produits: ['jus-presses', 'yaourt', 'salade-fruits'],
    }
  }

  /* ÉTAPE 4 — RE_EQUILIBRAGE */
  const veutReeq = objectifs.includes('Manger plus sainement') || objectifs.includes('Améliorer ma santé')
  const mauvaisesHabitudes = fruits === 'rarement' || legumes === 'rarement'
  if (veutReeq || mauvaisesHabitudes) {
    return {
      profil: ProfileType.RE_EQUILIBRAGE,
      modifier: tempsFaible ? ProfileType.PRATICITE : undefined,
      packRecommande: 'RE_EQUILIBRAGE',
      optionRepas,
      consultationRequise: false,
      services: ['consultation_nutritionnelle', 'guide_alimentaire', 'menu_personnalise'],
      produits: ['fonio', 'epices', 'vinaigrettes'],
    }
  }

  /* ÉTAPE 5 — MAINTIEN */
  if (objectifs.includes('Maintenir mon poids')) {
    return {
      profil: ProfileType.MAINTIEN,
      packRecommande: 'MAINTIEN',
      optionRepas,
      consultationRequise: false,
      services: ['menu_personnalise', 'suivi_nutritionnel'],
      produits: ['jus-naturels', 'epices', 'yaourt'],
    }
  }

  /* ÉTAPE 6 — MOTIVATION */
  if (motivation === 'peu motivé' || accompagnement === 'oui') {
    return {
      profil: ProfileType.MOTIVATION,
      packRecommande: 'MOTIVATION',
      optionRepas,
      consultationRequise: false,
      services: ['consultation_nutritionnelle', 'coaching', 'suivi_nutritionnel'],
      produits: ['cafe-baobab', 'miel', 'infusion-bio'],
    }
  }

  /* DÉFAUT — RE_EQUILIBRAGE */
  return {
    profil: ProfileType.RE_EQUILIBRAGE,
    packRecommande: 'RE_EQUILIBRAGE',
    optionRepas,
    consultationRequise: false,
    services: ['consultation_nutritionnelle', 'guide_alimentaire', 'menu_personnalise'],
    produits: ['fonio', 'epices', 'vinaigrettes'],
  }
}
