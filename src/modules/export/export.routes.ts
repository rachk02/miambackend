import { Router } from 'express'
import * as exportController from './export.controller'
import { authMiddleware } from '../../shared/middleware/auth.middleware'
import { requirePermission } from '../../shared/middleware/permission.middleware'

const router = Router()

router.use(authMiddleware)

// Liste des catégories d'export
router.get('/',                requirePermission('exports:list'),   exportController.getCategories)

// Export global
router.get('/global/zip',      requirePermission('exports:global'), exportController.exportGlobalZip)
router.get('/global/json',     requirePermission('exports:global'), exportController.exportGlobalJson)

// Export par catégorie
router.get('/category/:category', requirePermission('exports:export'), exportController.exportByCategory)

// Export par entité
router.get('/:entity',         requirePermission('exports:export'), exportController.exportEntity)

// Facture PDF
router.get('/facture/:commandeId', requirePermission('exports:invoice'), exportController.exportFacturePdf)

export default router
