import { prisma } from '../../shared/config/database'

export const ALL_PERMISSIONS = [
  // Dashboard & Stats
  'dashboard:view',
  'stats:view',

  // Utilisateurs
  'users:list',
  'users:view',
  'users:create',
  'users:edit',
  'users:block',
  'users:delete',

  // Commandes
  'orders:list',
  'orders:view',
  'orders:edit',
  'orders:export',
  'orders:preparation',

  // Menus & Programmes
  'menus:list',
  'menus:create',
  'menus:edit',
  'menus:delete',

  // Recettes
  'recipes:list',
  'recipes:create',
  'recipes:edit',
  'recipes:delete',
  'recipes:feature',

  // Produits
  'products:list',
  'products:create',
  'products:edit',
  'products:delete',
  'products:stock',

  // Articles blog
  'articles:list',
  'articles:create',
  'articles:edit',
  'articles:delete',
  'articles:publish',

  // Avis
  'reviews:list',
  'reviews:delete',

  // Abonnements
  'subscriptions:list',
  'subscriptions:create',
  'subscriptions:edit',

  // Newsletter
  'newsletter:list',
  'newsletter:send',
  'newsletter:delete',

  // Leads
  'leads:list',
  'leads:contact',

  // Notifications
  'notifications:send',

  // Gestion des rôles
  'roles:list',
  'roles:create',
  'roles:edit',
  'roles:delete',

  // Témoignages
  'testimonials:list',
  'testimonials:create',
  'testimonials:edit',
  'testimonials:delete',

  // Galerie
  'galerie:list',
  'galerie:create',
  'galerie:edit',
  'galerie:delete',

  // Exports
  'exports:list',
  'exports:export',
  'exports:global',
  'exports:invoice',
] as const

export type Permission = (typeof ALL_PERMISSIONS)[number]

export function getPermissionGroups() {
  return [
    { group: 'Dashboard', permissions: ['dashboard:view', 'stats:view'] },
    { group: 'Utilisateurs', permissions: ['users:list', 'users:view', 'users:create', 'users:edit', 'users:block', 'users:delete'] },
    { group: 'Commandes', permissions: ['orders:list', 'orders:view', 'orders:edit', 'orders:export', 'orders:preparation'] },
    { group: 'Menus & Programmes', permissions: ['menus:list', 'menus:create', 'menus:edit', 'menus:delete'] },
    { group: 'Recettes', permissions: ['recipes:list', 'recipes:create', 'recipes:edit', 'recipes:delete', 'recipes:feature'] },
    { group: 'Produits & Stock', permissions: ['products:list', 'products:create', 'products:edit', 'products:delete', 'products:stock'] },
    { group: 'Articles blog', permissions: ['articles:list', 'articles:create', 'articles:edit', 'articles:delete', 'articles:publish'] },
    { group: 'Avis', permissions: ['reviews:list', 'reviews:delete'] },
    { group: 'Abonnements', permissions: ['subscriptions:list', 'subscriptions:create', 'subscriptions:edit'] },
    { group: 'Newsletter', permissions: ['newsletter:list', 'newsletter:send', 'newsletter:delete'] },
    { group: 'Leads', permissions: ['leads:list', 'leads:contact'] },
    { group: 'Notifications', permissions: ['notifications:send'] },
    { group: 'Rôles & Permissions', permissions: ['roles:list', 'roles:create', 'roles:edit', 'roles:delete'] },
    { group: 'Témoignages', permissions: ['testimonials:list', 'testimonials:create', 'testimonials:edit', 'testimonials:delete'] },
    { group: 'Galerie', permissions: ['galerie:list', 'galerie:create', 'galerie:edit', 'galerie:delete'] },
    { group: 'Exports', permissions: ['exports:list', 'exports:export', 'exports:global', 'exports:invoice'] },
  ]
}

export async function listerRoles() {
  const [roles, nullRoleCount] = await Promise.all([
    prisma.role.findMany({
      orderBy: { nom: 'asc' },
      include: { _count: { select: { User: { where: { deletedAt: null } } } } },
    }),
    prisma.user.count({ where: { roleId: null, deletedAt: null } }),
  ])
  return roles.map(r => ({
    id: r.id,
    nom: r.nom,
    description: r.description,
    permissions: r.permissions,
    isSystem: r.isSystem,
    couleur: r.couleur,
    // Les utilisateurs sans roleId explicite comptent dans le rôle UTILISATEUR
    nbUtilisateurs: r._count.User + (r.nom === 'UTILISATEUR' ? nullRoleCount : 0),
    createdAt: r.createdAt,
  }))
}

export async function getRoleById(id: string) {
  const [role, nullRoleCount] = await Promise.all([
    prisma.role.findUnique({
      where: { id },
      include: { _count: { select: { User: { where: { deletedAt: null } } } } },
    }),
    prisma.user.count({ where: { roleId: null, deletedAt: null } }),
  ])
  if (!role) return null
  return {
    id: role.id,
    nom: role.nom,
    description: role.description,
    permissions: role.permissions,
    isSystem: role.isSystem,
    couleur: role.couleur,
    nbUtilisateurs: role._count.User + (role.nom === 'UTILISATEUR' ? nullRoleCount : 0),
    createdAt: role.createdAt,
  }
}

function validatePermissions(permissions: string[]): void {
  const invalid = permissions.filter(p => p !== '*' && !(ALL_PERMISSIONS as readonly string[]).includes(p))
  if (invalid.length > 0) {
    throw new Error(`Permissions inconnues : ${invalid.join(', ')}`)
  }
}

