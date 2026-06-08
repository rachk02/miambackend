import { Router } from 'express'
import * as userController from './user.controller'
import { authMiddleware } from '../../shared/middleware/auth.middleware'

const router = Router()

router.use(authMiddleware)

router.get('/me', userController.getProfil)
router.put('/me', userController.updateProfil)
router.delete('/me', userController.supprimerCompte)
router.get('/me/export', userController.exporterDonnees)
router.get('/me/dashboard', userController.getDashboard)
router.get('/me/poids', userController.getPoids)
router.post('/me/poids', userController.ajouterPoids)
router.get('/me/notifications', userController.getNotifications)
router.patch('/me/notifications/lire-tout', userController.marquerToutesNotificationsLues)
router.delete('/me/notifications', userController.supprimerToutesNotifications)
router.patch('/me/notifications/:id/lire', userController.marquerNotificationLue)

router.get('/me/preferences', userController.getPreferences)
router.put('/me/preferences', userController.updatePreferences)
router.put('/me/password', userController.changerMotDePasse)
router.put('/me/profil-nutritionnel', userController.updateProfilNutritionnel)
router.patch('/me/photo', userController.updatePhoto)
router.get('/me/historique', userController.getHistorique)

export default router
