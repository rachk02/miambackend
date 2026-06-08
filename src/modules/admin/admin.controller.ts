import { Request, Response, NextFunction } from 'express'
import { z } from 'zod'
import * as adminService from './admin.service'
import * as blogService from '../blog/blog.service'
import { successResponse, errorResponse } from '../../shared/utils/response'
import { OrderStatus, PaymentMode, CommandType, MealCategory, ProductCategory, AbonnementStatus, RecipeMealType, RecipeStatus, ModeAbonnement } from '@prisma/client'
import { uploadTemoignage, getTemoignageUploadUrl, uploadRecette, getRecetteUploadUrl } from '../../shared/config/upload'
import { Parser } from 'json2csv'

function qs(val: unknown): string | undefined {
  if (typeof val === 'string') return val
  if (Array.isArray(val) && typeof val[0] === 'string') return val[0]
  return undefined
}

function qn(val: unknown, fallback: number): number {
  const s = qs(val)
  const n = s ? parseInt(s, 10) : NaN
  return isNaN(n) ? fallback : n
}

// ─── Dashboard / Stats // ─── Menus ─────────────────────────────────────────────────────// ─── Menus ─────────────────────────────────────────────────────// ─── Menus ─────────────────────────────────────────────────────// ─── Menus ─────────────────────────────────────────────────────────────

