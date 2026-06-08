import { prisma } from '../../shared/config/database'

export interface ExportFilters {
  from?: string
  to?: string
  ids?: string[]
}

function dateFilter(filters?: ExportFilters): Record<string, unknown> {
  if (!filters?.from && !filters?.to) return {}
  const result: Record<string, unknown> = {}
  const createdAt: Record<string, Date> = {}
  if (filters.from) createdAt.gte = new Date(filters.from)
  if (filters.to) createdAt.lte = new Date(filters.to)
  if (Object.keys(createdAt).length > 0) result.createdAt = createdAt
  return result
}

function idFilter(filters?: ExportFilters): Record<string, unknown> {
  if (!filters?.ids || filters.ids.length === 0) return {}
  return { id: { in: filters.ids } }
}

function mergeFilters(...filters: Record<string, unknown>[]): Record<string, unknown> {
  return Object.assign({}, ...filters)
}

// ── Catalogue ─────────────────────────────────────────────────────

export async function exportProduits(filters?: ExportFilters) {
  const where = mergeFilters(dateFilter(filters), idFilter(filters))
  const items = await prisma.produit.findMany({
    where,
    select: {
      id: true, nom: true, description: true, categorie: true,
      tags: true, prix: true, prixPromo: true, stock: true,
      disponible: true, createdAt: true,
    },
    orderBy: { createdAt: 'desc' },
  })
  return items.map(i => ({ ...i, categorie: i.categorie, tags: i.tags.join(', ') }))
}

export async function exportMenus(filters?: ExportFilters) {
  const where = mergeFilters(dateFilter(filters), idFilter(filters))
  return prisma.menu.findMany({
    where,
    select: {
      id: true, nom: true, description: true, categorie: true,
      prix: true, disponible: true, isSpecial: true, createdAt: true,
    },
    orderBy: { createdAt: 'desc' },
  })
}

export async function exportRecettes(filters?: ExportFilters) {
  const where = mergeFilters(dateFilter(filters), idFilter(filters))
  return prisma.recette.findMany({
    where,
    select: {
      id: true, titre: true, slug: true, typeRepas: true,
      difficulte: true, statut: true, isFeatured: true,
      tempsPrepa: true, tempsCuisson: true, portions: true,
      tags: true, createdAt: true,
    },
    orderBy: { createdAt: 'desc' },
  })
}

export async function exportIngredients(filters?: ExportFilters) {
  const where = idFilter(filters)
  return prisma.ingredient.findMany({
    where,
    select: {
      id: true, nom: true, slug: true, categorie: true,
      uniteParDefaut: true, kcal_100g: true, proteines_100g: true,
      glucides_100g: true, lipides_100g: true, fibres_100g: true, isLocal: true,
    },
    orderBy: { nom: 'asc' },
  })
}

// ── Clients ───────────────────────────────────────────────────────

export async function exportUtilisateurs(filters?: ExportFilters) {
  const where = mergeFilters({ deletedAt: null, ...dateFilter(filters) }, idFilter(filters))
  const items = await prisma.user.findMany({
    where,
    select: {
      id: true, nom: true, email: true, telephone: true,
      bloque: true, createdAt: true,
      Role: { select: { nom: true } },
      ProfilNutritionnel: { select: { profil: true } },
      _count: { select: { Commande: true, Abonnement: true } },
    },
    orderBy: { createdAt: 'desc' },
  })
  return items.map(u => ({
    id: u.id, nom: u.nom, email: u.email, telephone: u.telephone,
    role: u.Role?.nom ?? 'UTILISATEUR',
    profil: u.ProfilNutritionnel?.profil ?? null,
    bloque: u.bloque, commandes: u._count.Commande,
    abonnements: u._count.Abonnement, createdAt: u.createdAt,
  }))
}

export async function exportProfils(filters?: ExportFilters) {
  const where = dateFilter(filters)
  return prisma.profilNutritionnel.findMany({
    where,
    select: {
      id: true, userId: true, profil: true, objectif: true,
      pathologie: true, pathologiesCibles: true, tempsCuisine: true,
      taille: true, createdAt: true,
    },
    orderBy: { createdAt: 'desc' },
  })
}

export async function exportPoids(filters?: ExportFilters) {
  const where = dateFilter(filters)
  const items = await prisma.poids.findMany({
    where,
    select: { id: true, userId: true, valeur: true, date: true, createdAt: true },
    orderBy: { date: 'desc' },
  })
  return items
}

export async function exportAbonnements(filters?: ExportFilters) {
  const where = mergeFilters(dateFilter(filters), idFilter(filters))
  const items = await prisma.abonnement.findMany({
    where,
    select: {
      id: true, userId: true, mode: true, statut: true,
      dateDebut: true, dateFin: true, joursRestants: true,
      autoRenouvellement: true, createdAt: true,
      User: { select: { nom: true, email: true } },
      Programme: { select: { nom: true } },
      formule: { select: { nom: true, duree: true, prix: true } },
    },
    orderBy: { createdAt: 'desc' },
  })
  return items.map(a => ({
    id: a.id, userId: a.userId,
    client: a.User?.nom ?? '', email: a.User?.email ?? '',
    programme: a.Programme?.nom ?? '',
    formule: a.formule?.nom ?? '', duree: a.formule?.duree ?? 0,
    prix: a.formule?.prix ?? 0,
    mode: a.mode, statut: a.statut, dateDebut: a.dateDebut,
    dateFin: a.dateFin, joursRestants: a.joursRestants,
    autoRenouvellement: a.autoRenouvellement, createdAt: a.createdAt,
  }))
}

