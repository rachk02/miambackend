import { Router } from 'express'
import * as subController from './subscription.controller'
import { authMiddleware } from '../../shared/middleware/auth.middleware'

const router = Router()

router.use(authMiddleware)

router.get('/', subController.getAbonnements)
router.get('/actif', subController.getAbonnementActif)
router.get('/actif/menu-du-jour', subController.getMenuDuJour)
router.get('/actif/plan-semaine', subController.getPlanSemaine)
router.get('/actif/programme', subController.getProgramme)
router.get('/:id', subController.getAbonnementById)
router.post('/', subController.souscrire)
router.put('/:id', subController.updateAbonnement)
// annuler : POST (legacy) + PATCH + PUT (appelés selon la page)
router.post('/:id/annuler', subController.annuler)
router.patch('/:id/annuler', subController.annuler)
router.put('/:id/annuler', subController.annuler)
// renouveler : POST (legacy) + PATCH (appelé depuis abonnement/page.tsx)
router.post('/:id/renouveler', subController.renouveler)
router.patch('/:id/renouveler', subController.renouveler)
router.post('/:id/repas/validation', subController.validerRepas)
router.patch('/:id/pauser', subController.pauserAbonnement)
router.patch('/:id/reprendre', subController.reprendreAbonnement)

export default router
