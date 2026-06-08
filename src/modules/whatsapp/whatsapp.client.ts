import { Client, LocalAuth, MessageMedia } from 'whatsapp-web.js'
import { config } from '../../shared/config/env'
import { logInfo, logError } from '../../shared/utils/logger'

// ─── Types ─────────────────────────────────────────────────────────────────────

export type WAStatus = 'INITIALIZING' | 'QR_READY' | 'AUTHENTICATED' | 'READY' | 'DISCONNECTED' | 'AUTH_FAILURE'

// ─── État global singleton ────────────────────────────────────────────────────

let client: Client | null = null
let currentQR: string | null = null
let status: WAStatus = 'DISCONNECTED'
let connectedSince: Date | null = null
const qrListeners: Set<(qr: string) => void> = new Set()

// ─── Reconnexion exponentielle (Loops 5-10) ───────────────────────────────────

const MAX_RECONNECT_ATTEMPTS = 5
const BASE_DELAY_MS = 2000

let reconnectAttempts = 0
let reconnectTimer: NodeJS.Timeout | null = null
// Loop E — empêche la reconnexion auto lors d'une déconnexion volontaire (admin)
let intentionalDisconnect = false

function scheduleReconnect() {
  if (intentionalDisconnect) { intentionalDisconnect = false; return }
  if (reconnectAttempts >= MAX_RECONNECT_ATTEMPTS) {
    logError('[WhatsApp] Reconnexion abandonnée après tentatives', { max: MAX_RECONNECT_ATTEMPTS })
    return
  }
  const delay = BASE_DELAY_MS * Math.pow(2, reconnectAttempts)
  reconnectAttempts++
  logInfo(`[WhatsApp] Reconnexion dans ${delay}ms (tentative ${reconnectAttempts}/${MAX_RECONNECT_ATTEMPTS})`)
  reconnectTimer = setTimeout(() => { initializeWhatsApp() }, delay)
}

// ─── Accesseurs ───────────────────────────────────────────────────────────────

export function getStatus(): WAStatus { return status }
export function getCurrentQR(): string | null { return currentQR }
export function getConnectedSince(): Date | null { return connectedSince }
export function getClientInfo(): Record<string, unknown> | null {
  const info = client?.info
  return info ? (info as unknown as Record<string, unknown>) : null
}

export function subscribeQR(cb: (qr: string) => void): () => void {
  qrListeners.add(cb)
  return () => qrListeners.delete(cb)
}

// ─── Sanitisation du numéro (Loop 3) ─────────────────────────────────────────
// Supprime espaces, tirets, parenthèses — conserve les chiffres et le + initial.
// Format attendu par whatsapp-web.js : chiffres seuls, sans le +.

function sanitizeNumero(numero: string): string {
  const cleaned = numero.trim().replace(/[\s\-().]/g, '')
  if (!/^\+?\d{7,15}$/.test(cleaned)) throw new Error('NUMERO_INVALIDE')
  return cleaned.replace(/^\+/, '')
}

// ─── Initialisation client ────────────────────────────────────────────────────

function buildClient(): Client {
  return new Client({
    authStrategy: new LocalAuth({ dataPath: config.whatsappSessionPath }),
    puppeteer: {
      headless: config.whatsappHeadless,
      args: ['--no-sandbox', '--disable-setuid-sandbox', '--disable-dev-shm-usage'],
    },
  })
}

function attachEvents(c: Client) {
  c.on('qr', (qr) => {
    status = 'QR_READY'
    currentQR = qr
    qrListeners.forEach(cb => cb(qr))
  })

  c.on('authenticated', () => {
    status = 'AUTHENTICATED'
    currentQR = null
  })

  c.on('ready', () => {
    status = 'READY'
    currentQR = null
    connectedSince = new Date()
    // Réinitialiser le compteur de reconnexion après une connexion réussie
    reconnectAttempts = 0
    if (reconnectTimer) { clearTimeout(reconnectTimer); reconnectTimer = null }
  })

  c.on('auth_failure', () => {
    status = 'AUTH_FAILURE'
    currentQR = null
    connectedSince = null
  })

  c.on('disconnected', () => {
    status = 'DISCONNECTED'
    currentQR = null
    connectedSince = null
    client = null
    // Loops 5-10 — reconnexion automatique avec backoff exponentiel
    scheduleReconnect()
  })
}

