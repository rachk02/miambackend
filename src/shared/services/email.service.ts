import { config } from '../config/env'
import nodemailer from 'nodemailer'
import { logInfo, logError } from '../utils/logger'

// ─── Nodemailer Transport (Gmail SMTP) ───────────────────────────────────
// Lazy-initialized transport — créé une seule fois puis réutilisé.
let transporter: nodemailer.Transporter | null = null

function getTransporter(): nodemailer.Transporter {
  if (transporter) return transporter
  transporter = nodemailer.createTransport({
    host: 'smtp.gmail.com',
    port: 587,
    secure: false, // STARTTLS (port 587)
    auth: {
      user: config.gmailUser,
      pass: config.gmailAppPassword,
    },
  })
  return transporter
}

// ─── Layout HTML complet ──────────────────────────────────────────────────────
// Loop D — tous les clients email (Gmail, Outlook, Yahoo) exigent une structure HTML complète.
// CDN Tailwind ne fonctionne pas dans les emails → styles inline uniquement.

function layout(content: string, unsubscribeUrl?: string): string {
  const footerUnsubscribe = unsubscribeUrl
    ? `Vous recevez cet email car vous êtes abonné à la newsletter MIAM DIET.<br/>
       <a href="${unsubscribeUrl}" style="color:#437032;text-decoration:underline;">Se désabonner</a>`
    : `Si vous ne souhaitez plus recevoir ces emails, contactez notre support.`

  return `<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width,initial-scale=1.0"/>
</head>
<body style="margin:0;padding:0;background:#f9fafb;font-family:-apple-system,BlinkMacSystemFont,'Segoe UI',Helvetica,sans-serif;">
  <div style="max-width:600px;margin:0 auto;padding:24px 16px;">
    <div style="text-align:center;padding:24px 0 16px;">
      <span style="color:#22C55E;font-size:26px;font-weight:800;letter-spacing:-0.5px;">MIAM DIET</span>
      <span style="color:#6b7280;font-size:12px;display:block;margin-top:4px;">Un Style de Vie 🍓</span>
    </div>
    <div style="background:#ffffff;border-radius:12px;padding:32px 28px;box-shadow:0 1px 4px rgba(0,0,0,0.08);">
      ${content}
    </div>
    <div style="text-align:center;padding:20px 0;color:#9ca3af;font-size:11px;line-height:1.6;">
      © ${new Date().getFullYear()} MIAM DIET — Burkina Faso<br/>
      ${footerUnsubscribe}
    </div>
  </div>
</body>
</html>`
}

// Loop E — bouton CTA réutilisable : une seule source de vérité pour style + couleur
function btn(href: string, label: string, color = '#22C55E'): string {
  return `<div style="text-align:center;margin:24px 0;">
    <a href="${href}" style="display:inline-block;background:${color};color:#ffffff;padding:13px 28px;border-radius:8px;text-decoration:none;font-weight:600;font-size:15px;">${label}</a>
  </div>`
}

const signatureHtml = `<p style="color:#6b7280;font-size:13px;margin-top:24px;border-top:1px solid #f3f4f6;padding-top:16px;">
  L'équipe MIAM DIET 🍓
</p>`

// ─── Envoi générique ──────────────────────────────────────────────────────────

async function sendEmail(to: string, subject: string, html: string): Promise<void> {
  if (!config.gmailUser || !config.gmailAppPassword) {
    logInfo(`[EMAIL - DEV] To: ${to} | Subject: ${subject}`)
    return
  }

  try {
    await getTransporter().sendMail({ to, from: config.emailFrom, subject, html })
  } catch (err: unknown) {
    const msg = err instanceof Error ? err.message : String(err)
    logError(`[EMAIL] Échec envoi à ${to}`, { message: msg })
    throw new Error(`EMAIL_SEND_FAILED: ${msg}`, { cause: err })
  }
}

// ─── 1. Bienvenue ─────────────────────────────────────────────────────────────

