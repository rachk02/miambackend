export const config = {
  databaseUrl: process.env.DATABASE_URL!,

  jwtSecret: process.env.JWT_SECRET!,
  jwtExpiresIn: process.env.JWT_EXPIRES_IN || '7d',
  jwtRefreshExpiresIn: process.env.JWT_REFRESH_EXPIRES_IN || '30d',

  port: parseInt(process.env.PORT || '4000'),
  nodeEnv: process.env.NODE_ENV || 'development',
  frontendUrl: process.env.FRONTEND_URL || 'http://localhost:3000',
  frontendUrlAlt: process.env.FRONTEND_URL_ALT || '',

  gmailUser: process.env.GMAIL_USER || '',
  gmailAppPassword: process.env.GMAIL_APP_PASSWORD || '',
  emailFrom: process.env.EMAIL_FROM || 'noreply@miamdiet.com',

  whatsappSessionPath: process.env.WHATSAPP_SESSION_PATH || './whatsapp-sessions',
  whatsappHeadless: process.env.WHATSAPP_HEADLESS !== 'false',
  whatsappTimeout: parseInt(process.env.WHATSAPP_TIMEOUT || '30000'),

  // Numéro WhatsApp business affiché dans les emails et le footer
  whatsappPhone: process.env.WHATSAPP_PHONE || '22606250740',

  // Numéro WhatsApp de l'admin qui reçoit les messages du formulaire de contact
  adminWhatsapp: process.env.ADMIN_WHATSAPP_NUMBER || '22606250740',

  vapidPublicKey: process.env.VAPID_PUBLIC_KEY || '',
  vapidPrivateKey: process.env.VAPID_PRIVATE_KEY || '',
  vapidSubject: process.env.VAPID_SUBJECT || 'mailto:contact@miamdiet.com',
}
