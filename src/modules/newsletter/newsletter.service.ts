import crypto from 'crypto'
import { prisma } from '../../shared/config/database'
import { SubscriberSource } from '@prisma/client'
import { sendNewsletterEmail } from '../../shared/services/email.service'
import { logWarn } from '../../shared/utils/logger'

// ─── Subscribe (public) ──────────────────────────────────────────────────────────

export async function subscribe(email: string, nom?: string, userId?: string, source: SubscriberSource = 'INSCRIPTION') {
  const normalisedEmail = email.trim().toLowerCase()

  const existing = await prisma.newsletterSubscriber.findUnique({ where: { email: normalisedEmail } })

  if (existing) {
    if (existing.actif) {
      throw new Error('DEJA_ABONNE')
    }
    // Réactivation
    const updated = await prisma.newsletterSubscriber.update({
      where: { id: existing.id },
      data: {
        actif: true,
        desabonneLe: null,
        nom: nom ?? existing.nom,
        userId: userId ?? existing.userId,
        token: crypto.randomBytes(32).toString('hex'),
        source: userId && !existing.userId ? source : existing.source,
      },
    })
    return updated
  }

  const token = crypto.randomBytes(32).toString('hex')
  const subscriber = await prisma.newsletterSubscriber.create({
    data: {
      email: normalisedEmail,
      nom,
      token,
      source,
      userId,
    },
  })
  return subscriber
}

// ─── Unsubscribe (public, via token) ──────────────────────────────────────────────

export async function unsubscribe(token: string) {
  const sub = await prisma.newsletterSubscriber.findUnique({ where: { token } })
  if (!sub) throw new Error('TOKEN_INVALIDE')
  if (!sub.actif) return sub // déjà désabonné

  return prisma.newsletterSubscriber.update({
    where: { id: sub.id },
    data: { actif: false, desabonneLe: new Date() },
  })
}

// ─── My status (JWT) ─────────────────────────────────────────────────────────────

export async function getMySubscription(userId: string) {
  const subs = await prisma.newsletterSubscriber.findFirst({
    where: { userId, actif: true },
    select: { id: true, email: true, actif: true, createdAt: true, source: true },
  })
  return subs ?? null
}

// ─── Admin: list ──────────────────────────────────────────────────────────────────

export async function listerAbonnes(filters: {
  actif?: boolean
  source?: string
  q?: string
  page?: number
  limit?: number
}) {
  const page = filters.page ?? 1
  const limit = Math.min(filters.limit ?? 20, 100)
  const skip = (page - 1) * limit

  const where: Record<string, unknown> = {}
  if (filters.actif !== undefined) where.actif = filters.actif
  if (filters.source) where.source = filters.source
  if (filters.q) {
    where.OR = [
      { email: { contains: filters.q, mode: 'insensitive' } },
      { nom: { contains: filters.q, mode: 'insensitive' } },
    ]
  }

  const [subs, total] = await Promise.all([
    prisma.newsletterSubscriber.findMany({
      where,
      orderBy: { createdAt: 'desc' },
      skip,
      take: limit,
      include: { User: { select: { id: true, nom: true, email: true } } },
    }),
    prisma.newsletterSubscriber.count({ where }),
  ])

  return { abonnes: subs, pagination: { page, limit, total, totalPages: Math.ceil(total / limit) } }
}

// ─── Admin: get detail ────────────────────────────────────────────────────────────

export async function getAbonne(id: string) {
  const sub = await prisma.newsletterSubscriber.findUnique({
    where: { id },
    include: { User: { select: { id: true, nom: true, email: true, createdAt: true } } },
  })
  if (!sub) throw new Error('NOT_FOUND')
  return sub
}

// ─── Admin: create ────────────────────────────────────────────────────────────────