export async function sendWelcome(nom: string, email: string): Promise<void> {
  const prenom = (nom || '').split(' ')[0]
  await sendEmail(email, `Bienvenue chez MIAM DIET, ${prenom} !`, `<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width,initial-scale=1.0"/>
</head>
<body style="margin:0;padding:0;background:#f5f7f2;font-family:-apple-system,BlinkMacSystemFont,'Segoe UI',Helvetica,Arial,sans-serif;">
  <div style="max-width:620px;margin:0 auto;padding:32px 16px 48px;">

    <!-- ── Header : logo gauche + nom droit ── -->
    <table width="100%" cellpadding="0" cellspacing="0" style="margin-bottom:28px;">
      <tr>
        <td style="vertical-align:middle;">
          <img src="${config.frontendUrl}/logo.png" alt="MIAM DIET" height="44" style="display:block;height:44px;width:auto;" />
          <p style="margin:4px 0 0;font-size:11px;color:#437032;font-style:italic;letter-spacing:0.06em;">Un Style de Vie</p>
        </td>
        <td style="vertical-align:middle;text-align:right;">
          <span style="font-size:11px;color:#437032;letter-spacing:0.14em;text-transform:uppercase;font-weight:600;">Ouagadougou, Burkina Faso</span>
        </td>
      </tr>
    </table>

    <!-- ── Hero banner ── -->
    <div style="background:#1f3817;border-radius:16px;padding:36px 36px 32px;margin-bottom:24px;position:relative;overflow:hidden;">
      <p style="font-size:11px;color:#92D3A2;letter-spacing:0.2em;text-transform:uppercase;margin:0 0 10px;font-weight:600;">Votre compte est actif</p>
      <h1 style="font-size:28px;font-weight:800;color:#ffffff;margin:0 0 14px;line-height:1.2;">
        Bienvenue, ${prenom} !
      </h1>
      <p style="font-size:15px;color:rgba(255,255,255,0.75);margin:0;line-height:1.7;">
        Votre guichet unique pour une alimentation saine,<br/>équilibrée et ancrée dans les saveurs du terroir burkinabè.
      </p>
    </div>

    <!-- ── Carte principale ── -->
    <div style="background:#ffffff;border-radius:16px;padding:36px;box-shadow:0 2px 12px rgba(0,0,0,0.06);margin-bottom:20px;">

      <p style="font-size:15px;color:#374151;line-height:1.8;margin:0 0 24px;">
        Chez <strong style="color:#1f3817;">MIAM DIET</strong>, nous croyons qu'une bonne alimentation est la clé d'une santé durable et d'un bien-être optimal. Notre mission : vous fournir des solutions complètes pour une vie saine, avec des repas délicieux qui valorisent les produits locaux.
      </p>

      <!-- Séparateur -->
      <div style="height:1px;background:#f0f2ed;margin:0 0 28px;"></div>

      <!-- 3 points clés en tableau pour compatibilité email -->
      <p style="font-size:12px;color:#437032;letter-spacing:0.16em;text-transform:uppercase;font-weight:700;margin:0 0 18px;">Ce qui vous attend</p>

      <table width="100%" cellpadding="0" cellspacing="0" style="margin-bottom:8px;">
        <tr>
          <td style="padding:12px 0;border-bottom:1px solid #f5f5f0;vertical-align:top;">
            <table cellpadding="0" cellspacing="0">
              <tr>
                <td style="width:40px;vertical-align:top;">
                  <div style="width:32px;height:32px;background:#f0f7ed;border-radius:8px;text-align:center;line-height:32px;font-size:16px;">🥗</div>
                </td>
                <td style="padding-left:12px;vertical-align:top;">
                  <p style="font-size:14px;font-weight:700;color:#1a1d1a;margin:0 0 2px;">Repas équilibrés livrés</p>
                  <p style="font-size:13px;color:#6b7268;margin:0;line-height:1.5;">Menus variés, savoureux et nutritifs, livrés directement chez vous à Ouagadougou.</p>
                </td>
              </tr>
            </table>
          </td>
        </tr>
        <tr>
          <td style="padding:12px 0;border-bottom:1px solid #f5f5f0;vertical-align:top;">
            <table cellpadding="0" cellspacing="0">
              <tr>
                <td style="width:40px;vertical-align:top;">
                  <div style="width:32px;height:32px;background:#fff5f2;border-radius:8px;text-align:center;line-height:32px;font-size:16px;">🛍️</div>
                </td>
                <td style="padding-left:12px;vertical-align:top;">
                  <p style="font-size:14px;font-weight:700;color:#1a1d1a;margin:0 0 2px;">Boutique de produits naturels</p>
                  <p style="font-size:13px;color:#6b7268;margin:0;line-height:1.5;">Céréales, épices, jus, produits du terroir sélectionnés pour leur qualité nutritionnelle.</p>
                </td>
              </tr>
            </table>
          </td>
        </tr>
        <tr>
          <td style="padding:12px 0;vertical-align:top;">
            <table cellpadding="0" cellspacing="0">
              <tr>
                <td style="width:40px;vertical-align:top;">
                  <div style="width:32px;height:32px;background:#f0f7ed;border-radius:8px;text-align:center;line-height:32px;font-size:16px;">📋</div>
                </td>
                <td style="padding-left:12px;vertical-align:top;">
                  <p style="font-size:14px;font-weight:700;color:#1a1d1a;margin:0 0 2px;">Programme personnalisé</p>
                  <p style="font-size:13px;color:#6b7268;margin:0;line-height:1.5;">Un espace dédié pour suivre votre progression, vos commandes et votre bien-être au quotidien.</p>
                </td>
              </tr>
            </table>
          </td>
        </tr>
      </table>

      <!-- CTA -->
      <div style="text-align:center;margin-top:32px;">
        <a href="${config.frontendUrl}/menus" style="display:inline-block;background:#ff6b4a;color:#ffffff;padding:14px 36px;border-radius:999px;text-decoration:none;font-weight:700;font-size:15px;letter-spacing:0.02em;">
          Découvrir les menus →
        </a>
        <p style="font-size:12px;color:#9ca3af;margin:14px 0 0;">Disponible 7j/7 · Équipe qualifiée à votre disposition</p>
      </div>
    </div>

    <!-- ── Citation de marque ── -->
    <div style="background:#fff8f5;border-left:3px solid #ff6b4a;border-radius:4px;padding:16px 20px;margin-bottom:20px;">
      <p style="font-size:14px;color:#1f3817;font-style:italic;margin:0;line-height:1.7;">
        « Choisissez la santé, chaque bouchée compte ! »
      </p>
    </div>

    <!-- ── Footer ── -->
    <div style="text-align:center;padding:8px 0;">
      <p style="font-size:13px;color:#437032;font-weight:600;margin:0 0 6px;">L'équipe MIAM DIET</p>
      <p style="font-size:11px;color:#9ca3af;margin:0;line-height:1.8;">
        Ouagadougou, Patte D'oie – Cité Asecna<br/>
        +226 75 23 67 18 · contact@miamdiet.com<br/>
        <a href="${config.frontendUrl}" style="color:#437032;text-decoration:none;">miamdiet.com</a>
      </p>
      <!-- Réseaux sociaux -->
      <table align="center" cellpadding="0" cellspacing="0" style="margin:16px auto 0;">
        <tr>
          <td style="padding:0 6px;">
            <a href="https://wa.me/${config.whatsappPhone ?? '22606250740'}" target="_blank" style="text-decoration:none;">
              <svg width="32" height="32" viewBox="0 0 24 24" fill="#25D366"><path d="M17.472 14.382c-.297-.149-1.758-.867-2.03-.967-.273-.099-.471-.148-.67.15-.197.297-.767.966-.94 1.164-.173.199-.347.223-.644.075-.297-.15-1.255-.463-2.39-1.475-.883-.788-1.48-1.761-1.653-2.059-.173-.297-.018-.458.13-.606.134-.133.298-.347.446-.52.149-.174.198-.298.298-.497.099-.198.05-.371-.025-.52-.075-.149-.669-1.612-.916-2.207-.242-.579-.487-.5-.669-.51-.173-.008-.371-.01-.57-.01-.198 0-.52.074-.792.372-.272.297-1.04 1.016-1.04 2.479 0 1.462 1.065 2.875 1.213 3.074.149.198 2.096 3.2 5.077 4.487.709.306 1.262.489 1.694.625.712.227 1.36.195 1.871.118.571-.085 1.758-.719 2.006-1.413.248-.694.248-1.289.173-1.413-.074-.124-.272-.198-.57-.347m-5.421 7.403h-.004a9.87 9.87 0 0 1-5.031-1.378l-.361-.214-3.741.982.998-3.648-.235-.374a9.86 9.86 0 0 1-1.51-5.26c.001-5.45 4.436-9.884 9.888-9.884 2.64 0 5.122 1.03 6.988 2.898a9.825 9.825 0 0 1 2.893 6.994c-.003 5.45-4.437 9.884-9.885 9.884m8.413-18.297A11.815 11.815 0 0 0 12.05 0C5.495 0 .16 5.335.157 11.892c0 2.096.547 4.142 1.588 5.945L.057 24l6.305-1.654a11.882 11.882 0 0 0 5.683 1.448h.005c6.554 0 11.89-5.335 11.893-11.893a11.821 11.821 0 0 0-3.48-8.413z"/></svg>
            </a>
          </td>
          <td style="padding:0 6px;">
            <a href="https://www.facebook.com/MiamDiet.bf?mibextid=ZbWKwL" target="_blank" style="text-decoration:none;">
              <svg width="32" height="32" viewBox="0 0 24 24" fill="#1877F2"><path d="M24 12.073C24 5.405 18.627 0 12 0S0 5.405 0 12.073C0 18.1 4.388 23.094 10.125 24v-8.437H7.078v-3.49h3.047V9.41c0-3.025 1.792-4.697 4.533-4.697 1.312 0 2.686.236 2.686.236v2.97h-1.513c-1.491 0-1.956.93-1.956 1.887v2.267h3.328l-.532 3.49h-2.796V24C19.612 23.094 24 18.1 24 12.073z"/></svg>
            </a>
          </td>
          <td style="padding:0 6px;">
            <a href="https://www.tiktok.com/@miamdietbf?_t=8o5zh0yBZ3O&_r=1" target="_blank" style="text-decoration:none;">
              <svg width="32" height="32" viewBox="0 0 24 24" fill="#000000"><path d="M19.59 6.69a4.83 4.83 0 0 1-3.77-4.25V2h-3.45v13.67a2.89 2.89 0 0 1-2.88 2.5 2.89 2.89 0 0 1-2.89-2.89 2.89 2.89 0 0 1 2.89-2.89c.28 0 .54.04.79.1V9.01a6.33 6.33 0 0 0-.79-.05 6.34 6.34 0 0 0-6.34 6.34 6.34 6.34 0 0 0 6.34 6.34 6.34 6.34 0 0 0 6.33-6.34V8.69a8.18 8.18 0 0 0 4.78 1.52V6.76a4.85 4.85 0 0 1-1.01-.07z"/></svg>
            </a>
          </td>
          <td style="padding:0 6px;">
            <a href="https://www.instagram.com/miamdiet.bf?igsh=MWRlN2V5YWYzcnp3bg==" target="_blank" style="text-decoration:none;">
              <svg width="32" height="32" viewBox="0 0 24 24" fill="#E4405F"><path d="M12 2.163c3.204 0 3.584.012 4.85.07 3.252.148 4.771 1.691 4.919 4.919.058 1.265.069 1.645.069 4.849 0 3.205-.012 3.584-.069 4.849-.149 3.225-1.664 4.771-4.919 4.919-1.266.058-1.644.07-4.85.07-3.204 0-3.584-.012-4.849-.07-3.26-.149-4.771-1.699-4.919-4.92-.058-1.265-.07-1.644-.07-4.849 0-3.204.013-3.583.07-4.849.149-3.227 1.664-4.771 4.919-4.919 1.266-.057 1.645-.069 4.849-.069zM12 0C8.741 0 8.333.014 7.053.072 2.695.272.273 2.69.073 7.052.014 8.333 0 8.741 0 12c0 3.259.014 3.668.072 4.948.2 4.358 2.618 6.78 6.98 6.98C8.333 23.986 8.741 24 12 24c3.259 0 3.668-.014 4.948-.072 4.354-.2 6.782-2.618 6.979-6.98.059-1.28.073-1.689.073-4.948 0-3.259-.014-3.667-.072-4.947-.196-4.354-2.617-6.78-6.979-6.98C15.668.014 15.259 0 12 0zm0 5.838a6.162 6.162 0 1 0 0 12.324 6.162 6.162 0 0 0 0-12.324zM12 16a4 4 0 1 1 0-8 4 4 0 0 1 0 8zm6.406-11.845a1.44 1.44 0 1 0 0 2.881 1.44 1.44 0 0 0 0-2.881z"/></svg>
            </a>
          </td>
        </tr>
      </table>
      <p style="font-size:10px;color:#c4c9bf;margin:16px 0 0;">
        © ${new Date().getFullYear()} MIAM DIET — Burkina Faso · Si vous ne souhaitez plus recevoir ces emails, contactez notre support.
      </p>
    </div>

  </div>
</body>
</html>`)
}

