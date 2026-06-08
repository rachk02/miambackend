import { prisma } from '../config/database'
import { NotifType, AbonnementStatus } from '@prisma/client'
import * as emailService from './email.service'
import { sendWhatsAppMessage, getStatus, sendWhatsAppPDF } from '../../modules/whatsapp/whatsapp.client'
import { generateInvoicePDF, InvoiceItem, InvoiceData } from '../utils/generateInvoicePDF'
import { logInfo, logWarn } from '../utils/logger'
import { config } from '../config/env'

// ─── Helpers internes ─────────────────────────────────────────────────────────

function logNotifAudit(userId: string, canal: 'EMAIL' | 'WHATSAPP' | 'IN_APP', event: string) {
  logInfo('[Notif:audit]', { userId, canal, event, ts: new Date().toISOString() })
}

async function sauvegarderNotif(userId: string, type: NotifType, titre: string, message: string) {
  await prisma.notification.create({ data: { userId, type, titre, message } })
    .then(() => logNotifAudit(userId, 'IN_APP', message.slice(0, 80)))
    .catch(err =>
      logWarn('[DB] Notification non sauvegardée', { userId, message: err instanceof Error ? err.message : String(err) })
    )
}

async function envoyerWhatsApp(numero: string, message: string, userId?: string) {
  if (getStatus() !== 'READY') return
  await sendWhatsAppMessage(numero, message)
    .then(() => { if (userId) logNotifAudit(userId, 'WHATSAPP', message.slice(0, 80)) })
    .catch(err =>
      logWarn('[WhatsApp] Envoi échoué', { message: err instanceof Error ? err.message : String(err) })
    )
}

// Retourne les préférences ou null (null = defaults = tout activé)
// Pattern !==false : if (!prefs?.emailActif !== false) → true quand prefs absent
async function getPrefs(userId: string) {
  return prisma.userPreferences.findUnique({
    where:  { userId },
    select: {
      emailActif: true, whatsappActif: true, inAppActif: true,
      notifCommandes: true, notifAbonnement: true,
      notifRappelRepas: true, notifNouveaux: true,
    },
  })
}

// ─── 1. Inscription — événement sécurité, bypass prefs ───────────────────────

export async function notifierInscription(userId: string, nom: string, email: string) {
  await Promise.allSettled([
    emailService.sendWelcome(nom, email),
    sauvegarderNotif(userId, NotifType.EMAIL, 'Bienvenue !', `Bienvenue ${nom} sur MIAM DIET 🍓`),
  ])
}

// ─── 2. Commande créée ────────────────────────────────────────────────────────

export async function notifierCommandeCreee(
  userId: string, nom: string, email: string,
  telephone: string | null, commandeId: string, montant: number
) {
  const p = await getPrefs(userId)
  if (p?.notifCommandes === false) return

  const tasks: Promise<unknown>[] = []
  if (p?.emailActif !== false)
    tasks.push(emailService.sendCommandeConfirmee(nom, email, commandeId, montant))
  if (p?.whatsappActif !== false && telephone)
    tasks.push(envoyerWhatsApp(telephone,
      `✅ Commande reçue !\nBonjour ${nom}, votre commande #${commandeId.slice(-8).toUpperCase()} de ${montant.toLocaleString()} FCFA a bien été enregistrée.`
    ))
  if (p?.inAppActif !== false)
    tasks.push(sauvegarderNotif(userId, NotifType.IN_APP, 'Commande reçue', `Commande #${commandeId.slice(-8).toUpperCase()} enregistrée.`))
  await Promise.allSettled(tasks)
}

// ─── 3. Paiement confirmé ─────────────────────────────────────────────────────

export async function notifierPaiementConfirme(
  userId: string, nom: string, email: string,
  telephone: string | null, commandeId: string
) {
  const p = await getPrefs(userId)
  if (p?.notifCommandes === false) return

  const tasks: Promise<unknown>[] = []
  if (p?.emailActif !== false)
    tasks.push(emailService.sendPaiementConfirme(nom, email, commandeId))
  if (p?.whatsappActif !== false && telephone)
    tasks.push(envoyerWhatsApp(telephone,
      `💚 Paiement confirmé !\nBonjour ${nom}, le paiement de votre commande #${commandeId.slice(-8).toUpperCase()} a été validé. Votre commande est en préparation.`
    ))
  if (p?.inAppActif !== false)
    tasks.push(sauvegarderNotif(userId, NotifType.IN_APP, 'Paiement confirmé', `Commande #${commandeId.slice(-8).toUpperCase()} payée.`))
  await Promise.allSettled(tasks)
}

