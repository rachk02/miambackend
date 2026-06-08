import { Request, Response, NextFunction } from 'express'
import { z } from 'zod'
import * as galerieService from './galerie.service'
import { successResponse, errorResponse } from '../../shared/utils/response'
import { AuthRequest } from '../../shared/middleware/auth.middleware'
import { MediaType, GalerieTag } from '@prisma/client'
import multer from 'multer'
import { uploadGalerie, getUploadUrl } from '../../shared/config/upload'

function qs(val: unknown): string | undefined {
  if (typeof val === 'string') return val
  if (Array.isArray(val) && typeof val[0] === 'string') return val[0]
  return undefined
}

function qn(val: unknown, fallback: number): number {
  const s = qs(val)
  const n = s ? parseInt(s, 10) : NaN
  return isNaN(n) ? fallback : n
}

// ─── Schémas Zod ────────────────────────────────────────────────────

const creerBannerSchema = z.object({
  titre: z.string().min(1, 'Titre requis').max(200),
  description: z.string().max(2000).optional(),
  dateEvenement: z.string().datetime().optional().nullable(),
  lieu: z.string().max(200).optional().nullable(),
  auteur: z.string().max(200).optional().nullable(),
  actif: z.boolean().optional(),
})

const updateBannerSchema = z.object({
  titre: z.string().min(1).max(200).optional(),
  description: z.string().max(2000).optional().nullable(),
  actif: z.boolean().optional(),
  ordre: z.number().int().min(0).optional(),
  dateEvenement: z.string().datetime().optional().nullable(),
  lieu: z.string().max(200).optional().nullable(),
  auteur: z.string().max(200).optional().nullable(),
  tags: z.array(z.nativeEnum(GalerieTag)).optional(),
})

const reorderSchema = z.object({
  ids: z.array(z.string()).min(1),
})

const ajouterMediaSchema = z.object({
  type: z.nativeEnum(MediaType),
  url: z.string().min(1, 'URL requise'),
  thumbnail: z.string().optional(),
  titre: z.string().max(200).optional(),
  description: z.string().max(1000).optional(),
  tags: z.array(z.nativeEnum(GalerieTag)).optional().default([]),
  ordre: z.number().int().min(0).optional(),
})

const updateMediaSchema = z.object({
  type: z.nativeEnum(MediaType).optional(),
  url: z.string().min(1).optional(),
  thumbnail: z.string().optional().nullable(),
  titre: z.string().max(200).optional().nullable(),
  description: z.string().max(1000).optional().nullable(),
  tags: z.array(z.nativeEnum(GalerieTag)).optional(),
  ordre: z.number().int().min(0).optional(),
})

const creerBannerAvecMediasSchema = z.object({
  titre: z.string().min(1, 'Titre requis').max(200),
  description: z.string().max(2000).optional(),
  dateEvenement: z.string().datetime().optional().nullable(),
  lieu: z.string().max(200).optional().nullable(),
  auteur: z.string().max(200).optional().nullable(),
  actif: z.boolean().optional(),
  medias: z.array(z.object({
    type: z.nativeEnum(MediaType),
    url: z.string().min(1),
    thumbnail: z.string().optional(),
    titre: z.string().max(200).optional(),
    description: z.string().max(1000).optional(),
    tags: z.array(z.nativeEnum(GalerieTag)).optional().default([]),
  })).min(1, 'Au moins un média requis'),
})

// ─── Statistiques ─────────────────────────────────────────────────

