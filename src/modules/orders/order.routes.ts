import { Router } from 'express'
import rateLimit from 'express-rate-limit'
import * as orderController from './order.controller'
import { authMiddleware, optionalAuthMiddleware } from '../../shared/middleware/auth.middleware'

const router = Router()

// Rate limiter strict pour la recherche de commande invité (anti-brute-force)
// 10 tentatives par IP sur 15 minutes — identique au pattern authLimiter
const rechercheLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  max: 10,
  message: {
    success: false,
    data: null,
    error: { code: 'TOO_MANY_REQUESTS', message: 'Trop de tentatives, réessayez dans 15 minutes' },
  },
  standardHeaders: true,
  legacyHeaders: false,
})

// ─── Routes publiques (anonymes ou authentifiées) ─────────────────────────────

// Création de commande : JWT optionnel — anonyme si absent (téléphone requis dans ce cas)
router.post('/', optionalAuthMiddleware, orderController.creerCommande)

// Recherche de commande invité : pas de JWT, rate limité strictement
router.post('/recherche-invite', rechercheLimiter, orderController.rechercherCommandeInvite)

// ─── Routes protégées (JWT requis) ────────────────────────────────────────────

router.get('/',       authMiddleware, orderController.getCommandes)
router.get('/:id',    authMiddleware, orderController.getCommande)
// Paiement : JWT optionnel — invité ou authentifié
router.post('/:id/payment', optionalAuthMiddleware, orderController.initierPaiement)
router.post('/:id/cancel',  authMiddleware, orderController.annulerCommande)
router.patch('/:id/annuler', authMiddleware, orderController.annulerCommande)
router.patch('/:id/statut',  authMiddleware, orderController.updateStatut)

export default router