// ─── 4. Début livraison ───────────────────────────────────────────────────────

export async function notifierDebutLivraison(
  userId: string, nom: string, telephone: string | null, commandeId: string
) {
  const p = await getPrefs(userId)
  if (p?.notifCommandes === false) return

  const tasks: Promise<unknown>[] = []
  if (p?.whatsappActif !== false && telephone)
    tasks.push(envoyerWhatsApp(telephone,
      `🚚 Livraison en cours !\nBonjour ${nom}, votre commande #${commandeId.slice(-8).toUpperCase()} est en route. Notre livreur vous contactera bientôt.`
    ))
  if (p?.inAppActif !== false)
    tasks.push(sauvegarderNotif(userId, NotifType.IN_APP, 'Livraison en cours', `Commande #${commandeId.slice(-8).toUpperCase()} en route.`))
  await Promise.allSettled(tasks)
}

// ─── 5. Rappel repas ──────────────────────────────────────────────────────────

export async function notifierRappelRepas(userId: string, nom: string, email: string, streak: number) {
  const p = await getPrefs(userId)
  if (p?.notifRappelRepas === false) return

  const msg = streak > 0
    ? `🔥 ${streak} jour${streak > 1 ? 's' : ''} consécutif${streak > 1 ? 's' : ''} — continue comme ça ${nom} !`
    : `🍽️ N'oublie pas de valider ton repas aujourd'hui, ${nom} !`

  const tasks: Promise<unknown>[] = []
  if (p?.emailActif !== false)
    tasks.push(emailService.sendRappelRepas(email, nom, msg))
  if (p?.inAppActif !== false)
    tasks.push(sauvegarderNotif(userId, NotifType.IN_APP, 'Rappel repas', msg))
  await Promise.allSettled(tasks)
}

// ─── 6. Abonnement expiré ─────────────────────────────────────────────────────

export async function notifierAbonnementExpire(
  userId: string, nom: string, email: string,
  telephone: string | null, pack: string
) {
  const p = await getPrefs(userId)
  if (p?.notifAbonnement === false) return

  const tasks: Promise<unknown>[] = []
  if (p?.emailActif !== false)
    tasks.push(emailService.sendAbonnementExpire(nom, email, pack))
  if (p?.whatsappActif !== false && telephone)
    tasks.push(envoyerWhatsApp(telephone,
      `⚠️ Abonnement expiré\nBonjour ${nom}, votre abonnement ${pack} est arrivé à terme. Renouvelez sur l'app MIAM DIET pour continuer votre programme.`
    ))
  if (p?.inAppActif !== false)
    tasks.push(sauvegarderNotif(userId, NotifType.IN_APP, 'Abonnement expiré', `Votre abonnement ${pack} a expiré.`))
  await Promise.allSettled(tasks)
}

// ─── 7. Abonnement souscrit ───────────────────────────────────────────────────

export async function notifierAbonnementSouscrit(
  userId: string, nom: string, email: string,
  telephone: string | null, pack: string, dateDebut: string, dateFin: string, mode: string
) {
  const p = await getPrefs(userId)
  if (p?.notifAbonnement === false) return

  const tasks: Promise<unknown>[] = []
  if (p?.emailActif !== false)
    tasks.push(emailService.sendAbonnementSouscrit(nom, email, pack, dateDebut, dateFin, mode))
  if (p?.whatsappActif !== false && telephone)
    tasks.push(envoyerWhatsApp(telephone,
      `🌟 Programme activé !\nBonjour ${nom}, votre abonnement ${pack} est maintenant actif jusqu'au ${dateFin}. Votre plan repas est prêt dans votre espace.`
    ))
  if (p?.inAppActif !== false)
    tasks.push(sauvegarderNotif(userId, NotifType.IN_APP, 'Programme activé', `Abonnement ${pack} actif jusqu'au ${dateFin}.`))
  await Promise.allSettled(tasks)
}

// ─── 8. Abonnement renouvelé ──────────────────────────────────────────────────

