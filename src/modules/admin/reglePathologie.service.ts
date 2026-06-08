import { PathologieCible } from '@prisma/client'
import { prisma } from '../../shared/config/database'

export const PATHOLOGIE_CIBLE_VALUES = Object.values(PathologieCible) as PathologieCible[]

/** Ordre de priorité pour résoudre les conflits entre pathologies */
export const PATHO_PRIORITY: Record<string, number> = {
  DIABETE:      1,
  HYPERTENSION: 2,
  CHOLESTEROL:  3,
  SURPOIDS:     4,
  TOUS:         5,
}

type CreateRegleData = {
  pathologieCible: PathologieCible
  menuExcluId: string
  menuSubstitueId?: string | null
  formuleId?: string | null
  description?: string | null
  actif?: boolean
}

type UpdateRegleData = Partial<CreateRegleData>

// ─── Versioning ─────────────────────────────────────────────────────────────────

export async function getCurrentRegleVersion(): Promise<number> {
  const result = await prisma.regleSubstitutionPathologie.aggregate({
    _max: { version: true },
  })
  return result._max.version ?? 0
}

async function nextVersion(): Promise<number> {
  const current = await getCurrentRegleVersion()
  return current + 1
}

// ─── CRUD ───────────────────────────────────────────────────────────────────────

export async function listerRegles(params?: { formuleId?: string; pathologieCible?: string }) {
  const where: Record<string, unknown> = {}
  if (params?.formuleId) where.formuleId = params.formuleId
  if (params?.pathologieCible) where.pathologieCible = params.pathologieCible

  const items = await prisma.regleSubstitutionPathologie.findMany({
    where,
    include: {
      menuExclu: { select: { id: true, nom: true, categorie: true } },
      menuSubstitue: { select: { id: true, nom: true, categorie: true } },
      Formule: { select: { id: true, nom: true, programme: { select: { nom: true } } } },
    },
    orderBy: [{ pathologieCible: 'asc' }, { createdAt: 'desc' }],
  })
  return items
}

export async function getRegleById(id: string) {
  const item = await prisma.regleSubstitutionPathologie.findUnique({
    where: { id },
    include: {
      menuExclu: { select: { id: true, nom: true, categorie: true, prix: true } },
      menuSubstitue: { select: { id: true, nom: true, categorie: true, prix: true } },
      Formule: { select: { id: true, nom: true, programme: { select: { nom: true } } } },
    },
  })
  return item
}

export async function creerRegle(data: CreateRegleData) {
  if (data.menuSubstitueId && data.menuExcluId === data.menuSubstitueId) {
    throw new Error('SAME_MENU')
  }

  const menuExclu = await prisma.menu.findUnique({ where: { id: data.menuExcluId } })
  if (!menuExclu) throw new Error('MENU_NOT_FOUND')

  if (data.menuSubstitueId) {
    const menuSub = await prisma.menu.findUnique({ where: { id: data.menuSubstitueId } })
    if (!menuSub) throw new Error('SUBSTITUTE_NOT_FOUND')
  }

  if (data.formuleId) {
    const formule = await prisma.programmeFormule.findUnique({ where: { id: data.formuleId } })
    if (!formule) throw new Error('FORMULE_NOT_FOUND')
  }

  const version = await nextVersion()

  const item = await prisma.regleSubstitutionPathologie.create({
    data: {
      pathologieCible: data.pathologieCible,
      menuExcluId: data.menuExcluId,
      menuSubstitueId: data.menuSubstitueId ?? null,
      formuleId: data.formuleId ?? null,
      description: data.description ?? null,
      actif: data.actif ?? true,
      version,
    },
    include: {
      menuExclu: { select: { id: true, nom: true, categorie: true } },
      menuSubstitue: { select: { id: true, nom: true, categorie: true } },
      Formule: { select: { id: true, nom: true } },
    },
  })
  return item
}

