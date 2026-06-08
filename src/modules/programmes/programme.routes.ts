import { Router } from 'express'
import * as programmeController from './programme.controller'

const router = Router()

router.get('/', programmeController.listeProgrammes)
router.get('/:slug', programmeController.detailProgramme)

export default router