export async function notifierAbonnementRenouvele(
  userId: string, nom: string, email: string,
  telephone: string | null, pack: string, dateFin: string
) {
  const p = await getPrefs(userId)
  if (p?.notifAbonnement === false) return

  const tasks: Promise<unknown>[] = []
  if (p?.emailActif !== false)
    tasks.push(emailService.sendAbonnementRenouvele(nom, email, pack, dateFin))
  if (p?.whatsappActif !== false && telephone)
    tasks.push(envoyerWhatsApp(telephone,
      `✅ Renouvellement confirmé !\nBonjour ${nom}, votre abonnement ${pack} a été renouvelé jusqu'au ${dateFin}.`
    ))
  if (p?.inAppActif !== false)
    tasks.push(sauvegarderNotif(userId, NotifType.IN_APP, 'Abonnement renouvelé', `${pack} renouvelé jusqu'au ${dateFin}.`))
  await Promise.allSettled(tasks)
}

// ─── 9. Abonnement suspendu ───────────────────────────────────────────────────

export async function notifierAbonnementSuspendu(
  userId: string, nom: string, email: string,
  telephone: string | null, pack: string
) {
  const p = await getPrefs(userId)
  if (p?.notifAbonnement === false) return

  const tasks: Promise<unknown>[] = []
  if (p?.emailActif !== false)
    tasks.push(emailService.sendAbonnementSuspendu(nom, email, pack))
  if (p?.whatsappActif !== false && telephone)
    tasks.push(envoyerWhatsApp(telephone,
      `⚠️ Abonnement suspendu\nBonjour ${nom}, votre abonnement ${pack} a été temporairement suspendu. Contactez notre support pour plus d'informations.`
    ))
  if (p?.inAppActif !== false)
    tasks.push(sauvegarderNotif(userId, NotifType.IN_APP, 'Abonnement suspendu', `Votre abonnement ${pack} est suspendu.`))
  await Promise.allSettled(tasks)
}

// ─── 9b. Abonnement réactivé ─────────────────────────────────────────────────

export async function notifierAbonnementReactive(
  userId: string, nom: string, email: string,
  telephone: string | null, pack: string
) {
  const p = await getPrefs(userId)
  if (p?.notifAbonnement === false) return

  const tasks: Promise<unknown>[] = []
  if (p?.emailActif !== false)
    tasks.push(emailService.sendAbonnementReactive(nom, email, pack))
  if (p?.whatsappActif !== false && telephone)
    tasks.push(envoyerWhatsApp(telephone,
      `✅ Abonnement réactivé\nBonjour ${nom}, votre abonnement ${pack} est de nouveau actif. Bon retour chez MIAM DIET !`
    ))
  if (p?.inAppActif !== false)
    tasks.push(sauvegarderNotif(userId, NotifType.IN_APP, 'Abonnement réactivé', `Votre abonnement ${pack} est de nouveau actif.`))
  await Promise.allSettled(tasks)
}

// ─── 10. Rappel expiration J-3 ────────────────────────────────────────────────

export async function notifierRappelExpiration(
  userId: string, nom: string, email: string,
  telephone: string | null, pack: string, joursRestants: number,
  abonnementId: string
) {
  // Re-vérifier que l'abonnement est toujours ACTIF (guard TOCTOU scheduler)
  const abStillActif = await prisma.abonnement.findFirst({
    where:  { id: abonnementId, statut: AbonnementStatus.ACTIF, joursRestants: { lte: 3 } },
    select: { id: true },
  })
  if (!abStillActif) return

  const p = await getPrefs(userId)
  if (p?.notifAbonnement === false) return

  const tasks: Promise<unknown>[] = []
  if (p?.emailActif !== false)
    tasks.push(emailService.sendRappelExpirationAbonnement(nom, email, pack, joursRestants))
  if (p?.whatsappActif !== false && telephone)
    tasks.push(envoyerWhatsApp(telephone,
      `⏳ Abonnement bientôt expiré\nBonjour ${nom}, votre abonnement ${pack} expire dans ${joursRestants} jour${joursRestants > 1 ? 's' : ''}. Renouvelez sur l'app MIAM DIET.`
    ))
  if (p?.inAppActif !== false)
    tasks.push(sauvegarderNotif(userId, NotifType.IN_APP, 'Expiration imminente', `${pack} expire dans ${joursRestants} jour${joursRestants > 1 ? 's' : ''}.`))
  await Promise.allSettled(tasks)
}