export async function exportPlanRepas(filters?: ExportFilters) {
  const where = dateFilter(filters)
  const items = await prisma.planRepas.findMany({
    where,
    select: {
      id: true, abonnementId: true, jour: true, categorie: true,
      valide: true, createdAt: true,
      Menu: { select: { nom: true } },
      menuOriginalId: true,
    },
    orderBy: [{ abonnementId: 'asc' }, { jour: 'asc' }],
  })
  return items.map(p => ({
    id: p.id, abonnementId: p.abonnementId, jour: p.jour,
    categorie: p.categorie, menu: p.Menu?.nom ?? '',
    valide: p.valide, menuOriginalId: p.menuOriginalId,
    createdAt: p.createdAt,
  }))
}

// ── Commandes ─────────────────────────────────────────────────────

export async function exportCommandes(filters?: ExportFilters) {
  const where = mergeFilters(dateFilter(filters), idFilter(filters))
  const items = await prisma.commande.findMany({
    where,
    select: {
      id: true, numeroFacture: true, type: true, statut: true,
      montant: true, modePaiement: true, notes: true, createdAt: true,
      User: { select: { nom: true, email: true } },
    },
    orderBy: { createdAt: 'desc' },
  })
  return items.map(c => ({
    id: c.id, facture: c.numeroFacture ?? '',
    client: c.User?.nom ?? c.User?.email ?? 'Invité',
    type: c.type, statut: c.statut,
    montant: c.montant, paiement: c.modePaiement ?? '',
    notes: c.notes ?? '', date: c.createdAt,
  }))
}

export async function exportAvis(filters?: ExportFilters) {
  const where = mergeFilters(dateFilter(filters), idFilter(filters))
  const items = await prisma.avis.findMany({
    where,
    select: {
      id: true, userId: true, produitId: true, note: true,
      titre: true, commentaire: true, verifie: true, createdAt: true,
      User: { select: { nom: true } },
      Produit: { select: { nom: true } },
    },
    orderBy: { createdAt: 'desc' },
  })
  return items.map(a => ({
    id: a.id, utilisateur: a.User?.nom ?? '', produit: a.Produit.nom,
    note: a.note, titre: a.titre ?? '', commentaire: a.commentaire ?? '',
    verifie: a.verifie, date: a.createdAt,
  }))
}

export async function exportFacture(commandeId: string) {
  const commande = await prisma.commande.findUnique({
    where: { id: commandeId },
    select: {
      id: true, numeroFacture: true, montant: true, items: true,
      createdAt: true, userId: true,
      User: { select: { nom: true, email: true, telephone: true } },
    },
  })
  if (!commande) throw new Error('NOT_FOUND')

  return {
    id: commande.id,
    numeroFacture: commande.numeroFacture ?? `FACT-${commande.id.slice(0, 8)}`,
    montant: commande.montant,
    createdAt: commande.createdAt,
    User: commande.User ?? null,
    items: (commande.items as Array<{ nom?: string; quantite?: number; prix?: number }> ?? [])
      .map(i => ({ nom: i.nom ?? 'Article', quantite: i.quantite ?? 1, prix: i.prix ?? 0 })),
  }
}

// ── Marketing ─────────────────────────────────────────────────────

export async function exportLeads(filters?: ExportFilters) {
  const where = dateFilter(filters)
  return prisma.lead.findMany({
    where,
    select: {
      id: true, profil: true, objectif: true, pathologie: true,
      contact: true, createdAt: true,
    },
    orderBy: { createdAt: 'desc' },
  })
}

export async function exportNewsletter(filters?: ExportFilters) {
  const where = dateFilter(filters)
  return prisma.newsletterSubscriber.findMany({
    where,
    select: {
      id: true, email: true, nom: true, actif: true,
      source: true, createdAt: true,
    },
    orderBy: { createdAt: 'desc' },
  })
}

export async function exportTemoignages(filters?: ExportFilters) {
  const where = dateFilter(filters)
  return prisma.temoignage.findMany({
    where,
    select: { id: true, texte: true, actif: true, createdAt: true },
    orderBy: { createdAt: 'desc' },
  })
}

export async function exportArticles(filters?: ExportFilters) {
  const where = mergeFilters(dateFilter(filters), idFilter(filters))
  const items = await prisma.article.findMany({
    where,
    select: {
      id: true, titre: true, slug: true, extrait: true,
      publie: true, createdAt: true,
      User: { select: { nom: true } },
    },
    orderBy: { createdAt: 'desc' },
  })
  return items.map(a => ({
    id: a.id, titre: a.titre, slug: a.slug, extrait: a.extrait ?? '',
    auteur: a.User?.nom ?? '', publie: a.publie, date: a.createdAt,
  }))
}

