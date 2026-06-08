import { Router } from 'express'
import * as authController from './auth.controller'
import { authMiddleware } from '../../shared/middleware/auth.middleware'

const router = Router()

router.post('/register', authController.register)
router.post('/login', authController.login)
router.post('/refresh', authController.refresh)
router.get('/me', authMiddleware, authController.getMe)
router.post('/forgot-password', authController.forgotPassword)
router.get('/reset-password/validate', authController.validateResetToken)
router.post('/reset-password', authController.resetPassword)

export default router