// ─── 11. Commande annulée ─────────────────────────────────────────────────────

export async function notifierCommandeAnnulee(
  userId: string, nom: string, email: string,
  telephone: string | null, commandeId: string, montant: number
) {
  const p = await getPrefs(userId)
  if (p?.notifCommandes === false) return

  const tasks: Promise<unknown>[] = []
  if (p?.emailActif !== false)
    tasks.push(emailService.sendCommandeAnnulee(nom, email, commandeId, montant))
  if (p?.whatsappActif !== false && telephone)
    tasks.push(envoyerWhatsApp(telephone,
      `❌ Commande annulée\nBonjour ${nom}, votre commande #${commandeId.slice(-8).toUpperCase()} a été annulée. Remboursement sous 3-5 jours si applicable.`
    ))
  if (p?.inAppActif !== false)
    tasks.push(sauvegarderNotif(userId, NotifType.IN_APP, 'Commande annulée', `Commande #${commandeId.slice(-8).toUpperCase()} annulée.`))
  await Promise.allSettled(tasks)
}

// ─── 12. Commande livrée ──────────────────────────────────────────────────────

export async function notifierCommandeLivree(
  userId: string, nom: string, email: string,
  telephone: string | null, commandeId: string
) {
  const p = await getPrefs(userId)
  if (p?.notifCommandes === false) return

  const tasks: Promise<unknown>[] = []
  if (p?.emailActif !== false)
    tasks.push(emailService.sendCommandeLivree(nom, email, commandeId))
  if (p?.whatsappActif !== false && telephone)
    tasks.push(envoyerWhatsApp(telephone,
      `🎉 Livraison effectuée !\nBonjour ${nom}, votre commande #${commandeId.slice(-8).toUpperCase()} a été livrée. Bon appétit et n'oubliez pas de laisser un avis !`
    ))
  if (p?.inAppActif !== false)
    tasks.push(sauvegarderNotif(userId, NotifType.IN_APP, 'Commande livrée', `Commande #${commandeId.slice(-8).toUpperCase()} livrée.`))
  await Promise.allSettled(tasks)
}

// ─── 13. Diagnostic terminé ───────────────────────────────────────────────────

export async function notifierDiagnosticTermine(
  userId: string, nom: string, email: string,
  telephone: string | null, profil: string, pack: string
) {
  const p = await getPrefs(userId)

  const tasks: Promise<unknown>[] = []
  if (p?.emailActif !== false)
    tasks.push(emailService.sendDiagnosticTermine(nom, email, profil, pack))
  if (p?.whatsappActif !== false && telephone)
    tasks.push(envoyerWhatsApp(telephone,
      `🥗 Diagnostic terminé !\nBonjour ${nom}, votre profil nutritionnel est : ${profil}. Nous vous recommandons le pack ${pack}. Consultez votre espace pour votre programme personnalisé.`
    ))
  if (p?.inAppActif !== false)
    tasks.push(sauvegarderNotif(userId, NotifType.IN_APP, 'Diagnostic terminé', `Profil : ${profil} — Pack recommandé : ${pack}.`))
  await Promise.allSettled(tasks)
}

// ─── 14. Compte bloqué — sécurité, bypass prefs ──────────────────────────────

export async function notifierCompteBloque(
  userId: string, nom: string, email: string, telephone: string | null
) {
  await Promise.allSettled([
    emailService.sendCompteBloque(nom, email),
    telephone ? envoyerWhatsApp(telephone,
      `🔒 Compte suspendu\nBonjour ${nom}, votre compte MIAM DIET a été suspendu. Contactez notre support pour régulariser votre situation.`
    ) : Promise.resolve(),
    sauvegarderNotif(userId, NotifType.IN_APP, 'Compte suspendu', "Votre compte a été suspendu par l'administration."),
  ])
}

// ─── 15. Mot de passe changé — sécurité, bypass prefs ────────────────────────

export async function notifierMotDePasseChange(userId: string, nom: string, email: string) {
  await Promise.allSettled([
    emailService.sendMotDePasseChange(nom, email),
    sauvegarderNotif(userId, NotifType.IN_APP, 'Mot de passe modifié', 'Votre mot de passe a été mis à jour.'),
  ])
}

