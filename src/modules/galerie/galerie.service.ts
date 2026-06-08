import { prisma } from '../../shared/config/database'
import { MediaType, GalerieTag, Prisma } from '@prisma/client'

// ─── Bannières ──────────────────────────────────────────────────────

const BANNER_LIST_SELECT = {
  id: true,
  titre: true,
  description: true,
  actif: true,
  ordre: true,
  dateEvenement: true,
  lieu: true,
  auteur: true,
  createdAt: true,
  updatedAt: true,
  _count: { select: { medias: true } },
  medias: { select: { tags: true }, take: 5 },
} as const


export async function listerBannières(filters: {
  actif?: boolean
  page?: number
  limit?: number
  search?: string
  tag?: string
  type?: string
  orderBy?: 'ordre' | 'date'
}) {
  const page = filters.page ?? 1
  const limit = Math.min(filters.limit ?? 50, 100)
  const skip = (page - 1) * limit

  const where: Prisma.GalerieBannerWhereInput = {}
  if (filters.actif !== undefined) where.actif = filters.actif

  if (filters.search) {
    const s = filters.search
    where.OR = [
      { titre: { contains: s, mode: 'insensitive' } },
      { description: { contains: s, mode: 'insensitive' } },
      { lieu: { contains: s, mode: 'insensitive' } },
      { medias: { some: { titre: { contains: s, mode: 'insensitive' } } } },
    ]
  }

  if (filters.tag) {
    where.medias = { some: { tags: { has: filters.tag as GalerieTag } } }
  }

  // Filtre par type de média
  if (filters.type) {
    const existingMediasFilter = (where.medias ?? {}) as Prisma.GalerieMediaListRelationFilter
    const existingSome = (existingMediasFilter.some ?? {}) as Prisma.GalerieMediaWhereInput
    where.medias = {
      ...existingMediasFilter,
      some: {
        ...existingSome,
        type: filters.type as MediaType,
      },
    }
  }

  const orderBy = filters.orderBy === 'date'
    ? [{ createdAt: 'desc' as const }]
    : [{ ordre: 'asc' as const }, { createdAt: 'desc' as const }]

  const [items, total] = await Promise.all([
    prisma.galerieBanner.findMany({
      where,
      select: BANNER_LIST_SELECT,
      orderBy,
      skip,
      take: limit,
    }),
    prisma.galerieBanner.count({ where }),
  ])

  return {
    items,
    pagination: { page, limit, total, totalPages: Math.ceil(total / limit) },
  }
}

export async function getBanner(id: string, mediaType?: string) {
  const banner = await prisma.galerieBanner.findUnique({
    where: { id },
    include: {
      medias: {
        where: mediaType ? { type: mediaType as MediaType } : {},
        orderBy: [{ ordre: 'asc' as const }, { createdAt: 'desc' as const }],
      },
    },
  })
  if (!banner) throw new Error('NOT_FOUND')
  return banner
}

export async function creerBanner(data: {
  titre: string
  description?: string
  dateEvenement?: Date
  lieu?: string
  auteur?: string
  ordre?: number
}) {
  const maxOrdre = await prisma.galerieBanner.aggregate({ _max: { ordre: true } })
  return prisma.galerieBanner.create({
    data: {
      titre: data.titre,
      description: data.description,
      dateEvenement: data.dateEvenement,
      lieu: data.lieu,
      auteur: data.auteur,
      ordre: data.ordre ?? (maxOrdre._max.ordre ?? -1) + 1,
    },
    select: BANNER_LIST_SELECT,
  })
}

export async function modifierBanner(
  id: string,
  data: {
    titre?: string
    description?: string | null
    actif?: boolean
    ordre?: number
    dateEvenement?: Date | null
    lieu?: string | null
    auteur?: string | null
    tags?: GalerieTag[]
  }
) {
  const existing = await prisma.galerieBanner.findUnique({ where: { id } })
  if (!existing) throw new Error('NOT_FOUND')

  const { tags, ...bannerData } = data

  if (tags !== undefined) {
    await prisma.galerieMedia.updateMany({
      where: { bannerId: id },
      data: { tags },
    })
  }

  return prisma.galerieBanner.update({
    where: { id },
    data: bannerData,
    select: BANNER_LIST_SELECT,
  })
}

export async function supprimerBanner(id: string) {
  const existing = await prisma.galerieBanner.findUnique({ where: { id } })
  if (!existing) throw new Error('NOT_FOUND')

  await prisma.galerieMedia.deleteMany({ where: { bannerId: id } })
  await prisma.galerieBanner.delete({ where: { id } })
  return true
}

export async function reorderBanners(ids: string[]) {
  const updates = ids.map((id, index) =>
    prisma.galerieBanner.update({ where: { id }, data: { ordre: index } })
  )
  return prisma.$transaction(updates)
}

// ─── Médias sous bannière ────────────────────────────────────────────

