import crypto from 'crypto'
import bcrypt from 'bcrypt'
import { prisma } from '../../shared/config/database'
import { Prisma, OrderStatus, CommandType, MealCategory, ProductCategory, AbonnementStatus, RecipeMealType, RecipeStatus, ModeAbonnement, NotifType, PathologieCible } from '@prisma/client'
import {
  notifierPaiementConfirme, notifierDebutLivraison, notifierNouveauMenu,
  notifierCompteBloque, notifierAbonnementSuspendu, notifierNouveauProduit,
  notifierCommandeLivree, notifierFacture, notifierPromoActivee,
} from '../../shared/services/notification.service'
import { sendCustom, sendBienvenueAdmin, sendPasswordReset } from '../../shared/services/email.service'
import { sendWhatsAppMessage, getStatus as getWAStatus } from '../whatsapp/whatsapp.client'
import { logWarn, logInfo } from '../../shared/utils/logger'

// ─── Cache statistiques (Loop 21-25 — TTL 15 min) ────────────────────────────

let statsCache: { data: unknown; expiresAt: number } | null = null
const STATS_TTL_MS = 15 * 60 * 1000

// ─── Statistiques ─────────────────────────────────────────────────────────────

export async function getStatistiques(jours = 30) {
  // Retourner le cache uniquement pour la période par défaut (Loop 21-25)
  if (jours === 30 && statsCache && Date.now() < statsCache.expiresAt) {
    return statsCache.data
  }

  const debut = (() => {
    if (jours <= 0) return null
    const d = new Date()
    d.setDate(d.getDate() - (jours - 1))
    d.setHours(0, 0, 0, 0)
    return d
  })()
  const periodeFilter = debut ? { gte: debut } : undefined

  // eslint-disable-next-line @typescript-eslint/no-explicit-any
  const userWhere: Record<string, any> = { deletedAt: null, OR: [{ roleId: null }, { Role: { nom: 'UTILISATEUR' } }] }

  const [
    totalUsers, usersActifs, totalCommandes, commandesPeriode,
    revenuTotal, revenuPeriode, distribProfils,
    nouveauxClientsPeriode, usersAvecDiagnostic, commandesEnAttente,
  ] = await Promise.all([
    prisma.user.count({ where: userWhere }),
    prisma.abonnement.count({ where: { statut: 'ACTIF' } }),
    prisma.commande.count(),
    prisma.commande.count({ where: periodeFilter ? { createdAt: periodeFilter } : {} }),
    prisma.commande.aggregate({ _sum: { montant: true }, where: { statut: { not: 'ANNULE' } } }),
    prisma.commande.aggregate({ _sum: { montant: true }, where: { statut: { not: 'ANNULE' }, ...(periodeFilter ? { createdAt: periodeFilter } : {}) } }),
    prisma.profilNutritionnel.groupBy({ by: ['profil'], _count: { profil: true } }),
    prisma.user.count({ where: periodeFilter ? { ...userWhere, createdAt: periodeFilter } : userWhere }),
    prisma.profilNutritionnel.count(),
    prisma.commande.count({ where: { statut: 'EN_ATTENTE' } }),
  ])

  // Top produits par quantité vendue — requête brute car items est un champ JSON
  type TopProduitRaw = { produitId: string; quantite: bigint }
  const topProduitsRaw: TopProduitRaw[] = debut
    ? await prisma.$queryRaw`
        SELECT item->>'id' AS "produitId",
               COALESCE(SUM((item->>'quantite')::integer), 0) AS quantite
        FROM "Commande", jsonb_array_elements("items"::jsonb) AS item
        WHERE statut != 'ANNULE'
          AND "createdAt" >= ${debut}
          AND jsonb_typeof("items"::jsonb) = 'array'
        GROUP BY item->>'id'
        ORDER BY quantite DESC
        LIMIT 5`
    : await prisma.$queryRaw`
        SELECT item->>'id' AS "produitId",
               COALESCE(SUM((item->>'quantite')::integer), 0) AS quantite
        FROM "Commande", jsonb_array_elements("items"::jsonb) AS item
        WHERE statut != 'ANNULE'
          AND jsonb_typeof("items"::jsonb) = 'array'
        GROUP BY item->>'id'
        ORDER BY quantite DESC
        LIMIT 5`

  // Enrichir topProduits avec les noms depuis la table Produit
  // $queryRaw peut retourner null si item->>'id' est absent du JSON
  const produitIds = topProduitsRaw.map(p => p.produitId).filter((id): id is string => id !== null && id !== undefined)
  const produits = produitIds.length > 0
    ? await prisma.produit.findMany({ where: { id: { in: produitIds } }, select: { id: true, nom: true, prix: true } })
    : []
  const produitMap = Object.fromEntries(produits.map(p => [p.id, p]))
  const topProduits = topProduitsRaw.map(p => {
    const ventes = Number(p.quantite)
    return {
      produitId: p.produitId,
      nom:    produitMap[p.produitId]?.nom  ?? 'Produit inconnu',
      prix:   produitMap[p.produitId]?.prix ?? 0,
      ventes,
      revenu: (produitMap[p.produitId]?.prix ?? 0) * ventes,
    }
  })

  // Taux de conversion réel : utilisateurs ayant complété le quiz ET passé au moins une commande
  // sur total utilisateurs ayant complété le quiz
  const usersAvecCommandeEtDiagnostic = await prisma.user.count({
    where: {
      deletedAt: null,
      OR: [{ roleId: null }, { Role: { nom: 'UTILISATEUR' } }],
      ProfilNutritionnel: { isNot: null },
      Commande: { some: {} },
    },
  })
  const conversionQuiz = usersAvecDiagnostic > 0
    ? Math.round((usersAvecCommandeEtDiagnostic / usersAvecDiagnostic) * 100)
    : 0

  const data = {
    users:    { total: totalUsers, actifs: usersActifs, nouveauxMois: nouveauxClientsPeriode },
    commandes: { total: totalCommandes, mois: commandesPeriode, enAttente: commandesEnAttente },
    revenus:  { total: revenuTotal._sum.montant ?? 0, mois: revenuPeriode._sum.montant ?? 0 },
    topProduits,
    distribProfils,
    conversionQuiz,
  }

  if (jours === 30) statsCache = { data, expiresAt: Date.now() + STATS_TTL_MS }
  return data
}

// ─── Utilisateurs ─────────────────────────────────────────────────────────────

export async function listerUtilisateurs(filters: {
  profil?: string; bloque?: boolean; page?: number; limit?: number
}) {
  const page  = filters.page  ?? 1
  const limit = Math.min(filters.limit ?? 20, 50)  // Loop 3 — cap à 50 max
  const skip  = (page - 1) * limit

  // eslint-disable-next-line @typescript-eslint/no-explicit-any
  const where: Record<string, any> = { deletedAt: null }
  if (filters.bloque !== undefined) where.bloque = filters.bloque
  if (filters.profil) where.ProfilNutritionnel = { is: { profil: filters.profil } }

  const [utilisateurs, total] = await Promise.all([
    prisma.user.findMany({
      where,
      select: {
        id: true, email: true, nom: true, telephone: true, photoUrl: true, bloque: true, createdAt: true,
        Role: { select: { nom: true, couleur: true } },
        ProfilNutritionnel: { select: { profil: true } },
        Abonnement: {
          select: { id: true, statut: true, dateDebut: true, dateFin: true, joursRestants: true, Programme: { select: { id: true, nom: true } } },
          orderBy: { createdAt: 'desc' },
          take: 1,
        },
      },
      orderBy: { createdAt: 'desc' },
      skip,
      take: limit,
    }),
    prisma.user.count({ where }),
  ])

  return {
    utilisateurs: utilisateurs.map(u => {
      const { Role, ...rest } = u
      return { ...rest, role: Role?.nom ?? 'UTILISATEUR' }
    }),
    pagination: { page, limit, total, totalPages: Math.ceil(total / limit) },
  }
}

export async function getUtilisateurById(userId: string) {
  const user = await prisma.user.findUnique({
    where: { id: userId, deletedAt: null },
      select: {
        id: true, email: true, nom: true, telephone: true, photoUrl: true,
        bloque: true, createdAt: true, Role: { select: { nom: true, couleur: true } },
        ProfilNutritionnel: { select: { profil: true, objectif: true, pathologie: true, taille: true } },
      Abonnement: {
        select: { id: true, statut: true, dateDebut: true, dateFin: true, joursRestants: true, Programme: { select: { id: true, nom: true } } },
        orderBy: { createdAt: 'desc' },
        take: 5,
      },
      Commande: {
        select: { id: true, statut: true, montant: true, type: true, createdAt: true },
        orderBy: { createdAt: 'desc' },
        take: 10,
      },
    },
  })
  if (!user) throw new Error('NOT_FOUND')
  const { Role, ...rest } = user
  return { ...rest, role: Role?.nom ?? 'UTILISATEUR' }
}

export async function bloquerUtilisateur(userId: string, bloque: boolean) {
  const user = await prisma.user.findUnique({ where: { id: userId } })
  if (!user) throw new Error('NOT_FOUND')

  // Loop 4 — tokenVersion incrémenté invalide les JWT actifs de l'utilisateur immédiatement
  const updated = await prisma.user.update({
    where: { id: userId },
    data: { bloque, ...(bloque && { tokenVersion: { increment: 1 } }) },
    select: { id: true, nom: true, email: true, telephone: true, bloque: true },
  })

  if (bloque) {
    notifierCompteBloque(userId, updated.nom ?? '', updated.email, updated.telephone).catch(() => null)
  }
  return updated
}

export async function supprimerUtilisateur(userId: string) {
  const user = await prisma.user.findUnique({ where: { id: userId } })
  if (!user) throw new Error('NOT_FOUND')

  // Loop 5 — Soft Delete : préserve les commandes liées (pas de cascade)
  // La suppression réelle (RGPD) est réservée à DELETE /users/me par l'utilisateur lui-même
  await prisma.user.update({
    where: { id: userId },
    data: { bloque: true, deletedAt: new Date(), tokenVersion: { increment: 1 } },
  })
}

