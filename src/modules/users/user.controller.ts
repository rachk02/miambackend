import { Response } from 'express'
import { z } from 'zod'
import * as userService from './user.service'
import { successResponse, errorResponse } from '../../shared/utils/response'
import { AuthRequest } from '../../shared/middleware/auth.middleware'

const updateProfilSchema = z.object({
  nom: z.string().min(2).optional(),
  telephone: z.string().optional(),
})

const ajouterPoidsSchema = z.object({
  valeur: z.number().positive().max(500),
  date: z.string().datetime().optional(),
})

const preferencesSchema = z.object({
  theme:            z.enum(['light', 'dark', 'auto']).optional(),
  unitesMesure:     z.enum(['metric', 'imperial']).optional(),
  langue:           z.string().optional(),
  emailActif:       z.boolean().optional(),
  whatsappActif:    z.boolean().optional(),
  inAppActif:       z.boolean().optional(),
  notifCommandes:   z.boolean().optional(),
  notifAbonnement:  z.boolean().optional(),
  notifRappelRepas: z.boolean().optional(),
  notifNouveaux:    z.boolean().optional(),
  consentAnalytics: z.boolean().optional(),
  consentMarketing: z.boolean().optional(),
})

const passwordSchema = z.object({
  currentPassword: z.string().min(8),
  newPassword:     z.string().min(8).regex(/[A-Z]/, 'Doit contenir une majuscule').regex(/[0-9]/, 'Doit contenir un chiffre'),
})

const profilNutSchema = z.object({
  objectif:     z.string().optional(),
  pathologie:   z.string().optional(),
  tempsCuisine: z.string().optional(),
  taille:       z.number().positive().optional(),
})

export async function getProfil(req: AuthRequest, res: Response) {
  try {
    const user = await userService.getProfil(req.user!.id)
    successResponse(res, { user })
  } catch {
    errorResponse(res, 'Utilisateur introuvable', 404, 'NOT_FOUND')
  }
}

export async function updateProfil(req: AuthRequest, res: Response) {
  const parsed = updateProfilSchema.safeParse(req.body)
  if (!parsed.success) { errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR'); return }
  try {
    const user = await userService.updateProfil(req.user!.id, parsed.data)
    successResponse(res, { user })
  } catch {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function getPoids(req: AuthRequest, res: Response) {
  try {
    const poids = await userService.getPoids(req.user!.id)
    successResponse(res, { poids })
  } catch {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function ajouterPoids(req: AuthRequest, res: Response) {
  const parsed = ajouterPoidsSchema.safeParse(req.body)
  if (!parsed.success) { errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR'); return }
  try {
    const entry = await userService.ajouterPoids(req.user!.id, parsed.data.valeur, parsed.data.date ? new Date(parsed.data.date) : undefined)
    successResponse(res, { poids: entry }, 201)
  } catch {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function getDashboard(req: AuthRequest, res: Response) {
  try {
    const data = await userService.getDashboard(req.user!.id)
    successResponse(res, data)
  } catch {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function supprimerCompte(req: AuthRequest, res: Response) {
  try {
    await userService.supprimerCompte(req.user!.id)
    successResponse(res, { message: 'Compte supprimé' })
  } catch {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function exporterDonnees(req: AuthRequest, res: Response) {
  try {
    const data = await userService.exporterDonnees(req.user!.id)
    successResponse(res, data)
  } catch {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function getNotifications(req: AuthRequest, res: Response) {
  try {
    const page  = req.query.page  ? parseInt(String(req.query.page))  : 1
    const limit = req.query.limit ? parseInt(String(req.query.limit)) : 20
    const result = await userService.getNotifications(req.user!.id, page, limit)
    successResponse(res, result)
  } catch {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function marquerNotificationLue(req: AuthRequest, res: Response) {
  try {
    const notif = await userService.marquerNotificationLue(String(req.params.id), req.user!.id)
    successResponse(res, { notification: notif })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Notification introuvable', 404, 'NOT_FOUND')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

// ─── Préférences ──────────────────────────────────────────────────────────────

export async function getPreferences(req: AuthRequest, res: Response) {
  try {
    const prefs = await userService.getPreferences(req.user!.id)
    successResponse(res, { preferences: prefs })
  } catch {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function updatePreferences(req: AuthRequest, res: Response) {
  const parsed = preferencesSchema.safeParse(req.body)
  if (!parsed.success) { errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR'); return }
  try {
    const prefs = await userService.updatePreferences(req.user!.id, parsed.data)
    successResponse(res, { preferences: prefs })
  } catch {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function changerMotDePasse(req: AuthRequest, res: Response) {
  const parsed = passwordSchema.safeParse(req.body)
  if (!parsed.success) { errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR'); return }
  try {
    await userService.changerMotDePasse(req.user!.id, parsed.data.currentPassword, parsed.data.newPassword)
    successResponse(res, { message: 'Mot de passe modifié.' })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'MOT_DE_PASSE_INCORRECT') errorResponse(res, 'Mot de passe actuel incorrect', 400, 'MOT_DE_PASSE_INCORRECT')
    else if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Utilisateur introuvable', 404, 'NOT_FOUND')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function updateProfilNutritionnel(req: AuthRequest, res: Response) {
  const parsed = profilNutSchema.safeParse(req.body)
  if (!parsed.success) { errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR'); return }
  try {
    const profil = await userService.updateProfilNutritionnel(req.user!.id, parsed.data)
    successResponse(res, { profil })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'PROFIL_INTROUVABLE') errorResponse(res, 'Profil nutritionnel introuvable', 404, 'PROFIL_INTROUVABLE')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function marquerToutesNotificationsLues(req: AuthRequest, res: Response) {
  try {
    const result = await userService.marquerToutesNotificationsLues(req.user!.id)
    successResponse(res, { mises_a_jour: result.count })
  } catch {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function supprimerToutesNotifications(req: AuthRequest, res: Response) {
  try {
    const result = await userService.supprimerToutesNotifications(req.user!.id)
    successResponse(res, { supprimees: result.count })
  } catch {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function updatePhoto(req: AuthRequest, res: Response) {
  try {
    const { photoUrl } = req.body
    if (photoUrl !== null && typeof photoUrl !== 'string') {
      errorResponse(res, 'photoUrl doit être une string ou null', 400, 'VALIDATION_ERROR'); return
    }
    const user = await userService.updatePhoto(req.user!.id, photoUrl ?? null)
    successResponse(res, { user })
  } catch {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function getHistorique(req: AuthRequest, res: Response) {
  try {
    const data = await userService.getHistorique(req.user!.id)
    successResponse(res, data)
  } catch {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}
