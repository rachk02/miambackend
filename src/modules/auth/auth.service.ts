import bcrypt from 'bcrypt'
import jwt from 'jsonwebtoken'
import crypto from 'crypto'
import { Prisma } from '@prisma/client'
import { prisma } from '../../shared/config/database'
import { config } from '../../shared/config/env'
import { sendPasswordReset } from '../../shared/services/email.service'
import { notifierInscription, notifierMotDePasseChange } from '../../shared/services/notification.service'
import { subscribe as newsletterSubscribe } from '../newsletter/newsletter.service'
import { logWarn } from '../../shared/utils/logger'

const BCRYPT_ROUNDS = 12  // Loop 3

// ─── Validation (Loop 2) ──────────────────────────────────────────────────────

const EMAIL_REGEX = /^[^\s@]+@[^\s@]+\.[^\s@]+$/
const PASSWORD_REGEX = /^(?=.*[A-Z])(?=.*\d).{8,}$/

function validateEmail(email: string): void {
  if (!EMAIL_REGEX.test(email)) throw new Error('EMAIL_INVALIDE')
}

function validatePassword(password: string): void {
  if (!PASSWORD_REGEX.test(password)) throw new Error('MOT_DE_PASSE_TROP_FAIBLE')
}

// ─── Token (Loop 6 — tokenVersion pour révocation blacklist) ──────────────────

function signToken(payload: { id: string; email: string; role: string; tokenVersion: number }) {
  return jwt.sign(payload, config.jwtSecret, { expiresIn: config.jwtExpiresIn as jwt.SignOptions['expiresIn'], algorithm: 'HS256' })
}

// ─── register ─────────────────────────────────────────────────────────────────

export async function register(email: string, password: string, nom: string) {
  validateEmail(email)        // Loop 2 — format email
  validatePassword(password)  // Loop 2 — min 8 car., 1 majuscule, 1 chiffre

  const hashed = await bcrypt.hash(password, BCRYPT_ROUNDS)

  let user: { id: string; email: string; nom: string | null; roleName: string; tokenVersion: number; rolePermissions: string[] }
  try {
    const defaultRole = await prisma.role.findUnique({ where: { nom: 'UTILISATEUR' } })
    const created = await prisma.user.create({
      data: { email, password: hashed, nom, roleId: defaultRole?.id ?? null },
      select: { id: true, email: true, nom: true, tokenVersion: true, Role: { select: { nom: true, permissions: true } } },
    })
    user = { ...created, roleName: created.Role?.nom ?? 'UTILISATEUR', rolePermissions: created.Role?.permissions ?? [] }
  } catch (err) {
    // Loop 16-20 — race condition : deux register simultanés avec le même email
    if (err instanceof Prisma.PrismaClientKnownRequestError && err.code === 'P2002') {
      throw new Error('EMAIL_TAKEN', { cause: err })
    }
    throw err
  }

  const accessToken = signToken({ id: user.id, email: user.email, role: user.roleName, tokenVersion: user.tokenVersion })

  // Auto-subscribe à la newsletter
  newsletterSubscribe(user.email, user.nom ?? undefined, user.id, 'INSCRIPTION').catch(() => null)

  notifierInscription(user.id, user.nom ?? '', user.email).catch(() => null)
  return { user: { id: user.id, email: user.email, nom: user.nom, role: user.roleName, permissions: user.rolePermissions }, accessToken, refreshToken: accessToken }
}

// ─── login ────────────────────────────────────────────────────────────────────

export async function login(email: string, password: string) {
  const raw = await prisma.user.findUnique({
    where: { email, deletedAt: null },
    select: { id: true, email: true, nom: true, password: true, bloque: true, tokenVersion: true, permissionOverlays: true, Role: { select: { nom: true, permissions: true } } },
  })
  // Loop 5 — message uniforme, ne révèle pas si l'email existe
  if (!raw) throw new Error('INVALID_CREDENTIALS')

  const valid = await bcrypt.compare(password, raw.password)
  if (!valid) throw new Error('INVALID_CREDENTIALS')

  // Loop 11-15 — bloquer immédiatement si banni, même avec credentials valides
  if (raw.bloque) throw new Error('COMPTE_BLOQUE')

  const roleName = raw.Role?.nom ?? 'UTILISATEUR'
  const permissions = [...(raw.Role?.permissions ?? []), ...raw.permissionOverlays]
  const accessToken = signToken({ id: raw.id, email: raw.email, role: roleName, tokenVersion: raw.tokenVersion })
  return {
    user: { id: raw.id, email: raw.email, nom: raw.nom, role: roleName, permissions },
    accessToken,
    refreshToken: accessToken,
  }
}

