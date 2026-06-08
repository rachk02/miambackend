import { Router } from 'express'
import * as rolesController from './roles.controller'
import { authMiddleware } from '../../shared/middleware/auth.middleware'
import { requirePermission } from '../../shared/middleware/permission.middleware'

const router = Router()

router.use(authMiddleware)

// Liste des permissions disponibles (utilitaire pour le formulaire frontend)
router.get('/permissions', requirePermission('roles:list'), rolesController.getPermissionsList)

// CRUD rôles
router.get('/', requirePermission('roles:list'), rolesController.listerRoles)
router.get('/:id', requirePermission('roles:list'), rolesController.getRole)
router.get('/:id/utilisateurs', requirePermission('users:list'), rolesController.getRoleUtilisateurs)
router.get('/:id/utilisateurs-disponibles', requirePermission('users:list'), rolesController.getRoleUtilisateursDisponibles)
router.post('/', requirePermission('roles:create'), rolesController.creerRole)
router.put('/:id', requirePermission('roles:edit'), rolesController.modifierRole)
router.delete('/:id', requirePermission('roles:delete'), rolesController.supprimerRole)
router.post('/:id/suspendre', requirePermission('roles:delete'), rolesController.suspendreRole)

export default router
