import { Request, Response, NextFunction } from 'express'
import jwt from 'jsonwebtoken'
import { config } from '../config/env'
import { prisma } from '../config/database'
import { errorResponse } from '../utils/response'

export interface AuthRequest extends Request {
  user?: { id: string; email: string; role: string; tokenVersion: number; permissions: string[] }
}

type JwtPayload = { id: string; email: string; role: string; tokenVersion?: number }

export function optionalAuthMiddleware(req: AuthRequest, _res: Response, next: NextFunction) {
  const header = req.headers.authorization
  if (header?.startsWith('Bearer ')) {
    const token = header.split(' ')[1]
    try {
      const decoded = jwt.verify(token, config.jwtSecret, { algorithms: ['HS256'] }) as JwtPayload
      req.user = { ...decoded, tokenVersion: decoded.tokenVersion ?? 0, permissions: [] }
    } catch {
      // Ignore invalid tokens for optional auth
    }
  }
  next()
}

export async function authMiddleware(req: AuthRequest, res: Response, next: NextFunction) {
  const header = req.headers.authorization
  // EventSource ne peut pas envoyer de headers — fallback sur ?token= query param
  const queryToken = typeof req.query.token === 'string' ? req.query.token : undefined
  const rawToken = header?.startsWith('Bearer ') ? header.split(' ')[1] : queryToken

  if (!rawToken) {
    errorResponse(res, 'Token manquant', 401, 'UNAUTHORIZED')
    return
  }

  try {
    const decoded = jwt.verify(rawToken, config.jwtSecret, { algorithms: ['HS256'] }) as JwtPayload
    const tokenVersion = decoded.tokenVersion ?? 0

    // B1 — vérification live en DB : bannissement, suppression, révocation de session + rôle et permissions
    const dbUser = await prisma.user.findUnique({
      where: { id: decoded.id },
      select: {
        bloque: true,
        deletedAt: true,
        tokenVersion: true,
        roleId: true,
        permissionOverlays: true,
        Role: { select: { nom: true, permissions: true } },
      },
    })
    if (!dbUser || dbUser.deletedAt !== null) {
      errorResponse(res, 'Compte introuvable', 401, 'UNAUTHORIZED')
      return
    }
    if (dbUser.bloque) {
      errorResponse(res, 'Compte suspendu', 403, 'FORBIDDEN')
      return
    }
    if (dbUser.tokenVersion !== tokenVersion) {
      errorResponse(res, 'Session révoquée', 401, 'TOKEN_REVOKED')
      return
    }

    const roleName = dbUser.Role?.nom ?? 'UTILISATEUR'
    const permissions = [...(dbUser.Role?.permissions ?? []), ...dbUser.permissionOverlays]

    req.user = { ...decoded, role: roleName, tokenVersion, permissions }
    next()
  } catch {
    errorResponse(res, 'Token invalide ou expiré', 401, 'UNAUTHORIZED')
  }
}