export async function creerRole(data: {
  nom: string
  description?: string
  permissions: string[]
  couleur?: string
}) {
  validatePermissions(data.permissions)
  const role = await prisma.role.create({
    data: {
      nom: data.nom.toUpperCase(),
      description: data.description ?? null,
      permissions: data.permissions,
      couleur: data.couleur ?? '#1f3817',
    },
  })
  return role
}

export async function modifierRole(
  id: string,
  data: {
    nom?: string
    description?: string
    permissions?: string[]
    couleur?: string
  },
) {
  const existing = await prisma.role.findUnique({ where: { id } })
  if (!existing) throw new Error('Rôle introuvable')
  if (existing.isSystem && data.nom !== undefined && data.nom !== existing.nom) {
    throw new Error('Impossible de renommer un rôle système')
  }

  if (data.permissions !== undefined) {
    validatePermissions(data.permissions)
  }

  const role = await prisma.role.update({
    where: { id },
    data: {
      ...(data.nom !== undefined && { nom: data.nom.toUpperCase() }),
      ...(data.description !== undefined && { description: data.description }),
      ...(data.permissions !== undefined && { permissions: data.permissions }),
      ...(data.couleur !== undefined && { couleur: data.couleur }),
    },
  })
  return role
}

export async function supprimerRole(id: string) {
  const existing = await prisma.role.findUnique({ where: { id } })
  if (!existing) throw new Error('Rôle introuvable')
  if (existing.isSystem) throw new Error('Impossible de supprimer un rôle système')

  // Dissocier les utilisateurs de ce rôle avant suppression
  await prisma.user.updateMany({ where: { roleId: id }, data: { roleId: null } })
  await prisma.role.delete({ where: { id } })
}

export async function assignerRole(userId: string, roleId: string | null) {
  if (roleId) {
    const role = await prisma.role.findUnique({ where: { id: roleId } })
    if (!role) throw new Error('Rôle introuvable')
  }
  await prisma.user.update({ where: { id: userId }, data: { roleId } })
  // Incrémenter tokenVersion pour forcer reconnexion
  await prisma.user.update({ where: { id: userId }, data: { tokenVersion: { increment: 1 } } })
}

export async function mettreAJourOverlays(userId: string, overlays: string[]) {
  validatePermissions(overlays)
  await prisma.user.update({ where: { id: userId }, data: { permissionOverlays: overlays } })
  // Incrémenter tokenVersion pour forcer reconnexion
  await prisma.user.update({ where: { id: userId }, data: { tokenVersion: { increment: 1 } } })
}

export async function getRoleUtilisateurs(roleId: string, search?: string) {
  const role = await prisma.role.findUnique({ where: { id: roleId }, select: { nom: true } })
  const isUtilisateurRole = role?.nom === 'UTILISATEUR'

  // Pour UTILISATEUR : inclure aussi les utilisateurs sans roleId explicite
  const roleCondition = isUtilisateurRole
    ? { OR: [{ roleId }, { roleId: null as null }] }
    : { roleId }

  const where: Record<string, unknown> = { deletedAt: null, ...roleCondition }
  if (search) {
    where.AND = [{
      OR: [
        { nom: { contains: search, mode: 'insensitive' } },
        { email: { contains: search, mode: 'insensitive' } },
      ],
    }]
  }
  const users = await prisma.user.findMany({
    where,
    select: { id: true, email: true, nom: true, telephone: true, bloque: true, createdAt: true, roleId: true },
    orderBy: { nom: 'asc' },
  })
  return users
}

export async function getRoleUtilisateursDisponibles(roleId: string, search?: string) {
  const role = await prisma.role.findUnique({ where: { id: roleId }, select: { nom: true } })
  const isUtilisateurRole = role?.nom === 'UTILISATEUR'

  // Pour UTILISATEUR : disponibles = utilisateurs avec un rôle explicite différent
  // Pour les autres rôles : disponibles = utilisateurs sans rôle (null) OU avec un rôle différent
  const roleCondition = isUtilisateurRole
    ? { AND: [{ NOT: { roleId: null as null } }, { roleId: { not: roleId } }] }
    : { OR: [{ roleId: null as null }, { roleId: { not: roleId } }] }

  const where: Record<string, unknown> = { deletedAt: null, ...roleCondition }
  if (search) {
    const existingAnd = Array.isArray(where.AND) ? (where.AND as unknown[]) : []
    where.AND = [
      ...existingAnd,
      {
        OR: [
          { nom: { contains: search, mode: 'insensitive' } },
          { email: { contains: search, mode: 'insensitive' } },
        ],
      },
    ]
    delete where.OR
  }
  const users = await prisma.user.findMany({
    where,
    select: { id: true, email: true, nom: true, telephone: true, bloque: true, createdAt: true, roleId: true },
    orderBy: { nom: 'asc' },
    take: 50,
  })
  return users
}

export async function suspendreRole(roleId: string) {
  const existing = await prisma.role.findUnique({ where: { id: roleId } })
  if (!existing) throw new Error('Rôle introuvable')
  if (existing.nom === 'ADMIN') throw new Error('Impossible de suspendre le rôle ADMIN')

  const defaultRole = await prisma.role.findUnique({ where: { nom: 'UTILISATEUR' } })
  const defaultRoleId = defaultRole?.id ?? null

  // Réaffecter tous les utilisateurs de ce rôle → UTILISATEUR, incrémenter tokenVersion
  await prisma.user.updateMany({
    where: { roleId },
    data: { roleId: defaultRoleId, tokenVersion: { increment: 1 } },
  })

  return { updated: true }
}
