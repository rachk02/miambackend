import { Router } from 'express'
import * as packController from './pack.controller'

const router = Router()

router.get('/', packController.listePacks)
router.get('/:slug', packController.detailPack)

export default router
