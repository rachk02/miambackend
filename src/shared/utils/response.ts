import { Response } from 'express'

export function successResponse(res: Response, data: unknown, statusCode = 200) {
  return res.status(statusCode).json({ success: true, data, error: null })
}

export function errorResponse(res: Response, message: string, statusCode = 400, code?: string) {
  return res.status(statusCode).json({
    success: false,
    data: null,
    error: { code: code || 'ERROR', message },
  })
}
