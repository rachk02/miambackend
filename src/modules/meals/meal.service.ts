import { prisma } from '../../shared/config/database'
import { MealCategory, ProfileType } from '@prisma/client'
import { getRecetteTagsForProfil as getRecetteTags } from '../diagnostic/recommendationEngine'

// Loop 2 — projection : exclut contenu (JSON volumineux) des réponses de liste
const MENU_LIST_SELECT = {
  id:          true,
  nom:         true,
  description: true,
  categorie:   true,
  prix:        true,
  image:       true,
  isSpecial:   true,
  disponible:  true,
} as const

export async function listerMenus(filters: {
  categorie?: string
  isSpecial?: boolean
  disponible?: boolean
  page?: number
  limit?: number
}) {
  const page  = filters.page  ?? 1
  // Loop 2 — cap à 50 : protège contre les payload surdimensionnées
  const limit = Math.min(filters.limit ?? 20, 50)
  const skip  = (page - 1) * limit

  const where: Record<string, unknown> = {}
  if (filters.categorie && Object.values(MealCategory).includes(filters.categorie as MealCategory)) {
    where.categorie = filters.categorie as MealCategory
  }
  if (filters.isSpecial !== undefined) where.isSpecial = filters.isSpecial
  if (filters.disponible !== undefined) where.disponible = filters.disponible

  const [menus, total] = await Promise.all([
    prisma.menu.findMany({ where, select: MENU_LIST_SELECT, orderBy: { categorie: 'asc' }, skip, take: limit }),
    prisma.menu.count({ where }),
  ])

  return { menus, pagination: { page, limit, total, totalPages: Math.ceil(total / limit) } }
}

export async function getMenuDuJour() {
  const today = new Date().toISOString().split('T')[0]
  const adminMenus = await prisma.menuDuJourAdmin.findMany({
    where:   { date: today },
    include: { Menu: { select: MENU_LIST_SELECT } },
    orderBy: { categorie: 'asc' },
  })
  return adminMenus.map(m => m.Menu)
}

export async function getRecettes() {
  return prisma.recette.findMany({
    where: { statut: 'PUBLISHED' },
    orderBy: { createdAt: 'desc' },
    include: { Nutrition: true }
  })
}

export async function getRecettesByTags(tags: string[]) {
  return prisma.recette.findMany({
    where: {
      statut: 'PUBLISHED',
      tags: { hasSome: tags },
    },
    orderBy: [{ isFeatured: 'desc' }, { createdAt: 'desc' }],
    include: { Nutrition: true },
    take: 12,
  })
}

export function getRecetteTagsForProfil(profil: string): string[] {
  return getRecetteTags(profil as ProfileType)
}

export async function getMenu(id: string) {
  // Loops 5-10 — filtre disponible:true obligatoire : un menu inactif ne doit pas
  // être accessible via son ID sur les routes publiques
  const menu = await prisma.menu.findUnique({ where: { id, disponible: true } })
  if (!menu) throw new Error('NOT_FOUND')
  return menu
}