export async function creerAbonne(email: string, nom?: string) {
  const normalisedEmail = email.trim().toLowerCase()
  const existing = await prisma.newsletterSubscriber.findUnique({ where: { email: normalisedEmail } })
  if (existing?.actif) throw new Error('DEJA_ABONNE')

  const token = crypto.randomBytes(32).toString('hex')
  if (existing) {
    return prisma.newsletterSubscriber.update({
      where: { id: existing.id },
      data: { actif: true, desabonneLe: null, nom: nom ?? existing.nom, token },
    })
  }

  return prisma.newsletterSubscriber.create({
    data: { email: normalisedEmail, nom, token, source: 'ADMIN' },
  })
}

// ─── Admin: update ────────────────────────────────────────────────────────────────

export async function updateAbonne(id: string, data: { nom?: string; actif?: boolean }) {
  const sub = await prisma.newsletterSubscriber.findUnique({ where: { id } })
  if (!sub) throw new Error('NOT_FOUND')

  const updateData: Record<string, unknown> = {}
  if (data.nom !== undefined) updateData.nom = data.nom
  if (data.actif !== undefined) {
    updateData.actif = data.actif
    updateData.desabonneLe = data.actif ? null : new Date()
    if (data.actif) {
      updateData.token = crypto.randomBytes(32).toString('hex') // nouveau token si réactivation
    }
  }

  return prisma.newsletterSubscriber.update({ where: { id }, data: updateData })
}

// ─── Admin: delete ────────────────────────────────────────────────────────────────

export async function supprimerAbonne(id: string) {
  const sub = await prisma.newsletterSubscriber.findUnique({ where: { id } })
  if (!sub) throw new Error('NOT_FOUND')
  return prisma.newsletterSubscriber.delete({ where: { id } })
}

// ─── Admin: stats ─────────────────────────────────────────────────────────────────

export async function getStats() {
  const trenteJours = new Date(Date.now() - 30 * 24 * 60 * 60 * 1000)
  const septJours = new Date(Date.now() - 7 * 24 * 60 * 60 * 1000)

  const [total, actifs, desabonnes, ceMois, cetteSemaine, parSource] = await Promise.all([
    prisma.newsletterSubscriber.count(),
    prisma.newsletterSubscriber.count({ where: { actif: true } }),
    prisma.newsletterSubscriber.count({ where: { actif: false } }),
    prisma.newsletterSubscriber.count({ where: { createdAt: { gte: trenteJours } } }),
    prisma.newsletterSubscriber.count({ where: { createdAt: { gte: septJours } } }),
    prisma.newsletterSubscriber.groupBy({
      by: ['source'],
      _count: { source: true },
      where: { actif: true },
    }),
  ])

  return {
    total,
    actifs,
    desabonnes,
    ceMois,
    cetteSemaine,
    parSource: parSource.map(s => ({ source: s.source, count: s._count.source })),
  }
}

// ─── Admin: send newsletter ───────────────────────────────────────────────────────

export async function envoyerNewsletter(
  sujet: string,
  contenuHtml: string,
  options?: { filtreSource?: string; abonneIds?: string[] }
) {
  const BATCH = 50
  let cursor: string | undefined

  // Construire le filtre
  const where: Record<string, unknown> = { actif: true }
  if (options?.filtreSource) where.source = options.filtreSource
  if (options?.abonneIds?.length) where.id = { in: options.abonneIds }

  let totalEnvoyes = 0
  let totalEchecs = 0

  while (true) {
    const subs = await prisma.newsletterSubscriber.findMany({
      where,
      select: { id: true, email: true, nom: true, token: true },
      take: BATCH,
      ...(cursor ? { skip: 1, cursor: { id: cursor } } : {}),
      orderBy: { id: 'asc' },
    })

    if (subs.length === 0) break

    const results = await Promise.allSettled(
      subs.map(sub =>
        sendNewsletterEmail(sub.email, sub.nom ?? undefined, sujet, contenuHtml, sub.token).catch(err => {
          logWarn('[Newsletter] Échec envoi', { email: sub.email, message: (err as Error).message })
          throw err
        })
      )
    )

    for (const r of results) {
      if (r.status === 'fulfilled') totalEnvoyes++
      else totalEchecs++
    }

    if (subs.length < BATCH) break
    cursor = subs.at(-1)!.id
  }

  return { envoyes: totalEnvoyes, echecs: totalEchecs }
}