export async function creerUtilisateur(data: {
  email: string; nom?: string; telephone?: string; role?: string
}) {
  const existing = await prisma.user.findUnique({ where: { email: data.email } })
  if (existing) throw new Error('EMAIL_TAKEN')

  let roleId: string | null = null
  if (data.role) {
    const role = await prisma.role.findUnique({ where: { nom: data.role } })
    roleId = role?.id ?? null
  }

  // Mot de passe inutilisable — l'utilisateur devra passer par le lien de reset
  const unusableHash = await bcrypt.hash(crypto.randomBytes(32).toString('hex'), 12)

  const user = await prisma.user.create({
    data: {
      email: data.email,
      nom:   data.nom ?? null,
      telephone: data.telephone ?? null,
      password: unusableHash,
      roleId,
    },
    select: { id: true, email: true, nom: true, telephone: true, createdAt: true, Role: { select: { nom: true } } },
  })

  // Token setup valable 48h
  const token = crypto.randomBytes(32).toString('hex')
  const expiresAt = new Date(Date.now() + 48 * 60 * 60 * 1000)
  await prisma.passwordResetToken.create({ data: { userId: user.id, token, expiresAt } })

  sendBienvenueAdmin(user.nom ?? '', user.email, token).catch(() => null)

  return user
}

export async function modifierUtilisateur(userId: string, data: {
  nom?: string; email?: string; telephone?: string; role?: string
}) {
  const user = await prisma.user.findUnique({ where: { id: userId, deletedAt: null }, select: { id: true, email: true } })
  if (!user) throw new Error('NOT_FOUND')

  if (data.email && data.email !== user.email) {
    const conflict = await prisma.user.findUnique({ where: { email: data.email } })
    if (conflict) throw new Error('EMAIL_TAKEN')
  }

  let roleId: string | null | undefined
  if (data.role !== undefined) {
    const found = await prisma.role.findUnique({ where: { nom: data.role } })
    roleId = found?.id ?? null
  }

  const updated = await prisma.user.update({
    where: { id: userId },
    data: {
      ...(data.nom       !== undefined && { nom: data.nom }),
      ...(data.email     !== undefined && { email: data.email }),
      ...(data.telephone !== undefined && { telephone: data.telephone }),
      ...(roleId         !== undefined && { roleId }),
    },
    select: { id: true, email: true, nom: true, telephone: true, bloque: true, createdAt: true, Role: { select: { nom: true } } },
  })
  const { Role, ...rest } = updated
  return { ...rest, role: Role?.nom ?? 'UTILISATEUR' }
}

export async function envoyerResetLien(userId: string) {
  const user = await prisma.user.findUnique({ where: { id: userId, deletedAt: null } })
  if (!user) throw new Error('NOT_FOUND')

  // Invalider les tokens précédents non utilisés
  await prisma.passwordResetToken.deleteMany({ where: { userId, used: false } })

  const token = crypto.randomBytes(32).toString('hex')
  // 48h pour un lien envoyé par l'admin (vs 15min pour le self-service)
  const expiresAt = new Date(Date.now() + 48 * 60 * 60 * 1000)
  await prisma.passwordResetToken.create({ data: { userId, token, expiresAt } })

  await sendPasswordReset(user.nom ?? '', user.email, token)
}

export async function changerMdpAdmin(userId: string, newPassword: string) {
  if (!newPassword || newPassword.length < 8) throw new Error('MDP_TROP_COURT')

  const user = await prisma.user.findUnique({ where: { id: userId, deletedAt: null } })
  if (!user) throw new Error('NOT_FOUND')

  const hashed = await bcrypt.hash(newPassword, 12)
  await prisma.$transaction([
    prisma.user.update({
      where: { id: userId },
      data: { password: hashed, tokenVersion: { increment: 1 } },
    }),
    // Invalider tous les tokens de reset existants
    prisma.passwordResetToken.updateMany({
      where: { userId, used: false },
      data: { used: true },
    }),
  ])
}

// ─── Commandes ────────────────────────────────────────────────────────────────

export async function getCommandeAdmin(commandeId: string) {
  const commande = await prisma.commande.findUnique({
    where:   { id: commandeId },
    include: {
      User: { select: { id: true, nom: true, email: true, telephone: true } },
      Menu: { select: { id: true, nom: true, categorie: true, prix: true } },
    },
  })
  if (!commande) throw new Error('NOT_FOUND')

  // Résoudre les noms des produits depuis le JSON items
  const rawItems = (commande.items as { id: string; quantite: number }[]) ?? []
  const produitIds = rawItems.map(i => i.id)
  const produits = produitIds.length
    ? await prisma.produit.findMany({
        where:  { id: { in: produitIds } },
        select: { id: true, nom: true, prix: true },
      })
    : []

  const itemsResolved = rawItems.map(i => ({
    ...i,
    produit: produits.find(p => p.id === i.id) ?? null,
  }))

  return { ...commande, itemsResolved }
}

export async function listerCommandesAdmin(filters: {
  statut?: string; dateDebut?: string; dateFin?: string; page?: number; limit?: number
}) {
  const page  = filters.page  ?? 1
  const limit = Math.min(filters.limit ?? 20, 50)  // Loop 3 — cap à 50 max
  const skip  = (page - 1) * limit

  const where: Record<string, unknown> = {}
  if (filters.statut && Object.values(OrderStatus).includes(filters.statut as OrderStatus)) {
    where.statut = filters.statut as OrderStatus
  }
  if (filters.dateDebut || filters.dateFin) {
    where.createdAt = {
      ...(filters.dateDebut && { gte: new Date(filters.dateDebut) }),
      ...(filters.dateFin   && { lte: new Date(filters.dateFin) }),
    }
  }

  const [commandes, total] = await Promise.all([
    prisma.commande.findMany({
      where,
      include: { User: { select: { id: true, nom: true, email: true } }, Menu: { select: { nom: true } } },
      orderBy: { createdAt: 'desc' },
      skip,
      take: limit,
    }),
    prisma.commande.count({ where }),
  ])

  return { commandes, pagination: { page, limit, total, totalPages: Math.ceil(total / limit) } }
}

export async function updateStatutCommande(commandeId: string, statut: OrderStatus) {
  const commande = await prisma.commande.findUnique({ where: { id: commandeId } })
  if (!commande) throw new Error('NOT_FOUND')

  // Loop 11-15 — machine d'états stricte
  const transitions: Record<OrderStatus, OrderStatus[]> = {
    EN_ATTENTE:    [OrderStatus.CONFIRME, OrderStatus.ANNULE],
    CONFIRME:      [OrderStatus.EN_PREPARATION, OrderStatus.ANNULE],
    EN_PREPARATION:[OrderStatus.LIVRE, OrderStatus.ANNULE],
    LIVRE:         [],
    ANNULE:        [],
  }
  if (!transitions[commande.statut].includes(statut)) throw new Error('TRANSITION_INVALIDE')

  const updated = await prisma.commande.update({
    where: { id: commandeId },
    data: { statut },
    include: { User: { select: { id: true, nom: true, email: true, telephone: true } } },
  })

  // Notifications uniquement pour les commandes liées à un compte (pas les commandes anonymes)
  if (updated.User) {
    if (statut === OrderStatus.CONFIRME) {
      notifierPaiementConfirme(updated.User.id, updated.User.nom ?? '', updated.User.email, updated.User.telephone, commandeId).catch(() => null)
    }
    if (statut === OrderStatus.EN_PREPARATION) {
      notifierDebutLivraison(updated.User.id, updated.User.nom ?? '', updated.User.telephone, commandeId).catch(() => null)
    }
    if (statut === OrderStatus.LIVRE) {
      notifierCommandeLivree(updated.User.id, updated.User.nom ?? '', updated.User.email, updated.User.telephone, commandeId).catch(() => null)
      const dateStr = new Date().toLocaleDateString('fr-FR')
      const itemsStr = typeof updated.items === 'object' ? JSON.stringify(updated.items) : String(updated.items)
      notifierFacture(updated.User.id, updated.User.nom ?? '', updated.User.email, commandeId, updated.montant, itemsStr, dateStr).catch(() => null)
    }
  }

  return updated
}

export async function updateCommande(commandeId: string, data: { statut?: OrderStatus, notes?: string }) {
  const updateData: { statut?: OrderStatus, notes?: string } = {}
  if (data.statut) updateData.statut = data.statut
  if (data.notes !== undefined) updateData.notes = data.notes

  const commande = await prisma.commande.findUnique({ where: { id: commandeId } })
  if (!commande) throw new Error('NOT_FOUND')

  return prisma.commande.update({
    where: { id: commandeId },
    data: updateData,
  })
}

import { Parser } from 'json2csv';

export async function creerCommandeManuelle(data: {
  userId?: string
  telephoneInvite?: string
  items: Prisma.InputJsonValue[]
  montant: number
  modePaiement?: string
  statut?: string
  notes?: string
  type?: string
}) {
  const numeroFacture = `MIAM-${new Date().toISOString().slice(0, 10).replace(/-/g, '')}-${crypto.randomBytes(5).toString('hex').toUpperCase()}`
  const cmdType: CommandType = data.type === 'PRODUIT' ? CommandType.PRODUIT
    : data.type === 'ABONNEMENT' ? CommandType.ABONNEMENT
    : data.type === 'MIXTE' ? CommandType.MIXTE
    : CommandType.REPAS
  const cmdStatut: OrderStatus = data.statut === 'CONFIRME' ? OrderStatus.CONFIRME
    : data.statut === 'EN_PREPARATION' ? OrderStatus.EN_PREPARATION
    : data.statut === 'LIVRE' ? OrderStatus.LIVRE
    : data.statut === 'ANNULE' ? OrderStatus.ANNULE
    : OrderStatus.EN_ATTENTE
  return prisma.commande.create({
    data: {
      ...(data.userId ? { userId: data.userId } : {}),
      ...(data.telephoneInvite ? { telephoneInvite: data.telephoneInvite } : {}),
      montant: data.montant,
      // eslint-disable-next-line @typescript-eslint/no-explicit-any
      items: data.items as any,
      type: cmdType,
      statut: cmdStatut,
      ...(data.modePaiement ? { modePaiement: data.modePaiement as string } : {}),
      ...(data.notes ? { notes: data.notes } : {}),
      numeroFacture
    // eslint-disable-next-line @typescript-eslint/no-explicit-any
    } as any
  })
}

