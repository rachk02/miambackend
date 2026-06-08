import express from 'express'
import path from 'path'
import cors from 'cors'
import helmet from 'helmet'
import rateLimit from 'express-rate-limit'
import swaggerUi from 'swagger-ui-express'
import { config } from './shared/config/env'
import { swaggerSpec } from './shared/config/swagger'
import authRoutes from './modules/auth/auth.routes'
import diagnosticRoutes from './modules/diagnostic/diagnostic.routes'
import diagnosticRapideRoutes from './modules/diagnostic-rapide/diagnostic-rapide.routes'
import productRoutes from './modules/products/product.routes'
import mealRoutes from './modules/meals/meal.routes'
import orderRoutes from './modules/orders/order.routes'
import subscriptionRoutes from './modules/subscriptions/subscription.routes'
import userRoutes from './modules/users/user.routes'
import adminRoutes from './modules/admin/admin.routes'
import rolesRoutes from './modules/admin/roles.routes'
import consultationRoutes from './modules/consultation/consultation.routes'
import whatsappRoutes from './modules/whatsapp/whatsapp.routes'
import blogRoutes from './modules/blog/blog.routes'
import packRoutes from './modules/packs/pack.routes'
import temoignageRoutes from './modules/temoignages/temoignage.routes'
import contactRoutes from './modules/contact/contact.routes'
import newsletterRoutes from './modules/newsletter/newsletter.routes'
import galerieRoutes from './modules/galerie/galerie.routes'
import programmeRoutes from './modules/programmes/programme.routes'
import pushRoutes from './modules/push/push.controller'
import exportRoutes from './modules/export/export.routes'

const app = express()

// Nécessaire pour que express-rate-limit lise X-Forwarded-For derrière Nginx
app.set('trust proxy', 1)

app.use(helmet({
  contentSecurityPolicy: {
    directives: {
      defaultSrc: ["'self'"],
      scriptSrc: ["'self'"],
      styleSrc: ["'self'", "'unsafe-inline'"],
      imgSrc: ["'self'", 'data:', 'https:'],
      connectSrc: ["'self'"],
      fontSrc: ["'self'", 'https:'],
      objectSrc: ["'none'"],
      frameSrc: ["'none'"],
    },
  },
  crossOriginEmbedderPolicy: false,
}))
app.use(cors({
  origin: [config.frontendUrl, config.frontendUrlAlt].filter(Boolean),
  credentials: true,
}))
app.use(express.json({ limit: '5mb' }))

// Fichiers uploadés (galerie, etc.) — dev uniquement, Vercel a un filesystem éphémère
if (config.nodeEnv !== 'production') {
  app.use('/uploads', express.static(path.resolve(__dirname, '../uploads'), {
    maxAge: '7d',
  }))
}

const limiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  max: config.nodeEnv === 'production' ? 100 : 1000,
  skip: () => config.nodeEnv === 'test',
})
app.use(limiter)

// Rate limiter strict pour les routes d'authentification (brute-force protection)
const authLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  max: config.nodeEnv === 'production' ? 10 : 200,
  message: { success: false, data: null, error: { code: 'TOO_MANY_REQUESTS', message: 'Trop de tentatives, réessayez dans 15 minutes' } },
  standardHeaders: true,
  legacyHeaders: false,
  skip: () => config.nodeEnv === 'test',
})

app.get('/health', (_req, res) => {
  res.json({ status: 'ok', env: config.nodeEnv })
})

// Swagger UI — CSP allégé uniquement pour cette route
app.use('/api/v1/docs', (_req: express.Request, res: express.Response, next: express.NextFunction) => {
  res.setHeader('Content-Security-Policy', "default-src 'self'; script-src 'self' 'unsafe-inline'; style-src 'self' 'unsafe-inline'; img-src 'self' data: https:;")
  next()
}, swaggerUi.serve, swaggerUi.setup(swaggerSpec, {
  customSiteTitle: 'MIAM DIET — API Docs',
  swaggerOptions: { persistAuthorization: true },
}))

app.get('/api/v1/docs.json', (_req, res) => res.json(swaggerSpec))

app.use('/api/v1/auth', authLimiter, authRoutes)
app.use('/api/v1/diagnostics', diagnosticRoutes)
app.use('/api/v1/diagnostic-rapide', diagnosticRapideRoutes)
app.use('/api/v1/produits', productRoutes)
app.use('/api/v1/menus', mealRoutes)
app.use('/api/v1/commandes', orderRoutes)
app.use('/api/v1/abonnements', subscriptionRoutes)
app.use('/api/v1/users', userRoutes)
app.use('/api/v1/admin', adminRoutes)
app.use('/api/v1/admin/roles', rolesRoutes)
app.use('/api/v1/admin/export', exportRoutes)
app.use('/api/v1/consultation', consultationRoutes)
app.use('/api/v1/admin/whatsapp', whatsappRoutes)
app.use('/api/v1/articles', blogRoutes)
app.use('/api/v1/packs', packRoutes)
app.use('/api/v1/temoignages', temoignageRoutes)
app.use('/api/v1/contact', contactRoutes)
app.use('/api/v1/newsletter', newsletterRoutes)
app.use('/api/v1/galerie', galerieRoutes)
app.use('/api/v1/programmes', programmeRoutes)
app.use('/api/v1/push', pushRoutes)

app.use((_req, res) => {
  res.status(404).json({ success: false, data: null, error: { code: 'NOT_FOUND', message: 'Route introuvable' } })
})

export default app