// ─── API publique ─────────────────────────────────────────────────────────────

export function initializeWhatsApp() {
  // Loop A — guard double : client existant OU statut INITIALIZING en cours
  if (client || status === 'INITIALIZING') return
  intentionalDisconnect = false
  status = 'INITIALIZING'
  client = buildClient()
  attachEvents(client)
  client.initialize().catch(err => {
    logError('[WhatsApp] Erreur initialisation', { message: err instanceof Error ? err.message : String(err) })
    client = null
    status = 'DISCONNECTED'
    currentQR = null
    connectedSince = null
    if (!intentionalDisconnect) scheduleReconnect()
  })
}

export async function disconnectWhatsApp() {
  // Loop E — marquer la déconnexion comme volontaire pour bloquer le backoff
  intentionalDisconnect = true
  if (reconnectTimer) { clearTimeout(reconnectTimer); reconnectTimer = null }
  reconnectAttempts = 0
  if (!client) return
  await client.destroy().catch(() => null)
  client = null
  status = 'DISCONNECTED'
  currentQR = null
  connectedSince = null
}

export async function reconnectWhatsApp() {
  await disconnectWhatsApp()
  // Réinitialiser le flag : reconnect manuel ≠ déconnexion volontaire finale
  intentionalDisconnect = false
  initializeWhatsApp()
}

// Loop C — timeout 10s via Promise.race : client.sendMessage() peut rester en suspens
const SEND_TIMEOUT_MS = 10_000

function isDetachedFrameError(err: unknown): boolean {
  const msg = err instanceof Error ? err.message : String(err)
  return msg.toLowerCase().includes('detached frame') || msg.toLowerCase().includes('detached')
}

// Réinitialise l'état et planifie une reconnexion après une erreur Puppeteer fatale
function handleClientCrash() {
  logError('[WhatsApp] Puppeteer crash détecté — réinitialisation de l\'état')
  client = null
  status = 'DISCONNECTED'
  currentQR = null
  connectedSince = null
  scheduleReconnect()
}

export async function sendWhatsAppMessage(numero: string, message: string) {
  if (!client || status !== 'READY') throw new Error('WHATSAPP_NOT_READY')
  const chatId = `${sanitizeNumero(numero)}@c.us`
  try {
    await Promise.race([
      client.sendMessage(chatId, message),
      new Promise<never>((_, reject) =>
        setTimeout(() => reject(new Error('WHATSAPP_TIMEOUT')), SEND_TIMEOUT_MS)
      ),
    ])
  } catch (err) {
    if (isDetachedFrameError(err)) {
      handleClientCrash()
      throw new Error('WHATSAPP_SESSION_CRASHED', { cause: err })
    }
    throw err
  }
}

export async function sendWhatsAppPDF(numero: string, pdfBuffer: Buffer, filename: string) {
  if (!client || status !== 'READY') throw new Error('WHATSAPP_NOT_READY')
  const chatId = `${sanitizeNumero(numero)}@c.us`
  const media = new MessageMedia('application/pdf', pdfBuffer.toString('base64'), filename)
  try {
    await Promise.race([
      client.sendMessage(chatId, media),
      new Promise<never>((_, reject) =>
        setTimeout(() => reject(new Error('WHATSAPP_TIMEOUT')), SEND_TIMEOUT_MS)
      ),
    ])
  } catch (err) {
    if (isDetachedFrameError(err)) {
      handleClientCrash()
      throw new Error('WHATSAPP_SESSION_CRASHED', { cause: err })
    }
    throw err
  }
}