export async function exportGeneric(type: string, filters: { from?: string; to?: string }) {
  const dateFilter = (filters.from || filters.to) ? {
    createdAt: {
      ...(filters.from && { gte: new Date(filters.from) }),
      ...(filters.to   && { lte: new Date(filters.to) }),
    }
  } : {}

  switch (type) {
    case 'utilisateurs':
      return prisma.user.findMany({
        where: dateFilter,
        select: { id: true, nom: true, email: true, telephone: true, createdAt: true, Role: { select: { nom: true } }, bloque: true },
        orderBy: { createdAt: 'desc' },
      })
    case 'commandes':
      return prisma.commande.findMany({
        where: dateFilter,
        include: { User: { select: { nom: true, email: true } } },
        orderBy: { createdAt: 'desc' },
      })
    case 'abonnements':
      return prisma.abonnement.findMany({
        where: dateFilter,
        include: { User: { select: { nom: true, email: true } } },
        orderBy: { createdAt: 'desc' },
      })
    case 'diagnostics':
      return prisma.profilNutritionnel.findMany({
        where: dateFilter,
        select: { id: true, profil: true, objectif: true, pathologie: true, createdAt: true, userId: true },
        orderBy: { createdAt: 'desc' },
      })
    default:
      throw new Error('TYPE_INVALIDE')
  }
}

export async function exportCommandes(filters: { statut?: string; dateDebut?: string; dateFin?: string }) {
  const where: Record<string, unknown> = {}
  if (filters.statut) where.statut = filters.statut
  if (filters.dateDebut || filters.dateFin) {
    where.createdAt = {
      ...(filters.dateDebut && { gte: new Date(filters.dateDebut) }),
      ...(filters.dateFin && { lte: new Date(filters.dateFin) }),
    }
  }

  const commandes = await prisma.commande.findMany({ where, include: { User: true } })
  const parser = new Parser({ fields: ['id', 'numeroFacture', 'statut', 'montant', 'createdAt'] })
  return parser.parse(commandes)
}

export async function getFichePreparation() {
  const commandes = await prisma.commande.findMany({
    where: { statut: 'EN_PREPARATION' }
  })
  const items: Record<string, number> = {}
  commandes.forEach(c => {
    const orderItems = (c.items as Array<{ nom: string; quantite: number }>) || []
    orderItems.forEach(i => {
      items[i.nom] = (items[i.nom] || 0) + i.quantite
    })
  })
  return Object.entries(items).map(([nom, total]) => ({ nom, total }))
}

export async function getFicheJour(dateStr: string) {
  const date = new Date(dateStr)
  const startOfDay = new Date(date); startOfDay.setHours(0, 0, 0, 0)
  const endOfDay   = new Date(date); endOfDay.setHours(23, 59, 59, 999)
  const deuxHeuresAvant = new Date(Date.now() - 2 * 60 * 60 * 1000)

  const [commandes, abonnements] = await Promise.all([
    prisma.commande.findMany({
      where: {
        statut: { in: ['EN_ATTENTE', 'CONFIRME', 'EN_PREPARATION'] },
        createdAt: { gte: startOfDay, lte: endOfDay },
      },
      include: {
        Menu: true,
        User: { select: { id: true, nom: true, telephone: true } },
      },
      orderBy: { createdAt: 'asc' },
    }),
    prisma.abonnement.findMany({
      where: { statut: 'ACTIF', dateFin: { gte: startOfDay } },
      include: {
        User: { select: { id: true, nom: true, telephone: true } },
        formule: true,
        PlanRepas: { include: { Menu: true } },
      },
    }),
  ])

  const today = new Date()
  const abosAvecRepas = abonnements.map(ab => {
    const debStart = new Date(ab.dateDebut); debStart.setHours(0, 0, 0, 0)
    const jourNum = Math.floor((date.getTime() - debStart.getTime()) / 86400000) + 1
    const repasAujourdhui = ab.PlanRepas.filter(p => p.jour === jourNum)
    // Compute joursRestants dynamically — stored value goes stale
    const joursRestants = Math.max(0, Math.ceil((new Date(ab.dateFin).getTime() - today.getTime()) / 86400000))
    return {
      id: ab.id,
      joursRestants,
      mode: ab.mode,
      client: ab.User ? { nom: ab.User.nom, telephone: ab.User.telephone } : { nom: null, telephone: null },
      formule: ab.formule ? { nom: ab.formule.nom, typeLivraison: ab.formule.typeLivraison, repasInclus: ab.formule.repasInclus, categoriesRepas: (ab.formule as { categoriesRepas?: string[] }).categoriesRepas ?? [] } : null,
      repasAujourdhui: repasAujourdhui.map(p => ({
        categorie: p.categorie,
        jour: jourNum,
        valide: p.valide,
        menu: p.Menu ? { id: p.Menu.id, nom: p.Menu.nom, image: p.Menu.image, categorie: p.Menu.categorie } : null,
      })),
      nonPlanifie: repasAujourdhui.length === 0,
    }
  })
  // Include ALL active abonnements — not just those with PlanRepas today

  type CatKey = 'PETIT_DEJEUNER' | 'DEJEUNER' | 'DINER' | 'COLLATION'
  const parCategorie: Record<CatKey, { menuId: string; menuNom: string; total: number; commandes: number; abonnements: number }[]> = {
    PETIT_DEJEUNER: [], DEJEUNER: [], DINER: [], COLLATION: [],
  }

  const upsertCat = (cat: CatKey, menuId: string, menuNom: string, src: 'commandes' | 'abonnements') => {
    const list = parCategorie[cat]
    if (!list) return
    const existing = list.find(x => x.menuId === menuId)
    if (existing) { existing.total++; existing[src]++ }
    else list.push({ menuId, menuNom, total: 1, commandes: src === 'commandes' ? 1 : 0, abonnements: src === 'abonnements' ? 1 : 0 })
  }

  commandes.forEach(c => {
    if (c.Menu) upsertCat(c.Menu.categorie as CatKey, c.Menu.id, c.Menu.nom, 'commandes')
  })
  abosAvecRepas.forEach(ab => {
    ab.repasAujourdhui.forEach(r => {
      if (r.menu) {
        upsertCat(r.menu.categorie as CatKey, r.menu.id, r.menu.nom, 'abonnements')
      } else if (r.categorie) {
        // PlanRepas with no menu yet — aggregate under a placeholder
        const cat = r.categorie as CatKey
        upsertCat(cat, `__none__${cat}`, 'Menu à définir', 'abonnements')
      }
    })
  })

  // Only count abonnements that have PlanRepas for today in KPIs
  const abosAvecPlanRepas  = abosAvecRepas.filter(ab => !ab.nonPlanifie)
  const abosRepasTotal     = abosAvecPlanRepas.reduce((s, ab) => s + ab.repasAujourdhui.length, 0)
  const totalRepas         = commandes.length + abosRepasTotal

  // Count per repas (not per abonnement) — an abonné with DEJEUNER+DINER = 2 livraisons
  const aboRepasLivraison  = abosAvecPlanRepas.reduce((s, ab) => {
    const isLivraison = ab.formule?.typeLivraison === 'LIVRAISON' || ab.mode === 'LIVRAISON'
    return s + (isLivraison ? ab.repasAujourdhui.length : 0)
  }, 0)
  const aboRepasRetrait    = abosRepasTotal - aboRepasLivraison

  // Commandes are always prepared and delivered/picked up — count them as à livrer
  const livraisons         = commandes.filter(c => c.Menu !== null).length + aboRepasLivraison
  const aRetirer           = aboRepasRetrait
  const prepares           = commandes.filter(c => c.statut === 'EN_PREPARATION').length
  const urgents            = commandes.filter(c => c.statut === 'EN_ATTENTE' && new Date(c.createdAt) < deuxHeuresAvant).length

  return {
    date: dateStr,
    kpis: { totalRepas, livraisons, aRetirer, prepares, urgents },
    parCategorie,
    commandes: commandes.map(c => ({
      id: c.id,
      statut: c.statut,
      notes: c.notes,
      montant: c.montant,
      modePaiement: c.modePaiement,
      createdAt: c.createdAt,
      menu: c.Menu ? { id: c.Menu.id, nom: c.Menu.nom, categorie: c.Menu.categorie, image: c.Menu.image } : null,
      items: (c.items as Array<{ nom?: string; quantite?: number }> || []).map(i => ({ nom: i.nom ?? '', quantite: i.quantite ?? 1 })),
      client: c.User
        ? { nom: c.User.nom, telephone: c.User.telephone }
        : { nom: 'Invité', telephone: c.telephoneInvite ?? null },
      urgent: c.statut === 'EN_ATTENTE' && new Date(c.createdAt) < deuxHeuresAvant,
    })),
    abonnements: abosAvecRepas,
  }
}

// ─── Menus ────────────────────────────────────────────────────────────────────

export async function getMenuAdmin(menuId: string) {
  const menu = await prisma.menu.findUnique({ where: { id: menuId } })
  if (!menu) throw new Error('NOT_FOUND')
  return menu
}

export async function getMenusAdmin(filters: {
  categorie?: string
  disponible?: boolean
  isSpecial?: boolean
}) {
  const where: Record<string, unknown> = {}
  if (filters.categorie && Object.values(MealCategory).includes(filters.categorie as MealCategory)) {
    where.categorie = filters.categorie as MealCategory
  }
  if (filters.disponible !== undefined) where.disponible = filters.disponible
  if (filters.isSpecial  !== undefined) where.isSpecial  = filters.isSpecial

  return prisma.menu.findMany({
    where,
    orderBy: [{ isSpecial: 'desc' }, { categorie: 'asc' }, { createdAt: 'desc' }],
    select: {
      id: true, nom: true, description: true, categorie: true,
      prix: true, image: true, disponible: true, isSpecial: true,
      contenu: true, createdAt: true,
    },
  })
}

export async function getMenusByCategory() {
  const menus = await prisma.menu.findMany({
    where: { disponible: true },
    select: { id: true, nom: true, categorie: true, prix: true },
    orderBy: [{ categorie: 'asc' }, { nom: 'asc' }],
  })
  const grouped: Record<string, { id: string; nom: string; categorie: string; prix: number }[]> = {}
  for (const m of menus) {
    if (!grouped[m.categorie]) grouped[m.categorie] = []
    grouped[m.categorie].push(m)
  }
  return grouped
}

type MenuCreateData = { nom: string; description?: string | null; categorie: MealCategory; prix: number; image?: string | null; contenu: object; isSpecial?: boolean }
type MenuUpdateData = Partial<{ nom: string; description: string | null; categorie: MealCategory; prix: number; image: string | null; contenu: object; disponible: boolean; isSpecial: boolean }>

export async function creerMenu(data: MenuCreateData) {
  // Loop 6-10 — validation métier : prix ne peut pas être nul ou négatif
  if (data.prix <= 0) throw new Error('PRIX_INVALIDE')

  const menu = await prisma.menu.create({ data })
  notifierNouveauMenu(menu.nom, menu.categorie).catch(() => null)
  return menu
}

