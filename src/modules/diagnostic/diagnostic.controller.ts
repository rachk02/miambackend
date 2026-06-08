import { Request, Response } from 'express'
import { z } from 'zod'
import * as diagnosticService from './diagnostic.service'
import { successResponse, errorResponse } from '../../shared/utils/response'
import { AuthRequest } from '../../shared/middleware/auth.middleware'

const soumettreSchema = z.object({
  reponses: z.array(
    z.object({
      questionKey: z.string().min(1).max(50),
      reponse: z.string().min(1).max(500),
    })
  ).min(1).max(26),
  questionnaireVersion: z.string().optional(),
  forceReevaluation: z.boolean().optional(),
})

export function getQuestions(_req: Request, res: Response) {
  const { questions, questionnaireVersion } = diagnosticService.getQuestions()
  successResponse(res, { questions, questionnaireVersion })
}

export async function ajouterContact(req: Request, res: Response) {
  const id = String(req.params.id)
  const { contact } = req.body
  if (!contact || typeof contact !== 'string') {
    errorResponse(res, 'Contact requis', 400, 'VALIDATION_ERROR')
    return
  }
  try {
    const lead = await diagnosticService.ajouterContactLead(id, contact)
    successResponse(res, lead)
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'CONTACT_INVALIDE') {
      errorResponse(res, 'Contact invalide', 400, 'CONTACT_INVALIDE')
    } else {
      errorResponse(res, 'Lead introuvable', 404, 'NOT_FOUND')
    }
  }
}

export async function soumettre(req: AuthRequest, res: Response) {
  const parsed = soumettreSchema.safeParse(req.body)
  if (!parsed.success) {
    errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR')
    return
  }

  try {
    const result = await diagnosticService.soumettreDiagnostic(
      parsed.data.reponses,
      req.user?.id,
      {
        questionnaireVersion: parsed.data.questionnaireVersion,
        forceReevaluation: parsed.data.forceReevaluation,
      }
    )
    successResponse(res, result, 201)
  } catch (err: unknown) {
    if (!(err instanceof Error)) {
      errorResponse(res, 'Erreur lors du diagnostic', 500, 'SERVER_ERROR')
      return
    }

    const errCode = err.message
    switch (errCode) {
      case 'VERSION_OBSOLETE':
        errorResponse(res, 'Questionnaire obsolète. Rechargez le formulaire.', 422, errCode)
        break
      case 'REPONSES_DUPLIQUEES':
        errorResponse(res, 'Réponses en double détectées', 400, errCode)
        break
      case 'SCORE_NUL':
        errorResponse(res, 'Impossible de déterminer le profil', 422, errCode)
        break
      default:
        if (errCode.startsWith('QUESTION_INCONNUE:') || errCode.startsWith('REPONSE_INVALIDE:') || errCode.startsWith('REPONSES_INCOMPLETES:')) {
          errorResponse(res, err.message, 400, 'VALIDATION_ERROR')
        } else {
          errorResponse(res, 'Erreur lors du diagnostic', 500, 'SERVER_ERROR')
        }
    }
  }
}