export async function modifierRegle(id: string, data: UpdateRegleData) {
  const existing = await prisma.regleSubstitutionPathologie.findUnique({ where: { id } })
  if (!existing) throw new Error('NOT_FOUND')

  const menuExcluId = data.menuExcluId ?? existing.menuExcluId
  const menuSubstitueId = data.menuSubstitueId !== undefined ? data.menuSubstitueId : existing.menuSubstitueId

  if (menuSubstitueId && menuExcluId === menuSubstitueId) {
    throw new Error('SAME_MENU')
  }

  if (data.menuExcluId) {
    const menuExclu = await prisma.menu.findUnique({ where: { id: data.menuExcluId } })
    if (!menuExclu) throw new Error('MENU_NOT_FOUND')
  }

  if (data.menuSubstitueId) {
    const menuSub = await prisma.menu.findUnique({ where: { id: data.menuSubstitueId } })
    if (!menuSub) throw new Error('SUBSTITUTE_NOT_FOUND')
  }

  if (data.formuleId) {
    const formule = await prisma.programmeFormule.findUnique({ where: { id: data.formuleId } })
    if (!formule) throw new Error('FORMULE_NOT_FOUND')
  }

  const version = await nextVersion()

  const item = await prisma.regleSubstitutionPathologie.update({
    where: { id },
    data: {
      ...(data.pathologieCible !== undefined && { pathologieCible: data.pathologieCible }),
      ...(data.menuExcluId !== undefined && { menuExcluId: data.menuExcluId }),
      ...(data.menuSubstitueId !== undefined && { menuSubstitueId: data.menuSubstitueId }),
      ...(data.formuleId !== undefined && { formuleId: data.formuleId }),
      ...(data.description !== undefined && { description: data.description }),
      ...(data.actif !== undefined && { actif: data.actif }),
      version,
    },
    include: {
      menuExclu: { select: { id: true, nom: true, categorie: true } },
      menuSubstitue: { select: { id: true, nom: true, categorie: true } },
      Formule: { select: { id: true, nom: true } },
    },
  })
  return item
}

export async function supprimerRegle(id: string) {
  const existing = await prisma.regleSubstitutionPathologie.findUnique({ where: { id } })
  if (!existing) throw new Error('NOT_FOUND')
  await prisma.regleSubstitutionPathologie.delete({ where: { id } })
  return { deleted: true }
}

// ─── Moteur de règles avec résolution de conflit ────────────────────────────────

export async function getReglesApplicables(
  pathologiesCibles: PathologieCible[],
  formuleId?: string,
) {
  if (pathologiesCibles.length === 0) return []

  // Collecter TOUTES les règles actives qui matchent au moins une pathologie
  const toutes = await prisma.regleSubstitutionPathologie.findMany({
    where: {
      actif: true,
      pathologieCible: { in: pathologiesCibles },
      ...(formuleId
        ? { OR: [{ formuleId }, { formuleId: null }] }
        : { formuleId: null }),
    },
    select: {
      id: true, pathologieCible: true, menuExcluId: true,
      menuSubstitueId: true, formuleId: true, version: true,
    },
  })

  // Grouper par menuExcluId → résoudre les conflits (plusieurs pathologies sur le même menu)
  const parMenu = new Map<string, typeof toutes>()
  for (const r of toutes) {
    const arr = parMenu.get(r.menuExcluId) ?? []
    arr.push(r)
    parMenu.set(r.menuExcluId, arr)
  }

  // Résolution : pour chaque menu en conflit, garder la règle gagnante
  const result: typeof toutes = []
  for (const [, conflits] of parMenu) {
    // Trier par priorité pathologie (1 = prioritaire), puis par spécificité (formule > global)
    conflits.sort((a, b) => {
      const pa = PATHO_PRIORITY[a.pathologieCible] ?? 99
      const pb = PATHO_PRIORITY[b.pathologieCible] ?? 99
      if (pa !== pb) return pa - pb
      // À priorité égale, la règle formule-specific écrase la globale
      if (a.formuleId && !b.formuleId) return -1
      if (!a.formuleId && b.formuleId) return 1
      return 0
    })
    result.push(conflits[0]) // le gagnant
  }

  return result
}
