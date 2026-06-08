import { Request, Response } from 'express'
import { successResponse, errorResponse } from '../../shared/utils/response'
import * as programmeService from './programme.service'

export async function listeProgrammes(req: Request, res: Response) {
  try {
    const programmes = await programmeService.listerProgrammes()
    successResponse(res, { programmes })
  } catch {
    errorResponse(res, 'Erreur lors de la récupération des programmes', 500)
  }
}

export async function detailProgramme(req: Request, res: Response) {
  try {
    const programme = await programmeService.getProgramme(req.params.slug as string)
    if (!programme) return errorResponse(res, 'Programme introuvable', 404, 'NOT_FOUND')
    successResponse(res, { programme })
  } catch {
    errorResponse(res, 'Erreur lors de la récupération du programme', 500)
  }
}
