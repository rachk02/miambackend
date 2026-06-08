type LogLevel = 'info' | 'warn' | 'error'

function shouldLog(): boolean {
  return process.env.NODE_ENV !== 'production'
}

function formatMessage(level: LogLevel, message: string, meta?: Record<string, unknown>): string {
  const timestamp = new Date().toISOString()
  const metaStr = meta ? ` ${JSON.stringify(meta)}` : ''
  return `[${timestamp}] [${level.toUpperCase()}] ${message}${metaStr}`
}

export function logInfo(message: string, meta?: Record<string, unknown>): void {
  if (shouldLog()) console.log(formatMessage('info', message, meta))
}

export function logWarn(message: string, meta?: Record<string, unknown>): void {
  if (shouldLog()) console.warn(formatMessage('warn', message, meta))
}

export function logError(message: string, meta?: Record<string, unknown>): void {
  if (shouldLog()) console.error(formatMessage('error', message, meta))
}
