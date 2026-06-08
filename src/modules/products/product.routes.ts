import { Router } from 'express'
import * as productController from './product.controller'
import { authMiddleware } from '../../shared/middleware/auth.middleware'

const router = Router()

router.get('/', productController.listerProduits)
router.get('/:id', productController.getProduit)
router.get('/:id/avis', productController.getAvisProduit)
router.post('/:id/avis', authMiddleware, productController.creerAvis)

export default router
