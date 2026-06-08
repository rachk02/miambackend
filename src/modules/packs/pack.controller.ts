import { Request, Response } from 'express'
import { listerPacks, getPack } from './pack.service'
import { successResponse, errorResponse } from '../../shared/utils/response'

export async function listePacks(req: Request, res: Response) {
  try {
    const packs = await listerPacks()
    successResponse(res, { packs })
  } catch {
    errorResponse(res, 'Erreur lors de la récupération des packs', 500)
  }
}

export async function detailPack(req: Request, res: Response) {
  try {
    const pack = await getPack(req.params.slug as string)
    if (!pack) return errorResponse(res, 'Pack introuvable', 404, 'NOT_FOUND')
    successResponse(res, { pack })
  } catch {
    errorResponse(res, 'Erreur lors de la récupération du pack', 500)
  }
}
