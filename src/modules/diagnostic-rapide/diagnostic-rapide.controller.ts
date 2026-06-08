import { Request, Response } from 'express'
import { z } from 'zod'
import * as service from './diagnostic-rapide.service'
import { analyzeDiagnostic } from './diagnostic-rapide.engine'
import { successResponse, errorResponse } from '../../shared/utils/response'

const schema = z.object({
  pathologies: z.any(),
  morphologie: z.string(),
  eauQuotidienne: z.number().int(),
  fruitsJours: z.number().int(),
  legumesAssiette: z.number().int(),
  sportMinutes: z.number().int(),
})

export async function submit(req: Request, res: Response) {
  const parsed = schema.safeParse(req.body)
  if (!parsed.success) {
    return errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR')
  }
  try {
    const input = {
      pathologies: parsed.data.pathologies || {},
      morphologie: parsed.data.morphologie,
      eauQuotidienne: parsed.data.eauQuotidienne,
      fruitsJours: parsed.data.fruitsJours,
      legumesAssiette: parsed.data.legumesAssiette,
      sportMinutes: parsed.data.sportMinutes,
    }
    const diagnostic = await service.enregistrerDiagnosticRapide(input)
    const analysis = analyzeDiagnostic(input)
    successResponse(res, { diagnostic: { ...diagnostic, analysis } }, 201)
  } catch (e) {
    console.error(e)
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}