// ── Configuration ─────────────────────────────────────────────────

export async function exportProgrammes(filters?: ExportFilters) {
  const where = dateFilter(filters)
  const items = await prisma.programme.findMany({
    where,
    select: {
      id: true, slug: true, nom: true, tagline: true,
      description: true, consultationRequise: true, actif: true,
      _count: { select: { formules: true, Abonnements: true } },
      createdAt: true,
    },
    orderBy: { createdAt: 'desc' },
  })
  return items.map(p => ({
    id: p.id, slug: p.slug, nom: p.nom, tagline: p.tagline ?? '',
    consultationRequise: p.consultationRequise, actif: p.actif,
    nbFormules: p._count.formules, nbAbonnements: p._count.Abonnements,
    date: p.createdAt,
  }))
}

export async function exportFormules(filters?: ExportFilters) {
  const where = dateFilter(filters)
  const items = await prisma.programmeFormule.findMany({
    where,
    select: {
      id: true, nom: true, description: true, duree: true, prix: true,
      repasInclus: true, categoriesRepas: true, typeLivraison: true,
      actif: true, createdAt: true,
      programme: { select: { nom: true } },
    },
    orderBy: { createdAt: 'desc' },
  })
  return items.map(f => ({
    id: f.id, programme: f.programme.nom, nom: f.nom,
    duree: f.duree, prix: f.prix, repasInclus: f.repasInclus ?? 0,
    categories: f.categoriesRepas.join(', '), livraison: f.typeLivraison ?? '',
    actif: f.actif, date: f.createdAt,
  }))
}

export async function exportRoles(filters?: ExportFilters) {
  const where = dateFilter(filters)
  const items = await prisma.role.findMany({
    where,
    select: {
      id: true, nom: true, description: true, isSystem: true,
      couleur: true, permissions: true, createdAt: true,
      _count: { select: { User: true } },
    },
    orderBy: { nom: 'asc' },
  })
  return items.map(r => ({
    id: r.id, nom: r.nom, description: r.description ?? '',
    permissions: r.permissions.join(', '), isSystem: r.isSystem,
    couleur: r.couleur, nbUtilisateurs: r._count.User, date: r.createdAt,
  }))
}

export async function exportNotifications(filters?: ExportFilters) {
  const where = dateFilter(filters)
  return prisma.notification.findMany({
    where,
    select: {
      id: true, userId: true, type: true, categorie: true,
      titre: true, message: true, lu: true, createdAt: true,
    },
    orderBy: { createdAt: 'desc' },
  })
}

// ── Contenu ───────────────────────────────────────────────────────

export async function exportGalerie(filters?: ExportFilters) {
  const where = dateFilter(filters)
  const items = await prisma.galerieBanner.findMany({
    where,
    select: {
      id: true, titre: true, description: true, actif: true,
      dateEvenement: true, lieu: true, createdAt: true,
      _count: { select: { medias: true } },
    },
    orderBy: { createdAt: 'desc' },
  })
  return items.map(g => ({
    id: g.id, titre: g.titre, description: g.description ?? '',
    actif: g.actif, dateEvenement: g.dateEvenement ?? null,
    lieu: g.lieu ?? '', nbMedias: g._count.medias, date: g.createdAt,
  }))
}

export async function exportMenuDuJour(filters?: ExportFilters) {
  const where = dateFilter(filters)
  const items = await prisma.menuDuJourAdmin.findMany({
    where,
    select: {
      id: true, date: true, categorie: true,
      Menu: { select: { nom: true } },
      createdAt: true,
    },
    orderBy: [{ date: 'desc' }, { categorie: 'asc' }],
  })
  return items.map(m => ({
    id: m.id, date: m.date, categorie: m.categorie,
    menu: m.Menu?.nom ?? '', createdAt: m.createdAt,
  }))
}

export async function exportDiagnosticRapide(filters?: ExportFilters) {
  const where = dateFilter(filters)
  return prisma.diagnosticRapide.findMany({
    where,
    orderBy: { createdAt: 'desc' },
  })
}

// ── Global export helpers ─────────────────────────────────────────

export const ALL_EXPORT_FUNCTIONS: Record<string, (filters?: ExportFilters) => Promise<unknown[]>> = {
  produits: exportProduits,
  menus: exportMenus,
  recettes: exportRecettes,
  ingredients: exportIngredients,
  utilisateurs: exportUtilisateurs,
  profils: exportProfils,
  poids: exportPoids,
  abonnements: exportAbonnements,
  planrepas: exportPlanRepas,
  commandes: exportCommandes,
  avis: exportAvis,
  leads: exportLeads,
  newsletter: exportNewsletter,
  temoignages: exportTemoignages,
  articles: exportArticles,
  programmes: exportProgrammes,
  formules: exportFormules,
  roles: exportRoles,
  notifications: exportNotifications,
  galerie: exportGalerie,
  menudujour: exportMenuDuJour,
  diagnosticrapide: exportDiagnosticRapide,
}
