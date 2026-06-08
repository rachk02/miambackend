import { Response } from 'express'
import { z } from 'zod'
import * as subService from './subscription.service'
import { successResponse, errorResponse } from '../../shared/utils/response'
import { AuthRequest } from '../../shared/middleware/auth.middleware'
import { ModeAbonnement } from '@prisma/client'

const updateAbonnementSchema = z.object({
  autoRenouvellement: z.boolean(),
})

const souscrireSchema = z.object({
  programmeId: z.string(),
  formuleId: z.string().optional(),
  mode: z.nativeEnum(ModeAbonnement).optional(),
})

const validationSchema = z.object({
  statut: z.enum(['CONSOMME', 'NON_CONSOMME', 'REPORT']),
})

export async function getAbonnementById(req: AuthRequest, res: Response) {
  try {
    const ab = await subService.getAbonnementById(String(req.params.id), req.user!.id)
    successResponse(res, { abonnement: ab })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Abonnement introuvable', 404, 'NOT_FOUND')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function updateAbonnement(req: AuthRequest, res: Response) {
  const parsed = updateAbonnementSchema.safeParse(req.body)
  if (!parsed.success) { errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR'); return }
  try {
    const ab = await subService.updateAutoRenouvellement(String(req.params.id), req.user!.id, parsed.data.autoRenouvellement)
    successResponse(res, { abonnement: ab })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Abonnement introuvable', 404, 'NOT_FOUND')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function souscrire(req: AuthRequest, res: Response) {
  const parsed = souscrireSchema.safeParse(req.body)
  if (!parsed.success) { errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR'); return }

  try {
    const ab = await subService.souscrire(req.user!.id, parsed.data.programmeId, parsed.data.mode, parsed.data.formuleId)
    successResponse(res, { abonnement: ab }, 201)
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'PROGRAMME_NOT_FOUND') errorResponse(res, 'Programme introuvable', 404, 'PROGRAMME_NOT_FOUND')
    else if (err instanceof Error && err.message === 'ABONNEMENT_ACTIF_EXISTANT') errorResponse(res, 'Un abonnement actif existe déjà', 409, 'CONFLICT')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function getAbonnements(req: AuthRequest, res: Response) {
  try {
    const abonnements = await subService.getAbonnements(req.user!.id)
    successResponse(res, { abonnements })
  } catch {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function getAbonnementActif(req: AuthRequest, res: Response) {
  try {
    const abonnement = await subService.getAbonnementActif(req.user!.id)
    successResponse(res, { abonnement })
  } catch {
    errorResponse(res, 'Aucun abonnement actif', 404, 'NOT_FOUND')
  }
}

export async function annuler(req: AuthRequest, res: Response) {
  try {
    const ab = await subService.annuler(String(req.params.id), req.user!.id)
    successResponse(res, { abonnement: ab })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Abonnement introuvable', 404, 'NOT_FOUND')
    else if (err instanceof Error && err.message === 'NON_ACTIF') errorResponse(res, 'Abonnement non actif', 400, 'NON_ACTIF')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function validerRepas(req: AuthRequest, res: Response) {
  const parsed = validationSchema.safeParse(req.body)
  if (!parsed.success) { errorResponse(res, 'Statut invalide', 400, 'VALIDATION_ERROR'); return }

  try {
    const ab = await subService.validerRepas(String(req.params.id), req.user!.id, parsed.data.statut)
    successResponse(res, { abonnement: ab })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Abonnement introuvable', 404, 'NOT_FOUND')
    else if (err instanceof Error && err.message === 'DEJA_VALIDE_AUJOURD_HUI') errorResponse(res, 'Repas déjà validé aujourd\'hui', 409, 'DEJA_VALIDE')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function renouveler(req: AuthRequest, res: Response) {
  try {
    const ab = await subService.renouveler(String(req.params.id), req.user!.id)
    successResponse(res, { abonnement: ab })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Abonnement introuvable', 404, 'NOT_FOUND')
    else if (err instanceof Error && err.message === 'DEJA_ACTIF') errorResponse(res, 'Abonnement déjà actif', 400, 'DEJA_ACTIF')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function getMenuDuJour(req: AuthRequest, res: Response) {
  try {
    const data = await subService.getMenuDuJour(req.user!.id)
    successResponse(res, data)
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Aucun abonnement actif', 404, 'NOT_FOUND')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function getPlanSemaine(req: AuthRequest, res: Response) {
  try {
    const data = await subService.getPlanSemaine(req.user!.id)
    successResponse(res, data)
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Aucun abonnement actif', 404, 'NOT_FOUND')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function getProgramme(req: AuthRequest, res: Response) {
  try {
    const data = await subService.getProgramme(req.user!.id)
    successResponse(res, data)
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Aucun abonnement actif', 404, 'NOT_FOUND')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function pauserAbonnement(req: AuthRequest, res: Response) {
  try {
    const ab = await subService.pauserAbonnement(String(req.params.id), req.user!.id)
    successResponse(res, { abonnement: ab })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Abonnement introuvable ou non actif', 404, 'NOT_FOUND')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function reprendreAbonnement(req: AuthRequest, res: Response) {
  try {
    const ab = await subService.reprendreAbonnement(String(req.params.id), req.user!.id)
    successResponse(res, { abonnement: ab })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Abonnement introuvable ou non suspendu', 404, 'NOT_FOUND')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}
