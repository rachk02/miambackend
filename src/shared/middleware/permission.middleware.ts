import { Request, Response, NextFunction, RequestHandler } from 'express'
import { errorResponse } from '../utils/response'

interface RequestWithUser extends Request {
  user?: { permissions?: string[] }
}

/**
 * Vérifie que l'utilisateur connecté possède toutes les permissions requises.
 * Les permissions sont chargées dans req.user.permissions par authMiddleware.
 * Le rôle ADMIN possède la permission '*' qui outrepasse tout.
 */
export function requirePermission(...permissions: string[]): RequestHandler {
  return (req: RequestWithUser, res: Response, next: NextFunction) => {
    const userPerms = req.user?.permissions ?? []

    // ADMIN a la permission '*' = tout faire
    if (userPerms.includes('*')) {
      return next()
    }

    const hasAll = permissions.every(p => userPerms.includes(p))
    if (!hasAll) {
      const missing = permissions.filter(p => !userPerms.includes(p))
      errorResponse(res, `Permissions insuffisantes : ${missing.join(', ')}`, 403, 'FORBIDDEN')
      return
    }

    next()
  }
}
