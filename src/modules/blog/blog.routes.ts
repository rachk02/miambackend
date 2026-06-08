import { Router } from 'express'
import * as blogController from './blog.controller'
import { authMiddleware } from '../../shared/middleware/auth.middleware'
import { requirePermission } from '../../shared/middleware/permission.middleware'
import { uploadArticle } from '../../shared/config/upload'

const router = Router()

// ─── Public ───────────────────────────────────────────────────────────────────
router.get('/', blogController.listerArticles)
router.get('/:slug', blogController.getArticle)

// ─── Admin ────────────────────────────────────────────────────────────────────
router.get('/admin/liste', authMiddleware, requirePermission('*'), blogController.listerArticlesAdmin)
router.post('/', authMiddleware, requirePermission('*'), blogController.creerArticle)
router.put('/:id', authMiddleware, requirePermission('*'), blogController.updateArticle)
router.patch('/:id/publier', authMiddleware, requirePermission('*'), blogController.togglePublier)
router.delete('/:id', authMiddleware, requirePermission('*'), blogController.supprimerArticle)

// ─── Upload ───────────────────────────────────────────────────────────────────
router.post('/upload', authMiddleware, requirePermission('*'), uploadArticle.single('image'), blogController.uploadImage)

export default router
