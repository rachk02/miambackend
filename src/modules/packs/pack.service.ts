import { PackType } from '@prisma/client'
import { prisma } from '../../shared/config/database'

const FORMULES_FALLBACK = {
  detox: [
    { nom: 'Cuisiner soi-même', duree: 21, prix: 40000, categoriesRepas: [], typeLivraison: 'AUTONOME' },
    { nom: 'Livraison PdJ + Déjeuner', duree: 21, prix: 110000, categoriesRepas: ['PETIT_DEJEUNER', 'DEJEUNER'], typeLivraison: 'LIVRAISON' },
    { nom: 'Livraison Déjeuner + Dîner', duree: 21, prix: 110000, categoriesRepas: ['DEJEUNER', 'DINER'], typeLivraison: 'LIVRAISON' },
    { nom: 'Livraison PdJ + Déjeuner + Dîner', duree: 21, prix: 155000, repasInclus: 63, categoriesRepas: ['PETIT_DEJEUNER', 'DEJEUNER', 'DINER'], typeLivraison: 'LIVRAISON' },
  ],
  maintien: [
    { nom: 'Déjeuner', duree: 21, prix: 90000, categoriesRepas: ['DEJEUNER'] },
    { nom: 'Déjeuner + Dîner', duree: 21, prix: 170000, repasInclus: 42, categoriesRepas: ['DEJEUNER', 'DINER'] },
    { nom: 'PdJ + Déjeuner + Dîner', duree: 21, prix: 250000, repasInclus: 63, categoriesRepas: ['PETIT_DEJEUNER', 'DEJEUNER', 'DINER'] },
  ],
  sante: [
    { nom: 'PdJ + Déjeuner + Dîner', duree: 21, prix: 230000, repasInclus: 63, categoriesRepas: ['PETIT_DEJEUNER', 'DEJEUNER', 'DINER'] },
    { nom: 'Déjeuner + Dîner', duree: 21, prix: 160000, repasInclus: 42, categoriesRepas: ['DEJEUNER', 'DINER'] },
    { nom: 'PdJ + Déjeuner + Dîner 30j', duree: 30, prix: 330000, repasInclus: 90, categoriesRepas: ['PETIT_DEJEUNER', 'DEJEUNER', 'DINER'] },
  ],
}

const PACKS_FALLBACK = [
  {
    slug: 'detox',
    nom: 'Detox',
    tagline: 'Perte de poids & détox',
    description: 'Perte de poids, détox, discipline alimentaire. Idéal pour perdre du poids et installer de bonnes habitudes.',
    packType: PackType.DETOX_MINCEUR,
    icon: '🥗',
    couleur: '#1f3817',
    couleurFond: '#f0f7ed',
    badge: 'Le plus populaire',
    avantages: ['Plan alimentaire adapté', '3 consultations', 'Journal photo + rappels', '50 recettes personnalisées', 'Suivi WhatsApp quotidien'],
    menuSample: ['Petit-déjeuner: bowl oat au baobab', 'Déjeuner: poulet grillé + fonio', 'Dîner: soupe chômeur'],
    ideal: 'Perte de poids & détox',
    consultationRequise: false,
    formules: FORMULES_FALLBACK.detox,
  },
  {
    slug: 'sante',
    nom: 'Santé',
    tagline: 'Diabète, hypertension, cholestérol',
    description: 'Pour les personnes avec des problèmes de santé. Consultation initiale obligatoire avec notre nutritionniste.',
    packType: PackType.SANTE,
    icon: '❤️',
    couleur: '#b91c1c',
    couleurFond: '#fef2f2',
    badge: 'Consultation obligatoire',
    avantages: ['Consultation initiale obligatoire', 'Suivi médicalisé', 'Plan alimentaire adapté', 'Consultations illimitées', 'Groupe WhatsApp privé'],
    menuSample: ['Petit-déjeuner: tisane + pain complet', 'Déjeuner: poisson + riz brun', 'Dîner: salade composée'],
    ideal: 'Diabète, hypertension, cholestérol',
    consultationRequise: true,
    formules: FORMULES_FALLBACK.sante,
  },
  {
    slug: 'maintien',
    nom: 'Maintien',
    tagline: 'Stabiliser & continuer',
    description: 'Pour stabiliser votre poids et maintenir une bonne alimentation. Idéal après un programme detox.',
    packType: PackType.MAINTIEN,
    icon: '⚖️',
    couleur: '#437032',
    couleurFond: '#f0f7ed',
    avantages: ['Plan alimentaire équilibré', '1 consultation par semaine', 'Journal simple', 'Rappels hebdo', 'Accès boutique prioritaire'],
    menuSample: ['Petit-déjeuner: yaourts + fruits', 'Déjeuner: plats variés', 'Dîner: léger'],
    ideal: 'Stabiliser & continuer',
    consultationRequise: false,
    formules: FORMULES_FALLBACK.maintien,
  },
]

const PROGRAMME_INCLUDE = {
  Programme: {
    include: {
      formules: {
        where: { actif: true },
        select: {
          id: true,
          nom: true,
          description: true,
          duree: true,
          prix: true,
          repasInclus: true,
          categoriesRepas: true,
          typeLivraison: true,
          pathologiesActives: true,
          pathologiesCibles: true,
          ordre: true,
        },
        orderBy: { ordre: 'asc' as const },
      },
    },
  },
}

export async function listerPacks() {
  const packs = await prisma.pack.findMany({
    where: { actif: true },
    include: PROGRAMME_INCLUDE,
    orderBy: { createdAt: 'asc' },
  })
  if (packs.length === 0) return PACKS_FALLBACK
  return packs.map(p => ({
    ...p,
    formules: p.Programme?.formules ?? [],
  }))
}

export async function getPack(slug: string) {
  const pack = await prisma.pack.findUnique({
    where: { slug },
    include: PROGRAMME_INCLUDE,
  })
  if (!pack) {
    return PACKS_FALLBACK.find(p => p.slug === slug) ?? null
  }
  return {
    ...pack,
    formules: pack.Programme?.formules ?? [],
  }
}