// ─── 2. Réinitialisation mot de passe ─────────────────────────────────────────

export async function sendPasswordReset(nom: string, email: string, token: string): Promise<void> {
  const resetUrl = `${config.frontendUrl}/reset-password/${token}`
  await sendEmail(email, 'Réinitialisation de votre mot de passe — MIAM DIET', layout(`
    <h2 style="color:#111827;font-size:22px;margin:0 0 16px;">Réinitialisation du mot de passe 🔑</h2>
    <p style="color:#374151;line-height:1.7;">Bonjour ${nom || ''}, vous avez demandé la réinitialisation de votre mot de passe.</p>
    ${btn(resetUrl, 'Réinitialiser mon mot de passe')}
    <p style="color:#ef4444;font-size:13px;text-align:center;">
      ⚠️ Ce lien est valable <strong>15 minutes</strong> uniquement.
    </p>
    <p style="color:#6b7280;font-size:13px;margin-top:16px;">Si vous n'êtes pas à l'origine de cette demande, ignorez cet email. Votre mot de passe ne sera pas modifié.</p>
    ${signatureHtml}
  `))
}

// ─── 2b. Bienvenue admin (compte créé par l'admin) ───────────────────────────

export async function sendBienvenueAdmin(nom: string, email: string, token: string): Promise<void> {
  const setupUrl = `${config.frontendUrl}/reset-password/${token}`
  await sendEmail(email, 'Votre compte MIAM DIET a été créé 🎉', layout(`
    <h2 style="color:#111827;font-size:22px;margin:0 0 16px;">Bienvenue chez MIAM DIET ${nom ? `, ${nom}` : ''} ! 🍓</h2>
    <p style="color:#374151;line-height:1.7;">Un compte a été créé pour vous sur la plateforme <strong>MIAM DIET</strong>.</p>
    <p style="color:#374151;line-height:1.7;">Pour accéder à votre espace, commencez par définir votre mot de passe en cliquant sur le bouton ci-dessous :</p>
    ${btn(setupUrl, 'Définir mon mot de passe')}
    <p style="color:#ef4444;font-size:13px;text-align:center;">
      ⚠️ Ce lien est valable <strong>48 heures</strong>.
    </p>
    <p style="color:#6b7280;font-size:13px;margin-top:16px;">Si vous n'attendiez pas ce message, ignorez-le. Aucune action ne sera effectuée.</p>
    ${signatureHtml}
  `))
}

