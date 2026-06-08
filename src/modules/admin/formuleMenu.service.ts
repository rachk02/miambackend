import { PathologieCible } from '@prisma/client'
import { prisma } from '../../shared/config/database'

export const PATHOLOGIE_CIBLE_VALUES = Object.values(PathologieCible)

export async function listerFormuleMenus(formuleId?: string) {
  const where = formuleId ? { formuleId } : {}
  const items = await prisma.formuleMenu.findMany({
    where,
    include: {
      Formule: { select: { id: true, nom: true, programmeId: true, programme: { select: { nom: true, slug: true } } } },
      Menu: { select: { id: true, nom: true, categorie: true, prix: true, disponible: true } },
    },
    orderBy: [
      { Formule: { programme: { nom: 'asc' } } },
      { Formule: { nom: 'asc' } },
      { pathologieCible: 'asc' },
    ],
  })
  return items
}

export async function getFormuleMenuById(id: string) {
  const item = await prisma.formuleMenu.findUnique({
    where: { id },
    include: {
      Formule: { select: { id: true, nom: true, programmeId: true, programme: { select: { nom: true, slug: true } } } },
      Menu: { select: { id: true, nom: true, categorie: true, prix: true, disponible: true, contenu: true } },
    },
  })
  return item
}

export async function creerFormuleMenu(data: {
  formuleId: string
  menuId: string
  pathologieCible: PathologieCible
}) {
  const formule = await prisma.programmeFormule.findUnique({ where: { id: data.formuleId } })
  if (!formule) throw new Error('FORMULE_NOT_FOUND')

  const menu = await prisma.menu.findUnique({ where: { id: data.menuId } })
  if (!menu) throw new Error('MENU_NOT_FOUND')

  const existing = await prisma.formuleMenu.findUnique({
    where: { formuleId_menuId_pathologieCible: { formuleId: data.formuleId, menuId: data.menuId, pathologieCible: data.pathologieCible } },
  })
  if (existing) throw new Error('DUPLICATE_ENTRY')

  const item = await prisma.formuleMenu.create({
    data,
    include: {
      Formule: { select: { id: true, nom: true, programmeId: true, programme: { select: { nom: true, slug: true } } } },
      Menu: { select: { id: true, nom: true, categorie: true, prix: true, disponible: true } },
    },
  })
  return item
}

export async function modifierFormuleMenu(
  id: string,
  data: { formuleId?: string; menuId?: string; pathologieCible?: PathologieCible },
) {
  const existing = await prisma.formuleMenu.findUnique({ where: { id } })
  if (!existing) throw new Error('NOT_FOUND')

  const formuleId = data.formuleId ?? existing.formuleId
  const menuId = data.menuId ?? existing.menuId
  const pathologieCible = data.pathologieCible ?? existing.pathologieCible
  const changed = data.formuleId !== undefined || data.menuId !== undefined || data.pathologieCible !== undefined
  if (changed) {
    const dup = await prisma.formuleMenu.findUnique({
      where: { formuleId_menuId_pathologieCible: { formuleId, menuId, pathologieCible } },
    })
    if (dup && dup.id !== id) throw new Error('DUPLICATE_ENTRY')
  }

  if (data.formuleId) {
    const formule = await prisma.programmeFormule.findUnique({ where: { id: data.formuleId } })
    if (!formule) throw new Error('FORMULE_NOT_FOUND')
  }
  if (data.menuId) {
    const menu = await prisma.menu.findUnique({ where: { id: data.menuId } })
    if (!menu) throw new Error('MENU_NOT_FOUND')
  }

  const item = await prisma.formuleMenu.update({
    where: { id },
    data,
    include: {
      Formule: { select: { id: true, nom: true, programmeId: true, programme: { select: { nom: true, slug: true } } } },
      Menu: { select: { id: true, nom: true, categorie: true, prix: true, disponible: true } },
    },
  })
  return item
}

export async function supprimerFormuleMenu(id: string) {
  const existing = await prisma.formuleMenu.findUnique({ where: { id } })
  if (!existing) throw new Error('NOT_FOUND')
  await prisma.formuleMenu.delete({ where: { id } })
  return { deleted: true }
}

export async function syncFormuleMenus(
  formuleId: string,
  pathologieCible: PathologieCible,
  menuIds: string[],
) {
  await prisma.$transaction(async (tx) => {
    await tx.formuleMenu.deleteMany({
      where: {
        formuleId,
        pathologieCible,
        menuId: { notIn: menuIds },
      },
    })

    const existing = await tx.formuleMenu.findMany({
      where: { formuleId, pathologieCible },
      select: { menuId: true },
    })
    const existingIds = new Set(existing.map(e => e.menuId))
    const toCreate = menuIds
      .filter(mid => !existingIds.has(mid))
      .map(menuId => ({ formuleId, menuId, pathologieCible }))

    if (toCreate.length > 0) {
      await tx.formuleMenu.createMany({ data: toCreate })
    }
  })

  return { synced: true }
}
