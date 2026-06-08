import { Request, Response } from 'express'
import { z } from 'zod'
import * as blogService from './blog.service'
import { successResponse, errorResponse } from '../../shared/utils/response'
import { AuthRequest } from '../../shared/middleware/auth.middleware'
import { getArticleUploadUrl } from '../../shared/config/upload'

const articleSchema = z.object({
  titre:   z.string().min(3),
  contenu: z.string().min(10),
  extrait: z.string().optional(),
  image:   z.string().url().optional(),
  publie:  z.boolean().optional(),
})

function qs(val: unknown): string | undefined {
  if (typeof val === 'string') return val
  if (Array.isArray(val) && typeof val[0] === 'string') return val[0]
  return undefined
}

// Loop E — guard NaN : parseInt('abc') = NaN → skip = NaN → Prisma rejette la requête
function qp(val: unknown, fallback: number): number {
  const n = parseInt(qs(val) ?? '', 10)
  return isNaN(n) || n < 1 ? fallback : n
}

// ─── Public ───────────────────────────────────────────────────────────────────

export async function listerArticles(req: Request, res: Response) {
  const result = await blogService.listerArticles(qp(req.query.page, 1), qp(req.query.limit, 10))
  successResponse(res, result)
}

export async function getArticle(req: Request, res: Response) {
  try {
    const article = await blogService.getArticleParSlug(String(req.params.slug))
    successResponse(res, article)
  } catch {
    errorResponse(res, 'Article introuvable', 404, 'NOT_FOUND')
  }
}

// ─── Admin ────────────────────────────────────────────────────────────────────

export async function listerArticlesAdmin(req: Request, res: Response) {
  const result = await blogService.listerArticlesAdmin(qp(req.query.page, 1), qp(req.query.limit, 20))
  successResponse(res, result)
}

export async function creerArticle(req: AuthRequest, res: Response) {
  const parsed = articleSchema.safeParse(req.body)
  if (!parsed.success) {
    errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR')
    return
  }
  try {
    const article = await blogService.creerArticle(req.user!.id, parsed.data)
    successResponse(res, article, 201)
  } catch {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function updateArticle(req: AuthRequest, res: Response) {
  const parsed = articleSchema.partial().safeParse(req.body)
  if (!parsed.success) {
    errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR')
    return
  }
  try {
    const article = await blogService.updateArticle(String(req.params.id), parsed.data)
    successResponse(res, article)
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') {
      errorResponse(res, 'Article introuvable', 404, 'NOT_FOUND')
    } else {
      errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
    }
  }
}

export async function togglePublier(req: AuthRequest, res: Response) {
  try {
    const article = await blogService.togglePublier(String(req.params.id))
    successResponse(res, article)
  } catch (err: unknown) {
    // Loop F — distinguer NOT_FOUND du 500 : un catch-all 404 masque les vraies erreurs DB
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Article introuvable', 404, 'NOT_FOUND')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function supprimerArticle(req: AuthRequest, res: Response) {
  try {
    await blogService.supprimerArticle(String(req.params.id))
    successResponse(res, { message: 'Article supprimé.' })
  } catch (err: unknown) {
    // Loop F — idem : distinguer NOT_FOUND du 500
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Article introuvable', 404, 'NOT_FOUND')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

// ─── Upload ────────────────────────────────────────────────────────────────────

export async function uploadImage(req: AuthRequest, res: Response) {
  const file = (req as Request & { file?: Express.Multer.File }).file
  if (!file) {
    errorResponse(res, 'Aucun fichier fourni', 400, 'NO_FILE')
    return
  }
  successResponse(res, { url: getArticleUploadUrl(file.filename), filename: file.filename })
}
