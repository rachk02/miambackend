import { Response, NextFunction } from 'express'
import { AuthRequest } from '../../shared/middleware/auth.middleware'
import { successResponse, errorResponse } from '../../shared/utils/response'
import * as rolesService from './roles.service'

export async function listerRoles(_req: AuthRequest, res: Response, _next: NextFunction) {
  try {
    const roles = await rolesService.listerRoles()
    successResponse(res, { roles })
  } catch (err: unknown) {
    errorResponse(res, err instanceof Error ? err.message : 'Erreur serveur', 500)
  }
}

export async function getRole(req: AuthRequest, res: Response, _next: NextFunction) {
  try {
    const role = await rolesService.getRoleById(String(req.params.id))
    if (!role) return errorResponse(res, 'Rôle introuvable', 404)
    successResponse(res, role)
  } catch (err: unknown) {
    errorResponse(res, err instanceof Error ? err.message : 'Erreur serveur', 500)
  }
}

export async function creerRole(req: AuthRequest, res: Response, _next: NextFunction) {
  try {
    const { nom, description, permissions, couleur } = req.body
    if (!nom || !Array.isArray(permissions)) {
      return errorResponse(res, 'Champs obligatoires : nom, permissions', 400)
    }
    const role = await rolesService.creerRole({ nom, description, permissions, couleur })
    successResponse(res, role, 201)
  } catch (err: unknown) {
    errorResponse(res, err instanceof Error ? err.message : 'Erreur serveur', 400)
  }
}

export async function modifierRole(req: AuthRequest, res: Response, _next: NextFunction) {
  try {
    const role = await rolesService.modifierRole(String(req.params.id), req.body)
    successResponse(res, role)
  } catch (err: unknown) {
    const msg = err instanceof Error ? err.message : 'Erreur serveur'
    const status = msg.includes('introuvable') ? 404 : msg.includes('Impossible') ? 400 : 500
    errorResponse(res, msg, status)
  }
}

export async function supprimerRole(req: AuthRequest, res: Response, _next: NextFunction) {
  try {
    await rolesService.supprimerRole(String(req.params.id))
    successResponse(res, { deleted: true })
  } catch (err: unknown) {
    const msg = err instanceof Error ? err.message : 'Erreur serveur'
    const status = msg.includes('introuvable') ? 404 : 400
    errorResponse(res, msg, status)
  }
}

export async function getPermissionsList(_req: AuthRequest, res: Response, _next: NextFunction) {
  successResponse(res, { groups: rolesService.getPermissionGroups() })
}

export async function getRoleUtilisateurs(req: AuthRequest, res: Response, _next: NextFunction) {
  try {
    const search = typeof req.query.search === 'string' ? req.query.search : undefined
    const users = await rolesService.getRoleUtilisateurs(String(req.params.id), search)
    successResponse(res, { users })
  } catch (err: unknown) {
    errorResponse(res, err instanceof Error ? err.message : 'Erreur serveur', 500)
  }
}

export async function getRoleUtilisateursDisponibles(req: AuthRequest, res: Response, _next: NextFunction) {
  try {
    const search = typeof req.query.search === 'string' ? req.query.search : undefined
    const users = await rolesService.getRoleUtilisateursDisponibles(String(req.params.id), search)
    successResponse(res, { users })
  } catch (err: unknown) {
    errorResponse(res, err instanceof Error ? err.message : 'Erreur serveur', 500)
  }
}

export async function assignerRoleUtilisateur(req: AuthRequest, res: Response, _next: NextFunction) {
  try {
    const { roleId } = req.body
    await rolesService.assignerRole(String(req.params.id), roleId ?? null)
    successResponse(res, { updated: true })
  } catch (err: unknown) {
    const msg = err instanceof Error ? err.message : 'Erreur serveur'
    errorResponse(res, msg, msg.includes('introuvable') ? 404 : 400)
  }
}

export async function mettreAJourOverlays(req: AuthRequest, res: Response, _next: NextFunction) {
  try {
    const { overlays } = req.body
    if (!Array.isArray(overlays)) return errorResponse(res, 'overlays doit être un tableau', 400)
    await rolesService.mettreAJourOverlays(String(req.params.id), overlays)
    successResponse(res, { updated: true })
  } catch (err: unknown) {
    errorResponse(res, err instanceof Error ? err.message : 'Erreur serveur', 500)
  }
}

export async function suspendreRole(req: AuthRequest, res: Response, _next: NextFunction) {
  try {
    await rolesService.suspendreRole(String(req.params.id))
    successResponse(res, { updated: true })
  } catch (err: unknown) {
    const msg = err instanceof Error ? err.message : 'Erreur serveur'
    const status = msg.includes('introuvable') ? 404 : 400
    errorResponse(res, msg, status)
  }
}
