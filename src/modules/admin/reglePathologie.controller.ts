import { Response } from 'express'
import { PathologieCible } from '@prisma/client'
import { AuthRequest } from '../../shared/middleware/auth.middleware'
import { successResponse, errorResponse } from '../../shared/utils/response'
import * as reglePathologieService from './reglePathologie.service'

export async function listerRegles(req: AuthRequest, res: Response) {
  try {
    const formuleId = typeof req.query.formuleId === 'string' ? req.query.formuleId : undefined
    const pathologieCible = typeof req.query.pathologieCible === 'string' ? req.query.pathologieCible : undefined
    const items = await reglePathologieService.listerRegles({ formuleId, pathologieCible })
    successResponse(res, { items })
  } catch {
    errorResponse(res, 'Erreur serveur', 500)
  }
}

export async function getRegle(req: AuthRequest, res: Response) {
  try {
    const item = await reglePathologieService.getRegleById(String(req.params.id))
    if (!item) return errorResponse(res, 'Règle introuvable', 404)
    successResponse(res, item)
  } catch {
    errorResponse(res, 'Erreur serveur', 500)
  }
}

export async function creerRegle(req: AuthRequest, res: Response) {
  try {
    const { pathologieCible, menuExcluId, menuSubstitueId, formuleId, description, actif } = req.body
    if (!pathologieCible || !menuExcluId) {
      return errorResponse(res, 'Champs obligatoires : pathologieCible, menuExcluId', 400)
    }
    if (!Object.values(PathologieCible).includes(pathologieCible)) {
      return errorResponse(res, 'pathologieCible invalide', 400)
    }

    const item = await reglePathologieService.creerRegle({
      pathologieCible, menuExcluId, menuSubstitueId: menuSubstitueId ?? null,
      formuleId: formuleId ?? null, description: description ?? null, actif: actif ?? true,
    })
    successResponse(res, item, 201)
  } catch (err: unknown) {
    const msg = err instanceof Error ? err.message : 'Erreur serveur'
    if (msg === 'MENU_NOT_FOUND') return errorResponse(res, 'Menu exclu introuvable', 404)
    if (msg === 'SUBSTITUTE_NOT_FOUND') return errorResponse(res, 'Menu substitue introuvable', 404)
    if (msg === 'FORMULE_NOT_FOUND') return errorResponse(res, 'Formule introuvable', 404)
    if (msg === 'SAME_MENU') return errorResponse(res, 'Le menu exclu et le menu substitue doivent être différents', 400)
    errorResponse(res, 'Erreur serveur', 500)
  }
}

export async function modifierRegle(req: AuthRequest, res: Response) {
  try {
    const data: Record<string, unknown> = {}
    if (req.body.pathologieCible !== undefined) {
      if (!Object.values(PathologieCible).includes(req.body.pathologieCible)) {
        return errorResponse(res, 'pathologieCible invalide', 400)
      }
      data.pathologieCible = req.body.pathologieCible
    }
    if (req.body.menuExcluId !== undefined) data.menuExcluId = req.body.menuExcluId
    if (req.body.menuSubstitueId !== undefined) data.menuSubstitueId = req.body.menuSubstitueId
    if (req.body.formuleId !== undefined) data.formuleId = req.body.formuleId
    if (req.body.description !== undefined) data.description = req.body.description
    if (req.body.actif !== undefined) data.actif = req.body.actif

    const item = await reglePathologieService.modifierRegle(String(req.params.id), data)
    successResponse(res, item)
  } catch (err: unknown) {
    const msg = err instanceof Error ? err.message : 'Erreur serveur'
    if (msg === 'NOT_FOUND') return errorResponse(res, 'Règle introuvable', 404)
    if (msg === 'MENU_NOT_FOUND') return errorResponse(res, 'Menu exclu introuvable', 404)
    if (msg === 'SUBSTITUTE_NOT_FOUND') return errorResponse(res, 'Menu substitue introuvable', 404)
    if (msg === 'FORMULE_NOT_FOUND') return errorResponse(res, 'Formule introuvable', 404)
    if (msg === 'SAME_MENU') return errorResponse(res, 'Les menus doivent être différents', 400)
    errorResponse(res, 'Erreur serveur', 500)
  }
}

export async function supprimerRegle(req: AuthRequest, res: Response) {
  try {
    await reglePathologieService.supprimerRegle(String(req.params.id))
    successResponse(res, { deleted: true })
  } catch (err: unknown) {
    const msg = err instanceof Error ? err.message : 'Erreur serveur'
    if (msg === 'NOT_FOUND') return errorResponse(res, 'Règle introuvable', 404)
    errorResponse(res, 'Erreur serveur', 500)
  }
}

export async function getReglesByPathologie(req: AuthRequest, res: Response) {
  try {
    const pathologie = String(req.params.pathologie)
    if (!Object.values(PathologieCible).includes(pathologie as PathologieCible)) {
      return errorResponse(res, 'pathologieCible invalide', 400)
    }
    const items = await reglePathologieService.listerRegles({ pathologieCible: pathologie })
    successResponse(res, { items })
  } catch {
    errorResponse(res, 'Erreur serveur', 500)
  }
}
