import { ProfileType, PackType } from '@prisma/client'
import { DiagnosticResult } from './diagnosticEngine'

// ─── Interfaces ───────────────────────────────────────────────────────────────────

export interface RecommendationResult {
  packs: PackType[]
  produits: { id: string; nom: string; prix: number; emoji: string; tags: string[] }[]
  services: string[]
  consultationRequise: boolean
  produitTags: string[]
  recetteTags: string[]
}

type ProduitReco = { id: string; nom: string; prix: number; emoji: string; tags: string[] }

// ─── Table PRODUITS by category ────────────────────────────────────────────────

const PRODUITS_PAR_TAG: Record<string, ProduitReco[]> = {
  'minceur-equilibre': [
    { id: 'vinaigre-ail', nom: 'Vinaigre d\'ail', prix: 2500, emoji: '🧄', tags: ['minceur-equilibre'] },
    { id: 'jus-sans-sucre', nom: 'Jus sans sucre', prix: 2000, emoji: '🧃', tags: ['minceur-equilibre'] },
    { id: 'salade-fruits', nom: 'Salade de fruits', prix: 1500, emoji: '🥗', tags: ['minceur-equilibre'] },
  ],
  'cerealiers': [
    { id: 'fonio', nom: 'Fonio précuit', prix: 3500, emoji: '🌾', tags: ['cerealiers'] },
    { id: 'couscous-patate', nom: 'Couscous patate douce', prix: 3000, emoji: '🍲', tags: ['cerealiers'] },
    { id: 'farine-patate', nom: 'Farine de patate douce', prix: 2500, emoji: '🌾', tags: ['cerealiers'] },
  ],
  'naturels-immunite': [
    { id: 'miel', nom: 'Miel naturel', prix: 3500, emoji: '🍯', tags: ['naturels-immunite'] },
    { id: 'infusion', nom: 'Infusion bio', prix: 1500, emoji: '🍵', tags: ['naturels-immunite'] },
    { id: 'cafe-baobab', nom: 'Café baobab bio', prix: 4000, emoji: '☕', tags: ['naturels-immunite'] },
  ],
  'frais': [
    { id: 'yaourt', nom: 'Yaourt', prix: 1000, emoji: '🥛', tags: ['frais'] },
    { id: 'jus-presse', nom: 'Jus frais pressé', prix: 2000, emoji: '🧃', tags: ['frais'] },
    { id: 'salade-fruits-frais', nom: 'Salade de fruits', prix: 1500, emoji: '🥗', tags: ['frais'] },
  ],
  'culinaires': [
    { id: 'epices', nom: 'Épices naturelles', prix: 3000, emoji: '🌶', tags: ['culinaires'] },
    { id: 'vinaigrette', nom: 'Vinaigrette maison', prix: 1500, emoji: '🫒', tags: ['culinaires'] },
  ],
}

// ─── Table SERVICES by profil ─────────────────────────────────────────────────

const SERVICES_PAR_PROFIL: Record<ProfileType, string[]> = {
  MINCEUR: ['consultation', 'programme-minceur', 'menu-personnalise'],
  RE_EQUILIBRAGE: ['consultation', 'guide-alimentaire', 'menu-personnalise'],
  SANTE: ['consultation', 'menu-therapeutique', 'suivi-nutritionnel'],
  PRATICITE: ['abonnement-repas', 'menu-personnalise'],
  MOTIVATION: ['consultation', 'suivi-nutritionnel', 'programme-personnalise'],
  APPRENTISSAGE: ['guide-alimentaire', 'consultation', 'menu-simple'],
  MAINTIEN: ['consultation', 'guide-alimentaire', 'menu-equilibre'],
}

// ─── Table PACKS by profil ───────────────────────────────────────────────────

const PACKS_PAR_PROFIL: Record<ProfileType, PackType[]> = {
  MINCEUR: [PackType.DETOX_MINCEUR],
  RE_EQUILIBRAGE: [PackType.DETOX_MINCEUR],
  SANTE: [PackType.SANTE],
  PRATICITE: [PackType.DETOX_MINCEUR, PackType.MAINTIEN],
  MOTIVATION: [PackType.DETOX_MINCEUR],
  APPRENTISSAGE: [PackType.DETOX_MINCEUR],
  MAINTIEN: [PackType.MAINTIEN],
}