const MEDIA_SELECT = {
  id: true,
  type: true,
  url: true,
  thumbnail: true,
  titre: true,
  description: true,
  tags: true,
  ordre: true,
  createdAt: true,
  bannerId: true,
} as const

export async function ajouterMedia(
  bannerId: string,
  data: {
    type: MediaType
    url: string
    thumbnail?: string
    titre?: string
    description?: string
    tags?: GalerieTag[]
    ordre?: number
  }
) {
  const banner = await prisma.galerieBanner.findUnique({ where: { id: bannerId } })
  if (!banner) throw new Error('BANNER_NOT_FOUND')

  const maxOrdre = await prisma.galerieMedia.aggregate({
    where: { bannerId },
    _max: { ordre: true },
  })

  return prisma.galerieMedia.create({
    data: {
      type: data.type,
      url: data.url,
      thumbnail: data.thumbnail,
      titre: data.titre,
      description: data.description,
      tags: data.tags ?? [],
      ordre: data.ordre ?? (maxOrdre._max.ordre ?? -1) + 1,
      bannerId,
    },
    select: MEDIA_SELECT,
  })
}

export async function modifierMedia(
  id: string,
  data: {
    type?: MediaType
    url?: string
    thumbnail?: string | null
    titre?: string | null
    description?: string | null
    tags?: GalerieTag[]
    ordre?: number
  }
) {
  const existing = await prisma.galerieMedia.findUnique({ where: { id } })
  if (!existing) throw new Error('NOT_FOUND')

  return prisma.galerieMedia.update({
    where: { id },
    data,
    select: MEDIA_SELECT,
  })
}

export async function supprimerMedia(id: string) {
  const existing = await prisma.galerieMedia.findUnique({ where: { id } })
  if (!existing) throw new Error('NOT_FOUND')

  return prisma.galerieMedia.delete({ where: { id } })
}

export async function reorderMedias(ids: string[]) {
  const updates = ids.map((id, index) =>
    prisma.galerieMedia.update({ where: { id }, data: { ordre: index } })
  )
  return prisma.$transaction(updates)
}

// ─── Statistiques ──────────────────────────────────────────────────

export async function getStats() {
  const [total, actifCount, mediasCount, allMedias] = await Promise.all([
    prisma.galerieBanner.count(),
    prisma.galerieBanner.count({ where: { actif: true } }),
    prisma.galerieMedia.count(),
    prisma.galerieMedia.findMany({ select: { tags: true } }),
  ])

  const parTag: Record<string, number> = {}
  for (const m of allMedias) {
    for (const tag of m.tags) {
      parTag[tag] = (parTag[tag] || 0) + 1
    }
  }

  return {
    total,
    publiees: actifCount,
    brouillons: total - actifCount,
    totalMedias: mediasCount,
    parTag,
  }
}

// ─── Upload batch (création rapide bannière + médias) ────────────────

export async function creerBannerAvecMedias(data: {
  titre: string
  description?: string
  dateEvenement?: Date
  lieu?: string
  auteur?: string
  actif?: boolean
  medias: Array<{
    type: MediaType
    url: string
    thumbnail?: string
    titre?: string
    description?: string
    tags?: GalerieTag[]
  }>
}) {
  const maxOrdre = await prisma.galerieBanner.aggregate({ _max: { ordre: true } })

  return prisma.galerieBanner.create({
    data: {
      titre: data.titre,
      description: data.description,
      dateEvenement: data.dateEvenement,
      lieu: data.lieu,
      auteur: data.auteur,
      actif: data.actif ?? false,
      ordre: (maxOrdre._max.ordre ?? -1) + 1,
      medias: {
        create: data.medias.map((m, i) => ({
          type: m.type,
          url: m.url,
          thumbnail: m.thumbnail,
          titre: m.titre,
          description: m.description,
          tags: m.tags ?? [],
          ordre: i,
        })),
      },
    },
    include: {
      medias: { orderBy: { ordre: 'asc' } },
    },
  })
}

// ─── Hero carousel (images aléatoires issues des bannières actives) ──

export async function getRandomHeroMedias(limit = 10) {
  const medias = await prisma.$queryRawUnsafe<Array<{
    id: string; type: string; url: string; thumbnail: string | null
    titre: string | null; description: string | null; tags: string[]
    ordre: number; "createdAt": Date; bannerId: string
  }>>(
    `SELECT gm.id, gm.type, gm.url, gm.thumbnail, gm.titre, gm.description,
            gm.tags, gm.ordre, gm."createdAt", gm."bannerId"
     FROM "GalerieMedia" gm
     INNER JOIN "GalerieBanner" gb ON gb.id = gm."bannerId"
     WHERE gm.type = 'IMAGE' AND gb.actif = true
     ORDER BY RANDOM()
     LIMIT $1`,
    limit,
  )
  return medias
}
