import { Router } from 'express'
import * as diagnosticController from './diagnostic.controller'
import { authMiddleware } from '../../shared/middleware/auth.middleware'

const router = Router()

router.get('/', authMiddleware, diagnosticController.getQuestions)
// Maintenant réservé aux utilisateurs connectés
router.post('/', authMiddleware, diagnosticController.soumettre)
// Ajout contact sur un lead invité (public — le leadId est le seul "secret")
router.patch('/leads/:id/contact', diagnosticController.ajouterContact)

export default router