// ─── 17. Facture ──────────────────────────────────────────────────────────────

async function buildInvoiceData(
  commandeId: string, montant: number, items: string, date: string,
  clientNom?: string | null, clientTelephone?: string | null
): Promise<InvoiceData> {
  let parsedItems: InvoiceItem[] = []
  try {
    const arr = JSON.parse(items)
    if (Array.isArray(arr)) {
      parsedItems = arr.map(i => ({
        name: String(i.name || 'Article'),
        quantity: Number(i.quantity) || 1,
        unitPrice: Number(i.price) || 0,
      }))
    }
  } catch { /* ignore */ }
  return {
    numeroFacture: commandeId,
    date: new Date(date),
    items: parsedItems,
    total: montant,
    clientNom,
    clientTelephone,
  }
}

export async function notifierFacture(
  userId: string, nom: string, email: string,
  commandeId: string, montant: number, items: string, date: string
) {
  const p = await getPrefs(userId)

  const tasks: Promise<unknown>[] = []
  if (p?.emailActif !== false) {
    const invoiceData = await buildInvoiceData(commandeId, montant, items, date, nom)
    const pdfBuffer = await generateInvoicePDF(invoiceData)
    tasks.push(emailService.sendFacture(nom, email, commandeId, montant, items, date, pdfBuffer))
  }
  if (p?.whatsappActif !== false) {
    const user = await prisma.user.findUnique({ where: { id: userId }, select: { telephone: true } })
    if (user?.telephone) {
      const invoiceData = await buildInvoiceData(commandeId, montant, items, date, nom)
      const pdfBuffer = await generateInvoicePDF(invoiceData)
      const filename = `facture-${commandeId.slice(-8).toUpperCase()}.pdf`
      tasks.push(sendWhatsAppPDF(user.telephone, pdfBuffer, filename).catch(err =>
        logWarn('[WhatsApp] Échec envoi PDF', { message: err instanceof Error ? err.message : String(err) })
      ))
    }
  }
  if (p?.inAppActif !== false)
    tasks.push(sauvegarderNotif(userId, NotifType.IN_APP, 'Facture disponible', `Facture #${commandeId.slice(-8).toUpperCase()} — ${montant.toLocaleString()} FCFA.`))
  await Promise.allSettled(tasks)
}

// ─── 18. Plan repas généré ────────────────────────────────────────────────────

export async function notifierPlanRepasGenere(
  userId: string, nom: string, email: string, telephone: string | null, pack: string
) {
  const p = await getPrefs(userId)
  if (p?.notifAbonnement === false) return

  const tasks: Promise<unknown>[] = []
  if (p?.emailActif !== false)
    tasks.push(emailService.sendPlanRepasGenere(nom, email, pack))
  if (p?.whatsappActif !== false && telephone)
    tasks.push(envoyerWhatsApp(telephone,
      `📋 Plan repas prêt !\nBonjour ${nom}, votre plan repas ${pack} personnalisé est disponible dans votre espace MIAM DIET.`
    ))
  if (p?.inAppActif !== false)
    tasks.push(sauvegarderNotif(userId, NotifType.IN_APP, 'Plan repas disponible', `Votre plan repas ${pack} est prêt.`))
  await Promise.allSettled(tasks)
}

// ─── 19. Nouveau produit (broadcast) ─────────────────────────────────────────

export async function notifierNouveauProduit(nomProduit: string, categorie: string, prix: number) {
  const BATCH = 50
  let cursor: string | undefined

  while (true) {
    const users = await prisma.user.findMany({
      where:   { bloque: false, OR: [{ roleId: null }, { Role: { nom: 'UTILISATEUR' } }] },
      select:  { id: true, email: true },
      take:    BATCH,
      ...(cursor ? { skip: 1, cursor: { id: cursor } } : {}),
      orderBy: { id: 'asc' },
    })

    if (users.length === 0) break

    await Promise.allSettled(
      users.map(async u => {
        const p = await getPrefs(u.id)
        if (p?.notifNouveaux === false) return
        return Promise.allSettled([
          p?.emailActif !== false ? emailService.sendNouveauProduit(u.email, nomProduit, categorie, prix) : Promise.resolve(),
          p?.inAppActif !== false ? sauvegarderNotif(u.id, NotifType.IN_APP, 'Nouveau produit', `${nomProduit} est disponible en boutique.`) : Promise.resolve(),
        ])
      })
    )

    if (users.length < BATCH) break
    cursor = users.at(-1)!.id
  }
}

