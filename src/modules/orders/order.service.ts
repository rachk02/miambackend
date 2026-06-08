import { prisma } from '../../shared/config/database'
import { OrderStatus, CommandType } from '@prisma/client'
import { config } from '../../shared/config/env'
import { randomBytes } from 'crypto'
import {
  notifierCommandeCreee, notifierCommandeAnnulee,
  notifierCommandeLivree, notifierAdminNouvelleCommande, notifierFacture,
} from '../../shared/services/notification.service'
import { updateStatutCommande as adminUpdateStatut } from '../admin/admin.service'
import { sendWhatsAppMessage, getStatus } from '../whatsapp/whatsapp.client'

const WHATSAPP_NUMERO = config.adminWhatsapp

type ItemCommande = { id: string; quantite: number }

function genererLienWhatsApp(commandeId: string, montant: number, nomClient: string): string {
  const message = encodeURIComponent(
    `Bonjour MIAM DIET! 👋\nJe souhaite payer ma commande #${commandeId}\nMontant: ${montant.toLocaleString()} FCFA\nNom: ${nomClient}`
  )
  return `https://wa.me/${WHATSAPP_NUMERO}?text=${message}`
}

// randomBytes(5) → 10 chars hex → 40 bits → ~1 trillion de combinaisons par jour
function genererNumeroFacture(): string {
  const date = new Date().toISOString().slice(0, 10).replace(/-/g, '')
  const random = randomBytes(5).toString('hex').toUpperCase()
  return `MIAM-${date}-${random}`
}

// Normalise un numéro WhatsApp — format sortie : chiffres uniquement, sans le +
export function normaliserTelephone(numero: string): string {
  const cleaned = numero.trim().replace(/[\s\-().]/g, '')
  if (!/^\+?\d{7,15}$/.test(cleaned)) throw new Error('NUMERO_INVALIDE')
  return cleaned.replace(/^\+/, '')
}

// ─── Création de commande (authentifié ou anonyme) ────────────────────────────

export async function creerCommande(userId: string | null, data: {
  type: CommandType
  items: ItemCommande[]
  menuId?: string
  telephoneInvite?: string
}) {
  // Recalcul du montant côté serveur — le prix client est ignoré
  let montantCalcule = 0

  if (data.type === CommandType.REPAS || data.type === CommandType.MIXTE) {
    if (!data.menuId) throw new Error('MENU_REQUIS')
    const menu = await prisma.menu.findFirst({
      where:  { id: data.menuId, disponible: true },
      select: { prix: true },
    })
    if (!menu) throw new Error('MENU_INTROUVABLE')
    montantCalcule += menu.prix
  }

  if (data.type === CommandType.PRODUIT || data.type === CommandType.MIXTE) {
    if (!data.items.length) throw new Error('ITEMS_VIDES')
    const ids = data.items.map(i => i.id)
    const produits = await prisma.produit.findMany({
      where:  { id: { in: ids }, disponible: true },
      select: { id: true, prix: true, stock: true },
    })
    if (produits.length !== ids.length) throw new Error('PRODUIT_INTROUVABLE')
    for (const item of data.items) {
      const produit = produits.find(p => p.id === item.id)!
      if (produit.stock < item.quantite) throw new Error(`STOCK_INSUFFISANT:${item.id}`)
    }
    montantCalcule += data.items.reduce((sum, item) => {
      const produit = produits.find(p => p.id === item.id)!
      return sum + produit.prix * item.quantite
    },0)
  }

  if (montantCalcule <= 0) throw new Error('MONTANT_INVALIDE')

  const telNormalise = data.telephoneInvite ? normaliserTelephone(data.telephoneInvite) : undefined

  // Retry sur collision P2002 (probabilité ~1/trillion, mais on gère proprement)
  let commandeId: string | undefined
  for (let attempt = 0; attempt < 3; attempt++) {
    const numeroFacture = genererNumeroFacture()
    try {
      // M7 — transaction atomique : création commande + décrémentation stock en un seul write
      const [created] = await prisma.$transaction([
        prisma.commande.create({
          data: {
            userId:          userId ?? undefined,
            telephoneInvite: telNormalise,
            numeroFacture,
            type:            data.type,
            montant:         montantCalcule,
            items:           data.items,
            menuId:          data.menuId,
            statut:          OrderStatus.EN_ATTENTE,
          },
        }),
        ...(data.type === CommandType.PRODUIT || data.type === CommandType.MIXTE
          ? data.items.map(item =>
              prisma.produit.update({
                where: { id: item.id },
                data:  { stock: { decrement: item.quantite } },
              })
            )
          : []),
      ])
      commandeId = created.id
      break
    } catch (err: unknown) {
      const isP2002 = (err as { code?: string }).code === 'P2002'
      if (!isP2002 || attempt === 2) throw err
    }
  }

  if (!commandeId) throw new Error('SERVER_ERROR')

  const commande = await prisma.commande.findUnique({
    where:  { id: commandeId },
    include: { Menu: true, User: { select: { id: true, nom: true, email: true, telephone: true } } },
  })
  if (!commande) throw new Error('SERVER_ERROR')

  if (commande.User) {
    notifierCommandeCreee(
      commande.User.id,
      commande.User.nom ?? '',
      commande.User.email,
      commande.User.telephone,
      commande.id,
      commande.montant
    ).catch(() => null)
    notifierAdminNouvelleCommande(commande.id, commande.User.nom ?? 'Client', commande.montant, data.type).catch(() => null)
  } else if (telNormalise && commande.numeroFacture) {
    if (getStatus() === 'READY') {
      sendWhatsAppMessage(
        telNormalise,
        `🧁 Commande MIAM DIET reçue !\n\nVotre numéro de facture : *${commande.numeroFacture}*\nMontant : ${montantCalcule.toLocaleString()} FCFA\n\nConservez ce numéro — il vous permettra de suivre votre commande sur le site.`
      ).catch(() => null)
    }
    notifierAdminNouvelleCommande(commande.id, `Invité (${telNormalise})`, commande.montant, data.type).catch(() => null)
  }

  return commande
}

