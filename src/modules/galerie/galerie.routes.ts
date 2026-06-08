import { Router } from 'express'
import * as galerieController from './galerie.controller'

const router = Router()

// Routes publiques
router.get('/banners', galerieController.listerBannersPublic)
router.get('/banners/:id', galerieController.getBannerPublic)
router.get('/hero-medias', galerieController.getRandomHeroMedias)

export default router
