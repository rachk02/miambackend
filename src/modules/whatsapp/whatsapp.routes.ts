import { Router } from 'express'
import rateLimit from 'express-rate-limit'
import { authMiddleware } from '../../shared/middleware/auth.middleware'
import { requirePermission } from '../../shared/middleware/permission.middleware'
import * as whatsappController from './whatsapp.controller'

const router = Router()

router.use(authMiddleware, requirePermission('*'))

// Max 30 envois par minute par admin — évite le spam accidentel ou intentionnel
const whatsappSendLimiter = rateLimit({
  windowMs: 60 * 1000,
  max: 30,
  message: { success: false, data: null, error: { code: 'TOO_MANY_REQUESTS', message: 'Limite d\'envoi WhatsApp atteinte (30/min), réessayez dans une minute' } },
  standardHeaders: true,
  legacyHeaders: false,
})

router.get('/status', whatsappController.getWhatsAppStatus)
router.get('/qr', whatsappController.streamQR)
router.post('/disconnect', whatsappController.disconnect)
router.post('/reconnect', whatsappController.reconnect)
router.post('/send', whatsappSendLimiter, whatsappController.sendMessage)

export default router