// ─── 3. Commande confirmée ────────────────────────────────────────────────────

export async function sendCommandeConfirmee(nom: string, email: string, commandeId: string, montant: number): Promise<void> {
  const ref = commandeId.slice(-8).toUpperCase()
  await sendEmail(email, 'Votre commande a été reçue — MIAM DIET', layout(`
    <h2 style="color:#111827;font-size:22px;margin:0 0 16px;">Commande reçue ✅</h2>
    <p style="color:#374151;line-height:1.7;">Bonjour ${nom || ''}, votre commande a bien été enregistrée.</p>
    <div style="background:#f0fdf4;border-radius:8px;padding:16px;margin:20px 0;">
      <p style="margin:4px 0;color:#374151;"><strong>Référence :</strong> #${ref}</p>
      <p style="margin:4px 0;color:#374151;"><strong>Montant :</strong> ${montant.toLocaleString()} FCFA</p>
    </div>
    <p style="color:#374151;line-height:1.7;">Notre équipe va traiter votre commande dans les plus brefs délais.</p>
    ${signatureHtml}
  `))
}

// ─── 4. Paiement confirmé ─────────────────────────────────────────────────────

export async function sendPaiementConfirme(nom: string, email: string, commandeId: string): Promise<void> {
  await sendEmail(email, 'Paiement confirmé — MIAM DIET', layout(`
    <h2 style="color:#111827;font-size:22px;margin:0 0 16px;">Paiement confirmé 💚</h2>
    <p style="color:#374151;line-height:1.7;">Bonjour ${nom || ''}, le paiement de votre commande <strong>#${commandeId.slice(-8).toUpperCase()}</strong> a été validé.</p>
    <p style="color:#374151;line-height:1.7;">Votre commande est maintenant <strong>en préparation</strong>. Vous recevrez un message WhatsApp dès la mise en route de la livraison.</p>
    ${signatureHtml}
  `))
}

// ─── 5. Abonnement expiré ─────────────────────────────────────────────────────

export async function sendAbonnementExpire(nom: string, email: string, pack: string): Promise<void> {
  await sendEmail(email, 'Votre abonnement a expiré — MIAM DIET', layout(`
    <h2 style="color:#111827;font-size:22px;margin:0 0 16px;">Abonnement expiré ⏰</h2>
    <p style="color:#374151;line-height:1.7;">Bonjour ${nom || ''}, votre abonnement <strong>${pack}</strong> est arrivé à terme.</p>
    <p style="color:#374151;line-height:1.7;">Renouvelez dès maintenant pour ne pas perdre votre progression et continuer votre programme nutritionnel.</p>
    ${btn(`${config.frontendUrl}/abonnement`, 'Renouveler mon abonnement')}
    ${signatureHtml}
  `))
}

// ─── 6. Rappel repas ──────────────────────────────────────────────────────────

export async function sendRappelRepas(email: string, nom: string, message: string): Promise<void> {
  await sendEmail(email, 'Votre programme repas du jour — MIAM DIET', layout(`
    <h2 style="color:#111827;font-size:22px;margin:0 0 16px;">Rappel repas 🍽️</h2>
    <p style="color:#374151;line-height:1.7;">Bonjour ${nom || ''} !</p>
    <div style="background:#f0fdf4;border-radius:8px;padding:16px;margin:20px 0;color:#15803d;font-weight:500;">
      ${message}
    </div>
    ${btn(`${config.frontendUrl}/dashboard`, 'Voir mon programme du jour')}
    ${signatureHtml}
  `))
}