// ─── 19b. Promo activée (broadcast IN_APP uniquement) ────────────────────────

export async function notifierPromoActivee(nomProduit: string, remisePct: number) {
  const BATCH = 50
  let cursor: string | undefined
  while (true) {
    const users = await prisma.user.findMany({
      where:   { bloque: false, OR: [{ roleId: null }, { Role: { nom: 'UTILISATEUR' } }] },
      select:  { id: true },
      take:    BATCH,
      ...(cursor ? { skip: 1, cursor: { id: cursor } } : {}),
      orderBy: { id: 'asc' },
    })
    if (users.length === 0) break
    await Promise.allSettled(
      users.map(u =>
        sauvegarderNotif(u.id, NotifType.IN_APP, 'Promo en cours',
          `🎉 ${remisePct}% de réduction sur ${nomProduit} — offre limitée !`)
      )
    )
    if (users.length < BATCH) break
    cursor = users.at(-1)!.id
  }
}

// ─── 20. Admin — nouvelle commande ───────────────────────────────────────────

export async function notifierAdminNouvelleCommande(
  commandeId: string, clientNom: string, montant: number, type: string
) {
  const admins = await prisma.user.findMany({
    where:  { Role: { nom: 'ADMIN' } },
    select: { email: true },
  })
  await Promise.allSettled(
    admins.map(a => emailService.sendAdminNouvelleCommande(a.email, commandeId, clientNom, montant, type))
  )
}

// ─── 21. Nouveau menu (broadcast) ────────────────────────────────────────────

export async function notifierNouveauMenu(nomMenu: string, categorie: string) {
  const BATCH = 50
  let cursor: string | undefined

  while (true) {
    const users = await prisma.user.findMany({
      where:   { bloque: false, OR: [{ roleId: null }, { Role: { nom: 'UTILISATEUR' } }] },
      select:  { id: true, email: true },
      take:    BATCH,
      ...(cursor ? { skip: 1, cursor: { id: cursor } } : {}),
      orderBy: { id: 'asc' },
    })

    if (users.length === 0) break

    await Promise.allSettled(
      users.map(async u => {
        const p = await getPrefs(u.id)
        if (p?.notifNouveaux === false) return
        return Promise.allSettled([
          p?.emailActif !== false ? emailService.sendNouveauMenu(u.email, nomMenu, categorie) : Promise.resolve(),
          p?.inAppActif !== false ? sauvegarderNotif(u.id, NotifType.IN_APP, 'Nouveau menu', `${nomMenu} est disponible !`) : Promise.resolve(),
        ])
      })
    )

    if (users.length < BATCH) break
    cursor = users.at(-1)!.id
  }
}

// ─── 22. Lead invité — contact laissé après diagnostic ───────────────────────

const PROFIL_LABELS: Record<string, string> = {
  MINCEUR: 'Minceur', RE_EQUILIBRAGE: 'Rééquilibrage', SANTE: 'Santé',
  PRATICITE: 'Praticité', MOTIVATION: 'Motivation', APPRENTISSAGE: 'Apprentissage', MAINTIEN: 'Maintien',
}

export async function notifierLeadContact(contact: string, profil: string) {
  const profilLabel = PROFIL_LABELS[profil] ?? profil
  const isEmail = contact.includes('@')
  const tasks: Promise<unknown>[] = []

  if (isEmail) {
    tasks.push(emailService.sendDiagnosticTermine('', contact, profilLabel, 'DETOX_MINCEUR'))
  } else {
    const numero = contact.replace(/[\s\-.+()]/g, '')
    tasks.push(envoyerWhatsApp(numero,
      `🥗 *Votre diagnostic MIAM DIET est prêt !*\n\nBonjour ! Votre profil nutritionnel : *${profilLabel}*.\n\nNous allons vous contacter très prochainement avec vos recommandations personnalisées.\n\nÀ très vite ! 🌿`
    ))
  }

  tasks.push(envoyerWhatsApp(config.adminWhatsapp,
    `📬 *Nouveau lead diagnostic*\n\nContact : ${contact}\nProfil : ${profilLabel}\n\nÀ contacter 👆`
  ))

  await Promise.allSettled(tasks)
}
