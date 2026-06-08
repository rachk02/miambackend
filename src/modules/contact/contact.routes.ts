import { Router, Request, Response } from 'express'
import { z } from 'zod'
import { prisma } from '../../shared/config/database'
import { NotifType } from '@prisma/client'
import { sendWhatsAppMessage, getStatus as getWAStatus } from '../whatsapp/whatsapp.client'
import { sendContactConfirmation } from '../../shared/services/email.service'
import { config } from '../../shared/config/env'
import { successResponse, errorResponse } from '../../shared/utils/response'

const router = Router()

const contactSchema = z.object({
  prenom:  z.string().min(1).max(60),
  nom:     z.string().min(1).max(60),
  email:   z.string().email(),
  sujet:   z.string().min(1).max(120),
  message: z.string().min(5).max(2000),
})

router.post('/', async (req: Request, res: Response) => {
  const parsed = contactSchema.safeParse(req.body)
  if (!parsed.success) {
    errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR')
    return
  }

  const { prenom, nom, email, sujet, message } = parsed.data
  const fullName = `${prenom} ${nom}`

  const waMessage =
    `📩 *Nouveau message de contact*\n\n` +
    `*De :* ${fullName}\n` +
    `*Email :* ${email}\n` +
    `*Sujet :* ${sujet}\n\n` +
    `*Message :*\n${message}`

  const results = await Promise.allSettled([
    // WhatsApp vers l'admin (si le client est connecté)
    getWAStatus() === 'READY'
      ? sendWhatsAppMessage(config.adminWhatsapp, waMessage)
      : Promise.resolve(),

    // Email de confirmation au visiteur
    sendContactConfirmation(prenom, email, sujet, message),
  ])

  prisma.notification.create({
    data: {
      destGuest: email,
      type: NotifType.EMAIL,
      categorie: 'CONTACT',
      titre: 'Nouveau message de contact',
      message: `De: ${fullName} — Sujet: ${sujet}`,
      lu: true,
    },
  }).catch(() => null)

  // On répond succès même si WhatsApp n'est pas connecté — l'email suffit comme confirmation
  const waOk = results[0].status === 'fulfilled'
  const emailOk = results[1].status === 'fulfilled'

  if (!waOk && !emailOk) {
    errorResponse(res, 'Impossible d\'envoyer le message. Réessayez ou contactez-nous directement.', 500, 'SEND_FAILED')
    return
  }

  successResponse(res, {
    sent: true,
    channels: { whatsapp: waOk, email: emailOk },
    message: waOk
      ? 'Message transmis à notre équipe via WhatsApp.'
      : 'Message enregistré. Confirmation envoyée par email.',
  })
})

export default router
