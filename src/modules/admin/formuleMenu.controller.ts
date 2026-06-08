import { Response } from 'express'
import { PathologieCible } from '@prisma/client'
import { AuthRequest } from '../../shared/middleware/auth.middleware'
import { successResponse, errorResponse } from '../../shared/utils/response'
import * as formuleMenuService from './formuleMenu.service'

export async function listerFormuleMenus(req: AuthRequest, res: Response) {
  try {
    const formuleId = typeof req.query.formuleId === 'string' ? req.query.formuleId : undefined
    const items = await formuleMenuService.listerFormuleMenus(formuleId)
    successResponse(res, { items })
  } catch {
    errorResponse(res, 'Erreur serveur', 500)
  }
}

export async function getFormuleMenu(req: AuthRequest, res: Response) {
  try {
    const item = await formuleMenuService.getFormuleMenuById(String(req.params.id))
    if (!item) return errorResponse(res, 'Association introuvable', 404)
    successResponse(res, item)
  } catch {
    errorResponse(res, 'Erreur serveur', 500)
  }
}

export async function creerFormuleMenu(req: AuthRequest, res: Response) {
  try {
    const { formuleId, menuId, pathologieCible } = req.body
    if (!formuleId || !menuId || !pathologieCible) {
      return errorResponse(res, 'Champs obligatoires : formuleId, menuId, pathologieCible', 400)
    }
    if (!Object.values(PathologieCible).includes(pathologieCible)) {
      return errorResponse(res, 'pathologieCible invalide', 400)
    }
    const item = await formuleMenuService.creerFormuleMenu({ formuleId, menuId, pathologieCible })
    successResponse(res, item, 201)
  } catch (err: unknown) {
    const msg = err instanceof Error ? err.message : 'Erreur serveur'
    if (msg === 'FORMULE_NOT_FOUND') return errorResponse(res, 'Formule introuvable', 404)
    if (msg === 'MENU_NOT_FOUND') return errorResponse(res, 'Menu introuvable', 404)
    if (msg === 'DUPLICATE_ENTRY') return errorResponse(res, 'Cette association formule + menu + pathologie existe déjà', 409)
    errorResponse(res, 'Erreur serveur', 500)
  }
}

export async function modifierFormuleMenu(req: AuthRequest, res: Response) {
  try {
    const { formuleId, menuId, pathologieCible } = req.body
    if (pathologieCible !== undefined && !Object.values(PathologieCible).includes(pathologieCible)) {
      return errorResponse(res, 'pathologieCible invalide', 400)
    }
    const item = await formuleMenuService.modifierFormuleMenu(String(req.params.id), { formuleId, menuId, pathologieCible })
    successResponse(res, item)
  } catch (err: unknown) {
    const msg = err instanceof Error ? err.message : 'Erreur serveur'
    if (msg === 'NOT_FOUND') return errorResponse(res, 'Association introuvable', 404)
    if (msg === 'FORMULE_NOT_FOUND') return errorResponse(res, 'Formule introuvable', 404)
    if (msg === 'MENU_NOT_FOUND') return errorResponse(res, 'Menu introuvable', 404)
    if (msg === 'DUPLICATE_ENTRY') return errorResponse(res, 'Cette association existe déjà', 409)
    errorResponse(res, 'Erreur serveur', 500)
  }
}

export async function supprimerFormuleMenu(req: AuthRequest, res: Response) {
  try {
    await formuleMenuService.supprimerFormuleMenu(String(req.params.id))
    successResponse(res, { deleted: true })
  } catch (err: unknown) {
    const msg = err instanceof Error ? err.message : 'Erreur serveur'
    if (msg === 'NOT_FOUND') return errorResponse(res, 'Association introuvable', 404)
    errorResponse(res, 'Erreur serveur', 500)
  }
}

export async function getPathologieCibles(_req: AuthRequest, res: Response) {
  successResponse(res, { values: formuleMenuService.PATHOLOGIE_CIBLE_VALUES })
}

export async function syncFormuleMenus(req: AuthRequest, res: Response) {
  try {
    const formuleId = String(req.params.id)
    const { pathologieCible, menuIds } = req.body
    if (!pathologieCible || !Array.isArray(menuIds)) {
      return errorResponse(res, 'Champs obligatoires : pathologieCible, menuIds[]', 400)
    }
    if (!Object.values(PathologieCible).includes(pathologieCible)) {
      return errorResponse(res, 'pathologieCible invalide', 400)
    }
    const result = await formuleMenuService.syncFormuleMenus(formuleId, pathologieCible, menuIds)
    successResponse(res, result)
  } catch (err: unknown) {
    const msg = err instanceof Error ? err.message : 'Erreur serveur'
    if (msg === 'FORMULE_NOT_FOUND') return errorResponse(res, 'Formule introuvable', 404)
    errorResponse(res, 'Erreur serveur', 500)
  }
}