// ─── Recherche commande invité (clé : téléphone + numéro de facture) ──────────

export async function rechercherCommandeInvite(telephone: string, numeroFacture: string) {
  const telNormalise = normaliserTelephone(telephone)
  const factureNormalisee = numeroFacture.trim().toUpperCase()

  const commande = await prisma.commande.findFirst({
    where: {
      numeroFacture:   factureNormalisee,
      telephoneInvite: telNormalise,
    },
    include: { Menu: { select: { nom: true, categorie: true, prix: true, image: true } } },
  })

  if (!commande) throw new Error('COMMANDE_INTROUVABLE')
  return commande
}

export async function initierPaiement(commandeId: string, userId: string | null) {
  // M3 — IDOR fix : userId: undefined silently drops the filter; use null explicitly for guests
  const commande = await prisma.commande.findFirst({
    where: { id: commandeId, userId: userId !== null ? userId : null },
  })
  if (!commande) throw new Error('NOT_FOUND')
  if (commande.statut !== OrderStatus.EN_ATTENTE) throw new Error('STATUT_INVALIDE')

  const nomClient = userId
    ? (await prisma.user.findUnique({ where: { id: userId }, select: { nom: true } }))?.nom ?? 'Client'
    : commande.telephoneInvite ?? 'Client'
  const lienWhatsApp = genererLienWhatsApp(commandeId, commande.montant, nomClient)

  return { commandeId, montant: commande.montant, lienWhatsApp }
}

// ─── Annulation ───────────────────────────────────────────────────────────────

export async function annulerCommande(commandeId: string, userId: string) {
  const commande = await prisma.commande.findFirst({
    where:   { id: commandeId, userId },
    include: { User: { select: { nom: true, email: true, telephone: true } } },
  })
  if (!commande) throw new Error('NOT_FOUND')
  const annulables: OrderStatus[] = [OrderStatus.EN_ATTENTE, OrderStatus.EN_PREPARATION]
  if (!annulables.includes(commande.statut)) throw new Error('ANNULATION_IMPOSSIBLE')

  const updated = await prisma.commande.update({
    where: { id: commandeId },
    data:  { statut: OrderStatus.ANNULE },
  })

  if (commande.User) {
    notifierCommandeAnnulee(userId, commande.User.nom ?? '', commande.User.email, commande.User.telephone, commandeId, commande.montant).catch(() => null)
  }
  return updated
}

// ─── Livraison ────────────────────────────────────────────────────────────────

export async function confirmerLivraison(commandeId: string) {
  const commande = await prisma.commande.findUnique({
    where:   { id: commandeId },
    include: { User: { select: { id: true, nom: true, email: true, telephone: true } } },
  })
  if (!commande) throw new Error('NOT_FOUND')
  if (commande.statut !== OrderStatus.EN_PREPARATION) throw new Error('STATUT_INVALIDE')

  const updated = await prisma.commande.update({
    where: { id: commandeId },
    data:  { statut: OrderStatus.LIVRE },
  })

  if (commande.User) {
    notifierCommandeLivree(commande.User.id, commande.User.nom ?? '', commande.User.email, commande.User.telephone, commandeId).catch(() => null)
    const dateStr  = new Date().toLocaleDateString('fr-FR')
    const itemsStr = typeof commande.items === 'object' ? JSON.stringify(commande.items) : String(commande.items)
    notifierFacture(commande.User.id, commande.User.nom ?? '', commande.User.email, commandeId, commande.montant, itemsStr, dateStr).catch(() => null)
  }
  return updated
}

// ─── Lecture ──────────────────────────────────────────────────────────────────

export async function getCommandes(userId: string, page = 1, limit = 10) {
  const cappedLimit = Math.min(limit, 50)
  const skip = (page - 1) * cappedLimit
  const [commandes, total] = await Promise.all([
    prisma.commande.findMany({
      where:   { userId },
      include: { Menu: { select: { nom: true, categorie: true } } },
      orderBy: { createdAt: 'desc' },
      skip,
      take:    cappedLimit,
    }),
    prisma.commande.count({ where: { userId } }),
  ])
  return { commandes, pagination: { page, limit: cappedLimit, total, totalPages: Math.ceil(total / cappedLimit) } }
}

export async function updateStatut(commandeId: string, userId: string, statut: OrderStatus) {
  const commande = await prisma.commande.findFirst({
    where: { id: commandeId, userId },
  })
  if (!commande) throw new Error('NOT_FOUND')
  // Délègue à la machine d'états + notifications du service admin
  return adminUpdateStatut(commandeId, statut)
}

export async function getCommande(commandeId: string, userId: string) {
  const commande = await prisma.commande.findFirst({
    where:   { id: commandeId, userId },
    include: { Menu: { select: { id: true, nom: true, categorie: true, prix: true, image: true } } },
  })
  if (!commande) throw new Error('NOT_FOUND')

  // Résoudre les noms des produits depuis le JSON items
  const rawItems = (commande.items as { id: string; quantite: number }[]) ?? []
  const produitIds = rawItems.map(i => i.id)
  const produits = produitIds.length
    ? await prisma.produit.findMany({
        where:  { id: { in: produitIds } },
        select: { id: true, nom: true, prix: true },
      })
    : []

  const itemsResolved = rawItems.map(i => ({
    ...i,
    produit: produits.find(p => p.id === i.id) ?? null,
  }))

  return { ...commande, itemsResolved }
}