// ─── 7. Nouveau menu ──────────────────────────────────────────────────────────

export async function sendNouveauMenu(email: string, nomMenu: string, categorie: string): Promise<void> {
  await sendEmail(email, `Nouveau menu disponible : ${nomMenu} — MIAM DIET`, layout(`
    <h2 style="color:#111827;font-size:22px;margin:0 0 16px;">Nouveau menu disponible 🍽️</h2>
    <p style="color:#374151;line-height:1.7;">Un nouveau menu vient d'être ajouté à notre catalogue !</p>
    <div style="background:#fff7ed;border-radius:8px;padding:16px;margin:20px 0;">
      <p style="font-size:18px;font-weight:700;color:#111827;margin:0 0 4px;">${nomMenu}</p>
      <p style="color:#6b7280;margin:0;">Catégorie : ${categorie}</p>
    </div>
    ${btn(`${config.frontendUrl}/menus`, 'Voir les menus', '#F97316')}
    ${signatureHtml}
  `))
}

// ─── 8. Facture ───────────────────────────────────────────────────────────────

export async function sendFacture(
  nom: string, email: string,
  commandeId: string, montant: number, items: string, date: string,
  pdfBuffer?: Buffer
): Promise<void> {
  const ref = commandeId.slice(-8).toUpperCase()
  const html = layout(`
    <h2 style="color:#111827;font-size:22px;margin:0 0 16px;">Facture MIAM DIET 🧾</h2>
    <p style="color:#374151;line-height:1.7;">Bonjour ${nom || ''}, voici le récapitulatif de votre commande du ${date}.</p>
    <table style="width:100%;border-collapse:collapse;margin:20px 0;">
      <thead>
        <tr style="background:#f3f4f6;">
          <th style="padding:10px 12px;text-align:left;border:1px solid #e5e7eb;color:#374151;font-size:13px;">Description</th>
          <th style="padding:10px 12px;text-align:right;border:1px solid #e5e7eb;color:#374151;font-size:13px;">Montant</th>
        </tr>
      </thead>
      <tbody>
        <tr>
          <td style="padding:10px 12px;border:1px solid #e5e7eb;color:#374151;">${items}</td>
          <td style="padding:10px 12px;text-align:right;border:1px solid #e5e7eb;color:#111827;font-weight:700;">${montant.toLocaleString()} FCFA</td>
        </tr>
      </tbody>
    </table>
    <p style="color:#374151;font-size:13px;"><strong>Référence :</strong> #${ref}</p>
    <p style="color:#9ca3af;font-size:12px;">Conservez cet email comme justificatif de paiement.</p>
    ${signatureHtml}
  `)
  const attachments = pdfBuffer
    ? [{ filename: `facture-${ref}.pdf`, content: pdfBuffer, contentType: 'application/pdf' }]
    : []
  if (!config.gmailUser || !config.gmailAppPassword) {
    logInfo(`[EMAIL - DEV] To: ${email} | Subject: Facture #${ref}`)
    return
  }
  try {
    await getTransporter().sendMail({ to: email, from: config.emailFrom, subject: `Votre facture #${ref} — MIAM DIET`, html, attachments })
  } catch (err: unknown) {
    const msg = err instanceof Error ? err.message : String(err)
    logError(`[EMAIL] Échec envoi facture à ${email}`, { message: msg })
    throw new Error(`EMAIL_SEND_FAILED: ${msg}`, { cause: err })
  }
}

// ─── 9. Abonnement souscrit ───────────────────────────────────────────────────

export async function sendAbonnementSouscrit(
  nom: string, email: string, pack: string, dateDebut: string, dateFin: string, mode: string
): Promise<void> {
  await sendEmail(email, `Bienvenue dans votre programme ${pack} — MIAM DIET`, layout(`
    <h2 style="color:#111827;font-size:22px;margin:0 0 16px;">Programme activé 🌟</h2>
    <p style="color:#374151;line-height:1.7;">Bonjour ${nom || ''} ! Votre abonnement <strong>${pack}</strong> est maintenant actif.</p>
    <ul style="background:#f0fdf4;padding:16px 16px 16px 32px;border-radius:8px;margin:20px 0;color:#374151;line-height:2;">
      <li>📅 <strong>Début :</strong> ${dateDebut}</li>
      <li>📅 <strong>Fin :</strong> ${dateFin}</li>
      <li>🚚 <strong>Mode :</strong> ${mode === 'LIVRAISON' ? 'Livraison à domicile' : 'Autonome'}</li>
    </ul>
    <p style="color:#374151;line-height:1.7;">Votre plan repas personnalisé est prêt dans votre espace.</p>
    ${btn(`${config.frontendUrl}/dashboard`, 'Démarrer mon programme')}
    ${signatureHtml}
  `))
}

// ─── 10. Abonnement renouvelé ─────────────────────────────────────────────────

export async function sendAbonnementRenouvele(
  nom: string, email: string, pack: string, dateFin: string
): Promise<void> {
  await sendEmail(email, `Votre abonnement ${pack} a été renouvelé — MIAM DIET`, layout(`
    <h2 style="color:#111827;font-size:22px;margin:0 0 16px;">Renouvellement confirmé ✅</h2>
    <p style="color:#374151;line-height:1.7;">Bonjour ${nom || ''} ! Votre abonnement <strong>${pack}</strong> a bien été renouvelé.</p>
    <p style="color:#374151;line-height:1.7;">Votre programme continue jusqu'au <strong>${dateFin}</strong>. Bonne continuation !</p>
    ${btn(`${config.frontendUrl}/abonnement`, 'Voir mon abonnement')}
    ${signatureHtml}
  `))
}

// ─── 11. Abonnement suspendu ──────────────────────────────────────────────────