export async function updateMenu(id: string, data: MenuUpdateData) {
  // Loop 6-10 — validation partielle si le prix est fourni
  if (data.prix !== undefined && data.prix <= 0) throw new Error('PRIX_INVALIDE')

  const menu = await prisma.menu.findUnique({ where: { id } })
  if (!menu) throw new Error('NOT_FOUND')
  return prisma.menu.update({ where: { id }, data })
}

export async function supprimerMenu(id: string) {
  // Loop 16-20 — bloquer si le menu est dans un plan repas actif
  const actifs = await prisma.planRepas.count({
    where: { menuId: id, Abonnement: { statut: AbonnementStatus.ACTIF } },
  })
  if (actifs > 0) throw new Error('MENU_UTILISE')

  return prisma.menu.update({ where: { id }, data: { disponible: false } })
}

// ─── Recettes ─────────────────────────────────────────────────────────────────

export async function getRecettesAdmin(filters: {
  typeRepas?: RecipeMealType; statut?: RecipeStatus; search?: string
}) {
  const where: Record<string, unknown> = {}
  if (filters.typeRepas) where.typeRepas = filters.typeRepas
  if (filters.statut) where.statut = filters.statut
  if (filters.search) {
    where.OR = [
      { titre: { contains: filters.search, mode: 'insensitive' } },
      { sousTitre: { contains: filters.search, mode: 'insensitive' } },
    ]
  }

  return prisma.recette.findMany({
    where,
    orderBy: { createdAt: 'desc' },
    include: { ingredients: { include: { Ingredient: true } }, Nutrition: true }
  })
}

export async function getRecetteAdmin(id: string) {
  const recette = await prisma.recette.findUnique({
    where: { id },
    include: { ingredients: { include: { Ingredient: true } }, Nutrition: true }
  })
  if (!recette) throw new Error('NOT_FOUND')
  return recette
}

type RecetteIngredientInput = { ingredientId: string; quantite?: number | null; unite?: string | null; note?: string | null; isOptionnel?: boolean; groupe?: string | null }
type RecetteInput = { ingredients?: RecetteIngredientInput[]; nutrition?: Record<string, unknown>; [key: string]: unknown }

export async function creerRecette(data: RecetteInput) {
  const { ingredients, nutrition, ...rest } = data
  return prisma.recette.create({
    data: {
      // eslint-disable-next-line @typescript-eslint/no-explicit-any
      ...(rest as any),
      ingredients: ingredients ? {
        create: ingredients.map((i: RecetteIngredientInput) => ({
          ingredientId: i.ingredientId,
          quantite: i.quantite,
          unite: i.unite,
          note: i.note,
          isOptionnel: i.isOptionnel,
          groupe: i.groupe
        }))
      } : undefined,
      Nutrition: nutrition ? { create: nutrition } : undefined
    }
  })
}

export async function updateRecette(id: string, data: RecetteInput) {
  const { ingredients, nutrition, ...rest } = data

  // Pour simplifier l'update des ingrédients, on supprime tout et on recrée
  // (Pattern courant pour les relations complexes en admin)
  if (ingredients) {
    await prisma.recetteIngredient.deleteMany({ where: { recetteId: id } })
  }

  return prisma.recette.update({
    where: { id },
    data: {
      // eslint-disable-next-line @typescript-eslint/no-explicit-any
      ...(rest as any),
      ingredients: ingredients ? {
        create: ingredients.map((i: RecetteIngredientInput) => ({
          ingredientId: i.ingredientId,
          quantite: i.quantite,
          unite: i.unite,
          note: i.note,
          isOptionnel: i.isOptionnel,
          groupe: i.groupe
        }))
      } : undefined,
      Nutrition: nutrition ? {
        upsert: {
          create: nutrition,
          update: nutrition
        }
      } : undefined
    }
  })
}

export async function supprimerRecette(id: string) {
  return prisma.recette.delete({ where: { id } })
}

export async function toggleFeaturedRecette(id: string) {
  const recette = await prisma.recette.findUnique({ where: { id }, select: { isFeatured: true } })
  if (!recette) throw new Error('NOT_FOUND')
  return prisma.recette.update({ where: { id }, data: { isFeatured: !recette.isFeatured }, select: { id: true, isFeatured: true } })
}

// ─── Programmes ──────────────────────────────────────────────────────────────

export async function listerProgrammes() {
  return prisma.programme.findMany({
    orderBy: { createdAt: 'desc' },
    include: {
      formules: {
        select: {
          id: true, nom: true, description: true,
          duree: true, prix: true, repasInclus: true,
          categoriesRepas: true, typeLivraison: true, ordre: true,
          pathologiesActives: true, pathologiesCibles: true, actif: true,
        },
        orderBy: { ordre: 'asc' },
      },
      Pack: { select: { id: true, slug: true, nom: true, packType: true } },
      _count: { select: { formules: true, Abonnements: true } },
    },
  })
}

export async function creerProgramme(data: {
  slug: string; nom: string; tagline?: string; description?: string;
  icon?: string; couleur?: string; couleurFond?: string;
  badge?: string; consultationRequise?: boolean; actif?: boolean;
}) {
  return prisma.programme.create({ data })
}

export async function updateProgramme(id: string, data: Record<string, unknown>) {
  return prisma.programme.update({ where: { id }, data })
}

// ─── Témoignages ────────────────────────────────────────────────────────────

export async function listerTemoignagesAdmin() {
  return prisma.temoignage.findMany({ orderBy: { createdAt: 'desc' } })
}

export async function creerTemoignageAdmin(data: {
  nom: string; ville: string; programme: string; texte: string; initiales: string; actif?: boolean
}) {
  return prisma.temoignage.create({ data })
}

export async function updateTemoignageAdmin(id: string, data: Record<string, unknown>) {
  return prisma.temoignage.update({ where: { id }, data })
}

export async function supprimerTemoignageAdmin(id: string) {
  return prisma.temoignage.delete({ where: { id } })
}

export async function supprimerProgramme(id: string) {
  // Annuler les abonnements actifs liés à ce programme
  await prisma.abonnement.updateMany({
    where: { programmeId: id, statut: AbonnementStatus.ACTIF },
    data: { statut: AbonnementStatus.ANNULE },
  })
  // Supprimer le programme (les relations en cascade ProgrammeImage, ProgrammeFormule, etc. sont gérées par Prisma)
  return prisma.programme.delete({ where: { id } })
}

// ─── Formules (ProgrammeFormule) ───────────────────────────────────────────────

export async function listerFormules(programmeId: string) {
  return prisma.programmeFormule.findMany({
    where: { programmeId },
    orderBy: { ordre: 'asc' },
  })
}

export async function creerFormule(programmeId: string, data: {
  nom: string; description?: string; duree: number; prix: number;
  categoriesRepas: string[];
  repasInclus?: number; typeLivraison?: string; lienWhatsapp?: string;
  ordre?: number; actif?: boolean;
  pathologiesActives?: boolean; pathologiesCibles?: PathologieCible[];
}) {
  return prisma.programmeFormule.create({
    data: { ...data, programmeId },
  })
}

export async function getFormule(id: string) {
  return prisma.programmeFormule.findUnique({
    where: { id },
    select: {
      id: true, nom: true, description: true, programmeId: true,
      duree: true, prix: true, repasInclus: true,
      categoriesRepas: true, typeLivraison: true, lienWhatsapp: true,
      ordre: true, actif: true,
      pathologiesActives: true, pathologiesCibles: true,
      programme: { select: { id: true, nom: true, slug: true } },
    },
  })
}

export async function updateFormule(id: string, data: Record<string, unknown>) {
  return prisma.programmeFormule.update({ where: { id }, data })
}

export async function supprimerFormule(id: string) {
  return prisma.programmeFormule.delete({ where: { id } })
}

// ─── Produits ─────────────────────────────────────────────────────────────────

type ProduitCreateData = {
  nom: string; description?: string | null; categorie: ProductCategory; tags: string[];
  prix: number; prixPromo?: number | null;
  image?: string | null; images?: string[];
  stock: number; disponible?: boolean;
  valeurNutritionnelle?: Record<string, unknown> | null;
  composition?: Array<Record<string, unknown>> | null;
}
type ProduitUpdateData = Partial<{
  nom: string; description: string | null; categorie: ProductCategory; tags: string[];
  prix: number; prixPromo: number | null;
  image: string | null; images: string[];
  stock: number; disponible: boolean;
  valeurNutritionnelle: Record<string, unknown> | null;
  composition: Array<Record<string, unknown>> | null;
}>

export async function getProduitAdmin(id: string) {
  const produit = await prisma.produit.findUnique({
    where: { id },
    select: {
      id: true, nom: true, description: true, categorie: true, tags: true,
      prix: true, prixPromo: true, image: true, images: true,
      disponible: true, stock: true, valeurNutritionnelle: true, composition: true,
      createdAt: true, updatedAt: true,
    },
  })
  if (!produit) throw new Error('NOT_FOUND')
  return produit
}

export async function listerProduits(filters: {
  categorie?: string; disponible?: boolean; stockMax?: number; search?: string; page?: number; limit?: number
}) {
  const page  = filters.page  ?? 1
  const limit = Math.min(filters.limit ?? 20, 50)
  const skip  = (page - 1) * limit

  const where: Record<string, unknown> = {}
  if (filters.categorie && Object.values(ProductCategory).includes(filters.categorie as ProductCategory)) {
    where.categorie = filters.categorie as ProductCategory
  }
  if (filters.disponible !== undefined) where.disponible = filters.disponible
  if (filters.stockMax !== undefined) where.stock = { lte: filters.stockMax }
  if (filters.search) where.OR = [
    { nom: { contains: filters.search, mode: 'insensitive' } },
    { tags: { has: filters.search } },
  ]

  const [produits, total] = await Promise.all([
    prisma.produit.findMany({
      where,
      orderBy: { createdAt: 'desc' },
      select: { id: true, nom: true, categorie: true, prix: true, stock: true, disponible: true, tags: true },
      skip,
      take: limit,
    }),
    prisma.produit.count({ where }),
  ])

  return { produits, pagination: { page, limit, total, totalPages: Math.ceil(total / limit) } }
}

function jsonNullify(v: Record<string, unknown> | Array<Record<string, unknown>> | null | undefined): Prisma.InputJsonValue | typeof Prisma.JsonNull | undefined {
  if (v === undefined) return undefined
  if (v === null)      return Prisma.JsonNull
  return v as Prisma.InputJsonValue
}

