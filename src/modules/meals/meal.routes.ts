import { Router } from 'express'
import * as mealController from './meal.controller'

const router = Router()

router.get('/', mealController.listerMenus)
router.get('/recettes', mealController.listerRecettes)
router.get('/recettes/recommandations/:profil', mealController.getRecettesReco)
router.get('/du-jour', mealController.getMenuDuJour)
router.get('/:id', mealController.getMenu)

export default router