export async function sendAbonnementSuspendu(nom: string, email: string, pack: string): Promise<void> {
  await sendEmail(email, `Votre abonnement ${pack} a été suspendu — MIAM DIET`, layout(`
    <h2 style="color:#111827;font-size:22px;margin:0 0 16px;">Abonnement suspendu ⚠️</h2>
    <p style="color:#374151;line-height:1.7;">Bonjour ${nom || ''}, votre abonnement <strong>${pack}</strong> a été temporairement suspendu par notre équipe.</p>
    <p style="color:#374151;line-height:1.7;">Si vous pensez qu'il s'agit d'une erreur ou pour toute question, contactez-nous via WhatsApp.</p>
    <p style="color:#9ca3af;font-size:12px;">Votre programme sera réactivé dès que la situation sera résolue.</p>
    ${signatureHtml}
  `))
}

export async function sendAbonnementReactive(nom: string, email: string, pack: string): Promise<void> {
  await sendEmail(email, `Votre abonnement ${pack} est réactivé — MIAM DIET`, layout(`
    <h2 style="color:#111827;font-size:22px;margin:0 0 16px;">Abonnement réactivé ✅</h2>
    <p style="color:#374151;line-height:1.7;">Bonjour ${nom || ''}, bonne nouvelle : votre abonnement <strong>${pack}</strong> est de nouveau actif.</p>
    <p style="color:#374151;line-height:1.7;">Votre programme reprend là où vous vous étiez arrêté. Bon retour !</p>
    ${btn(`${config.frontendUrl}/dashboard`, 'Accéder à mon espace', '#1f3817')}
    ${signatureHtml}
  `))
}

// ─── 12. Rappel expiration J-3 ────────────────────────────────────────────────

export async function sendRappelExpirationAbonnement(
  nom: string, email: string, pack: string, joursRestants: number
): Promise<void> {
  const pluriel = joursRestants > 1 ? 's' : ''
  await sendEmail(
    email,
    `Votre abonnement ${pack} expire dans ${joursRestants} jour${pluriel} — MIAM DIET`,
    layout(`
      <h2 style="color:#111827;font-size:22px;margin:0 0 16px;">Programme bientôt terminé ⏳</h2>
      <p style="color:#374151;line-height:1.7;">Bonjour ${nom || ''} !</p>
      <div style="background:#fff7ed;border-left:4px solid #F97316;border-radius:4px;padding:14px 16px;margin:20px 0;">
        <p style="margin:0;color:#c2410c;font-weight:600;">Votre abonnement <strong>${pack}</strong> expire dans <strong>${joursRestants} jour${pluriel}</strong>.</p>
      </div>
      <p style="color:#374151;line-height:1.7;">Renouvelez maintenant pour ne pas interrompre votre progression et maintenir vos résultats.</p>
      ${btn(`${config.frontendUrl}/abonnement`, 'Renouveler avant expiration', '#F97316')}
      ${signatureHtml}
    `)
  )
}

// ─── 13. Commande annulée ─────────────────────────────────────────────────────

export async function sendCommandeAnnulee(
  nom: string, email: string, commandeId: string, montant: number
): Promise<void> {
  const ref = commandeId.slice(-8).toUpperCase()
  await sendEmail(email, `Commande #${ref} annulée — MIAM DIET`, layout(`
    <h2 style="color:#111827;font-size:22px;margin:0 0 16px;">Commande annulée ❌</h2>
    <p style="color:#374151;line-height:1.7;">Bonjour ${nom || ''}, votre commande <strong>#${ref}</strong> a été annulée.</p>
    <p style="color:#374151;line-height:1.7;">Si un paiement de <strong>${montant.toLocaleString()} FCFA</strong> a été effectué, il vous sera remboursé sous 3–5 jours ouvrés.</p>
    <p style="color:#374151;line-height:1.7;">Pour toute question, contactez notre support via WhatsApp.</p>
    ${signatureHtml}
  `))
}

// ─── 14. Commande livrée ──────────────────────────────────────────────────────

export async function sendCommandeLivree(nom: string, email: string, commandeId: string): Promise<void> {
  const ref = commandeId.slice(-8).toUpperCase()
  await sendEmail(email, `Commande #${ref} livrée — MIAM DIET`, layout(`
    <h2 style="color:#111827;font-size:22px;margin:0 0 16px;">Livraison effectuée 🎉</h2>
    <p style="color:#374151;line-height:1.7;">Bonjour ${nom || ''} ! Votre commande <strong>#${ref}</strong> a bien été livrée. Bon appétit !</p>
    <p style="color:#374151;line-height:1.7;">Nous espérons que vous êtes satisfait(e). N'hésitez pas à laisser un avis sur nos produits — cela aide toute la communauté MIAM DIET.</p>
    ${btn(`${config.frontendUrl}/boutique`, 'Laisser un avis')}
    ${signatureHtml}
  `))
}

// ─── 15. Diagnostic terminé ───────────────────────────────────────────────────

export async function sendDiagnosticTermine(
  nom: string, email: string, profil: string, pack: string
): Promise<void> {
  await sendEmail(email, 'Votre profil nutritionnel est prêt — MIAM DIET', layout(`
    <h2 style="color:#111827;font-size:22px;margin:0 0 16px;">Diagnostic terminé 🥗</h2>
    <p style="color:#374151;line-height:1.7;">Bonjour ${nom || ''} ! Votre diagnostic nutritionnel est terminé.</p>
    <div style="background:#f0fdf4;border-radius:8px;padding:20px;margin:20px 0;text-align:center;">
      <p style="margin:0 0 4px;color:#6b7280;font-size:13px;text-transform:uppercase;letter-spacing:0.05em;">Votre profil</p>
      <p style="margin:0;font-size:24px;font-weight:800;color:#22C55E;">${profil}</p>
    </div>
    <p style="color:#374151;line-height:1.7;">Nous vous recommandons le pack <strong>${pack}</strong>, spécialement conçu pour votre profil.</p>
    ${btn(`${config.frontendUrl}/packs`, 'Découvrir mon pack recommandé')}
    ${signatureHtml}
  `))
}

