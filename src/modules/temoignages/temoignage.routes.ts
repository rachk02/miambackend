import { Router } from 'express'
import * as temoignageController from './temoignage.controller'

const router = Router()

router.get('/', temoignageController.listeTemoignages)

export default router
