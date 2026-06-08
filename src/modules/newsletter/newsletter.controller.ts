import { Request, Response } from 'express'
import { z } from 'zod'
import * as newsletterService from './newsletter.service'
import { successResponse, errorResponse } from '../../shared/utils/response'
import { AuthRequest } from '../../shared/middleware/auth.middleware'

const subscribeSchema = z.object({
  email:  z.string().email(),
  nom:    z.string().max(100).optional(),
})

export async function subscribe(req: Request, res: Response) {
  const parsed = subscribeSchema.safeParse(req.body)
  if (!parsed.success) {
    errorResponse(res, 'Email invalide', 400, 'VALIDATION_ERROR')
    return
  }
  try {
    const sub = await newsletterService.subscribe(parsed.data.email, parsed.data.nom)
    successResponse(res, { abonne: { id: sub.id, email: sub.email } }, 201)
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'DEJA_ABONNE') {
      errorResponse(res, 'Cet email est déjà abonné à la newsletter', 409, 'DEJA_ABONNE')
    } else {
      errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
    }
  }
}

export async function unsubscribe(req: Request, res: Response) {
  const token = String(req.query.token || '')
  if (!token) {
    errorResponse(res, 'Token requis', 400, 'VALIDATION_ERROR')
    return
  }
  try {
    await newsletterService.unsubscribe(token)
    successResponse(res, { message: 'Désabonnement réussi' })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'TOKEN_INVALIDE') {
      errorResponse(res, 'Lien de désabonnement invalide ou expiré', 404, 'TOKEN_INVALIDE')
    } else {
      errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
    }
  }
}

export async function getMySubscription(req: AuthRequest, res: Response) {
  try {
    const sub = await newsletterService.getMySubscription(req.user!.id)
    successResponse(res, { abonne: sub })
  } catch {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

// ─── Admin ───────────────────────────────────────────────────────────────────────

export async function listerAbonnes(req: Request, res: Response) {
  try {
    const result = await newsletterService.listerAbonnes({
      actif:  req.query.actif === 'true' ? true : req.query.actif === 'false' ? false : undefined,
      source: req.query.source ? String(req.query.source) : undefined,
      q:      req.query.q ? String(req.query.q) : undefined,
      page:   req.query.page ? parseInt(String(req.query.page), 10) : 1,
      limit:  req.query.limit ? parseInt(String(req.query.limit), 10) : 20,
    })
    successResponse(res, result)
  } catch {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function getAbonne(req: Request, res: Response) {
  try {
    const abonne = await newsletterService.getAbonne(String(req.params.id))
    successResponse(res, { abonne })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') {
      errorResponse(res, 'Abonné introuvable', 404, 'NOT_FOUND')
    } else {
      errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
    }
  }
}

const creerAbonneSchema = z.object({
  email: z.string().email(),
  nom:   z.string().max(100).optional(),
})

export async function creerAbonne(req: Request, res: Response) {
  const parsed = creerAbonneSchema.safeParse(req.body)
  if (!parsed.success) {
    errorResponse(res, 'Email invalide', 400, 'VALIDATION_ERROR')
    return
  }
  try {
    const abonne = await newsletterService.creerAbonne(parsed.data.email, parsed.data.nom)
    successResponse(res, { abonne }, 201)
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'DEJA_ABONNE') {
      errorResponse(res, 'Cet email est déjà abonné', 409, 'DEJA_ABONNE')
    } else {
      errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
    }
  }
}

const updateAbonneSchema = z.object({
  nom:   z.string().max(100).optional(),
  actif: z.boolean().optional(),
})

export async function updateAbonne(req: Request, res: Response) {
  const parsed = updateAbonneSchema.safeParse(req.body)
  if (!parsed.success) {
    errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR')
    return
  }
  try {
    const abonne = await newsletterService.updateAbonne(String(req.params.id), parsed.data)
    successResponse(res, { abonne })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') {
      errorResponse(res, 'Abonné introuvable', 404, 'NOT_FOUND')
    } else {
      errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
    }
  }
}

export async function supprimerAbonne(req: Request, res: Response) {
  try {
    await newsletterService.supprimerAbonne(String(req.params.id))
    successResponse(res, { message: 'Abonné supprimé' })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') {
      errorResponse(res, 'Abonné introuvable', 404, 'NOT_FOUND')
    } else {
      errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
    }
  }
}

export async function getStats(_req: Request, res: Response) {
  try {
    const stats = await newsletterService.getStats()
    successResponse(res, stats)
  } catch {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

const envoyerNewsletterSchema = z.object({
  sujet:       z.string().min(1).max(200),
  contenuHtml: z.string().min(1),
  filtreSource: z.string().optional(),
  abonneIds:   z.array(z.string()).optional(),
})

export async function envoyerNewsletter(req: Request, res: Response) {
  const parsed = envoyerNewsletterSchema.safeParse(req.body)
  if (!parsed.success) {
    errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR')
    return
  }
  try {
    const result = await newsletterService.envoyerNewsletter(
      parsed.data.sujet,
      parsed.data.contenuHtml,
      { filtreSource: parsed.data.filtreSource, abonneIds: parsed.data.abonneIds }
    )
    successResponse(res, result)
  } catch {
    errorResponse(res, 'Erreur lors de l\'envoi', 500, 'SERVER_ERROR')
  }
}