export async function getDashboard(req: Request, res: Response) {
  try { successResponse(res, await adminService.getStatistiques(qn(req.query.jours, 30))) }
  catch { errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR') }
}

export async function getStatistiques(req: Request, res: Response) {
  try { successResponse(res, await adminService.getStatistiques(qn(req.query.jours, 30))) }
  catch { errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR') }
}

// ─── Utilisateurs // ─── Menus ─────────────────────────────────────────────────────// ─── Menus ─────────────────────────────────────────────────────// ─── Menus ─────────────────────────────────────────────────────// ─── Menus ─────────────────────────────────────────────────────// ─── Menus ──────────────────────────────────────────────────────

export async function listerUtilisateurs(req: Request, res: Response) {
  try {
    // Loop 3 — pagination obligatoire (page + limit transmis au service)
    const result = await adminService.listerUtilisateurs({
      profil: qs(req.query.profil),
      bloque: req.query.bloque === 'true' ? true : req.query.bloque === 'false' ? false : undefined,
      page:   qn(req.query.page, 1),
      limit:  qn(req.query.limit, 20),
    })
    successResponse(res, result)
  } catch { errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR') }
}

export async function getUtilisateurDetail(req: Request, res: Response) {
  try {
    successResponse(res, await adminService.getUtilisateurById(String(req.params.id)))
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Utilisateur introuvable', 404, 'NOT_FOUND')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function bloquerUtilisateur(req: Request, res: Response) {
  const parsed = z.object({ bloque: z.boolean() }).safeParse(req.body)
  if (!parsed.success) { errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR'); return }
  try {
    successResponse(res, { user: await adminService.bloquerUtilisateur(String(req.params.id), parsed.data.bloque) })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Utilisateur introuvable', 404, 'NOT_FOUND')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function supprimerUtilisateur(req: Request, res: Response) {
  try {
    await adminService.supprimerUtilisateur(String(req.params.id))
    successResponse(res, { message: 'Utilisateur désactivé' })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Utilisateur introuvable', 404, 'NOT_FOUND')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

const creerUtilisateurSchema = z.object({
  email:     z.string().email(),
  nom:       z.string().min(1).max(100).optional(),
  telephone: z.string().max(20).optional(),
  role:      z.string().optional(),
})

export async function creerUtilisateur(req: Request, res: Response) {
  const parsed = creerUtilisateurSchema.safeParse(req.body)
  if (!parsed.success) { errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR'); return }
  try {
    const user = await adminService.creerUtilisateur(parsed.data)
    successResponse(res, { user }, 201)
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'EMAIL_TAKEN') errorResponse(res, 'Email déjà utilisé', 409, 'EMAIL_TAKEN')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

const modifierUtilisateurSchema = z.object({
  nom:       z.string().min(1).max(100).optional(),
  email:     z.string().email().optional(),
  telephone: z.string().max(20).optional(),
  role:      z.string().optional(),
})

export async function modifierUtilisateur(req: Request, res: Response) {
  const parsed = modifierUtilisateurSchema.safeParse(req.body)
  if (!parsed.success) { errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR'); return }
  try {
    const user = await adminService.modifierUtilisateur(String(req.params.id), parsed.data)
    successResponse(res, user)
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Utilisateur introuvable', 404, 'NOT_FOUND')
    else if (err instanceof Error && err.message === 'EMAIL_TAKEN') errorResponse(res, 'Email déjà utilisé', 409, 'EMAIL_TAKEN')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function envoyerResetLien(req: Request, res: Response) {
  try {
    await adminService.envoyerResetLien(String(req.params.id))
    successResponse(res, { message: 'Lien de réinitialisation envoyé' })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Utilisateur introuvable', 404, 'NOT_FOUND')
    else errorResponse(res, 'Erreur lors de l\'envoi', 500, 'SERVER_ERROR')
  }
}

const changerMdpSchema = z.object({ newPassword: z.string().min(8) })

export async function changerMdpAdmin(req: Request, res: Response) {
  const parsed = changerMdpSchema.safeParse(req.body)
  if (!parsed.success) { errorResponse(res, 'Mot de passe trop court (min 8 caractères)', 400, 'VALIDATION_ERROR'); return }
  try {
    await adminService.changerMdpAdmin(String(req.params.id), parsed.data.newPassword)
    successResponse(res, { message: 'Mot de passe mis à jour' })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Utilisateur introuvable', 404, 'NOT_FOUND')
    else if (err instanceof Error && err.message === 'MDP_TROP_COURT') errorResponse(res, 'Mot de passe trop court', 400, 'VALIDATION_ERROR')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

// ─── Commandes ─────────────────────────────────────────────────────────────────

export async function getCommandeAdmin(req: Request, res: Response) {
  try {
    const commande = await adminService.getCommandeAdmin(String(req.params.id))
    successResponse(res, { commande })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Commande introuvable', 404, 'NOT_FOUND')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function listerCommandesAdmin(req: Request, res: Response) {
  try {
    // Loop 3 — pagination obligatoire
    const result = await adminService.listerCommandesAdmin({
      statut:    qs(req.query.statut),
      dateDebut: qs(req.query.dateDebut),
      dateFin:   qs(req.query.dateFin),
      page:      qn(req.query.page, 1),
      limit:     qn(req.query.limit, 20),
    })
    successResponse(res, result)
  } catch { errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR') }
}

export async function updateStatutCommande(req: Request, res: Response) {
  const parsed = z.object({ statut: z.nativeEnum(OrderStatus) }).safeParse(req.body)
  if (!parsed.success) { errorResponse(res, 'Statut invalide', 400, 'VALIDATION_ERROR'); return }
  try {
    successResponse(res, { commande: await adminService.updateStatutCommande(String(req.params.id), parsed.data.statut) })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Commande introuvable', 404, 'NOT_FOUND')
    else if (err instanceof Error && err.message === 'TRANSITION_INVALIDE') errorResponse(res, 'Transition de statut invalide', 400, 'TRANSITION_INVALIDE')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function updateCommande(req: Request, res: Response) {
  const parsed = z.object({
    statut: z.nativeEnum(OrderStatus).optional(),
    notes: z.string().optional(),
  }).safeParse(req.body)
  
  if (!parsed.success) { errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR'); return }
  try {
    if (parsed.data.statut) {
      // Route via updateStatutCommande pour la machine d'états + notifications
      successResponse(res, { commande: await adminService.updateStatutCommande(String(req.params.id), parsed.data.statut) })
    } else {
      successResponse(res, { commande: await adminService.updateCommande(String(req.params.id), parsed.data) })
    }
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Commande introuvable', 404, 'NOT_FOUND')
    else if (err instanceof Error && err.message === 'TRANSITION_INVALIDE') errorResponse(res, 'Transition de statut non autorisée', 400, 'TRANSITION_INVALIDE')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function creerCommandeManuelle(req: Request, res: Response) {
  const parsed = z.object({
    userId: z.string().optional(),
    telephoneInvite: z.string().optional(),
    items: z.array(z.any()),
    montant: z.number(),
    modePaiement: z.nativeEnum(PaymentMode).optional(),
    statut: z.nativeEnum(OrderStatus).optional(),
    notes: z.string().optional(),
    type: z.nativeEnum(CommandType).optional(),
  }).safeParse(req.body)

  if (!parsed.success) { errorResponse(res, 'Données invalides: ' + JSON.stringify(parsed.error.flatten()), 400, 'VALIDATION_ERROR'); return }
  try {
    successResponse(res, { commande: await adminService.creerCommandeManuelle(parsed.data) })
  } catch { errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR') }
}

export async function exportCommandes(req: Request, res: Response) {
  try {
    const csv = await adminService.exportCommandes({
      statut: qs(req.query.statut),
      dateDebut: qs(req.query.dateDebut),
      dateFin: qs(req.query.dateFin)
    })
    res.header('Content-Type', 'text/csv')
    res.attachment('commandes.csv')
    res.send(csv)
  } catch { errorResponse(res, 'Erreur export', 500, 'SERVER_ERROR') }
}

export async function exportGeneric(req: Request, res: Response) {
  try {
    const type = String(req.params.type)
    const format = qs(req.query.format) ?? 'csv'
    const from = qs(req.query.from)
    const to = qs(req.query.to)
    const data = await adminService.exportGeneric(type, { from, to })
    const filename = `miam-diet-${type}-${new Date().toISOString().split('T')[0]}`
    if (format === 'json') {
      res.setHeader('Content-Type', 'application/json')
      res.setHeader('Content-Disposition', `attachment; filename="${filename}.json"`)
      return res.send(JSON.stringify(data, null, 2))
    }
    const parser = new Parser()
    const csv = parser.parse(data as Record<string, unknown>[])
    res.setHeader('Content-Type', 'text/csv')
    res.setHeader('Content-Disposition', `attachment; filename="${filename}.csv"`)
    return res.send(csv)
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'TYPE_INVALIDE') errorResponse(res, 'Type d\'export invalide', 400, 'TYPE_INVALIDE')
    else errorResponse(res, 'Erreur export', 500, 'SERVER_ERROR')
  }
}

export async function getFichePreparation(req: Request, res: Response) {
  try { successResponse(res, await adminService.getFichePreparation()) }
  catch { errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR') }
}

export async function getFicheJour(req: Request, res: Response) {
  try {
    const date = typeof req.query.date === 'string' ? req.query.date : new Date().toISOString().split('T')[0]
    successResponse(res, await adminService.getFicheJour(date))
  } catch { errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR') }
}

// ─── Menus // ─── Menus ─────────────────────────────────────────────────────// ─── Menus ─────────────────────────────────────────────────────// ─── Menus ─────────────────────────────────────────────────────// ─── Menus ─────────────────────────────────────────────────────────────

export async function getMenuAdmin(req: Request, res: Response) {
  try {
    successResponse(res, { menu: await adminService.getMenuAdmin(String(req.params.id)) })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Menu introuvable', 404, 'NOT_FOUND')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

// ─── Menus ─────────────────────────────────────────────────────

export async function getMenusAdmin(req: Request, res: Response) {
  try {
    const categorie = req.query.categorie as string | undefined
    const disponible = req.query.disponible !== undefined ? req.query.disponible === 'true' : undefined
    const isSpecial  = req.query.isSpecial  !== undefined ? req.query.isSpecial  === 'true' : undefined
    const menus = await adminService.getMenusAdmin({ categorie, disponible, isSpecial })
    successResponse(res, { menus })
  } catch {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function getMenusByCategory(req: Request, res: Response) {
  try {
    const grouped = await adminService.getMenusByCategory()
    successResponse(res, { grouped })
  } catch {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

const menuSchema = z.object({
  nom: z.string().min(2),
  description: z.string().nullable().optional(),
  categorie: z.nativeEnum(MealCategory),
  prix: z.number().int().positive(),
  image: z.string().nullable().optional(),
  contenu: z.any().optional(),
  isSpecial: z.boolean().optional(),
})

const menuUpdateSchema = menuSchema.partial().extend({
  disponible: z.boolean().optional(),
})

export async function creerMenu(req: Request, res: Response) {
  const parsed = menuSchema.safeParse(req.body)
  if (!parsed.success) { errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR'); return }
  try {
    const data = { ...parsed.data, contenu: parsed.data.contenu ?? {} }
    successResponse(res, { menu: await adminService.creerMenu(data as Parameters<typeof adminService.creerMenu>[0]) }, 201)
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'PRIX_INVALIDE') errorResponse(res, 'Le prix doit être supérieur à 0', 400, 'PRIX_INVALIDE')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function updateMenu(req: Request, res: Response) {
  // Loop 6-10 — validation stricte des données de mise à jour (req.body non validé avant)
  const parsed = menuUpdateSchema.safeParse(req.body)
  if (!parsed.success) { errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR'); return }
  try {
    successResponse(res, { menu: await adminService.updateMenu(String(req.params.id), parsed.data) })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Menu introuvable', 404, 'NOT_FOUND')
    else if (err instanceof Error && err.message === 'PRIX_INVALIDE') errorResponse(res, 'Le prix doit être supérieur à 0', 400, 'PRIX_INVALIDE')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function supprimerMenu(req: Request, res: Response) {
  try {
    successResponse(res, { menu: await adminService.supprimerMenu(String(req.params.id)) })
  } catch (err: unknown) {
    // Loop 16-20 — 409 si menu utilisé dans un plan repas actif
    if (err instanceof Error && err.message === 'MENU_UTILISE') errorResponse(res, 'Ce menu est utilisé dans un programme actif', 409, 'MENU_UTILISE')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

// ─── Recettes ──────────────────────────────────────────────────

export async function getRecettesAdmin(req: Request, res: Response) {
  try {
    const typeRepas = req.query.typeRepas as RecipeMealType | undefined
    const statut = req.query.statut as RecipeStatus | undefined
    const search = req.query.search as string | undefined
    const recettes = await adminService.getRecettesAdmin({ typeRepas, statut, search })
    successResponse(res, { recettes })
  } catch {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function getRecetteAdmin(req: Request, res: Response) {
  try {
    const recette = await adminService.getRecetteAdmin(String(req.params.id))
    successResponse(res, { recette })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Recette introuvable', 404, 'NOT_FOUND')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

const recetteSchema = z.object({
  slug: z.string().min(2),
  titre: z.string().min(2),
  sousTitre: z.string().nullable().optional(),
  intro: z.string().nullable().optional(),
  image: z.string().nullable().optional(),
  emoji: z.string().nullable().optional(),
  couleurFond: z.string().nullable().optional(),
  typeRepas: z.nativeEnum(RecipeMealType),
  cuisine: z.string().nullable().optional(),
  portions: z.number().int().positive(),
  tempsPrepa: z.number().int().positive().nullable().optional(),
  tempsCuisson: z.number().int().positive().nullable().optional(),
  totalTemps: z.number().int().positive().nullable().optional(),
  difficulte: z.number().int().min(1).max(5).nullable().optional(),
  coutEstime: z.number().int().positive().nullable().optional(),
  miamScore: z.string().nullable().optional(),
  etapes: z.any().nullable().optional(),
  astuceChef: z.string().nullable().optional(),
  statut: z.nativeEnum(RecipeStatus).optional(),
  isFeatured: z.boolean().optional(),
  tags: z.array(z.string()).optional(),
  ingredients: z.array(z.object({
    ingredientId: z.string(),
    quantite: z.number().nullable().optional(),
    unite: z.string().nullable().optional(),
    note: z.string().nullable().optional(),
    isOptionnel: z.boolean().optional(),
    groupe: z.string().nullable().optional(),
  })).optional(),
  nutrition: z.object({
    kcal_portion: z.number().nullable().optional(),
    proteines: z.number().nullable().optional(),
    glucides: z.number().nullable().optional(),
    lipides: z.number().nullable().optional(),
    fibres: z.number().nullable().optional(),
  }).optional(),
})

export async function creerRecette(req: Request, res: Response) {
  const parsed = recetteSchema.safeParse(req.body)
  if (!parsed.success) { errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR'); return }
  try {
    successResponse(res, { recette: await adminService.creerRecette(parsed.data) }, 201)
  } catch {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function updateRecette(req: Request, res: Response) {
  const parsed = recetteSchema.partial().safeParse(req.body)
  if (!parsed.success) { errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR'); return }
  try {
    successResponse(res, { recette: await adminService.updateRecette(String(req.params.id), parsed.data) })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Recette introuvable', 404, 'NOT_FOUND')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function supprimerRecette(req: Request, res: Response) {
  try {
    successResponse(res, { recette: await adminService.supprimerRecette(String(req.params.id)) })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Recette introuvable', 404, 'NOT_FOUND')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function toggleFeaturedRecette(req: Request, res: Response) {
  try {
    const recette = await adminService.toggleFeaturedRecette(String(req.params.id))
    successResponse(res, { recette: { id: recette.id, isFeatured: recette.isFeatured } })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Recette introuvable', 404, 'NOT_FOUND')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

// ─── Programmes ────────────────────────────────────────────────

export async function listerProgrammes(req: Request, res: Response) {
  try {
    const programmes = await adminService.listerProgrammes()
    successResponse(res, { programmes })
  } catch {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

const programmeSchema = z.object({
  slug: z.string().min(2),
  nom: z.string().min(2),
  tagline: z.string().nullable().optional(),
  description: z.string().nullable().optional(),
  icon: z.string().optional(),
  couleur: z.string().optional(),
  couleurFond: z.string().optional(),
  badge: z.string().nullable().optional(),
  consultationRequise: z.boolean().optional(),
  actif: z.boolean().optional(),
})

export async function creerProgramme(req: Request, res: Response) {
  const parsed = programmeSchema.safeParse(req.body)
  if (!parsed.success) { errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR'); return }
  try {
    // eslint-disable-next-line @typescript-eslint/no-explicit-any
    const programme = await adminService.creerProgramme(parsed.data as any)
    successResponse(res, { programme }, 201)
  } catch {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function updateProgramme(req: Request, res: Response) {
  const parsed = programmeSchema.partial().safeParse(req.body)
  if (!parsed.success) { errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR'); return }
  try {
    const programme = await adminService.updateProgramme(String(req.params.id), parsed.data as Record<string, unknown>)
    successResponse(res, { programme })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Programme introuvable', 404, 'NOT_FOUND')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function supprimerProgramme(req: Request, res: Response) {
  try {
    await adminService.supprimerProgramme(String(req.params.id))
    successResponse(res, { message: 'Programme supprimé' })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Programme introuvable', 404, 'NOT_FOUND')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

// ─── Formules (ProgrammeFormule) ──────────────────────────────────────────────

export async function listerFormules(req: Request, res: Response) {
  try {
    const formules = await adminService.listerFormules(String(req.params.programmeId))
    successResponse(res, { formules })
  } catch {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

const formuleSchema = z.object({
  nom: z.string().min(2),
  description: z.string().nullable().optional(),
  duree: z.number().int().positive(),
  prix: z.number().positive(),
  categoriesRepas: z.array(z.string()).min(1),
  repasInclus: z.number().int().positive().nullable().optional(),
  typeLivraison: z.string().nullable().optional(),
  lienWhatsapp: z.string().nullable().optional(),
  ordre: z.number().int().optional(),
  actif: z.boolean().optional(),
  pathologiesActives: z.boolean().optional(),
  pathologiesCibles: z.array(z.enum(['TOUS', 'DIABETE', 'HYPERTENSION', 'CHOLESTEROL', 'SURPOIDS'])).optional(),
})

export async function getFormule(req: Request, res: Response) {
  try {
    const formule = await adminService.getFormule(String(req.params.id))
    if (!formule) return errorResponse(res, 'Formule introuvable', 404, 'NOT_FOUND')
    successResponse(res, { formule })
  } catch (err: unknown) {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function creerFormule(req: Request, res: Response) {
  const parsed = formuleSchema.safeParse(req.body)
  if (!parsed.success) { errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR'); return }
  try {
    // eslint-disable-next-line @typescript-eslint/no-explicit-any
    const formule = await adminService.creerFormule(String(req.params.programmeId), parsed.data as any)
    successResponse(res, { formule }, 201)
  } catch {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function updateFormule(req: Request, res: Response) {
  const parsed = formuleSchema.partial().safeParse(req.body)
  if (!parsed.success) { errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR'); return }
  try {
    const formule = await adminService.updateFormule(String(req.params.id), parsed.data as Record<string, unknown>)
    successResponse(res, { formule })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Formule introuvable', 404, 'NOT_FOUND')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

const formulePathologiesSchema = z.object({
  pathologiesActives: z.boolean(),
  pathologiesCibles: z.array(z.enum(['TOUS', 'DIABETE', 'HYPERTENSION', 'CHOLESTEROL', 'SURPOIDS'])),
})

export async function updateFormulePathologies(req: Request, res: Response) {
  const parsed = formulePathologiesSchema.safeParse(req.body)
  if (!parsed.success) { errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR'); return }
  try {
    const formule = await adminService.updateFormule(String(req.params.id), parsed.data as Record<string, unknown>)
    successResponse(res, { formule })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Formule introuvable', 404, 'NOT_FOUND')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function supprimerFormule(req: Request, res: Response) {
  try {
    await adminService.supprimerFormule(String(req.params.id))
    successResponse(res, { message: 'Formule supprimée' })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Formule introuvable', 404, 'NOT_FOUND')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

// ─── Témoignages ──────────────────────────────────────────────────────────

const temoignageSchema = z.object({
  texte: z.string().optional(),
  image: z.string().nullable().optional(),
  actif: z.boolean().optional(),
})

export async function listerTemoignagesAdmin(_req: Request, res: Response) {
  try {
    const temoignages = await adminService.listerTemoignagesAdmin()
    successResponse(res, { temoignages })
  } catch {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function creerTemoignage(req: Request, res: Response) {
  const parsed = temoignageSchema.safeParse(req.body)
  if (!parsed.success) { errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR'); return }
  try {
    // eslint-disable-next-line @typescript-eslint/no-explicit-any
    const temoignage = await adminService.creerTemoignageAdmin(parsed.data as any)
    successResponse(res, { temoignage }, 201)
  } catch {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function updateTemoignage(req: Request, res: Response) {
  const parsed = temoignageSchema.partial().safeParse(req.body)
  if (!parsed.success) { errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR'); return }
  try {
    const temoignage = await adminService.updateTemoignageAdmin(String(req.params.id), parsed.data as Record<string, unknown>)
    successResponse(res, { temoignage })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Témoignage introuvable', 404, 'NOT_FOUND')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function supprimerTemoignage(req: Request, res: Response) {
  try {
    await adminService.supprimerTemoignageAdmin(String(req.params.id))
    successResponse(res, { message: 'Témoignage supprimé' })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Témoignage introuvable', 404, 'NOT_FOUND')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export const uploadTemoignageImage = [
  (req: Request, res: Response, next: NextFunction) => {
    uploadTemoignage.single('image')(req, res, (err: unknown) => {
      if (err) {
        if (err instanceof Error) return errorResponse(res, err.message, 400, 'UPLOAD_ERROR')
        return errorResponse(res, 'Erreur lors de l\'upload', 400, 'UPLOAD_ERROR')
      }
      next()
    })
  },
  async (req: Request, res: Response) => {
    const file = req.file
    if (!file) {
      return errorResponse(res, 'Aucun fichier fourni', 400, 'NO_FILE')
    }
    successResponse(res, {
      url: getTemoignageUploadUrl(file.filename),
      filename: file.filename,
    })
  },
]

export const uploadRecetteImage = [
  (req: Request, res: Response, next: NextFunction) => {
    uploadRecette.single('image')(req, res, (err: unknown) => {
      if (err) {
        if (err instanceof Error) return errorResponse(res, err.message, 400, 'UPLOAD_ERROR')
        return errorResponse(res, 'Erreur lors de l\'upload', 400, 'UPLOAD_ERROR')
      }
      next()
    })
  },
  async (req: Request, res: Response) => {
    const file = req.file
    if (!file) {
      return errorResponse(res, 'Aucun fichier fourni', 400, 'NO_FILE')
    }
    successResponse(res, {
      url: getRecetteUploadUrl(file.filename),
      filename: file.filename,
    })
  },
]

// ─── Produits ──────────────────────────────────────────────────────────

export async function getProduitAdmin(req: Request, res: Response) {
  try {
    const produit = await adminService.getProduitAdmin(String(req.params.id))
    successResponse(res, { produit })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Produit introuvable', 404, 'NOT_FOUND')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function listerProduits(req: Request, res: Response) {
  try {
    const q = req.query
    const produits = await adminService.listerProduits({
      categorie:  q.categorie as string | undefined,
      disponible: q.disponible === 'true' ? true : q.disponible === 'false' ? false : undefined,
      stockMax:   q.stockMax ? parseInt(q.stockMax as string) : undefined,
      search:     q.search as string | undefined,
      page:       q.page ? parseInt(q.page as string) : undefined,
      limit:      q.limit ? parseInt(q.limit as string) : undefined,
    })
    successResponse(res, produits)
  } catch { errorResponse(res, 'Erreur serveur', 500) }
}

const produitSchema = z.object({
  nom:                  z.string().min(2),
  description:          z.string().nullable().optional(),
  categorie:            z.nativeEnum(ProductCategory),
  tags:                 z.array(z.string()),
  prix:                 z.number().int().positive(),
  prixPromo:            z.number().int().positive().nullable().optional(),
  image:                z.string().nullable().optional(),
  images:               z.array(z.string()).optional(),
  stock:                z.number().int().min(0),
  disponible:           z.boolean().optional(),
  valeurNutritionnelle: z.record(z.unknown()).nullable().optional(),
  composition:          z.array(z.record(z.unknown())).nullable().optional(),
})

// Loop 6-10 — schema strict partiel pour les mises à jour
const produitUpdateSchema = produitSchema.partial()

export async function creerProduit(req: Request, res: Response) {
  const parsed = produitSchema.safeParse(req.body)
  if (!parsed.success) { errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR'); return }
  try {
    successResponse(res, { produit: await adminService.creerProduit(parsed.data) }, 201)
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'PRIX_INVALIDE') errorResponse(res, 'Le prix doit être supérieur à 0', 400, 'PRIX_INVALIDE')
    else if (err instanceof Error && err.message === 'STOCK_INVALIDE') errorResponse(res, 'Le stock ne peut pas être négatif', 400, 'STOCK_INVALIDE')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function updateProduit(req: Request, res: Response) {
  // Loop 6-10 — validation stricte des données de mise à jour (req.body non validé avant)
  const parsed = produitUpdateSchema.safeParse(req.body)
  if (!parsed.success) { errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR'); return }
  try {
    successResponse(res, { produit: await adminService.updateProduit(String(req.params.id), parsed.data) })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Produit introuvable', 404, 'NOT_FOUND')
    else if (err instanceof Error && err.message === 'PRIX_INVALIDE') errorResponse(res, 'Le prix doit être supérieur à 0', 400, 'PRIX_INVALIDE')
    else if (err instanceof Error && err.message === 'STOCK_INVALIDE') errorResponse(res, 'Le stock ne peut pas être négatif', 400, 'STOCK_INVALIDE')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function supprimerProduit(req: Request, res: Response) {
  try {
    successResponse(res, { produit: await adminService.supprimerProduit(String(req.params.id)) })
  } catch (err: unknown) {
    // Loop 16-20 — 409 si produit dans une commande active
    if (err instanceof Error && err.message === 'PRODUIT_UTILISE') errorResponse(res, 'Ce produit est dans une commande active', 409, 'PRODUIT_UTILISE')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function bulkSupprimerProduits(req: Request, res: Response) {
  const { ids } = req.body
  if (!Array.isArray(ids) || ids.length === 0) {
    return errorResponse(res, 'ids requis (tableau non vide)', 400, 'IDS_REQUIS')
  }
  try {
    successResponse(res, await adminService.bulkSupprimerProduits(ids.map(String)))
  } catch (err: unknown) {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

// ─── Alertes Stock Bas ────────────────────────────────────────────────────────

export async function getProduitsStockFaible(_req: Request, res: Response) {
  try {
    successResponse(res, await adminService.getProduitsStockFaible())
  } catch { errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR') }
}

export async function notifierStocksBas(_req: Request, res: Response) {
  try {
    const result = await adminService.verifierEtNotifierStocksBas()
    successResponse(res, result)
  } catch { errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR') }
}

// ─── Avis // ─── Menus ─────────────────────────────────────────────────────// ─── Menus ─────────────────────────────────────────────────────// ─── Menus ─────────────────────────────────────────────────────// ─── Menus ─────────────────────────────────────────────────────// ─── Menus ──────────────────────────────────────────────────────────────

export async function getAvisAdmin(req: Request, res: Response) {
  try {
    const visibleParam = req.query.visible
    const visible = visibleParam === 'true' ? true : visibleParam === 'false' ? false : undefined
    const items = await adminService.getAvisAdmin({ visible })
    successResponse(res, { items, total: items.length })
  } catch {
    errorResponse(res, 'Erreur récupération avis', 500, 'SERVER_ERROR')
  }
}

export async function updateAvis(req: Request, res: Response) {
  try {
    const avis = await adminService.updateAvisVisibility(String(req.params.id), Boolean(req.body.visible))
    successResponse(res, { avis })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Avis introuvable', 404, 'NOT_FOUND')
    else errorResponse(res, 'Erreur mise à jour avis', 500, 'SERVER_ERROR')
  }
}

export async function supprimerAvis(req: Request, res: Response) {
  try {
    await adminService.supprimerAvis(String(req.params.id))
    successResponse(res, { message: 'Avis supprimé' })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Avis introuvable', 404, 'NOT_FOUND')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

// ─── Flux d'activité // ─── Menus ─────────────────────────────────────────────────────// ─── Menus ─────────────────────────────────────────────────────// ─── Menus ────────────────────────────────────────────────────────────────

export async function getActivityFeed(req: Request, res: Response) {
  const limit = qn(req.query.limit, 20)
  try { successResponse(res, { feed: await adminService.getActivityFeed(limit) }) }
  catch { errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR') }
}

export async function getVentes30j(req: Request, res: Response) {
  try { successResponse(res, await adminService.getVentes30j(qn(req.query.jours, 30))) }
  catch { errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR') }
}

// ─── Statistiques par page // ─── Menus ─────────────────────────────────────────────────────// ─── Menus ─────────────────────────────────────────────────────// ─── Menus ─────────────────────────────────────────────────────────────

export async function getCommandesStats(_req: Request, res: Response) {
  try { successResponse(res, await adminService.getCommandesStats()) }
  catch { errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR') }
}

export async function getUtilisateursStats(_req: Request, res: Response) {
  try { successResponse(res, await adminService.getUtilisateursStats()) }
  catch { errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR') }
}

export async function getLeads(req: Request, res: Response) {
  const page = qn(req.query.page, 1)
  const limit = qn(req.query.limit, 20)
  const sort = qs(req.query.sort)
  try { successResponse(res, await adminService.getLeads(page, limit, sort)) }
  catch { errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR') }
}

export async function getProduitsStats(_req: Request, res: Response) {
  try { successResponse(res, await adminService.getProduitsStats()) }
  catch { errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR') }
}

// ─── Contacter un lead ───────────────────────────────────────────────

const contacterLeadSchema = z.object({
  email: z.boolean().optional(),
  whatsapp: z.boolean().optional(),
})

export async function contacterLead(req: Request, res: Response) {
  const parsed = contacterLeadSchema.safeParse(req.body)
  if (!parsed.success) { errorResponse(res, 'Paramètres invalides (email ou whatsapp requis)', 400, 'VALIDATION_ERROR'); return }
  if (!parsed.data.email && !parsed.data.whatsapp) { errorResponse(res, 'Au moins un canal (email/whatsapp) requis', 400, 'VALIDATION_ERROR'); return }
  try {
    const result = await adminService.contacterLead(String(req.params.id), parsed.data)
    successResponse(res, result)
  } catch (e: unknown) {
    if (e instanceof Error && e.message === 'NOT_FOUND') errorResponse(res, 'Lead introuvable', 404, 'NOT_FOUND')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

// ─── Notifications ───────────────────────────────────────────────────

export async function listerNotificationsAdmin(req: Request, res: Response) {
  try {
    const luRaw = qs(req.query.lu)
    const lu = luRaw === 'true' ? true : luRaw === 'false' ? false : undefined
    const type = qs(req.query.type)
    const result = await adminService.listerNotificationsAdmin(qn(req.query.page, 1), qn(req.query.limit, 30), lu, type)
    successResponse(res, result)
  } catch { errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR') }
}

export async function rechercherUtilisateurs(req: Request, res: Response) {
  const q = qs(req.query.q) ?? ''
  try { successResponse(res, await adminService.rechercherUtilisateurs(q)) }
  catch { errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR') }
}

export async function getTopUtilisateurs(req: Request, res: Response) {
  const limit = qn(req.query.limit, 5)
  try { successResponse(res, await adminService.getTopUtilisateurs(limit)) }
  catch { errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR') }
}

export async function rechercherProduits(req: Request, res: Response) {
  const q = qs(req.query.q) ?? ''
  try { successResponse(res, await adminService.rechercherProduits(q)) }
  catch { errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR') }
}

export async function rechercherMenus(req: Request, res: Response) {
  const q = qs(req.query.q) ?? ''
  try { successResponse(res, await adminService.rechercherMenus(q)) }
  catch { errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR') }
}

const envoyerNotifSchema = z.object({
  userId:    z.string().optional(),
  userIds:   z.array(z.string()).optional(),
  email:     z.string().email().optional(),
  telephone: z.string().optional(),
  titre:     z.string().min(1),
  message:   z.string().min(1),
  type:      z.enum(['EMAIL', 'WHATSAPP', 'IN_APP']).default('IN_APP'),
  categorie: z.string().optional(),
  broadcast: z.boolean().optional(),
})

export async function envoyerNotificationAdmin(req: Request, res: Response) {
  const parsed = envoyerNotifSchema.safeParse(req.body)
  if (!parsed.success) { errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR'); return }
  try {
    const result = await adminService.envoyerNotificationAdmin(parsed.data)
    successResponse(res, result)
  } catch (e: unknown) {
    const err = e as { code?: string }
    const msg = err?.code === 'MISSING_USER'  ? 'Utilisateur requis pour IN_APP'
              : err?.code === 'MISSING_EMAIL' ? 'Email requis'
              : err?.code === 'MISSING_PHONE' ? 'Numéro de téléphone requis'
              : 'Erreur serveur'
    const status = (err?.code ?? '').startsWith('MISSING') ? 400 : 500
    errorResponse(res, msg, status, err?.code ?? 'SERVER_ERROR')
  }
}

export async function marquerNotifLue(req: Request, res: Response) {
  try {
    const result = await adminService.marquerNotifLue(String(req.params.id))
    successResponse(res, result)
  } catch { errorResponse(res, 'Notification introuvable', 404, 'NOT_FOUND') }
}

export async function marquerToutesNotifsLues(req: Request, res: Response) {
  try {
    const result = await adminService.marquerToutesNotifsLues()
    successResponse(res, result)
  } catch { errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR') }
}

export async function supprimerNotification(req: Request, res: Response) {
  try {
    await adminService.supprimerNotification(String(req.params.id))
    successResponse(res, { deleted: true })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Notification introuvable', 404, 'NOT_FOUND')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

// ─── Articles (Blog) ─────────────────────────────────────────────────────────

export async function getArticleAdmin(req: Request, res: Response) {
  try {
    const article = await blogService.getArticleParId(String(req.params.id))
    successResponse(res, { article })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Article introuvable', 404, 'NOT_FOUND')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function listerArticlesAdmin(req: Request, res: Response) {
  try {
    const result = await blogService.listerArticlesAdmin(qn(req.query.page, 1), qn(req.query.limit, 20))
    successResponse(res, result)
  } catch { errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR') }
}

const articleSchema = z.object({
  titre:   z.string().min(2),
  slug:    z.string().min(2).optional(),
  extrait: z.string().nullable().optional(),
  contenu: z.string().optional(),
  image:   z.string().nullable().optional(),
  publie:  z.boolean().optional(),
})

export async function creerArticle(req: Request, res: Response) {
  const parsed = articleSchema.safeParse(req.body)
  if (!parsed.success) { errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR'); return }
  try {
    const userId = (req as Request & { user?: { id: string } }).user?.id ?? ''
    const article = await blogService.creerArticle(userId, parsed.data as Parameters<typeof blogService.creerArticle>[1])
    successResponse(res, { article }, 201)
  } catch { errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR') }
}

export async function updateArticle(req: Request, res: Response) {
  const parsed = articleSchema.partial().safeParse(req.body)
  if (!parsed.success) { errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR'); return }
  try {
    const article = await blogService.updateArticle(String(req.params.id), parsed.data)
    successResponse(res, { article })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Article introuvable', 404, 'NOT_FOUND')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function togglePublierArticle(req: Request, res: Response) {
  try {
    const article = await blogService.togglePublier(String(req.params.id))
    successResponse(res, { article })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Article introuvable', 404, 'NOT_FOUND')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function supprimerArticle(req: Request, res: Response) {
  try {
    await blogService.supprimerArticle(String(req.params.id))
    successResponse(res, { message: 'Article supprimé' })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Article introuvable', 404, 'NOT_FOUND')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

// ─── Article Sources ────────────────────────────────────────────────────────

const articleSourceSchema = z.object({
  url: z.string().url(),
  plateforme: z.enum(['FACEBOOK', 'INSTAGRAM', 'X', 'TIKTOK', 'WHATSAPP_CHANNEL', 'LINKEDIN', 'YOUTUBE', 'MEDIUM', 'AUTRE']),
})

export async function ajouterSourceArticle(req: Request, res: Response) {
  const parsed = articleSourceSchema.safeParse(req.body)
  if (!parsed.success) { errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR'); return }
  try {
    const source = await blogService.ajouterSource(String(req.params.id), parsed.data.url, parsed.data.plateforme)
    successResponse(res, { source }, 201)
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Article introuvable', 404, 'NOT_FOUND')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function supprimerSourceArticle(req: Request, res: Response) {
  try {
    await blogService.supprimerSource(String(req.params.id))
    successResponse(res, { message: 'Source supprimée' })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Source introuvable', 404, 'NOT_FOUND')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

// ─── Abonnements // ─── Menus ─────────────────────────────────────────────────────// ─── Menus ─────────────────────────────────────────────────────// ─── Menus ─────────────────────────────────────────────────────// ─── Menus ─────────────────────────────────────────────────────// ─── Menus ───────────────────────────────────────────────────────

export async function listerAbonnements(req: Request, res: Response) {
  try {
    const result = await adminService.listerAbonnements({
      statut: qs(req.query.statut),
      page:   qn(req.query.page, 1),
      limit:  qn(req.query.limit, 20),
    })
    successResponse(res, result)
  } catch { errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR') }
}

const abonnementSchema = z.object({
  userId: z.string(),
  programmeId: z.string(),
  formuleId: z.string().nullable().optional(),
  mode: z.nativeEnum(ModeAbonnement),
  dateDebut: z.string().datetime().or(z.date()),
  dateFin: z.string().datetime().or(z.date()),
  joursRestants: z.number().int().min(0),
  statut: z.nativeEnum(AbonnementStatus).optional(),
})

export async function creerAbonnement(req: Request, res: Response) {
  const parsed = abonnementSchema.safeParse(req.body)
  if (!parsed.success) { errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR'); return }
  try {
    const ab = await adminService.creerAbonnement({
      userId: parsed.data.userId,
      programmeId: parsed.data.programmeId,
      formuleId: parsed.data.formuleId ?? null,
      mode: parsed.data.mode,
      joursRestants: parsed.data.joursRestants,
      statut: parsed.data.statut,
      dateDebut: new Date(parsed.data.dateDebut as string),
      dateFin: new Date(parsed.data.dateFin as string),
    })
    successResponse(res, { abonnement: ab }, 201)
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'FORMULE_NOT_FOUND') errorResponse(res, 'Formule introuvable', 404, 'FORMULE_NOT_FOUND')
    else if (err instanceof Error && err.message === 'FORMULE_PROGRAMME_MISMATCH') errorResponse(res, 'La formule n\'appartient pas à ce programme', 400, 'FORMULE_PROGRAMME_MISMATCH')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function updateAbonnement(req: Request, res: Response) {
  const parsed = abonnementSchema.partial().safeParse(req.body)
  if (!parsed.success) { errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR'); return }
  try {
    const { dateDebut, dateFin, ...rest } = parsed.data
    const ab = await adminService.updateAbonnement(String(req.params.id), {
      ...rest,
      ...(dateDebut !== undefined ? { dateDebut: new Date(dateDebut as string) } : {}),
      ...(dateFin !== undefined ? { dateFin: new Date(dateFin as string) } : {}),
    })
    successResponse(res, { abonnement: ab })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Abonnement introuvable', 404, 'NOT_FOUND')
    else if (err instanceof Error && err.message === 'FORMULE_NOT_FOUND') errorResponse(res, 'Formule introuvable', 404, 'FORMULE_NOT_FOUND')
    else if (err instanceof Error && err.message === 'FORMULE_PROGRAMME_MISMATCH') errorResponse(res, 'La formule n\'appartient pas à ce programme', 400, 'FORMULE_PROGRAMME_MISMATCH')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

const statutAbonnementSchema = z.object({ statut: z.nativeEnum(AbonnementStatus) })

export async function updateStatutAbonnement(req: Request, res: Response) {
  const parsed = statutAbonnementSchema.safeParse(req.body)
  if (!parsed.success) { errorResponse(res, 'Statut invalide', 400, 'VALIDATION_ERROR'); return }
  try {
    const ab = await adminService.updateStatutAbonnement(String(req.params.id), parsed.data.statut)
    successResponse(res, { abonnement: ab })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Abonnement introuvable', 404, 'NOT_FOUND')
    else if (err instanceof Error && err.message === 'TRANSITION_INVALIDE') errorResponse(res, 'Transition de statut invalide', 400, 'TRANSITION_INVALIDE')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function supprimerAbonnement(req: Request, res: Response) {
  try {
    await adminService.supprimerAbonnement(String(req.params.id))
    successResponse(res, { message: 'Abonnement supprimé' })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'Abonnement introuvable', 404, 'NOT_FOUND')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

// ─── Planning hebdomadaire ─────────────────────────────────────────────────────

export async function getPlanningAdmin(req: Request, res: Response) {
  const today = new Date().toISOString().split('T')[0]
  const dateDebut: string = qs(req.query.dateDebut) ?? today
  const dateFin:   string = qs(req.query.dateFin)   ?? dateDebut
  try {
    const data = await adminService.getPlanningAdmin(dateDebut, dateFin)
    successResponse(res, { abonnements: data })
  } catch (err: unknown) {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

const bulkAssignSchema = z.object({
  abonnementIds: z.array(z.string()).min(1),
  jour:          z.number().int().positive(),
  categorie:     z.string(),
  menuId:        z.string(),
})

export async function bulkAssignMenu(req: Request, res: Response) {
  const parsed = bulkAssignSchema.safeParse(req.body)
  if (!parsed.success) { errorResponse(res, 'Données invalides', 400, 'VALIDATION_ERROR'); return }
  try {
    const result = await adminService.bulkAssignMenu(
      parsed.data.abonnementIds, parsed.data.jour, parsed.data.categorie, parsed.data.menuId
    )
    successResponse(res, result)
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'MENU_NOT_FOUND') errorResponse(res, 'Menu introuvable', 404, 'MENU_NOT_FOUND')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

const swapMenuSchema = z.object({ menuId: z.string() })

export async function swapMenuPlanRepas(req: Request, res: Response) {
  const parsed = swapMenuSchema.safeParse(req.body)
  if (!parsed.success) { errorResponse(res, 'menuId requis', 400, 'VALIDATION_ERROR'); return }
  const id        = String(req.params.id)
  const jour      = parseInt(String(req.params.jour), 10)
  const categorie = String(req.params.categorie)
  try {
    const result = await adminService.swapMenuPlanRepas(id, jour, categorie, parsed.data.menuId)
    successResponse(res, result)
  } catch (err: unknown) {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

const validerRemiseSchema = z.object({ valide: z.boolean() })

export async function validerRemisePlanRepas(req: Request, res: Response) {
  const parsed = validerRemiseSchema.safeParse(req.body)
  if (!parsed.success) { errorResponse(res, 'valide (boolean) requis', 400, 'VALIDATION_ERROR'); return }
  const id        = String(req.params.id)
  const jour      = parseInt(String(req.params.jour), 10)
  const categorie = String(req.params.categorie)
  try {
    const result = await adminService.validerRemisePlanRepas(id, jour, categorie, parsed.data.valide)
    successResponse(res, result)
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') errorResponse(res, 'PlanRepas introuvable', 404, 'NOT_FOUND')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

// ─── Menu du jour public ───────────────────────────────────────────────────────

export async function getMenuDuJourPublic(req: Request, res: Response) {
  const date = String(req.query.date || new Date().toISOString().split('T')[0])
  try {
    const result = await adminService.getMenuDuJourPublic(date)
    successResponse(res, result)
  } catch {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

const menuDuJourSchema = z.object({
  date: z.string().regex(/^\d{4}-\d{2}-\d{2}$/),
  menuIds: z.array(z.string().min(1)).min(0),
})

export async function setMenuDuJourPublic(req: Request, res: Response) {
  const parsed = menuDuJourSchema.safeParse(req.body)
  if (!parsed.success) { errorResponse(res, 'date (YYYY-MM-DD) et menuIds[] requis', 400, 'VALIDATION_ERROR'); return }
  const categorie = String(req.params.categorie)
  try {
    const result = await adminService.setMenuDuJourPublic(parsed.data.date, categorie, parsed.data.menuIds)
    successResponse(res, result)
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'MENU_NOT_FOUND') errorResponse(res, 'Menu introuvable', 404, 'NOT_FOUND')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function deleteMenuDuJourPublic(req: Request, res: Response) {
  const date      = String(req.query.date || new Date().toISOString().split('T')[0])
  const categorie = String(req.params.categorie)
  try {
    await adminService.deleteMenuDuJourPublic(date, categorie)
    successResponse(res, { deleted: true })
  } catch {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

export async function getMenuDuJourPublicRange(req: Request, res: Response) {
  const dateDebut = String(req.query.dateDebut || '')
  const dateFin   = String(req.query.dateFin || '')
  if (!dateDebut || !dateFin) { errorResponse(res, 'dateDebut et dateFin requis', 400, 'VALIDATION_ERROR'); return }
  try {
    const result = await adminService.getMenuDuJourPublicRange(dateDebut, dateFin)
    successResponse(res, result)
  } catch {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

const bulkMenuSchema = z.object({
  entries: z.array(z.object({
    date: z.string().regex(/^\d{4}-\d{2}-\d{2}$/),
    categorie: z.string().min(1),
    menuIds: z.array(z.string()).min(0),
  })).min(1),
})

export async function bulkSetMenuDuJourPublic(req: Request, res: Response) {
  const parsed = bulkMenuSchema.safeParse(req.body)
  if (!parsed.success) { errorResponse(res, 'entries[] invalide', 400, 'VALIDATION_ERROR'); return }
  try {
    await adminService.bulkSetMenuDuJourPublic(parsed.data.entries)
    successResponse(res, { saved: parsed.data.entries.length })
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'MENU_NOT_FOUND') errorResponse(res, 'Menu introuvable', 404, 'NOT_FOUND')
    else errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}