export async function creerProduit(data: ProduitCreateData) {
  // Loop 6-10 — validation : prix positif et stock non négatif
  if (data.prix <= 0) throw new Error('PRIX_INVALIDE')
  if (data.stock < 0) throw new Error('STOCK_INVALIDE')

  const produit = await prisma.produit.create({
    data: {
      ...data,
      valeurNutritionnelle: jsonNullify(data.valeurNutritionnelle),
      composition:          jsonNullify(data.composition),
    },
  })
  notifierNouveauProduit(produit.nom, produit.categorie, produit.prix).catch(() => null)
  if (produit.stock <= SEUIL_STOCK_BAS && produit.disponible) {
    verifierEtNotifierStocksBas().catch(() => null)
  }
  return produit
}

export async function updateProduit(id: string, data: ProduitUpdateData) {
  // Loop 6-10 — validation partielle si prix ou stock sont fournis
  if (data.prix !== undefined && data.prix <= 0) throw new Error('PRIX_INVALIDE')
  if (data.stock !== undefined && data.stock < 0) throw new Error('STOCK_INVALIDE')

  const produit = await prisma.produit.findUnique({ where: { id } })
  if (!produit) throw new Error('NOT_FOUND')
  const { valeurNutritionnelle, composition, ...rest } = data
  const updated = await prisma.produit.update({
    where: { id },
    data: {
      ...rest,
      ...(valeurNutritionnelle !== undefined && { valeurNutritionnelle: jsonNullify(valeurNutritionnelle) }),
      ...(composition          !== undefined && { composition:          jsonNullify(composition) }),
    },
  })
  // Déclencher une alerte stock bas si le stock passe sous le seuil
  if (updated.stock <= SEUIL_STOCK_BAS && updated.disponible) {
    verifierEtNotifierStocksBas().catch(() => null)
  }
  // Notifier les utilisateurs si une promo vient d'être activée
  if (data.prixPromo != null && !produit.prixPromo) {
    const pct = Math.round((1 - data.prixPromo / updated.prix) * 100)
    notifierPromoActivee(updated.nom, pct).catch(() => null)
  }
  return updated
}

export async function bulkSupprimerProduits(ids: string[]) {
  const deleted: string[] = []
  const skipped: string[] = []
  await Promise.allSettled(
    ids.map(async (id) => {
      try {
        await supprimerProduit(id)
        deleted.push(id)
      } catch {
        skipped.push(id)
      }
    })
  )
  return { deleted, skipped }
}

export async function supprimerProduit(id: string) {
  // Loop 16-20 — vérifier si le produit est référencé dans une commande active
  // Utilisation d'une requête JSON car items est un champ Json sans FK directe
  const inActiveOrder = await prisma.$queryRaw<[{ count: bigint }]>`
    SELECT COUNT(*)::bigint AS count
    FROM "Commande"
    WHERE statut NOT IN ('LIVRE', 'ANNULE')
    AND items::text LIKE ${'%"' + id + '"%'}
  `
  if (Number(inActiveOrder[0].count) > 0) throw new Error('PRODUIT_UTILISE')

  return prisma.produit.update({ where: { id }, data: { disponible: false } })
}

// ─── Alertes Stock Bas ─────────────────────────────────────────────────────────
// Seuil en dessous duquel un produit est considéré comme "stock bas"
const SEUIL_STOCK_BAS = 5

export async function getProduitsStockFaible() {
  const produits = await prisma.produit.findMany({
    where: {
      disponible: true,
      stock: { lte: SEUIL_STOCK_BAS },
    },
    select: {
      id: true, nom: true, categorie: true, stock: true,
      prix: true, tags: true, image: true,
    },
    orderBy: { stock: 'asc' },
  })
  const seuil = SEUIL_STOCK_BAS
  return { produits, total: produits.length, seuil }
}

export async function verifierEtNotifierStocksBas() {
  const { produits } = await getProduitsStockFaible()
  if (produits.length === 0) return { notifie: false, total: 0 }

  const admins = await prisma.user.findMany({
    where: { Role: { nom: 'ADMIN' } },
    select: { id: true, email: true, telephone: true },
  })
  if (admins.length === 0) return { notifie: false, total: produits.length }

  // Créer une notification IN_APP par produit pour chaque admin (évite les doublons non lus)
  for (const p of produits) {
    const existingNotif = await prisma.notification.findFirst({
      where: {
        type: 'IN_APP',
        lu: false,
        titre: { contains: `Stock bas : ${p.nom}` },
        createdAt: { gte: new Date(Date.now() - 86_400_000) }, // dernières 24h
      },
      select: { id: true },
    })
    if (existingNotif) continue // déjà notifié

    const titre = `Stock bas : ${p.nom}`
    const message = `Il ne reste que ${p.stock} unité${p.stock > 1 ? 's' : ''} en stock (seuil : ${SEUIL_STOCK_BAS}).`

    for (const admin of admins) {
      await prisma.notification.create({
        data: {
          userId: admin.id,
          type: 'IN_APP',
          categorie: 'STOCK_BAS',
          titre,
          message,
        },
      }).catch(() => null)
    }
  }

  // Envoyer un email récapitulatif consolidé
  if (admins.some(a => a.email)) {
    const listHtml = produits.map(p =>
      `• <strong>${p.nom}</strong> (${p.categorie}) — ${p.stock} unité${p.stock > 1 ? 's' : ''} restante${p.stock > 1 ? 's' : ''}`
    ).join('<br/>')

    const adminEmails = admins.map(a => a.email).filter(Boolean) as string[]
    await Promise.allSettled(
      adminEmails.map(email =>
        sendCustom(email, '⚠️ Alertes Stock Bas — MIAM DIET',
          `Bonjour,<br/><br/>Les produits suivants ont un stock bas (seuil : ${SEUIL_STOCK_BAS}) :<br/><br/>${listHtml}<br/><br/>Connectez-vous à l'administration pour réapprovisionner.`
        )
      )
    )
  }

  // Envoyer un WhatsApp récapitulatif
  const adminPhones = admins.map(a => a.telephone).filter(Boolean) as string[]
  if (adminPhones.length > 0 && getWAStatus() === 'READY') {
    const listText = produits.map(p =>
      `• ${p.nom} (${p.categorie}) : ${p.stock} restant${p.stock > 1 ? 's' : ''}`
    ).join('\n')
    await Promise.allSettled(
      adminPhones.map(phone =>
        sendWhatsAppMessage(phone,
          `⚠️ *Alertes Stock Bas — MIAM DIET*\n\nLes produits suivants sont en stock bas (seuil : ${SEUIL_STOCK_BAS}) :\n\n${listText}\n\nConnectez-vous à l'admin pour réapprovisionner.`
        ).catch(err =>
          logWarn('[StockBas] WhatsApp échec', { message: err instanceof Error ? err.message : String(err) })
        ).then(() =>
          prisma.notification.create({
            data: {
              destGuest: phone,
              type: NotifType.WHATSAPP,
              categorie: 'STOCK_BAS',
              titre: 'Alertes Stock Bas',
              message: `${produits.length} produit(s) en stock bas`,
              lu: true,
            },
          }).catch(() => null)
        )
      )
    )
  }

  logInfo(`[StockBas] ${produits.length} produit(s) en stock bas — ${admins.length} admin(s) notifié(s)`)
  return { notifie: true, total: produits.length }
}

// ─── Abonnements ──────────────────────────────────────────────────────────────

export async function listerAbonnements(filters: { statut?: string; page?: number; limit?: number }) {
  const page  = filters.page  ?? 1
  const limit = Math.min(filters.limit ?? 20, 1000)
  const skip  = (page - 1) * limit

  const where: Record<string, unknown> = {}
  if (filters.statut && Object.values(AbonnementStatus).includes(filters.statut as AbonnementStatus)) {
    where.statut = filters.statut as AbonnementStatus
  }

  const [abonnements, total] = await Promise.all([
    prisma.abonnement.findMany({
      where,
      include: {
        User: { select: { id: true, nom: true, email: true, telephone: true } },
        Programme: true,
        formule: true,
      },
      orderBy: { createdAt: 'desc' },
      skip,
      take: limit,
    }),
    prisma.abonnement.count({ where }),
  ])

  const now = new Date()
  const abonnementsAvecJours = abonnements.map(ab => ({
    ...ab,
    joursRestants: Math.max(0, Math.ceil((new Date(ab.dateFin).getTime() - now.getTime()) / 86400000)),
  }))

  return { abonnements: abonnementsAvecJours, pagination: { page, limit, total, totalPages: Math.ceil(total / limit) } }
}

export async function supprimerAbonnement(id: string) {
  const ab = await prisma.abonnement.findUnique({ where: { id } })
  if (!ab) throw new Error('NOT_FOUND')
  // Delete related PlanRepas first to avoid FK constraint
  await prisma.planRepas.deleteMany({ where: { abonnementId: id } })
  await prisma.abonnement.delete({ where: { id } })
}

export async function creerAbonnement(data: {
  userId: string;
  programmeId: string;
  formuleId?: string | null;
  mode: ModeAbonnement;
  dateDebut: Date;
  dateFin: Date;
  joursRestants: number;
  statut?: AbonnementStatus;
}) {
  const { formuleId, ...rest } = data

  // Si une formule est fournie, vérifier la cohérence et forcer joursRestants
  if (formuleId) {
    const formule = await prisma.programmeFormule.findUnique({ where: { id: formuleId } })
    if (!formule) throw new Error('FORMULE_NOT_FOUND')
    if (formule.programmeId !== rest.programmeId) throw new Error('FORMULE_PROGRAMME_MISMATCH')
    rest.joursRestants = formule.duree
    // Recalculer dateFin à partir de dateDebut + duree
    const fin = new Date(rest.dateDebut)
    fin.setDate(fin.getDate() + formule.duree)
    rest.dateFin = fin
  }

  const abo = await prisma.abonnement.create({
    data: { ...rest, formuleId: formuleId ?? null },
    include: { User: true, Programme: true, formule: true }
  })

  // Auto-generate PlanRepas: one entry per day × per meal category, with default menu pre-assigned
  if (formuleId && abo.formule && (abo.formule as { categoriesRepas?: string[] }).categoriesRepas?.length) {
    const cats = (abo.formule as { categoriesRepas: string[] }).categoriesRepas
    const duree = (abo.formule as { duree: number }).duree

    // Load one available menu per category to auto-assign
    const menusByCat: Partial<Record<MealCategory, string>> = {}
    for (const cat of cats) {
      if (!Object.values(MealCategory).includes(cat as MealCategory)) continue
      const menu = await prisma.menu.findFirst({
        where: { categorie: cat as MealCategory, disponible: true },
        select: { id: true },
      })
      if (menu) menusByCat[cat as MealCategory] = menu.id
    }

    const planData: { abonnementId: string; jour: number; categorie: MealCategory; menuId?: string }[] = []
    for (let jour = 1; jour <= duree; jour++) {
      for (const categorie of cats) {
        if (!Object.values(MealCategory).includes(categorie as MealCategory)) continue
        const cat = categorie as MealCategory
        planData.push({ abonnementId: abo.id, jour, categorie: cat, ...(menusByCat[cat] ? { menuId: menusByCat[cat] } : {}) })
      }
    }
    if (planData.length > 0) {
      await prisma.planRepas.createMany({ data: planData, skipDuplicates: true })
    }
  }

  return abo
}

