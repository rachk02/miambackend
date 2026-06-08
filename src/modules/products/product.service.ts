import { prisma } from '../../shared/config/database'
import { ProductCategory } from '@prisma/client'

// Loop 2 — projection liste : exclut les avis bruts (agrégation séparée sur la fiche)
const PRODUIT_LIST_SELECT = {
  id:          true,
  nom:         true,
  description: true,
  categorie:   true,
  tags:        true,
  prix:        true,
  prixPromo:   true,
   image:       true,
   images:      true,
  disponible:  true,
  stock:       true,
  createdAt:   true,
  _count:      { select: { Avis: true } },
} as const

export async function listerProduits(filters: {
  categorie?: string
  tags?: string
  prixMin?: number
  prixMax?: number
  disponible?: boolean
  page?: number
  limit?: number
}) {
  const page  = filters.page  ?? 1
  // Loop 2 — cap à 50 pour protéger contre les payload surdimensionnées
  const limit = Math.min(filters.limit ?? 20, 50)
  const skip  = (page - 1) * limit

  // Loop 3 — disponible:true par défaut sur les routes publiques
  const where: Record<string, unknown> = {
    disponible: filters.disponible ?? true,
  }

  if (filters.categorie && Object.values(ProductCategory).includes(filters.categorie as ProductCategory)) {
    where.categorie = filters.categorie as ProductCategory
  }
  if (filters.tags) {
    where.tags = { hasSome: filters.tags.split(',').map((t) => t.trim()) }
  }
  if (filters.prixMin !== undefined || filters.prixMax !== undefined) {
    where.prix = {
      ...(filters.prixMin !== undefined && { gte: filters.prixMin }),
      ...(filters.prixMax !== undefined && { lte: filters.prixMax }),
    }
  }

  const [produits, total] = await Promise.all([
    prisma.produit.findMany({
      where,
      select:  PRODUIT_LIST_SELECT,
      orderBy: { createdAt: 'desc' },
      skip,
      take:    limit,
    }),
    prisma.produit.count({ where }),
  ])

  return { produits, pagination: { page, limit, total, totalPages: Math.ceil(total / limit) } }
}

export async function getProduit(id: string) {
  // Loops 5-10 — findFirst permet le filtre disponible:true en plus de l'id unique
  const produit = await prisma.produit.findFirst({
    where: { id, disponible: true },
    select: {
      id:                   true,
      nom:                  true,
      description:          true,
      categorie:            true,
      tags:                 true,
      prix:                 true,
      prixPromo:            true,
      image:                true,
      images:               true,
      disponible:           true,
      stock:                true,
      valeurNutritionnelle: true,
      composition:          true,
    },
  })
  if (!produit) throw new Error('NOT_FOUND')

  const [stats, avis] = await Promise.all([
    prisma.avis.aggregate({
      where:  { produitId: id },
      _avg:   { note: true },
      _count: { note: true },
    }),
    prisma.avis.findMany({
      where:   { produitId: id },
      include: { User: { select: { id: true, nom: true } } },
      orderBy: { createdAt: 'desc' },
      take:    20,
    }),
  ])

  // Normaliser User (Prisma) → user (frontend interface)
  const avisNorm = avis.map(({ User, ...rest }) => ({ ...rest, user: User }))

  return {
    ...produit,
    noteMoyenne: stats._avg.note  ?? null,
    nombreAvis:  stats._count.note,
    avis: avisNorm,
  }
}

export async function creerAvis(userId: string, produitId: string, note: number, commentaire?: string, titre?: string) {
  // Loop 4 — integer strict : 1.5 passe le check <1||>5 mais doit être rejeté
  if (!Number.isInteger(note) || note < 1 || note > 5) throw new Error('NOTE_INVALIDE')

  // Loop 4 — vérifier que le produit existe et est actif
  const produit = await prisma.produit.findFirst({ where: { id: produitId, disponible: true }, select: { id: true } })
  if (!produit) throw new Error('PRODUIT_INTROUVABLE')

  try {
    const created = await prisma.avis.create({
      data:    { userId, produitId, note, titre, commentaire },
      include: { User: { select: { id: true, nom: true } } },
    })
    // Normaliser User → user
    const { User, ...rest } = created
    return { ...rest, user: User }
  } catch (err: unknown) {
    // Loops 5-10 — P2002 = @@unique([userId, produitId]) violé → conflit explicite
    if (err instanceof Error && (err as { code?: string }).code === 'P2002') {
      throw new Error('AVIS_EXISTANT', { cause: err })
    }
    throw err
  }
}

export async function getAvisProduit(produitId: string, page = 1, limit = 20) {
  // Loop 11 — pagination : un produit populaire peut avoir des centaines d'avis
  const cappedLimit = Math.min(limit, 50)
  const skip = (page - 1) * cappedLimit

  // Loop 11 — vérifier l'existence du produit (ID inexistant ne doit pas retourner [])
  const produit = await prisma.produit.findUnique({ where: { id: produitId }, select: { id: true } })
  if (!produit) throw new Error('NOT_FOUND')

  const [avis, total] = await Promise.all([
    prisma.avis.findMany({
      where:   { produitId },
      include: { User: { select: { id: true, nom: true } } },
      orderBy: { createdAt: 'desc' },
      skip,
      take:    cappedLimit,
    }),
    prisma.avis.count({ where: { produitId } }),
  ])

  const avisNorm = avis.map(({ User, ...rest }) => ({ ...rest, user: User }))
  return { avis: avisNorm, pagination: { page, limit: cappedLimit, total, totalPages: Math.ceil(total / cappedLimit) } }
}
