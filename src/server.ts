import 'dotenv/config'
import app from './app'
import { config } from './shared/config/env'
import { prisma } from './shared/config/database'
import { initializeWhatsApp } from './modules/whatsapp/whatsapp.client'
import { startScheduler } from './shared/services/scheduler.service'
import { logInfo, logError } from './shared/utils/logger'

async function main() {
  if (!process.env.JWT_SECRET || process.env.JWT_SECRET.length < 32) {
    logError('JWT_SECRET manquant ou trop court (minimum 32 caractères)')
    process.exit(1)
  }

  await prisma.$connect()
  logInfo('Base de données connectée')

  app.listen(config.port, () => {
    logInfo(`Serveur MIAM DIET démarré sur http://localhost:${config.port}`)
    logInfo(`Environnement : ${config.nodeEnv}`)
  })

  // Initialiser WhatsApp en arrière-plan (non bloquant)
  // WHATSAPP_ENABLED=false obligatoire sur Vercel (Chromium incompatible serverless)
  const whatsappEnabled = process.env.WHATSAPP_ENABLED === 'true'
  if (config.nodeEnv !== 'test' && whatsappEnabled) {
    logInfo('Initialisation WhatsApp...')
    initializeWhatsApp()
    startScheduler()
  }
}

main().catch((err) => {
  logError('Erreur démarrage', { message: err instanceof Error ? err.message : String(err) })
  process.exit(1)
})
