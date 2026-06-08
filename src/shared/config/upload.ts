import multer from 'multer'
import path from 'path'
import crypto from 'crypto'

const UPLOADS_DIR = path.resolve(__dirname, '../../../uploads/galerie')

const storage = multer.diskStorage({
  destination: (_req, _file, cb) => {
    cb(null, UPLOADS_DIR)
  },
  filename: (_req, file, cb) => {
    const ext = path.extname(file.originalname).toLowerCase()
    const name = crypto.randomUUID() + ext
    cb(null, name)
  },
})

const FILE_SIZE_LIMIT = 200 * 1024 * 1024 // 200 Mo (pour les vidéos)

const ALLOWED_MIMES = [
  'image/jpeg', 'image/png', 'image/webp', 'image/avif', 'image/gif',
  'video/mp4', 'video/webm', 'video/ogg', 'video/quicktime',
]

export const uploadGalerie = multer({
  storage,
  limits: { fileSize: FILE_SIZE_LIMIT },
  fileFilter: (_req, file, cb) => {
    if (ALLOWED_MIMES.includes(file.mimetype)) {
      cb(null, true)
    } else {
      cb(new Error(`Format non accepté : ${file.mimetype}`))
    }
  },
})

// ─── Témoignages ─────────────────────────────────────────────────────

const TEMOIGNAGES_DIR = path.resolve(__dirname, '../../../uploads/temoignages')

const temoignageStorage = multer.diskStorage({
  destination: (_req, _file, cb) => { cb(null, TEMOIGNAGES_DIR) },
  filename: (_req, file, cb) => {
    const ext = path.extname(file.originalname).toLowerCase()
    cb(null, crypto.randomUUID() + ext)
  },
})

export const uploadTemoignage = multer({
  storage: temoignageStorage,
  limits: { fileSize: 10 * 1024 * 1024 }, // 10 Mo
  fileFilter: (_req, file, cb) => {
    if (['image/jpeg', 'image/png', 'image/webp', 'image/avif'].includes(file.mimetype)) {
      cb(null, true)
    } else {
      cb(new Error('Format non accepté. Utilisez JPEG, PNG, WebP ou AVIF.'))
    }
  },
})

export function getUploadUrl(filename: string): string {
  return `/uploads/galerie/${filename}`
}

export function getTemoignageUploadUrl(filename: string): string {
  return `/uploads/temoignages/${filename}`
}

// ─── Articles ──────────────────────────────────────────────────────

const ARTICLES_DIR = path.resolve(__dirname, '../../../uploads/articles')

const articleStorage = multer.diskStorage({
  destination: (_req, _file, cb) => { cb(null, ARTICLES_DIR) },
  filename: (_req, file, cb) => {
    const ext = path.extname(file.originalname).toLowerCase()
    cb(null, crypto.randomUUID() + ext)
  },
})

export const uploadArticle = multer({
  storage: articleStorage,
  limits: { fileSize: 5 * 1024 * 1024 }, // 5 Mo
  fileFilter: (_req, file, cb) => {
    if (['image/jpeg', 'image/png', 'image/webp', 'image/avif'].includes(file.mimetype)) {
      cb(null, true)
    } else {
      cb(new Error('Format non accepté. Utilisez JPEG, PNG, WebP ou AVIF.'))
    }
  },
})

export function getArticleUploadUrl(filename: string): string {
  return `/uploads/articles/${filename}`
}

// ─── Recettes ──────────────────────────────────────────────────────

const RECETTES_DIR = path.resolve(__dirname, '../../../uploads/recettes')

const recetteStorage = multer.diskStorage({
  destination: (_req, _file, cb) => { cb(null, RECETTES_DIR) },
  filename: (_req, file, cb) => {
    const ext = path.extname(file.originalname).toLowerCase()
    cb(null, crypto.randomUUID() + ext)
  },
})

export const uploadRecette = multer({
  storage: recetteStorage,
  limits: { fileSize: 10 * 1024 * 1024 }, // 10 Mo
  fileFilter: (_req, file, cb) => {
    if (['image/jpeg', 'image/png', 'image/webp', 'image/avif'].includes(file.mimetype)) {
      cb(null, true)
    } else {
      cb(new Error('Format non accepté. Utilisez JPEG, PNG, WebP ou AVIF.'))
    }
  },
})

export function getRecetteUploadUrl(filename: string): string {
  return `/uploads/recettes/${filename}`
}
