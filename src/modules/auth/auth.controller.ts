import { Request, Response } from 'express'
import { z } from 'zod'
import jwt from 'jsonwebtoken'
import * as authService from './auth.service'
import { successResponse, errorResponse } from '../../shared/utils/response'
import { AuthRequest } from '../../shared/middleware/auth.middleware'
import { config } from '../../shared/config/env'

const registerSchema = z.object({
  email: z.string().email(),
  password: z.string().min(8),
  nom: z.string().min(2),
})

const loginSchema = z.object({
  email: z.string().email(),
  password: z.string().min(1),
})

const forgotSchema = z.object({ email: z.string().email() })

const resetSchema = z.object({
  token: z.string().min(1),
  newPassword: z.string().min(8),
})

export async function register(req: Request, res: Response) {
  const parsed = registerSchema.safeParse(req.body)
  if (!parsed.success) {
    errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR')
    return
  }

  try {
    const result = await authService.register(parsed.data.email, parsed.data.password, parsed.data.nom)
    successResponse(res, result, 201)
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'EMAIL_TAKEN') {
      errorResponse(res, 'Cet email est déjà utilisé', 409, 'EMAIL_TAKEN')
    } else {
      errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
    }
  }
}

export async function login(req: Request, res: Response) {
  const parsed = loginSchema.safeParse(req.body)
  if (!parsed.success) {
    errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR')
    return
  }

  try {
    const result = await authService.login(parsed.data.email, parsed.data.password)
    successResponse(res, result)
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'INVALID_CREDENTIALS') {
      errorResponse(res, 'Email ou mot de passe incorrect', 401, 'INVALID_CREDENTIALS')
    } else if (err instanceof Error && err.message === 'COMPTE_BLOQUE') {
      errorResponse(res, 'Compte suspendu. Contactez le support.', 403, 'COMPTE_BLOQUE')
    } else if (err instanceof Error && err.message === 'MOT_DE_PASSE_TROP_FAIBLE') {
      errorResponse(res, 'Mot de passe trop faible (8 car. min, 1 majuscule, 1 chiffre)', 400, 'MOT_DE_PASSE_TROP_FAIBLE')
    } else if (err instanceof Error && err.message === 'EMAIL_INVALIDE') {
      errorResponse(res, 'Format d\'email invalide', 400, 'EMAIL_INVALIDE')
    } else {
      errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
    }
  }
}

export async function refresh(req: Request, res: Response) {
  const authHeader = req.headers.authorization
  const token = authHeader?.startsWith('Bearer ') ? authHeader.slice(7) : null
  if (!token) { errorResponse(res, 'Token manquant', 401, 'UNAUTHORIZED'); return }

  try {
    // Décoder sans vérifier l'expiration — permet le refresh après expiry
    const decoded = jwt.verify(token, config.jwtSecret, { ignoreExpiration: true }) as { id: string; tokenVersion: number }
    const result = await authService.refresh(decoded.id, decoded.tokenVersion ?? 0)
    successResponse(res, result)
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'COMPTE_BLOQUE') {
      errorResponse(res, 'Compte suspendu', 403, 'COMPTE_BLOQUE')
    } else if (err instanceof Error && err.message === 'TOKEN_REVOQUE') {
      errorResponse(res, 'Session expirée, veuillez vous reconnecter', 401, 'TOKEN_REVOQUE')
    } else {
      errorResponse(res, 'Token invalide', 401, 'UNAUTHORIZED')
    }
  }
}

export async function getMe(req: AuthRequest, res: Response) {
  try {
    const user = await authService.getMe(req.user!.id)
    successResponse(res, { user })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'COMPTE_BLOQUE') {
      errorResponse(res, 'Compte suspendu. Contactez le support.', 403, 'COMPTE_BLOQUE')
    } else {
      errorResponse(res, 'Utilisateur introuvable', 404, 'NOT_FOUND')
    }
  }
}

export async function forgotPassword(req: Request, res: Response) {
  const parsed = forgotSchema.safeParse(req.body)
  if (!parsed.success) {
    errorResponse(res, 'Email invalide', 400, 'VALIDATION_ERROR')
    return
  }
  // Toujours 200 — ne pas révéler si l'email existe
  await authService.demanderReset(parsed.data.email).catch(() => null)
  successResponse(res, { message: 'Si cet email existe, un lien de réinitialisation a été envoyé.' })
}

export async function validateResetToken(req: Request, res: Response) {
  const token = req.query.token as string
  if (!token) { errorResponse(res, 'Token manquant', 400, 'VALIDATION_ERROR'); return }
  try {
    const result = await authService.validateResetToken(token)
    successResponse(res, result)
  } catch {
    errorResponse(res, 'Token invalide ou expiré', 400, 'TOKEN_INVALIDE')
  }
}

export async function resetPassword(req: Request, res: Response) {
  const parsed = resetSchema.safeParse(req.body)
  if (!parsed.success) {
    errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR')
    return
  }
  try {
    await authService.resetPassword(parsed.data.token, parsed.data.newPassword)
    successResponse(res, { message: 'Mot de passe mis à jour avec succès.' })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'TOKEN_INVALIDE') {
      errorResponse(res, 'Lien invalide ou expiré', 400, 'TOKEN_INVALIDE')
    } else {
      errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
    }
  }
}