// ─── 16. Compte bloqué ────────────────────────────────────────────────────────

export async function sendCompteBloque(nom: string, email: string): Promise<void> {
  await sendEmail(email, 'Votre compte MIAM DIET a été suspendu', layout(`
    <h2 style="color:#111827;font-size:22px;margin:0 0 16px;">Compte suspendu 🔒</h2>
    <p style="color:#374151;line-height:1.7;">Bonjour ${nom || ''}, votre compte MIAM DIET a été suspendu suite à une activité inhabituelle détectée par notre équipe.</p>
    <p style="color:#374151;line-height:1.7;">Si vous pensez qu'il s'agit d'une erreur, contactez notre support immédiatement via WhatsApp.</p>
    <p style="color:#9ca3af;font-size:12px;">Si vous n'êtes pas à l'origine de cette action, votre mot de passe a peut-être été compromis.</p>
    ${signatureHtml}
  `))
}

// ─── 17. Mot de passe modifié ─────────────────────────────────────────────────

export async function sendMotDePasseChange(nom: string, email: string): Promise<void> {
  await sendEmail(email, 'Mot de passe modifié — MIAM DIET', layout(`
    <h2 style="color:#111827;font-size:22px;margin:0 0 16px;">Mot de passe mis à jour 🔐</h2>
    <p style="color:#374151;line-height:1.7;">Bonjour ${nom || ''} ! Le mot de passe de votre compte MIAM DIET a bien été modifié.</p>
    <p style="color:#374151;line-height:1.7;">Si vous n'êtes pas à l'origine de cette modification, réinitialisez immédiatement votre mot de passe et contactez notre support.</p>
    ${btn(`${config.frontendUrl}/forgot-password`, 'Réinitialiser d\'urgence', '#F97316')}
    ${signatureHtml}
  `))
}

// ─── 18. Nouveau produit ──────────────────────────────────────────────────────

export async function sendNouveauProduit(
  email: string, nomProduit: string, categorie: string, prix: number
): Promise<void> {
  await sendEmail(email, `Nouveau produit disponible : ${nomProduit} — MIAM DIET`, layout(`
    <h2 style="color:#111827;font-size:22px;margin:0 0 16px;">Nouveau produit en boutique 🛍️</h2>
    <p style="color:#374151;line-height:1.7;">Un nouveau produit vient d'arriver dans notre boutique !</p>
    <div style="background:#fff7ed;border-radius:8px;padding:16px 20px;margin:20px 0;">
      <p style="font-size:18px;font-weight:700;color:#111827;margin:0 0 6px;">${nomProduit}</p>
      <p style="color:#6b7280;margin:0 0 4px;font-size:13px;">Catégorie : ${categorie}</p>
      <p style="color:#F97316;font-weight:700;font-size:16px;margin:0;">${prix.toLocaleString()} FCFA</p>
    </div>
    ${btn(`${config.frontendUrl}/boutique`, 'Voir la boutique', '#F97316')}
    ${signatureHtml}
  `))
}

// ─── 19b. Plan repas généré ───────────────────────────────────────────────────

export async function sendPlanRepasGenere(nom: string, email: string, pack: string): Promise<void> {
  await sendEmail(email, `Votre plan repas ${pack} est prêt — MIAM DIET`, layout(`
    <h2 style="color:#111827;font-size:22px;margin:0 0 16px;">Plan repas disponible 📋</h2>
    <p style="color:#374151;line-height:1.7;">Bonjour ${nom || ''} ! Votre plan repas personnalisé <strong>${pack}</strong> est maintenant disponible dans votre espace MIAM DIET.</p>
    <p style="color:#374151;line-height:1.7;">Retrouvez votre programme complet, vos menus du jour et vos objectifs nutritionnels dans votre tableau de bord.</p>
    ${btn(`${config.frontendUrl}/dashboard`, 'Voir mon plan repas')}
    ${signatureHtml}
  `))
}

// ─── 20. Admin — nouvelle commande ───────────────────────────────────────────

export async function sendCustom(to: string, titre: string, message: string): Promise<void> {
  await sendEmail(to, titre, layout(`
    <h2 style="color:#111827;font-size:20px;margin:0 0 16px;">${titre}</h2>
    <p style="color:#374151;line-height:1.8;white-space:pre-wrap;">${message}</p>
    ${signatureHtml}
  `))
}

export async function sendAdminNouvelleCommande(
  adminEmail: string, commandeId: string, clientNom: string, montant: number, type: string
): Promise<void> {
  const ref = commandeId.slice(-8).toUpperCase()
  await sendEmail(adminEmail, `[ADMIN] Nouvelle commande #${ref} reçue`, layout(`
    <h2 style="color:#111827;font-size:22px;margin:0 0 16px;">Nouvelle commande reçue 📦</h2>
    <p style="color:#374151;line-height:1.7;">Une nouvelle commande vient d'être passée sur MIAM DIET.</p>
    <ul style="background:#f9fafb;padding:16px 16px 16px 32px;border-radius:8px;margin:20px 0;color:#374151;line-height:2;list-style:none;">
      <li><strong>Référence :</strong> #${ref}</li>
      <li><strong>Client :</strong> ${clientNom}</li>
      <li><strong>Type :</strong> ${type}</li>
      <li><strong>Montant :</strong> ${montant.toLocaleString()} FCFA</li>
    </ul>
    ${btn(`${config.frontendUrl}/admin/commandes/${commandeId}`, 'Traiter la commande')}
  `))
}

