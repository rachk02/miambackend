import { Request, Response } from 'express'
import { z } from 'zod'
import * as productService from './product.service'
import { successResponse, errorResponse } from '../../shared/utils/response'
import { AuthRequest } from '../../shared/middleware/auth.middleware'

function qs(val: unknown): string | undefined {
  if (typeof val === 'string') return val
  if (Array.isArray(val) && typeof val[0] === 'string') return val[0]
  return undefined
}

// Loop H — guard NaN : Number('') = 0, Number('abc') = NaN → Prisma reçoit des valeurs invalides
function qn(val: unknown): number | undefined {
  const s = qs(val)
  if (!s) return undefined
  const n = Number(s)
  return isNaN(n) ? undefined : n
}

const avisSchema = z.object({
  note:        z.number().int().min(1).max(5),
  titre:       z.string().max(120).optional(),
  commentaire: z.string().optional(),
})

export async function listerProduits(req: Request, res: Response) {
  try {
    const { categorie, tags, prixMin, prixMax, disponible } = req.query
    const result = await productService.listerProduits({
      categorie:  qs(categorie),
      tags:       qs(tags),
      prixMin:    qn(prixMin),
      prixMax:    qn(prixMax),
      disponible: disponible === 'true' ? true : disponible === 'false' ? false : undefined,
      page:       qn(req.query.page)  ? Math.floor(qn(req.query.page)!)  : undefined,
      limit:      qn(req.query.limit) ? Math.floor(qn(req.query.limit)!) : undefined,
    })
    successResponse(res, result)
  } catch {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function getProduit(req: Request, res: Response) {
  try {
    const produit = await productService.getProduit(String(req.params.id))
    successResponse(res, { produit })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') {
      errorResponse(res, 'Produit introuvable', 404, 'NOT_FOUND')
    } else {
      errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
    }
  }
}

export async function creerAvis(req: AuthRequest, res: Response) {
  const parsed = avisSchema.safeParse(req.body)
  if (!parsed.success) {
    errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR')
    return
  }
  try {
    const avis = await productService.creerAvis(req.user!.id, String(req.params.id), parsed.data.note, parsed.data.commentaire, parsed.data.titre)
    successResponse(res, { avis }, 201)
  } catch (err: unknown) {
    if (!(err instanceof Error)) { errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR'); return }
    if (err.message === 'NOTE_INVALIDE')       errorResponse(res, 'La note doit être un entier entre 1 et 5', 400, 'VALIDATION_ERROR')
    else if (err.message === 'PRODUIT_INTROUVABLE') errorResponse(res, 'Produit introuvable ou indisponible', 404, 'NOT_FOUND')
    // Loops 5-10 — 409 réservé au vrai conflit d'unicité (un avis par user par produit)
    else if (err.message === 'AVIS_EXISTANT')  errorResponse(res, 'Vous avez déjà noté ce produit', 409, 'AVIS_EXISTANT')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function getAvisProduit(req: Request, res: Response) {
  try {
    // Loop 11 — pagination transmise au service
    const result = await productService.getAvisProduit(
      String(req.params.id),
      qn(req.query.page)  ? Math.floor(qn(req.query.page)!)  : 1,
      qn(req.query.limit) ? Math.floor(qn(req.query.limit)!) : 20,
    )
    successResponse(res, result)
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Produit introuvable', 404, 'NOT_FOUND')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}
