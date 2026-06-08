import { Request, Response } from 'express'
import QRCode from 'qrcode'
import {
  getStatus, getCurrentQR, getConnectedSince, getClientInfo,
  subscribeQR, disconnectWhatsApp, reconnectWhatsApp, sendWhatsAppMessage,
} from './whatsapp.client'
import { successResponse, errorResponse } from '../../shared/utils/response'

export function getWhatsAppStatus(_req: Request, res: Response) {
  successResponse(res, {
    statut: getStatus(),
    connectedSince: getConnectedSince(),
    clientInfo: getClientInfo(),
  })
}

export async function streamQR(req: Request, res: Response) {
  res.setHeader('Content-Type', 'text/event-stream')
  res.setHeader('Cache-Control', 'no-cache')
  res.setHeader('Connection', 'keep-alive')
  res.setHeader('X-Accel-Buffering', 'no')
  res.flushHeaders()

  const sendQR = async (qrString: string) => {
    try {
      const base64 = await QRCode.toDataURL(qrString)
      res.write(`data: ${JSON.stringify({ qr: base64, statut: 'QR_READY' })}\n\n`)
    } catch {
      res.write(`data: ${JSON.stringify({ erreur: 'Génération QR échouée' })}\n\n`)
    }
  }

  const currentQR = getCurrentQR()
  if (currentQR) await sendQR(currentQR)

  if (!currentQR) {
    res.write(`data: ${JSON.stringify({ statut: getStatus() })}\n\n`)
  }

  const unsubscribe = subscribeQR(sendQR)

  const heartbeat = setInterval(() => {
    res.write(`: ping\n\n`)
  }, 20000)

  req.on('close', () => {
    unsubscribe()
    clearInterval(heartbeat)
  })
}

export async function disconnect(_req: Request, res: Response) {
  try {
    await disconnectWhatsApp()
    successResponse(res, { message: 'Session WhatsApp déconnectée.' })
  } catch {
    errorResponse(res, 'Erreur lors de la déconnexion', 500, 'SERVER_ERROR')
  }
}

export async function reconnect(_req: Request, res: Response) {
  try {
    await reconnectWhatsApp()
    successResponse(res, { message: 'Reconnexion en cours...' })
  } catch {
    errorResponse(res, 'Erreur lors de la reconnexion', 500, 'SERVER_ERROR')
  }
}

export async function sendMessage(req: Request, res: Response) {
  const { numero, message } = req.body
  if (!numero || !message) {
    return errorResponse(res, 'numero et message requis', 400, 'MISSING_FIELDS')
  }
  try {
    await sendWhatsAppMessage(numero, message)
    successResponse(res, { sent: true })
  } catch (err: unknown) {
    const code = err instanceof Error ? err.message : 'SEND_ERROR'
    if (code === 'WHATSAPP_NOT_READY' || code === 'WHATSAPP_SESSION_CRASHED') {
      return errorResponse(res, 'WhatsApp non connecté — veuillez reconnecter la session', 503, code)
    }
    if (code === 'NUMERO_INVALIDE') {
      return errorResponse(res, 'Numéro de téléphone invalide', 400, 'NUMERO_INVALIDE')
    }
    if (code === 'WHATSAPP_TIMEOUT') {
      return errorResponse(res, 'Délai d\'envoi dépassé', 504, 'WHATSAPP_TIMEOUT')
    }
    errorResponse(res, code, 500, 'SEND_ERROR')
  }
}
