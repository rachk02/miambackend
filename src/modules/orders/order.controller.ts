import { Request, Response } from 'express'
import { z } from 'zod'
import * as orderService from './order.service'
import { successResponse, errorResponse } from '../../shared/utils/response'
import { AuthRequest } from '../../shared/middleware/auth.middleware'
import { CommandType, OrderStatus } from '@prisma/client'

const creerCommandeSchema = z.object({
  type:            z.nativeEnum(CommandType),
  items:           z.array(z.object({ id: z.string(), quantite: z.number().int().positive() })).default([]),
  menuId:          z.string().optional(),
  telephoneInvite: z.string().optional(),
}).refine(data => {
  if (data.type === 'REPAS')  return !!data.menuId
  if (data.type === 'PRODUIT') return data.items.length > 0
  if (data.type === 'ABONNEMENT') return !!data.menuId || data.items.length > 0
  if (data.type === 'MIXTE')  return !!data.menuId || data.items.length > 0
  return true
}, { message: 'menuId ou items requis selon le type de commande' })

const rechercheInviteSchema = z.object({
  telephone:     z.string().min(7).max(20),
  numeroFacture: z.string().min(1).max(30),
})

export async function creerCommande(req: AuthRequest, res: Response) {
  const parsed = creerCommandeSchema.safeParse(req.body)
  if (!parsed.success) { errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR'); return }

  // Commande anonyme : telephoneInvite obligatoire si pas de session JWT
  if (!req.user && !parsed.data.telephoneInvite) {
    errorResponse(res, 'Un numéro WhatsApp est requis pour commander sans compte', 400, 'TELEPHONE_REQUIS')
    return
  }

  try {
    const commande = await orderService.creerCommande(req.user?.id ?? null, parsed.data)
    successResponse(res, { commande }, 201)
  } catch (err: unknown) {
    if (!(err instanceof Error)) { errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR'); return }
    if (err.message === 'MENU_REQUIS')               errorResponse(res, 'Un menuId est requis pour une commande REPAS', 400, 'MENU_REQUIS')
    else if (err.message === 'MENU_INTROUVABLE')     errorResponse(res, 'Menu introuvable ou indisponible', 404, 'NOT_FOUND')
    else if (err.message === 'ITEMS_VIDES')          errorResponse(res, 'La commande doit contenir au moins un produit', 400, 'ITEMS_VIDES')
    else if (err.message === 'PRODUIT_INTROUVABLE')  errorResponse(res, 'Un ou plusieurs produits sont introuvables ou indisponibles', 404, 'NOT_FOUND')
    else if (err.message === 'NUMERO_INVALIDE')      errorResponse(res, 'Numéro WhatsApp invalide (format attendu : +22670000000)', 400, 'NUMERO_INVALIDE')
    else if (err.message.startsWith('STOCK_INSUFFISANT')) errorResponse(res, `Stock insuffisant pour le produit ${err.message.split(':')[1]}`, 409, 'STOCK_INSUFFISANT')
    else if (err.message === 'MONTANT_INVALIDE') errorResponse(res, 'Impossible de créer une commande à 0 FCFA', 400, 'MONTANT_INVALIDE')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function rechercherCommandeInvite(req: Request, res: Response) {
  const parsed = rechercheInviteSchema.safeParse(req.body)
  if (!parsed.success) {
    errorResponse(res, 'Numéro WhatsApp et numéro de facture requis', 400, 'VALIDATION_ERROR')
    return
  }
  try {
    const commande = await orderService.rechercherCommandeInvite(parsed.data.telephone, parsed.data.numeroFacture)
    successResponse(res, { commande })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NUMERO_INVALIDE')
      errorResponse(res, 'Numéro WhatsApp invalide (format attendu : +22670000000)', 400, 'NUMERO_INVALIDE')
    else if (err instanceof Error && err.message === 'COMMANDE_INTROUVABLE')
      errorResponse(res, 'Le numéro WhatsApp ne correspond pas à cette facture', 404, 'COMMANDE_INTROUVABLE')
    else
      errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function initierPaiement(req: AuthRequest, res: Response) {
  try {
    const result = await orderService.initierPaiement(String(req.params.id), req.user?.id ?? null)
    successResponse(res, result)
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Commande introuvable', 404, 'NOT_FOUND')
    else if (err instanceof Error && err.message === 'STATUT_INVALIDE') errorResponse(res, 'Commande déjà traitée', 400, 'STATUT_INVALIDE')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function annulerCommande(req: AuthRequest, res: Response) {
  try {
    const commande = await orderService.annulerCommande(String(req.params.id), req.user!.id)
    successResponse(res, { commande })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Commande introuvable', 404, 'NOT_FOUND')
    else if (err instanceof Error && err.message === 'ANNULATION_IMPOSSIBLE') errorResponse(res, 'Annulation impossible à ce stade', 400, 'ANNULATION_IMPOSSIBLE')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function getCommandes(req: AuthRequest, res: Response) {
  try {
    // Loop E — pagination transmise depuis la query string
    const page  = req.query.page  ? parseInt(String(req.query.page),  10) : 1
    const limit = req.query.limit ? parseInt(String(req.query.limit), 10) : 10
    // Loop F — successResponse(res, result) : le service retourne déjà { commandes, pagination }
    const result = await orderService.getCommandes(req.user!.id, isNaN(page) ? 1 : page, isNaN(limit) ? 10 : limit)
    successResponse(res, result)
  } catch {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function getCommande(req: AuthRequest, res: Response) {
  try {
    const commande = await orderService.getCommande(String(req.params.id), req.user!.id)
    successResponse(res, { commande })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Commande introuvable', 404, 'NOT_FOUND')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function updateStatut(req: AuthRequest, res: Response) {
  const parsed = z.object({
    statut: z.nativeEnum(OrderStatus),
  }).safeParse(req.body)

  if (!parsed.success) { errorResponse(res, 'Statut invalide', 400, 'VALIDATION_ERROR'); return }
  try {
    const commande = await orderService.updateStatut(String(req.params.id), req.user!.id, parsed.data.statut)
    successResponse(res, { commande })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Commande introuvable', 404, 'NOT_FOUND')
    else if (err instanceof Error && err.message === 'TRANSITION_INVALIDE') errorResponse(res, 'Transition de statut non autorisée', 400, 'TRANSITION_INVALIDE')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}