export async function updateAbonnement(id: string, data: {
  programmeId?: string;
  formuleId?: string | null;
  mode?: ModeAbonnement;
  dateDebut?: Date;
  dateFin?: Date;
  joursRestants?: number;
  statut?: AbonnementStatus;
}) {
  // Si formuleId est modifié, vérifier la cohérence avec le programme
  if (data.formuleId !== undefined) {
    const ab = await prisma.abonnement.findUnique({
      where: { id },
      select: { programmeId: true, dateDebut: true }
    })
    if (!ab) throw new Error('NOT_FOUND')

    const progId = data.programmeId ?? ab.programmeId
    if (!data.formuleId) {
      // On enlève la formule → laisser joursRestants inchangé
      data.joursRestants = undefined
    } else {
      const formule = await prisma.programmeFormule.findUnique({ where: { id: data.formuleId } })
      if (!formule) throw new Error('FORMULE_NOT_FOUND')
      if (progId && formule.programmeId !== progId) throw new Error('FORMULE_PROGRAMME_MISMATCH')
      data.joursRestants = formule.duree
      // Recalculer dateFin
      const debut = data.dateDebut ?? ab.dateDebut
      const fin = new Date(debut)
      fin.setDate(fin.getDate() + formule.duree)
      data.dateFin = fin
    }
  }

  return prisma.abonnement.update({
    where: { id },
    data,
    include: { User: true, Programme: true, formule: true }
  })
}

export async function updateStatutAbonnement(abonnementId: string, statut: AbonnementStatus) {
  // Loop 11-15 — machine d'états stricte pour les abonnements
  const transitions: Record<AbonnementStatus, AbonnementStatus[]> = {
    ACTIF:    [AbonnementStatus.SUSPENDU, AbonnementStatus.ANNULE],
    SUSPENDU: [AbonnementStatus.ACTIF, AbonnementStatus.ANNULE],
    EXPIRE:   [],
    ANNULE:   [],
  }

  const ab = await prisma.abonnement.findUnique({
    where: { id: abonnementId },
    include: { 
      User: { select: { id: true, nom: true, email: true, telephone: true } },
      Programme: true
    },
  })
  if (!ab) throw new Error('NOT_FOUND')
  if (!transitions[ab.statut].includes(statut)) throw new Error('TRANSITION_INVALIDE')

  const updateData: { statut: AbonnementStatus; dateFin?: Date } = { statut }

  if (statut === AbonnementStatus.ACTIF && ab.statut === AbonnementStatus.SUSPENDU) {
    const pauseMs = Date.now() - new Date(ab.updatedAt).getTime()
    const pauseJours = Math.max(1, Math.round(pauseMs / (1000 * 60 * 60 * 24)))
    const nouvelleDateFin = new Date(ab.dateFin)
    nouvelleDateFin.setDate(nouvelleDateFin.getDate() + pauseJours)
    updateData.dateFin = nouvelleDateFin
  }

  const updated = await prisma.abonnement.update({ where: { id: abonnementId }, data: updateData })

  if (statut === AbonnementStatus.SUSPENDU) {
    notifierAbonnementSuspendu(ab.User.id, ab.User.nom ?? '', ab.User.email, ab.User.telephone, ab.Programme?.nom || 'Programme').catch(() => null)
  }

  return updated
}

// ─── Avis modération ──────────────────────────────────────────────────────────

export async function getAvisAdmin(filters: { visible?: boolean } = {}) {
  const items = await prisma.avis.findMany({
    where: filters.visible !== undefined ? { verifie: filters.visible } : {},
    include: {
      User: { select: { nom: true, email: true } },
      Produit: { select: { id: true, nom: true } },
    },
    orderBy: { createdAt: 'desc' },
  })
  return items.map(a => ({ ...a, visible: a.verifie }))
}

export async function updateAvisVisibility(avisId: string, visible: boolean) {
  const avis = await prisma.avis.findUnique({ where: { id: avisId } })
  if (!avis) throw new Error('NOT_FOUND')
  const updated = await prisma.avis.update({
    where: { id: avisId },
    data: { verifie: visible },
    include: {
      User: { select: { nom: true, email: true } },
      Produit: { select: { id: true, nom: true } },
    },
  })
  return { ...updated, visible: updated.verifie }
}

export async function supprimerAvis(avisId: string) {
  const avis = await prisma.avis.findUnique({ where: { id: avisId } })
  if (!avis) throw new Error('NOT_FOUND')
  return prisma.avis.delete({ where: { id: avisId } })
}

// ─── Flux d'activité ───────────────────────────────────────────────



// ─── Flux d'activité ───────────────────────────────────────────────

export async function getActivityFeed(limit = 20) {
  const since = new Date()
  since.setDate(since.getDate() - 7)

  type FeedItem = {
    type: 'commande' | 'utilisateur' | 'avis' | 'abonnement'
    message: string
    time: Date
    icon: string
    link: string
  }

  const [commandes, utilisateurs, avis, abonnements] = await Promise.all([
    prisma.commande.findMany({
      where: { createdAt: { gte: since } },
      include: { User: { select: { id: true, nom: true } } },
      orderBy: { createdAt: 'desc' },
      take: limit,
    }),
    prisma.user.findMany({
      where: { createdAt: { gte: since }, deletedAt: null },
      select: { id: true, nom: true, email: true, createdAt: true },
      orderBy: { createdAt: 'desc' },
      take: limit,
    }),
    prisma.avis.findMany({
      where: { createdAt: { gte: since } },
      include: { User: { select: { nom: true } }, Produit: { select: { nom: true } } },
      orderBy: { createdAt: 'desc' },
      take: limit,
    }),
    prisma.abonnement.findMany({
      where: { createdAt: { gte: since } },
      include: { User: { select: { nom: true } }, Programme: { select: { nom: true } } },
      orderBy: { createdAt: 'desc' },
      take: limit,
    }),
  ])

  const feed: FeedItem[] = []
  for (const c of commandes) {
    feed.push({ type: 'commande', message: `Nouvelle commande · ${c.User?.nom ?? 'Client invité'} — ${(c.montant ?? 0).toLocaleString('fr-FR')} FCFA`, time: c.createdAt, icon: '💰', link: `/admin/commandes/${c.id}` })
  }
  for (const u of utilisateurs) {
    feed.push({ type: 'utilisateur', message: `Nouvel utilisateur · ${u.nom} (${u.email})`, time: u.createdAt, icon: '👤', link: `/admin/utilisateurs/${u.id}` })
  }
  for (const a of avis) {
    feed.push({ type: 'avis', message: `Nouvel avis ${'★'.repeat(a.note)}${'☆'.repeat(5 - a.note)} · ${a.Produit?.nom ?? 'produit'} — ${a.User?.nom ?? 'Anonyme'}`, time: a.createdAt, icon: '⭐', link: `/admin/produits` })
  }
  for (const a of abonnements) {
    feed.push({ type: 'abonnement', message: `Nouvel abonnement · ${a.User?.nom ?? '—'} — ${a.Programme?.nom || 'Programme'}`, time: a.createdAt, icon: '🎯', link: `/admin/utilisateurs` })
  }

  feed.sort((a, b) => b.time.getTime() - a.time.getTime())
  return feed.slice(0, limit)
}

// ─── Statistiques Commandes ───────────────────────────────────────────

export async function getCommandesStats() {
  const [total, enAttente, confirme, enPreparation, livre, annule] = await Promise.all([
    prisma.commande.count(),
    prisma.commande.count({ where: { statut: 'EN_ATTENTE' } }),
    prisma.commande.count({ where: { statut: 'CONFIRME' } }),
    prisma.commande.count({ where: { statut: 'EN_PREPARATION' } }),
    prisma.commande.count({ where: { statut: 'LIVRE' } }),
    prisma.commande.count({ where: { statut: 'ANNULE' } }),
  ])
  return { total, parStatut: { enAttente, confirme, enPreparation, livre, annule } }
}

// ─── Statistiques Utilisateurs ────────────────────────────────────────

export async function getUtilisateursStats() {
  const [total, actifs, minceur, sante, reequilibrage] = await Promise.all([
    prisma.user.count({ where: { deletedAt: null } }),
    prisma.user.count({ where: { deletedAt: null, bloque: false } }),
    prisma.user.count({ where: { deletedAt: null, ProfilNutritionnel: { profil: 'MINCEUR' } } }),
    prisma.user.count({ where: { deletedAt: null, ProfilNutritionnel: { profil: 'SANTE' } } }),
    prisma.user.count({ where: { deletedAt: null, ProfilNutritionnel: { profil: 'RE_EQUILIBRAGE' } } }),
  ])
  return { total, actifs, profils: { MINCEUR: minceur, SANTE: sante, RE_EQUILIBRAGE: reequilibrage } }
}

// ─── Statistiques Produits ────────────────────────────────────────────

export async function getProduitsStats() {
  const [total, disponibles, lowStockItems] = await Promise.all([
    prisma.produit.count(),
    prisma.produit.count({ where: { disponible: true } }),
    prisma.produit.findMany({ where: { stock: { lte: 5 } }, select: { id: true, nom: true, stock: true }, orderBy: { stock: 'asc' } }),
  ])
  return { total, disponibles, lowStock: lowStockItems.length, lowStockItems }
}


// ─── Leads Quiz ──────────────────────────────────────────────────────

