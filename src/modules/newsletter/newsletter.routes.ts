import { Router } from 'express'
import * as newsletterController from './newsletter.controller'
import { authMiddleware } from '../../shared/middleware/auth.middleware'

const router = Router()

router.post('/subscribe',   newsletterController.subscribe)
router.get('/unsubscribe',  newsletterController.unsubscribe)
router.get('/me',           authMiddleware, newsletterController.getMySubscription)

export default router