export async function getGalerieStats(req: AuthRequest, res: Response) {
  try {
    const stats = await galerieService.getStats()
    successResponse(res, stats)
  } catch {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

// ─── Routes publiques ───────────────────────────────────────────────

export async function listerBannersPublic(req: Request, res: Response) {
  try {
    const mediaType = qs(req.query.type)
    const result = await galerieService.listerBannières({
      actif: true,
      page: qn(req.query.page, 1),
      limit: qn(req.query.limit, 24),
      search: qs(req.query.search),
      tag: qs(req.query.tag),
      type: mediaType,
      orderBy: 'date',
    })

    const bannersWithMedia = await Promise.all(
      result.items.map(b => galerieService.getBanner(b.id, mediaType))
    )

    successResponse(res, {
      items: bannersWithMedia,
      pagination: result.pagination,
    })
  } catch {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function getBannerPublic(req: Request, res: Response) {
  try {
    const banner = await galerieService.getBanner(String(req.params.id))
    if (!banner.actif) {
      return errorResponse(res, 'Bannière introuvable', 404, 'NOT_FOUND')
    }
    successResponse(res, { banner })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') {
      errorResponse(res, 'Bannière introuvable', 404, 'NOT_FOUND')
    } else {
      errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
    }
  }
}

// ─── Routes admin : Bannières ───────────────────────────────────────

export async function listerBannersAdmin(req: AuthRequest, res: Response) {
  try {
    const actifParam = req.query.actif
    const actif = actifParam === 'true' ? true : actifParam === 'false' ? false : undefined

    const result = await galerieService.listerBannières({
      actif,
      page: qn(req.query.page, 1),
      limit: qn(req.query.limit, 50),
    })
    successResponse(res, result)
  } catch {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function getBannerAdmin(req: AuthRequest, res: Response) {
  try {
    const banner = await galerieService.getBanner(String(req.params.id))
    successResponse(res, { banner })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') {
      errorResponse(res, 'Bannière introuvable', 404, 'NOT_FOUND')
    } else {
      errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
    }
  }
}

export async function creerBanner(req: AuthRequest, res: Response) {
  const parsed = creerBannerSchema.safeParse(req.body)
  if (!parsed.success) {
    errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR')
    return
  }
  try {
    const data = parsed.data
    const banner = await galerieService.creerBanner({
      titre: data.titre,
      description: data.description,
      dateEvenement: data.dateEvenement ? new Date(data.dateEvenement) : undefined,
      lieu: data.lieu ?? undefined,
      auteur: data.auteur ?? undefined,
    })
    successResponse(res, { banner }, 201)
  } catch {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function modifierBanner(req: AuthRequest, res: Response) {
  const parsed = updateBannerSchema.safeParse(req.body)
  if (!parsed.success) {
    errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR')
    return
  }
  try {
    const data = parsed.data
    const banner = await galerieService.modifierBanner(String(req.params.id), {
      titre: data.titre,
      description: data.description !== undefined ? (data.description ?? null) : undefined,
      actif: data.actif,
      ordre: data.ordre,
      dateEvenement: data.dateEvenement !== undefined
        ? (data.dateEvenement ? new Date(data.dateEvenement) : null)
        : undefined,
      lieu: data.lieu !== undefined ? (data.lieu ?? null) : undefined,
      auteur: data.auteur !== undefined ? (data.auteur ?? null) : undefined,
      tags: data.tags,
    })
    successResponse(res, { banner })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') {
      errorResponse(res, 'Bannière introuvable', 404, 'NOT_FOUND')
    } else {
      errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
    }
  }
}

export async function supprimerBanner(req: AuthRequest, res: Response) {
  try {
    await galerieService.supprimerBanner(String(req.params.id))
    successResponse(res, null, 204)
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') {
      errorResponse(res, 'Bannière introuvable', 404, 'NOT_FOUND')
    } else {
      errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
    }
  }
}

export async function reorderBanners(req: AuthRequest, res: Response) {
  const parsed = reorderSchema.safeParse(req.body)
  if (!parsed.success) {
    errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR')
    return
  }
  try {
    await galerieService.reorderBanners(parsed.data.ids)
    successResponse(res, { reordered: parsed.data.ids })
  } catch {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

// ─── Routes admin : Médias ──────────────────────────────────────────

export async function ajouterMedia(req: AuthRequest, res: Response) {
  const parsed = ajouterMediaSchema.safeParse(req.body)
  if (!parsed.success) {
    errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR')
    return
  }
  try {
    const data = parsed.data
    const media = await galerieService.ajouterMedia(String(req.params.bannerId), {
      type: data.type,
      url: data.url,
      thumbnail: data.thumbnail,
      titre: data.titre,
      description: data.description,
      tags: data.tags,
      ordre: data.ordre,
    })
    successResponse(res, { media }, 201)
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'BANNER_NOT_FOUND') {
      errorResponse(res, 'Bannière introuvable', 404, 'NOT_FOUND')
    } else {
      errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
    }
  }
}

export async function modifierMedia(req: AuthRequest, res: Response) {
  const parsed = updateMediaSchema.safeParse(req.body)
  if (!parsed.success) {
    errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR')
    return
  }
  try {
    const data = parsed.data
    const media = await galerieService.modifierMedia(String(req.params.id), {
      type: data.type,
      url: data.url,
      thumbnail: data.thumbnail !== undefined ? (data.thumbnail ?? null) : undefined,
      titre: data.titre !== undefined ? (data.titre ?? null) : undefined,
      description: data.description !== undefined ? (data.description ?? null) : undefined,
      tags: data.tags,
      ordre: data.ordre,
    })
    successResponse(res, { media })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') {
      errorResponse(res, 'Média introuvable', 404, 'NOT_FOUND')
    } else {
      errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
    }
  }
}

export async function supprimerMedia(req: AuthRequest, res: Response) {
  try {
    await galerieService.supprimerMedia(String(req.params.id))
    successResponse(res, null, 204)
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') {
      errorResponse(res, 'Média introuvable', 404, 'NOT_FOUND')
    } else {
      errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
    }
  }
}

export async function reorderMedias(req: AuthRequest, res: Response) {
  const parsed = reorderSchema.safeParse(req.body)
  if (!parsed.success) {
    errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR')
    return
  }
  try {
    await galerieService.reorderMedias(parsed.data.ids)
    successResponse(res, { reordered: parsed.data.ids })
  } catch {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

// ─── Upload et création groupée ─────────────────────────────────────

export const uploadMedias = [
  (req: AuthRequest, res: Response, next: NextFunction) => {
    uploadGalerie.array('files', 20)(req, res, (err: unknown) => {
      if (err) {
        if (err instanceof multer.MulterError) {
          if (err.code === 'LIMIT_FILE_SIZE') {
            return errorResponse(res, 'Fichier trop volumineux (max 200 Mo)', 400, 'FILE_TOO_LARGE')
          }
          if (err.code === 'LIMIT_UNEXPECTED_FILE') {
            return errorResponse(res, 'Trop de fichiers (max 20)', 400, 'TOO_MANY_FILES')
          }
          return errorResponse(res, err.message, 400, 'UPLOAD_ERROR')
        }
        return errorResponse(res, err instanceof Error ? err.message : 'Erreur upload', 400, 'UPLOAD_ERROR')
      }
      next()
    })
  },
  async (req: AuthRequest, res: Response) => {
    const files = req.files as Express.Multer.File[] | undefined
    if (!files || files.length === 0) {
      return errorResponse(res, 'Aucun fichier fourni', 400, 'NO_FILES')
    }

    const entries = files.map((file, i) => {
      const type = file.mimetype.startsWith('video/') ? 'VIDEO' as const : 'IMAGE' as const
      return {
        index: i,
        filename: file.filename,
        originalName: file.originalname,
        url: getUploadUrl(file.filename),
        type,
        size: file.size,
      }
    })

    successResponse(res, { entries }, 201)
  },
]

export async function creerBannerAvecMedias(req: AuthRequest, res: Response) {
  const parsed = creerBannerAvecMediasSchema.safeParse(req.body)
  if (!parsed.success) {
    errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR')
    return
  }
  try {
    const data = parsed.data
    const banner = await galerieService.creerBannerAvecMedias({
      titre: data.titre,
      description: data.description,
      dateEvenement: data.dateEvenement ? new Date(data.dateEvenement) : undefined,
      lieu: data.lieu ?? undefined,
      auteur: data.auteur ?? undefined,
      actif: data.actif,
      medias: data.medias.map(m => ({
        type: m.type,
        url: m.url,
        thumbnail: m.thumbnail,
        titre: m.titre,
        description: m.description,
        tags: m.tags,
      })),
    })
    successResponse(res, { banner }, 201)
  } catch {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

// ─── Hero carousel ──────────────────────────────────────────────────

export async function getRandomHeroMedias(req: Request, res: Response) {
  try {
    const limit = Math.min(qn(req.query.limit, 10), 20)
    const medias = await galerieService.getRandomHeroMedias(limit)
    successResponse(res, { items: medias })
  } catch {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}
