import { Request, Response } from 'express'
import * as mealService from './meal.service'
import { successResponse, errorResponse } from '../../shared/utils/response'

function qs(val: unknown): string | undefined {
  if (typeof val === 'string') return val
  if (Array.isArray(val) && typeof val[0] === 'string') return val[0]
  return undefined
}

export async function listerMenus(req: Request, res: Response) {
  try {
    const { categorie, isSpecial, disponible } = req.query
    const result = await mealService.listerMenus({
      categorie: qs(categorie),
      isSpecial: isSpecial === 'true' ? true : isSpecial === 'false' ? false : undefined,
      disponible: disponible === 'true' ? true : disponible === 'false' ? false : undefined,
      page:  req.query.page  ? parseInt(qs(req.query.page)  ?? '1')  : undefined,
      limit: req.query.limit ? parseInt(qs(req.query.limit) ?? '20') : undefined,
    })
    successResponse(res, result)
  } catch {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function getMenuDuJour(_req: Request, res: Response) {
  try {
    const menus = await mealService.getMenuDuJour()
    successResponse(res, { menus })
  } catch {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function getMenu(req: Request, res: Response) {
  try {
    const menu = await mealService.getMenu(String(req.params.id))
    successResponse(res, { menu })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') {
      errorResponse(res, 'Menu introuvable', 404, 'NOT_FOUND')
    } else {
      errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
    }
  }
}

export async function listerRecettes(_req: Request, res: Response) {
  try {
    const recettes = await mealService.getRecettes()
    successResponse(res, { recettes })
  } catch {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function getRecettesReco(req: Request, res: Response) {
  try {
    const profil = String(req.params.profil ?? '')
    if (!profil) {
      errorResponse(res, 'Profil requis', 400, 'VALIDATION_ERROR')
      return
    }
    const tags = mealService.getRecetteTagsForProfil(profil.toUpperCase())
    const recettes = await mealService.getRecettesByTags(tags)
    successResponse(res, { recettes, tags })
  } catch (err: unknown) {
    if (err instanceof Error && err.message.startsWith('PROFIL_INCONNU')) {
      errorResponse(res, 'Profil invalide', 400, 'PROFIL_INCONNU')
    } else {
      errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
    }
  }
}