export async function sendContactConfirmation(
  prenom: string, email: string, sujet: string, message: string
): Promise<void> {
  await sendEmail(email, `Votre message a bien été reçu — MIAM DIET`, layout(`
    <h2 style="color:#111827;font-size:22px;margin:0 0 16px;">Bonjour ${prenom} 👋</h2>
    <p style="color:#374151;line-height:1.7;">Nous avons bien reçu votre message concernant <strong>${sujet}</strong>.</p>
    <p style="color:#374151;line-height:1.7;">Notre équipe vous répondra dans les meilleurs délais, généralement sous 24h (lun–sam).</p>
    <div style="background:#f0f7ed;border-left:4px solid #1f3817;border-radius:4px;padding:14px 16px;margin:20px 0;color:#374151;font-size:14px;font-style:italic;">
      ${message.replace(/\n/g, '<br>')}
    </div>
    <p style="color:#9ca3af;font-size:12px;">Si vous n'avez pas envoyé ce message, ignorez cet email.</p>
    ${signatureHtml}
  `))
}

const PROFIL_EMAIL_LABELS: Record<string, string> = {
  MINCEUR: 'Minceur', SANTE: 'Santé', RE_EQUILIBRAGE: 'Rééquilibrage',
  PRATICITE: 'Praticité', MOTIVATION: 'Motivation', APPRENTISSAGE: 'Apprentissage',
}

const PROFIL_EMAIL_RECS: Record<string, string> = {
  MINCEUR: "nos produits minceur (vinaigre d'ail, infusion bio, jus sans sucre) et nos repas adaptés",
  SANTE: 'nos produits santé (fonio, farine patate douce, infusion bio, jus sans sucre)',
  RE_EQUILIBRAGE: 'nos produits rééquilibrage (fonio, épices, vinaigrettes)',
  PRATICITE: 'nos solutions pratiques (jus pressés, yaourts, salades de fruits)',
  MOTIVATION: 'nos produits bien-être (café baobab bio, miel naturel, infusion bio)',
  APPRENTISSAGE: 'nos produits découverte (épices, vinaigrettes)',
}

function timeGreeting(): string {
  const h = new Date().getHours()
  return h >= 6 && h < 18 ? 'Bonjour' : 'Bonsoir'
}

export async function sendDiagnosticFollowUp(
  nom: string, email: string, profil: string
): Promise<void> {
  const label = PROFIL_EMAIL_LABELS[profil] ?? profil
  const recs  = PROFIL_EMAIL_RECS[profil] ?? 'nos produits et repas adaptés à vos besoins'
  const greeting = timeGreeting()
  await sendEmail(email, `Suite de votre diagnostic MIAM DIET — Votre profil ${label}`, layout(`
    <h2 style="color:#111827;font-size:22px;margin:0 0 16px;">${greeting} ${nom || ''} !</h2>
    <p style="color:#374151;line-height:1.8;">Suite à votre diagnostic nutritionnel, nous avons identifié que le profil <strong>${label}</strong> vous correspond.</p>
    <div style="background:#f0fdf4;border-radius:10px;padding:20px;margin:20px 0;text-align:center;">
      <p style="margin:0 0 4px;color:#6b7280;font-size:11px;text-transform:uppercase;letter-spacing:0.08em;">Votre profil nutritionnel</p>
      <p style="margin:0;font-size:26px;font-weight:800;color:#22C55E;">${label}</p>
    </div>
    <p style="color:#374151;line-height:1.8;">Nous vous recommandons <strong>${recs}</strong>.</p>
    <p style="color:#374151;line-height:1.8;">Pour en savoir plus, répondez à cet email ou contactez-nous par WhatsApp. Notre équipe est là pour vous accompagner dans votre démarche nutritionnelle.</p>
    <div style="text-align:center;margin:28px 0;">
      <a href="${config.frontendUrl}/packs" style="display:inline-block;background:#ff6b4a;color:#ffffff;padding:14px 36px;border-radius:999px;text-decoration:none;font-weight:700;font-size:15px;">
        Découvrir nos programmes →
      </a>
    </div>
    <p style="color:#9ca3af;font-size:12px;text-align:center;">
      Ou contactez-nous sur WhatsApp au +226 75 23 67 18
    </p>
    ${signatureHtml}
  `))
}

export async function sendDiagnosticFollowUpSms(
  nom: string, telephone: string, profil: string
): Promise<void> {
  const label = PROFIL_EMAIL_LABELS[profil] ?? profil
  const recs  = PROFIL_EMAIL_RECS[profil] ?? 'nos produits et repas adaptés à vos besoins'
  const greeting = timeGreeting()
  const message = `${greeting} ${nom},\n\nSuite à votre diagnostic nutritionnel, nous avons identifié que le profil ${label} vous correspond. Nous vous recommandons ${recs}.\n\nN'hésitez pas à nous contacter pour toute question !\n\nL'équipe MIAM DIET`
  const { sendWhatsAppMessage } = await import('../../modules/whatsapp/whatsapp.client')
  await sendWhatsAppMessage(telephone, message)
}

export async function sendNewsletterEmail(
  to: string, nom: string | undefined, sujet: string, contenuHtml: string, token: string
): Promise<void> {
  const prenom = nom ?? 'Cher abonné'
  const unsubscribeUrl = `${config.frontendUrl}/newsletter/desabonnement?token=${token}`
  const html = layout(`
    <p style="color:#374151;font-size:16px;margin:0 0 16px;">Bonjour ${prenom},</p>
    ${contenuHtml}
    <p style="color:#9ca3af;font-size:12px;text-align:center;margin-top:20px;">
      Vous recevez cet email car vous êtes abonné à la newsletter MIAM DIET.
    </p>
  `, unsubscribeUrl)
  await sendEmail(to, sujet, html)
}