// ─── refresh ──────────────────────────────────────────────────────────────────

export async function refresh(userId: string, tokenVersion: number) {
  const user = await prisma.user.findUnique({
    where: { id: userId },
    select: { id: true, email: true, bloque: true, tokenVersion: true, roleId: true },
  })
  if (!user) throw new Error('USER_NOT_FOUND')

  // Loop 11-15 — banni → rejet même si JWT encore structurellement valide
  if (user.bloque) throw new Error('COMPTE_BLOQUE')

  // Loop 6 — tokenVersion ne correspond plus → token révoqué (changement mdp, bannissement)
  if (user.tokenVersion !== tokenVersion) throw new Error('TOKEN_REVOQUE')

  const role = user.roleId ? await prisma.role.findUnique({ where: { id: user.roleId }, select: { nom: true } }) : null
  const roleName = role?.nom ?? 'UTILISATEUR'
  const token = signToken({ id: user.id, email: user.email, role: roleName, tokenVersion: user.tokenVersion })
  return { token }
}

// ─── demanderReset ────────────────────────────────────────────────────────────

export async function demanderReset(email: string) {
  const user = await prisma.user.findUnique({ where: { email } })
  // Réponse silencieuse : ne révèle pas si l'email existe (anti-énumération)
  if (!user) return

  await Promise.all([
    prisma.passwordResetToken.updateMany({
      where: { userId: user.id, used: false },
      data: { used: true },
    }),
    prisma.passwordResetToken.deleteMany({
      where: { expiresAt: { lt: new Date() } },
    }),
  ])

  const token = crypto.randomBytes(32).toString('hex')
  // Loop 8 — token éphémère 15 minutes (pas 1 heure)
  const expiresAt = new Date(Date.now() + 15 * 60 * 1000)

  await prisma.passwordResetToken.create({
    data: { userId: user.id, token, expiresAt },
  })

  // Loop 9 — ne pas faire planter l'API si SendGrid est injoignable
  try {
    await sendPasswordReset(user.nom ?? '', user.email, token)
  } catch (err) {
    logWarn('[Auth] Envoi email reset échoué', { message: (err as Error).message })
  }
}

// ─── resetPassword ────────────────────────────────────────────────────────────

export async function resetPassword(token: string, newPassword: string) {
  validatePassword(newPassword)  // Loop 2 — valider le nouveau mot de passe

  const record = await prisma.passwordResetToken.findUnique({ where: { token } })
  if (!record || record.used || record.expiresAt < new Date()) {
    throw new Error('TOKEN_INVALIDE')
  }

  const hashed = await bcrypt.hash(newPassword, BCRYPT_ROUNDS)

  // Loop 10 — tokenVersion incrémenté : invalide tous les JWT existants de l'utilisateur
  await prisma.$transaction([
    prisma.user.update({
      where: { id: record.userId },
      data: { password: hashed, tokenVersion: { increment: 1 } },
    }),
    prisma.passwordResetToken.update({ where: { id: record.id }, data: { used: true } }),
  ])

  const user = await prisma.user.findUnique({
    where: { id: record.userId },
    select: { nom: true, email: true },
  })
  if (user) {
    notifierMotDePasseChange(record.userId, user.nom ?? '', user.email).catch(() => null)
  }
}

// ─── validateResetToken ───────────────────────────────────────────────────────

export async function validateResetToken(token: string): Promise<{ valid: boolean }> {
  const record = await prisma.passwordResetToken.findUnique({ where: { token } })
  if (!record || record.used || record.expiresAt < new Date()) {
    throw new Error('TOKEN_INVALIDE')
  }
  return { valid: true }
}

// ─── getMe ────────────────────────────────────────────────────────────────────

export async function getMe(userId: string) {
  const user = await prisma.user.findUnique({
    where: { id: userId },
    // Loop 7 — password exclu de la sélection explicitement
    select: { id: true, email: true, nom: true, createdAt: true, bloque: true, roleId: true, Role: { select: { nom: true, couleur: true } } },
  })
  if (!user) throw new Error('USER_NOT_FOUND')

  // Loop 11-15 — bloquer l'accès même avec un JWT encore valide
  if (user.bloque) throw new Error('COMPTE_BLOQUE')

  const { bloque: _, ...safeUser } = user
  return safeUser
}