// ─── Table TAGS by profil ────────────────────────────────────────────────

const TAGS_PAR_PROFIL: Record<ProfileType, string[]> = {
  MINCEUR: ['minceur-equilibre', 'frais'],
  RE_EQUILIBRAGE: ['cereales', 'culinaires'],
  SANTE: ['cereales', 'naturels-immunite'],
  PRATICITE: ['frais', 'naturels-immunite'],
  MOTIVATION: ['naturels-immunite'],
  APPRENTISSAGE: ['culinaires'],
  MAINTIEN: ['cereales', 'frais'],
}

// ─── Table RECETTE TAGS by profil ───────────────────────────────────────
// Chaque profil reçoit des recettes dont les tags correspondent à ses besoins.

const RECETTES_TAGS_PAR_PROFIL: Record<ProfileType, string[]> = {
  MINCEUR: ['minceur-equilibre', 'frais'],
  RE_EQUILIBRAGE: ['cerealiers', 'culinaires'],
  SANTE: ['cerealiers', 'naturels-immunite'],
  PRATICITE: ['frais', 'naturels-immunite'],
  MOTIVATION: ['naturels-immunite'],
  APPRENTISSAGE: ['culinaires'],
  MAINTIEN: ['cerealiers', 'frais'],
}

// ─── Helpers ────────────────────────────────────────────────────────────────────────

function dedup<T>(arr: T[]): T[] {
  return Array.from(new Set(arr))
}

function produitsParTags(tags: string[]): ProduitReco[] {
  const seen = new Map<string, ProduitReco>()
  for (const tag of tags) {
    const prods = PRODUITS_PAR_TAG[tag] ?? []
    for (const p of prods) {
      if (!seen.has(p.id)) seen.set(p.id, p)
    }
  }
  return Array.from(seen.values())
}

// ─── Helpers for recettes tags ────────────────────────────────────────────

export function getRecetteTagsForProfil(profil: ProfileType, modifier?: ProfileType | null): string[] {
  if (!RECETTES_TAGS_PAR_PROFIL[profil]) {
    throw new Error(`PROFIL_INCONNU:${profil}`)
  }
  let tags = [...RECETTES_TAGS_PAR_PROFIL[profil]]
  if (modifier === ProfileType.PRATICITE) {
    tags = dedup([...tags, ...RECETTES_TAGS_PAR_PROFIL[ProfileType.PRATICITE]])
  }
  return tags
}

// ─── Main engine ────────────────────────────────────────────────────────────────

export function getRecommendations(result: DiagnosticResult): RecommendationResult {
  const profil = result.profil

  // Check profil exists
  if (!PACKS_PAR_PROFIL[profil]) {
    throw new Error(`PROFIL_INCONNU:${profil}`)
  }

  // Get base recommendations
  const packs = [...PACKS_PAR_PROFIL[profil]]
  let tags = [...TAGS_PAR_PROFIL[profil]]
  let services = [...SERVICES_PAR_PROFIL[profil]]
  let recetteTags = [...RECETTES_TAGS_PAR_PROFIL[profil]]

  // Apply modifier (MINCEUR + PRATICITE)
  if (result.modifier === ProfileType.PRATICITE) {
    tags = dedup([...tags, ...TAGS_PAR_PROFIL[ProfileType.PRATICITE]])
    services = dedup([...services, ...SERVICES_PAR_PROFIL[ProfileType.PRATICITE]])
    recetteTags = dedup([...recetteTags, ...RECETTES_TAGS_PAR_PROFIL[ProfileType.PRATICITE]])
  }

  // Get produits
  let produits = produitsParTags(tags)

  // Add specific produits based on objectif
  if (profil === ProfileType.MINCEUR) {
    produits = [
      ...produits,
      PRODUITS_PAR_TAG['minceur-equilibre'][0], // vinaigre d'ail
      PRODUITS_PAR_TAG['naturels-immunite'][1], // infusion
    ].filter((p, i, arr) => arr.findIndex(x => x.id === p.id) === i)
  }

  return {
    packs,
    produits: produits.slice(0, 6),
    services: dedup(services),
    consultationRequise: profil === ProfileType.SANTE,
    produitTags: dedup(tags),
    recetteTags: dedup(recetteTags),
  }
}
