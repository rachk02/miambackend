import { prisma } from '../config/database'
import { AbonnementStatus } from '@prisma/client'
import {
  notifierRappelExpiration,
  notifierAbonnementExpire,
  notifierRappelRepas,
} from './notification.service'
import { logInfo } from '../utils/logger'

// ─── Job recalcul joursRestants ───────────────────────────────────────────────
// Doit tourner AVANT les rappels pour que les filtres joursRestants soient exacts.

async function recalculJoursRestantsJob() {
  const today = new Date()
  today.setHours(0, 0, 0, 0)

  const actifs = await prisma.abonnement.findMany({
    where: { statut: AbonnementStatus.ACTIF },
    select: { id: true, dateFin: true, joursRestants: true },
  })

  const updates: Promise<unknown>[] = []
  for (const ab of actifs) {
    const dateFin = new Date(ab.dateFin)
    dateFin.setHours(0, 0, 0, 0)
    const diff = Math.round((dateFin.getTime() - today.getTime()) / (1000 * 60 * 60 * 24))
    const joursRestants = Math.max(0, diff)
    if (joursRestants !== ab.joursRestants) {
      updates.push(
        prisma.abonnement.update({ where: { id: ab.id }, data: { joursRestants } })
      )
    }
  }

  if (updates.length > 0) {
    await Promise.all(updates)
    logInfo(`[Scheduler] joursRestants recalculés : ${updates.length} abonnement(s) mis à jour`)
  }
}

// ─── Job rappels expiration (J-7, J-3, J-1) ──────────────────────────────────

async function rappelExpirationJob() {
  const SEUILS = [7, 3, 1]

  for (const jours of SEUILS) {
    const abonnements = await prisma.abonnement.findMany({
      where: { statut: AbonnementStatus.ACTIF, joursRestants: jours },
      include: {
        User: { select: { id: true, nom: true, email: true, telephone: true } },
        Programme: true,
      },
    })

    for (const ab of abonnements) {
      notifierRappelExpiration(
        ab.User.id,
        ab.User.nom ?? '',
        ab.User.email,
        ab.User.telephone,
        ab.Programme?.nom || 'Programme',
        ab.joursRestants,
        ab.id
      ).catch(() => null)
    }

    if (abonnements.length > 0) {
      logInfo(`[Scheduler] Rappels J-${jours} envoyés : ${abonnements.length} abonnement(s)`)
    }
  }
}

// ─── Job auto-expiration ──────────────────────────────────────────────────────
// Passe ACTIF → EXPIRE pour tout abonnement dont dateFin < maintenant

async function autoExpirationJob() {
  const now = new Date()
  const expires = await prisma.abonnement.findMany({
    where: { statut: AbonnementStatus.ACTIF, dateFin: { lt: now } },
    include: { 
      User: { select: { id: true, nom: true, email: true, telephone: true } },
      Programme: true
    },
  })

  if (expires.length === 0) return

  await prisma.abonnement.updateMany({
    where: { id: { in: expires.map(a => a.id) } },
    data: { statut: AbonnementStatus.EXPIRE, joursRestants: 0 },
  })

  for (const ab of expires) {
    notifierAbonnementExpire(
      ab.User.id,
      ab.User.nom ?? '',
      ab.User.email,
      ab.User.telephone,
      ab.Programme?.nom || 'Programme'
    ).catch(() => null)
  }

  logInfo(`[Scheduler] Auto-expiration : ${expires.length} abonnement(s) passé(s) à EXPIRE`)
}

// ─── Job rappel repas quotidien ───────────────────────────────────────────────
// Envoyé chaque matin pour tous les abonnés actifs

async function rappelRepasJob() {
  const BATCH = 100
  let cursor: string | undefined

  while (true) {
    const abonnements = await prisma.abonnement.findMany({
      where: { statut: AbonnementStatus.ACTIF },
      include: { User: { select: { id: true, nom: true, email: true, telephone: true } } },
      take: BATCH,
      ...(cursor ? { cursor: { id: cursor }, skip: 1 } : {}),
      orderBy: { id: 'asc' },
    })

    if (abonnements.length === 0) break

    for (const ab of abonnements) {
      const validations = Array.isArray(ab.repasValidations)
        ? (ab.repasValidations as { statut: string }[])
        : []
      const streak = validations
        .filter(v => v.statut !== 'REPORT')
        .reverse()
        .reduce((acc, v) => v.statut === 'CONSOMME' ? acc + 1 : 0, 0)
      notifierRappelRepas(
        ab.User.id,
        ab.User.nom ?? '',
        ab.User.email,
        streak
      ).catch(() => null)
    }

    if (abonnements.length < BATCH) break
    cursor = abonnements.at(-1)!.id
  }

  logInfo('[Scheduler] Rappels repas du jour envoyés')
}

// ─── Job rétention notifications (purge > 90 jours) ──────────────────────────

async function purgeNotificationsJob() {
  const cutoff = new Date(Date.now() - 90 * 24 * 60 * 60 * 1000)
  const { count } = await prisma.notification.deleteMany({
    where: { createdAt: { lt: cutoff } },
  })
  if (count > 0) {
    logInfo(`[Scheduler] Purge notifications : ${count} entrée(s) supprimée(s) (> 90 jours)`)
  }
}

// ─── Démarrage ────────────────────────────────────────────────────────────────

export function startScheduler(): NodeJS.Timeout[] {
  // Séquence de démarrage : recalcul d'abord, puis les jobs qui dépendent de joursRestants
  recalculJoursRestantsJob()
    .then(() => rappelExpirationJob())
    .then(() => autoExpirationJob())
    .catch(() => null)
  purgeNotificationsJob().catch(() => null)

  const MS_24H = 24 * 60 * 60 * 1000
  const MS_8H  =  8 * 60 * 60 * 1000

  const dailySequence = async () => {
    await recalculJoursRestantsJob()
    await rappelExpirationJob()
    await autoExpirationJob()
  }

  const intervals: NodeJS.Timeout[] = [
    setInterval(() => dailySequence().catch(() => null),          MS_24H),
    setInterval(() => rappelRepasJob().catch(() => null),         MS_8H),
    setInterval(() => purgeNotificationsJob().catch(() => null),  MS_24H),
  ]

  logInfo('Scheduler démarré (recalcul joursRestants, rappels J-7/J-3/J-1, auto-expiration, rappels repas, purge notifications)')
  return intervals
}
