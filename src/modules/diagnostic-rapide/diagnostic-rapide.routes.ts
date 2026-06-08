import { Router } from 'express'
import * as controller from './diagnostic-rapide.controller'

const router = Router()

router.post('/', controller.submit)

export default router
