import { Router, Request, Response } from 'express'
import { subscribe, unsubscribe, sendToUser, sendToAll } from './push.service'
import { successResponse, errorResponse } from '../../shared/utils/response'
import { authMiddleware } from '../../shared/middleware/auth.middleware'

const router = Router()

router.post('/subscribe', async (req: Request, res: Response) => {
  try {
    const { endpoint, p256dh, auth: authKey, userAgent } = req.body
    if (!endpoint || !p256dh || !authKey) {
      return errorResponse(res, 'endpoint, p256dh et auth sont requis', 400, 'BAD_REQUEST')
    }

    const userId = (req as any).user?.id ?? null
    const sub = await subscribe(userId, endpoint, p256dh, authKey, userAgent)
    return successResponse(res, { id: sub.id }, 201)
  } catch (err: any) {
    console.error('[Push] Subscribe error:', err)
    return errorResponse(res, err.message ?? 'Internal error', 500, 'INTERNAL_ERROR')
  }
})

router.delete('/unsubscribe', async (req: Request, res: Response) => {
  try {
    const { endpoint } = req.body
    if (!endpoint) {
      return errorResponse(res, 'endpoint est requis', 400, 'BAD_REQUEST')
    }
    const result = await unsubscribe(endpoint)
    return successResponse(res, result)
  } catch (err: any) {
    console.error('[Push] Unsubscribe error:', err)
    return errorResponse(res, err.message ?? 'Internal error', 500, 'INTERNAL_ERROR')
  }
})

router.post('/send', authMiddleware, async (req: Request, res: Response) => {
  try {
    const { title, body, url, userId: targetUserId, all } = req.body
    if (!title || !body) {
      return errorResponse(res, 'title et body sont requis', 400, 'BAD_REQUEST')
    }

    let result
    if (all) {
      result = await sendToAll({ title, body, url })
    } else if (targetUserId) {
      result = await sendToUser(targetUserId, { title, body, url })
    } else {
      result = await sendToUser((req as any).user.id, { title, body, url })
    }

    return successResponse(res, result)
  } catch (err: any) {
    console.error('[Push] Send error:', err)
    return errorResponse(res, err.message ?? 'Internal error', 500, 'INTERNAL_ERROR')
  }
})

export default router