export async function getLeads(page = 1, limit = 20, sort = 'desc') {
  const cappedLimit = Math.min(limit, 50)
  // B6 — cap DB fetch to avoid full table scan; merging two tables prevents true DB pagination
  const MAX_FETCH = 2000
  const orderDir = sort === 'asc' ? 'asc' : 'desc'
  const [profils, guestLeads, totalProfils, totalGuests] = await Promise.all([
    prisma.profilNutritionnel.findMany({
      orderBy: { createdAt: orderDir },
      take: MAX_FETCH,
      select: {
        id: true, profil: true, objectif: true, pathologie: true, createdAt: true,
        User: { select: { id: true, nom: true, email: true, telephone: true, photoUrl: true } },
      },
    }),
    prisma.lead.findMany({
      orderBy: { createdAt: orderDir },
      take: MAX_FETCH,
      select: { id: true, profil: true, objectif: true, pathologie: true, contact: true, createdAt: true },
    }),
    prisma.profilNutritionnel.count(),
    prisma.lead.count(),
  ])

  const merged = [
    ...profils.map(p => ({ ...p, source: 'authenticated' as const, contact: null as string | null })),
    ...guestLeads.map(l => ({ ...l, source: 'guest' as const, User: null })),
  ].sort((a, b) => {
    const da = new Date(a.createdAt).getTime()
    const db = new Date(b.createdAt).getTime()
    return orderDir === 'desc' ? db - da : da - db
  })

  const total = totalProfils + totalGuests
  const skip = (page - 1) * cappedLimit
  const leads = merged.slice(skip, skip + cappedLimit)

  // Distribution des profils
  const distrib: Record<string, number> = {}
  merged.forEach(l => { distrib[l.profil] = (distrib[l.profil] ?? 0) + 1 })

  return { leads, pagination: { page, limit: cappedLimit, total, totalPages: Math.ceil(total / cappedLimit) }, distrib } as const
}

// ─── Contacter un lead ─────────────────────────────────────────────

export async function contacterLead(leadId: string, channels: { email?: boolean; whatsapp?: boolean }) {
  // Chercher d'abord dans ProfilNutritionnel (authenticated), puis dans Lead (guest)
  const profil = await prisma.profilNutritionnel.findUnique({
    where: { id: leadId },
    select: {
      id: true, profil: true,
      User: { select: { id: true, nom: true, email: true, telephone: true } },
    },
  })

  const guestLead = !profil ? await prisma.lead.findUnique({
    where: { id: leadId },
    select: { id: true, profil: true, contact: true },
  }) : null

  if (!profil && !guestLead) throw new Error('NOT_FOUND')

  const nom = profil?.User?.nom ?? ''
  const email = profil?.User?.email
  const telephone = profil?.User?.telephone ?? guestLead?.contact
  const profilType = profil?.profil ?? guestLead!.profil

  // Importer dynamiquement les fonctions email/WA
  const { sendDiagnosticFollowUp, sendDiagnosticFollowUpSms } = await import('../../shared/services/email.service')

  const results: { email?: string; whatsapp?: string } = {}

  if (channels.email && email) {
    try {
      await sendDiagnosticFollowUp(nom, email, profilType)
      results.email = 'sent'
      await prisma.notification.create({
        data: { userId: profil?.User?.id, type: 'EMAIL', titre: 'Suivi diagnostic', message: `Relance profil ${profilType}`, lu: true },
      }).catch(() => null)
    } catch {
      results.email = 'failed'
    }
  }

  if (channels.whatsapp && telephone) {
    try {
      await sendDiagnosticFollowUpSms(nom, telephone, profilType)
      results.whatsapp = 'sent'
      await prisma.notification.create({
        data: { userId: profil?.User?.id, type: 'WHATSAPP', titre: 'Suivi diagnostic', message: `Relance profil ${profilType}`, lu: true },
      }).catch(() => null)
    } catch {
      results.whatsapp = 'failed'
    }
  }

  return results
}

// ─── Notifications Admin ─────────────────────────────────────────────

export async function listerNotificationsAdmin(page = 1, limit = 20, lu?: boolean, type?: string) {
  const skip = (page - 1) * limit
  const where: Record<string, unknown> = {}
  if (lu !== undefined) where.lu = lu
  if (type) where.type = type
  const [notifications, total, nonLus] = await Promise.all([
    prisma.notification.findMany({
      where,
      orderBy: { createdAt: 'desc' },
      skip,
      take: limit,
      include: { User: { select: { nom: true, email: true } } },
    }),
    prisma.notification.count({ where }),
    prisma.notification.count({ where: { lu: false } }),
  ])
  return { notifications, total, nonLus, page, limit, totalPages: Math.ceil(total / limit) }
}

export async function marquerNotifLue(id: string) {
  return prisma.notification.update({ where: { id }, data: { lu: true } })
}

export async function getTopUtilisateurs(limit: number) {
  const n = Math.max(1, Math.min(20, limit))
  const users = await prisma.user.findMany({
    where: { deletedAt: null, bloque: false },
    orderBy: { Commande: { _count: 'desc' } },
    take: n,
    select: {
      id: true, nom: true, email: true, telephone: true,
      _count: { select: { Commande: true } },
    },
  })
  return users.map(u => ({
    id: u.id, nom: u.nom, email: u.email, telephone: u.telephone,
    totalCommandes: u._count.Commande,
  }))
}

export async function marquerToutesNotifsLues() {
  const { count } = await prisma.notification.updateMany({ where: { lu: false }, data: { lu: true } })
  return { count }
}

export async function supprimerNotification(id: string) {
  const notif = await prisma.notification.findUnique({ where: { id } })
  if (!notif) throw new Error('NOT_FOUND')
  await prisma.notification.delete({ where: { id } })
}

export async function rechercherUtilisateurs(q: string) {
  const term = q.trim()
  if (!term) return []
  return prisma.user.findMany({
    where: {
      deletedAt: null,
      OR: [
        { id:        { equals:   term } },
        { email:     { contains: term, mode: 'insensitive' } },
        { nom:       { contains: term, mode: 'insensitive' } },
        { telephone: { contains: term } },
      ],
    },
    select: { id: true, nom: true, email: true, telephone: true },
    take: 6,
  })
}

export async function rechercherProduits(q: string) {
  const term = q.trim()
  if (!term) return []
  return prisma.produit.findMany({
    where: {
      disponible: true,
      OR: [
        { nom: { contains: term, mode: 'insensitive' } },
        { description: { contains: term, mode: 'insensitive' } },
      ],
    },
    select: { id: true, nom: true, prix: true, stock: true },
    take: 6,
  })
}

export async function rechercherMenus(q: string) {
  const term = q.trim()
  if (!term) return []
  return prisma.menu.findMany({
    where: {
      disponible: true,
      nom: { contains: term, mode: 'insensitive' },
    },
    select: { id: true, nom: true, prix: true },
    take: 6,
  })
}

export async function envoyerNotificationAdmin(data: {
  userId?: string
  userIds?: string[]
  email?: string
  telephone?: string
  titre: string
  message: string
  type: 'IN_APP' | 'EMAIL' | 'WHATSAPP'
  categorie?: string
  broadcast?: boolean
}) {
  const { userId, userIds, email, telephone, titre, message, type, categorie, broadcast } = data

  // ── Envoi groupé à plusieurs utilisateurs enregistrés ────────────
  if (userIds && userIds.length > 0) {
    const users = await prisma.user.findMany({
      where: { id: { in: userIds }, deletedAt: null },
      select: { id: true, email: true, telephone: true },
    })
    let count = 0
    for (const u of users) {
      if (type === 'IN_APP') {
        await prisma.notification.create({ data: { userId: u.id, type: 'IN_APP', categorie, titre, message, lu: false } }).then(() => count++).catch(() => {})
      } else if (type === 'EMAIL' && u.email) {
        await sendCustom(u.email, titre, message).then(() => count++).catch(() => {})
        await prisma.notification.create({ data: { userId: u.id, type: 'EMAIL', categorie, titre, message, lu: false } }).catch(() => {})
      } else if (type === 'WHATSAPP' && u.telephone && getWAStatus() === 'READY') {
        await sendWhatsAppMessage(u.telephone, `*${titre}*\n\n${message}`).then(() => count++).catch(() => {})
        await prisma.notification.create({ data: { userId: u.id, type: 'WHATSAPP', categorie, titre, message, lu: false } }).catch(() => {})
      }
    }
    return { sent: true, canal: type, count }
  }

  // ── Broadcast tous les utilisateurs ──────────────────────────────
  if (broadcast) {
    const users = await prisma.user.findMany({
      where: { deletedAt: null, bloque: false },
      select: { id: true, email: true, telephone: true },
    })

    // Enregistre une ligne d'audit broadcast dans la table (destGuest='broadcast')
    const audit = { type, categorie, titre, message, lu: true, destGuest: 'broadcast' } as const

    if (type === 'IN_APP') {
      await Promise.all([
        prisma.notification.createMany({
          data: users.map(u => ({ userId: u.id, type: 'IN_APP', categorie, titre, message, lu: false })),
        }),
        prisma.notification.create({ data: audit }).catch(() => null),
      ])
      return { sent: true, canal: 'IN_APP', count: users.length }
    }

    if (type === 'EMAIL') {
      await prisma.notification.create({ data: audit }).catch(() => null)
      let count = 0
      for (const u of users) {
        await sendCustom(u.email, titre, message).then(() => { count++ }).catch(() => {})
      }
      return { sent: true, canal: 'EMAIL', count }
    }

    if (type === 'WHATSAPP') {
      await prisma.notification.create({ data: audit }).catch(() => null)
      let count = 0
      if (getWAStatus() === 'READY') {
        for (const u of users.filter(u => u.telephone)) {
          await sendWhatsAppMessage(u.telephone!, `*${titre}*\n\n${message}`).then(() => { count++ }).catch(() => {})
        }
      }
      return { sent: true, canal: 'WHATSAPP', count }
    }
  }

  // ── Envoi individuel ──────────────────────────────────────────────
  if (type === 'IN_APP') {
    if (!userId) throw Object.assign(new Error('userId requis pour IN_APP'), { code: 'MISSING_USER' })
    return prisma.notification.create({ data: { userId, type: 'IN_APP', categorie, titre, message, lu: false } })
  }

  if (type === 'EMAIL') {
    let targetEmail = email
    if (!targetEmail && userId) {
      const u = await prisma.user.findUnique({ where: { id: userId }, select: { email: true } })
      targetEmail = u?.email
    }
    if (!targetEmail) throw Object.assign(new Error('email requis'), { code: 'MISSING_EMAIL' })
    await sendCustom(targetEmail, titre, message)
    const notifData = userId
      ? { userId, type: 'EMAIL' as const, categorie, titre, message, lu: false }
      : { destGuest: targetEmail, type: 'EMAIL' as const, categorie, titre, message, lu: false }
    await prisma.notification.create({ data: notifData }).catch(() => null)
    return { sent: true, canal: 'EMAIL', to: targetEmail }
  }

  if (type === 'WHATSAPP') {
    let targetPhone = telephone
    if (!targetPhone && userId) {
      const u = await prisma.user.findUnique({ where: { id: userId }, select: { telephone: true } })
      targetPhone = u?.telephone ?? undefined
    }
    if (!targetPhone) throw Object.assign(new Error('numéro requis'), { code: 'MISSING_PHONE' })
    if (getWAStatus() === 'READY') {
      await sendWhatsAppMessage(targetPhone, `*${titre}*\n\n${message}`).catch((e: Error) => {
        logWarn('[WA admin]', { message: e.message })
      })
    }
    const notifData = userId
      ? { userId, type: 'WHATSAPP' as const, categorie, titre, message, lu: false }
      : { destGuest: targetPhone, type: 'WHATSAPP' as const, categorie, titre, message, lu: false }
    await prisma.notification.create({ data: notifData }).catch(() => null)
    return { sent: true, canal: 'WHATSAPP', to: targetPhone }
  }
}

