import { prisma } from '../../shared/config/database'
import webpush from 'web-push'
import { config } from '../../shared/config/env'

webpush.setVapidDetails(
  config.vapidSubject,
  config.vapidPublicKey,
  config.vapidPrivateKey
)

export interface PushPayload {
  title: string
  body: string
  url?: string
  actions?: { action: string; title: string }[]
}

export async function subscribe(
  userId: string | null,
  endpoint: string,
  p256dh: string,
  auth: string,
  userAgent?: string
) {
  const existing = await prisma.pushSubscription.findUnique({ where: { endpoint } })
  if (existing) {
    return existing
  }

  return prisma.pushSubscription.create({
    data: {
      userId,
      endpoint,
      p256dh,
      auth,
      userAgent: userAgent ?? null,
    },
  })
}

export async function unsubscribe(endpoint: string) {
  await prisma.pushSubscription.deleteMany({ where: { endpoint } })
  return { success: true }
}

export async function sendToUser(userId: string, payload: PushPayload) {
  const subs = await prisma.pushSubscription.findMany({ where: { userId } })
  if (subs.length === 0) return { sent: 0 }

  const body = JSON.stringify(payload)
  const results = await Promise.allSettled(
    subs.map((sub) =>
      webpush.sendNotification(
        { endpoint: sub.endpoint, keys: { p256dh: sub.p256dh, auth: sub.auth } },
        body
      )
    )
  )

  const failed = results.filter((r) => r.status === 'rejected') as PromiseRejectedResult[]
  if (failed.length > 0) {
    console.error('[Push] Failed to send to', failed.length, 'subscriptions')
  }

  return { sent: results.filter((r) => r.status === 'fulfilled').length }
}

export async function sendToAll(payload: PushPayload) {
  const subs = await prisma.pushSubscription.findMany()
  if (subs.length === 0) return { sent: 0 }

  const body = JSON.stringify(payload)
  const results = await Promise.allSettled(
    subs.map((sub) =>
      webpush.sendNotification(
        { endpoint: sub.endpoint, keys: { p256dh: sub.p256dh, auth: sub.auth } },
        body
      )
    )
  )

  return { sent: results.filter((r) => r.status === 'fulfilled').length }
}
