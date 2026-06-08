import { Request, Response } from 'express'
import { listerTemoignages } from './temoignage.service'
import { successResponse, errorResponse } from '../../shared/utils/response'

export async function listeTemoignages(_req: Request, res: Response) {
  try {
    const temoignages = await listerTemoignages()
    successResponse(res, { temoignages })
  } catch {
    errorResponse(res, 'Erreur lors de la récupération des témoignages', 500)
  }
}