// ─── Graphique Ventes 30 jours ────────────────────────────────────────

export async function getVentes30j(jours = 30) {
  const n = Math.max(1, jours > 0 ? jours : 365)
  const since = new Date()
  since.setDate(since.getDate() - (n - 1))
  since.setHours(0, 0, 0, 0)

  const [commandes, leads] = await Promise.all([
    prisma.commande.findMany({
      where: { createdAt: { gte: since } },
      select: { createdAt: true, montant: true },
    }),
    prisma.profilNutritionnel.findMany({
      where: { createdAt: { gte: since } },
      select: { createdAt: true },
    }),
  ])

  const days: { date: string; ventes: number; rdv: number }[] = []
  for (let i = 0; i < n; i++) {
    const d = new Date(since)
    d.setDate(since.getDate() + i)
    days.push({ date: d.toISOString().slice(0, 10), ventes: 0, rdv: 0 })
  }

  for (const c of commandes) {
    const key = c.createdAt.toISOString().slice(0, 10)
    const day = days.find(d => d.date === key)
    if (day) day.ventes += c.montant
  }

  for (const l of leads) {
    const key = l.createdAt.toISOString().slice(0, 10)
    const day = days.find(d => d.date === key)
    if (day) day.rdv += 1
  }

  return { days }
}

// ─── Planning hebdomadaire ────────────────────────────────────────────────────

export async function getPlanningAdmin(dateDebut: string, dateFin: string) {
  const abonnements = await prisma.abonnement.findMany({
    where: { statut: AbonnementStatus.ACTIF },
    include: {
      User:      { select: { id: true, nom: true, telephone: true } },
      formule:   { select: { nom: true, categoriesRepas: true, typeLivraison: true } },
      Programme: { select: { nom: true } },
    },
    orderBy: { createdAt: 'asc' },
  })

  const debut = new Date(dateDebut)
  const fin   = new Date(dateFin)

  const result = []
  for (const ab of abonnements) {
    const joursTotal  = Math.round((new Date(ab.dateFin).getTime() - new Date(ab.dateDebut).getTime()) / 86400000)
    const jourActuel  = Math.max(1, joursTotal - ab.joursRestants + 1)
    const dateDebutAb = new Date(ab.dateDebut)

    const jourDebut = Math.max(1, Math.round((debut.getTime() - dateDebutAb.getTime()) / 86400000) + 1)
    const jourFin   = Math.min(joursTotal, Math.round((fin.getTime() - dateDebutAb.getTime()) / 86400000) + 1)

    if (jourDebut > joursTotal || jourFin < 1) continue

    const planRepas = await prisma.planRepas.findMany({
      where:   { abonnementId: ab.id, jour: { gte: jourDebut, lte: jourFin } },
      include: { Menu: { select: { id: true, nom: true, categorie: true, image: true } } },
      orderBy: [{ jour: 'asc' }, { categorie: 'asc' }],
    })

    result.push({ ...ab, jourActuel, jourDebut, jourFin, planRepas })
  }
  return result
}

export async function bulkAssignMenu(abonnementIds: string[], jour: number, categorie: string, menuId: string) {
  const menu = await prisma.menu.findFirst({ where: { id: menuId, disponible: true } })
  if (!menu) throw new Error('MENU_NOT_FOUND')

  const updates = await Promise.allSettled(
    abonnementIds.map(async abonnementId => {
      const { menuFinal, menuOriginalId } = await appliquerReglesPathologie(abonnementId, menuId)
      return prisma.planRepas.upsert({
        where:  { abonnementId_jour_categorie: { abonnementId, jour, categorie: categorie as MealCategory } },
        update: { menuId: menuFinal, menuOriginalId: menuOriginalId ?? undefined },
        create: { abonnementId, jour, categorie: categorie as MealCategory, menuId: menuFinal, menuOriginalId: menuOriginalId ?? undefined },
      })
    })
  )
  return { updated: updates.filter(r => r.status === 'fulfilled').length }
}

export async function swapMenuPlanRepas(abonnementId: string, jour: number, categorie: string, menuId: string) {
  const { menuFinal, menuOriginalId } = await appliquerReglesPathologie(abonnementId, menuId)
  const existing = await prisma.planRepas.findUnique({
    where: { abonnementId_jour_categorie: { abonnementId, jour, categorie: categorie as MealCategory } },
  })
  const originalToStore = menuOriginalId ?? existing?.menuOriginalId ?? existing?.menuId ?? undefined
  return prisma.planRepas.upsert({
    where:  { abonnementId_jour_categorie: { abonnementId, jour, categorie: categorie as MealCategory } },
    update: { menuId: menuFinal, menuOriginalId: originalToStore },
    create: { abonnementId, jour, categorie: categorie as MealCategory, menuId: menuFinal, menuOriginalId: originalToStore },
  })
}

export async function validerRemisePlanRepas(abonnementId: string, jour: number, categorie: string, valide: boolean) {
  const existing = await prisma.planRepas.findUnique({
    where: { abonnementId_jour_categorie: { abonnementId, jour, categorie: categorie as MealCategory } },
  })
  if (!existing) throw new Error('NOT_FOUND')
  return prisma.planRepas.update({
    where: { abonnementId_jour_categorie: { abonnementId, jour, categorie: categorie as MealCategory } },
    data:  { valide },
  })
}

// ─── Menu du jour public ───────────────────────────────────────────────────────

export async function getMenuDuJourPublic(date: string) {
  return prisma.menuDuJourAdmin.findMany({
    where: { date },
    include: { Menu: { select: { id: true, nom: true, categorie: true, prix: true, image: true, description: true } } },
    orderBy: { categorie: 'asc' },
  })
}

export async function setMenuDuJourPublic(date: string, categorie: string, menuIds: string[]) {
  if (menuIds.length === 0) {
    return prisma.menuDuJourAdmin.deleteMany({ where: { date, categorie: categorie as MealCategory } })
  }
  const menus = await prisma.menu.findMany({ where: { id: { in: menuIds }, disponible: true } })
  if (menus.length !== menuIds.length) throw new Error('MENU_NOT_FOUND')
  return prisma.$transaction([
    prisma.menuDuJourAdmin.deleteMany({ where: { date, categorie: categorie as MealCategory } }),
    prisma.menuDuJourAdmin.createMany({
      data: menuIds.map(menuId => ({ date, categorie: categorie as MealCategory, menuId })),
    }),
  ])
}

export async function deleteMenuDuJourPublic(date: string, categorie: string) {
  return prisma.menuDuJourAdmin.deleteMany({
    where: { date, categorie: categorie as MealCategory },
  })
}

export async function getMenuDuJourPublicRange(dateDebut: string, dateFin: string) {
  const entries = await prisma.menuDuJourAdmin.findMany({
    where: { date: { gte: dateDebut, lte: dateFin } },
    include: { Menu: { select: { id: true, nom: true, categorie: true, prix: true, image: true, description: true } } },
    orderBy: [{ date: 'asc' }, { categorie: 'asc' }],
  })
  return entries.reduce<Record<string, Record<string, typeof entries>>>((acc, e) => {
    if (!acc[e.date]) acc[e.date] = {}
    if (!acc[e.date][e.categorie]) acc[e.date][e.categorie] = []
    acc[e.date][e.categorie].push(e)
    return acc
  }, {})
}

export async function bulkSetMenuDuJourPublic(
  entries: Array<{ date: string; categorie: string; menuIds: string[] }>
) {
  const allMenuIds = [...new Set(entries.flatMap(e => e.menuIds))]
  if (allMenuIds.length > 0) {
    const found = await prisma.menu.findMany({ where: { id: { in: allMenuIds }, disponible: true } })
    if (found.length !== allMenuIds.length) throw new Error('MENU_NOT_FOUND')
  }
  await prisma.$transaction(async tx => {
    for (const entry of entries) {
      await tx.menuDuJourAdmin.deleteMany({ where: { date: entry.date, categorie: entry.categorie as MealCategory } })
      if (entry.menuIds.length > 0) {
        await tx.menuDuJourAdmin.createMany({
          data: entry.menuIds.map(menuId => ({ date: entry.date, categorie: entry.categorie as MealCategory, menuId })),
        })
      }
    }
  })
}

// ─── Application automatique des règles pathologiques ─────────────────────────

async function appliquerReglesPathologie(
  abonnementId: string,
  menuId: string,
): Promise<{ menuFinal: string; menuOriginalId: string | null }> {
  const ab = await prisma.abonnement.findUnique({
    where: { id: abonnementId },
    include: { User: { include: { ProfilNutritionnel: { select: { pathologiesCibles: true } } } } },
  })
  const pathologies = (ab?.User?.ProfilNutritionnel?.pathologiesCibles ?? []) as PathologieCible[]
  if (pathologies.length === 0) return { menuFinal: menuId, menuOriginalId: null }

  const regle = await prisma.regleSubstitutionPathologie.findFirst({
    where: {
      menuExcluId:     menuId,
      pathologieCible: { in: pathologies },
      menuSubstitueId: { not: null },
    },
    orderBy: { createdAt: 'asc' },
  })

  if (!regle?.menuSubstitueId) return { menuFinal: menuId, menuOriginalId: null }
  return { menuFinal: regle.menuSubstitueId, menuOriginalId: menuId }
}
