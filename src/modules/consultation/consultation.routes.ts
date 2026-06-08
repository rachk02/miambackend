import { Router } from 'express'
import { getConsultationInfo } from './consultation.controller'

const router = Router()

router.get('/', getConsultationInfo)

export default router
