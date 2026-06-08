export type ExportEntityType =
  // Catalogue
  | 'produits' | 'menus' | 'recettes' | 'ingredients'
  // Clients
  | 'utilisateurs' | 'profils' | 'poids' | 'abonnements' | 'planrepas'
  // Commandes
  | 'commandes' | 'avis'
  // Marketing
  | 'leads' | 'newsletter' | 'temoignages' | 'articles'
  // Configuration
  | 'programmes' | 'formules' | 'roles' | 'notifications'
  // Contenu
  | 'galerie' | 'menudujour' | 'diagnosticrapide'

export type ExportFormat = 'csv' | 'json' | 'xlsx' | 'pdf'

export interface ExportOptions {
  format: ExportFormat
  from?: string
  to?: string
  ids?: string[]
  fields?: Record<string, string> // field name → french label mapping
}

export interface ExportCategory {
  name: string
  label: string
  types: { entity: ExportEntityType; label: string; icon: string }[]
}

export const EXPORT_CATEGORIES: ExportCategory[] = [
  {
    name: 'catalogue',
    label: 'Catalogue',
    types: [
      { entity: 'produits', label: 'Produits', icon: '🛒' },
      { entity: 'menus', label: 'Menus', icon: '🍽️' },
      { entity: 'recettes', label: 'Recettes', icon: '📖' },
      { entity: 'ingredients', label: 'Ingrédients', icon: '🥕' },
    ],
  },
  {
    name: 'commandes',
    label: 'Commandes',
    types: [
      { entity: 'commandes', label: 'Commandes', icon: '📦' },
      { entity: 'avis', label: 'Avis clients', icon: '⭐' },
    ],
  },
  {
    name: 'clients',
    label: 'Clients',
    types: [
      { entity: 'utilisateurs', label: 'Utilisateurs', icon: '👥' },
      { entity: 'profils', label: 'Profils nutritionnels', icon: '📊' },
      { entity: 'poids', label: 'Suivi poids', icon: '⚖️' },
      { entity: 'abonnements', label: 'Abonnements', icon: '📋' },
      { entity: 'planrepas', label: 'Plans repas', icon: '📅' },
    ],
  },
  {
    name: 'marketing',
    label: 'Marketing',
    types: [
      { entity: 'leads', label: 'Leads', icon: '🎯' },
      { entity: 'newsletter', label: 'Newsletter', icon: '📧' },
      { entity: 'temoignages', label: 'Témoignages', icon: '💬' },
      { entity: 'articles', label: 'Articles blog', icon: '📝' },
    ],
  },
  {
    name: 'configuration',
    label: 'Configuration',
    types: [
      { entity: 'programmes', label: 'Programmes', icon: '🏆' },
      { entity: 'formules', label: 'Formules', icon: '📄' },
      { entity: 'roles', label: 'Rôles', icon: '🔒' },
      { entity: 'notifications', label: 'Notifications', icon: '🔔' },
    ],
  },
  {
    name: 'contenu',
    label: 'Contenu',
    types: [
      { entity: 'galerie', label: 'Galerie', icon: '🖼️' },
      { entity: 'menudujour', label: 'Menu du jour', icon: '📆' },
      { entity: 'diagnosticrapide', label: 'Diagnostics rapides', icon: '🔍' },
    ],
  },
]

export const ENTITY_FIELD_LABELS: Record<string, Record<string, string>> = {
  produits: {
    id: 'ID', nom: 'Nom', description: 'Description', categorie: 'Catégorie',
    tags: 'Tags', prix: 'Prix (FCFA)', prixPromo: 'Prix promo (FCFA)',
    stock: 'Stock', disponible: 'Disponible', createdAt: 'Créé le',
  },
  menus: {
    id: 'ID', nom: 'Nom', description: 'Description', categorie: 'Catégorie',
    prix: 'Prix (FCFA)', disponible: 'Disponible', isSpecial: 'Spécial',
    createdAt: 'Créé le',
  },
  utilisateurs: {
    id: 'ID', nom: 'Nom', email: 'Email', telephone: 'Téléphone',
    role: 'Rôle', bloque: 'Bloqué', createdAt: 'Inscrit le',
  },
  commandes: {
    id: 'ID', numeroFacture: 'N° Facture', type: 'Type', statut: 'Statut',
    montant: 'Montant (FCFA)', modePaiement: 'Paiement', client: 'Client',
    createdAt: 'Date',
  },
}
