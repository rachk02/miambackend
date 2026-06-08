import { Router } from 'express'
import * as adminController from './admin.controller'
import * as rolesController from './roles.controller'
import * as formuleMenuController from './formuleMenu.controller'
import * as reglePathologieController from './reglePathologie.controller'
import * as newsletterController from '../newsletter/newsletter.controller'
import * as galerieController from '../galerie/galerie.controller'
import { authMiddleware } from '../../shared/middleware/auth.middleware'
import { requirePermission } from '../../shared/middleware/permission.middleware'

const router = Router()

router.use(authMiddleware)

// ─── Dashboard & Stats ──────────────────────────────────────────────────────────
router.get('/',                       requirePermission('dashboard:view'), adminController.getDashboard)
router.get('/statistiques',           requirePermission('stats:view'),    adminController.getStatistiques)
router.get('/export/:type',           requirePermission('orders:export'),  adminController.exportGeneric)

// ─── Utilisateurs ───────────────────────────────────────────────────────────────
router.get('/utilisateurs/rechercher',     requirePermission('users:list'),   adminController.rechercherUtilisateurs)
router.get('/utilisateurs/top',            requirePermission('users:list'),   adminController.getTopUtilisateurs)
router.get('/utilisateurs',                requirePermission('users:list'),   adminController.listerUtilisateurs)
router.post('/utilisateurs',               requirePermission('users:create'), adminController.creerUtilisateur)
router.get('/utilisateurs/:id',            requirePermission('users:view'),   adminController.getUtilisateurDetail)
router.put('/utilisateurs/:id',            requirePermission('users:edit'),   adminController.modifierUtilisateur)
router.put('/utilisateurs/:id/bloquer',    requirePermission('users:block'),  adminController.bloquerUtilisateur)
router.put('/utilisateurs/:id/mdp',        requirePermission('users:edit'),   adminController.changerMdpAdmin)
router.post('/utilisateurs/:id/envoyer-reset', requirePermission('users:edit'), adminController.envoyerResetLien)
router.delete('/utilisateurs/:id',         requirePermission('users:delete'), adminController.supprimerUtilisateur)

// ─── Rôles (assignation sur utilisateur) ────────────────────────────────────────
router.put('/utilisateurs/:id/role',      requirePermission('roles:edit'), rolesController.assignerRoleUtilisateur)
router.put('/utilisateurs/:id/overlays',  requirePermission('roles:edit'), rolesController.mettreAJourOverlays)

// ─── Commandes ──────────────────────────────────────────────────────────────────
router.get('/commandes',             requirePermission('orders:list'),        adminController.listerCommandesAdmin)
router.get('/commandes/export',      requirePermission('orders:export'),      adminController.exportCommandes)
router.get('/commandes/preparation', requirePermission('orders:preparation'), adminController.getFichePreparation)
router.get('/commandes/fiche',       requirePermission('orders:preparation'), adminController.getFicheJour)
router.post('/commandes/manuel',     requirePermission('orders:edit'),        adminController.creerCommandeManuelle)
router.get('/commandes/:id',         requirePermission('orders:view'),        adminController.getCommandeAdmin)
router.patch('/commandes/:id',       requirePermission('orders:edit'),        adminController.updateCommande)

// ─── Menus ──────────────────────────────────────────────────────────────────────
router.get('/menus/rechercher',      requirePermission('menus:list'),  adminController.rechercherMenus)
router.get('/menus/by-category',     requirePermission('menus:list'),  adminController.getMenusByCategory)
router.get('/menus',                 requirePermission('menus:list'),  adminController.getMenusAdmin)
router.post('/menus',                requirePermission('menus:create'), adminController.creerMenu)
router.get('/menus/:id',             requirePermission('menus:list'),  adminController.getMenuAdmin)
router.put('/menus/:id',             requirePermission('menus:edit'),  adminController.updateMenu)
router.delete('/menus/:id',          requirePermission('menus:delete'), adminController.supprimerMenu)

// ─── Recettes ───────────────────────────────────────────────────────────────────
router.get('/recettes',              requirePermission('recipes:list'),   adminController.getRecettesAdmin)
router.post('/recettes/upload',      requirePermission('recipes:create'), ...adminController.uploadRecetteImage)
router.post('/recettes',             requirePermission('recipes:create'), adminController.creerRecette)
router.get('/recettes/:id',          requirePermission('recipes:list'),   adminController.getRecetteAdmin)
router.put('/recettes/:id',          requirePermission('recipes:edit'),   adminController.updateRecette)
router.patch('/recettes/:id/featured', requirePermission('recipes:feature'), adminController.toggleFeaturedRecette)
router.delete('/recettes/:id',       requirePermission('recipes:delete'), adminController.supprimerRecette)

// ─── Programmes ─────────────────────────────────────────────────────────────────
router.get('/programmes',            requirePermission('menus:list'),   adminController.listerProgrammes)
router.post('/programmes',           requirePermission('menus:create'), adminController.creerProgramme)
router.put('/programmes/:id',        requirePermission('menus:edit'),   adminController.updateProgramme)
router.delete('/programmes/:id',     requirePermission('menus:delete'), adminController.supprimerProgramme)

// ─── Formules (ProgrammeFormule) ──────────────────────────────────────────────
router.get('/programmes/:programmeId/formules',      requirePermission('menus:list'),   adminController.listerFormules)
router.post('/programmes/:programmeId/formules',      requirePermission('menus:create'), adminController.creerFormule)
router.get('/formules/:id',                            requirePermission('menus:list'),   adminController.getFormule)
router.put('/formules/:id',                           requirePermission('menus:edit'),   adminController.updateFormule)
router.put('/formules/:id/pathologies',               requirePermission('menus:edit'),   adminController.updateFormulePathologies)
router.delete('/formules/:id',                        requirePermission('menus:delete'), adminController.supprimerFormule)

// ─── FormulesMenus (déclinaisons par pathologie) ──────────────────────────────
router.get('/formules-menus',                              requirePermission('menus:list'),   formuleMenuController.listerFormuleMenus)
router.get('/formules-menus/pathologie-cibles',            requirePermission('menus:list'),   formuleMenuController.getPathologieCibles)
router.get('/formules-menus/:id',                          requirePermission('menus:list'),   formuleMenuController.getFormuleMenu)
router.post('/formules-menus',                             requirePermission('menus:create'), formuleMenuController.creerFormuleMenu)
router.put('/formules-menus/:id',                          requirePermission('menus:edit'),   formuleMenuController.modifierFormuleMenu)
router.delete('/formules-menus/:id',                       requirePermission('menus:delete'), formuleMenuController.supprimerFormuleMenu)
// Bulk sync
router.put('/formules/:id/menus/sync',                     requirePermission('menus:edit'),   formuleMenuController.syncFormuleMenus)

// ─── Règles Pathologies (exclusion/substitution) ──────────────────────────────
router.get('/regles-pathologie',                             requirePermission('menus:list'),   reglePathologieController.listerRegles)
router.get('/regles-pathologie/pathologie/:pathologie',      requirePermission('menus:list'),   reglePathologieController.getReglesByPathologie)
router.get('/regles-pathologie/:id',                         requirePermission('menus:list'),   reglePathologieController.getRegle)
router.post('/regles-pathologie',                            requirePermission('menus:create'), reglePathologieController.creerRegle)
router.put('/regles-pathologie/:id',                         requirePermission('menus:edit'),   reglePathologieController.modifierRegle)
router.delete('/regles-pathologie/:id',                      requirePermission('menus:delete'), reglePathologieController.supprimerRegle)

// ─── Produits ───────────────────────────────────────────────────────────────────
router.get('/produits/rechercher',        requirePermission('products:list'),   adminController.rechercherProduits)
router.get('/produits/stock-faible',       requirePermission('products:stock'),  adminController.getProduitsStockFaible)
router.get('/produits',                    requirePermission('products:list'),   adminController.listerProduits)
router.post('/produits',                   requirePermission('products:create'), adminController.creerProduit)
router.get('/produits/:id',                requirePermission('products:list'),   adminController.getProduitAdmin)
router.put('/produits/:id',                requirePermission('products:edit'),   adminController.updateProduit)
router.delete('/produits',                 requirePermission('products:delete'), adminController.bulkSupprimerProduits)
router.delete('/produits/:id',             requirePermission('products:delete'), adminController.supprimerProduit)
router.post('/produits/notifier-stock',    requirePermission('products:stock'),  adminController.notifierStocksBas)

// ─── Articles (Blog) ────────────────────────────────────────────────────────────
router.get('/articles',                  requirePermission('articles:list'),   adminController.listerArticlesAdmin)
router.post('/articles',                 requirePermission('articles:create'), adminController.creerArticle)
router.get('/articles/:id',              requirePermission('articles:list'),   adminController.getArticleAdmin)
router.put('/articles/:id',              requirePermission('articles:edit'),   adminController.updateArticle)
router.patch('/articles/:id/publier',     requirePermission('articles:publish'), adminController.togglePublierArticle)
router.delete('/articles/:id',            requirePermission('articles:delete'), adminController.supprimerArticle)
router.post('/articles/:id/sources',      requirePermission('articles:edit'),   adminController.ajouterSourceArticle)
router.delete('/articles/:id/sources/:sourceId', requirePermission('articles:edit'), adminController.supprimerSourceArticle)

// ─── Avis modération ────────────────────────────────────────────────────────────
router.get('/avis',                      requirePermission('reviews:delete'), adminController.getAvisAdmin)
router.put('/avis/:id',                  requirePermission('reviews:delete'), adminController.updateAvis)
router.delete('/avis/:id',               requirePermission('reviews:delete'), adminController.supprimerAvis)

// ─── Flux d'activité ────────────────────────────────────────────────────────────
router.get('/feed',                      requirePermission('dashboard:view'), adminController.getActivityFeed)

// ─── Statistiques par page ──────────────────────────────────────────────────────
router.get('/statistiques/commandes',    requirePermission('stats:view'), adminController.getCommandesStats)
router.get('/statistiques/utilisateurs', requirePermission('stats:view'), adminController.getUtilisateursStats)
router.get('/statistiques/produits',     requirePermission('stats:view'), adminController.getProduitsStats)
router.get('/statistiques/ventes-30j',   requirePermission('stats:view'), adminController.getVentes30j)
router.get('/leads',                     requirePermission('leads:list'),  adminController.getLeads)
router.post('/leads/:id/contacter',      requirePermission('leads:contact'), adminController.contacterLead)

// ─── Notifications ──────────────────────────────────────────────────────────────
router.get('/notifications',               requirePermission('notifications:send'), adminController.listerNotificationsAdmin)
router.post('/notifications/envoyer',      requirePermission('notifications:send'), adminController.envoyerNotificationAdmin)
router.patch('/notifications/tout-lire',   requirePermission('notifications:send'), adminController.marquerToutesNotifsLues)
router.patch('/notifications/:id/lire',    requirePermission('notifications:send'), adminController.marquerNotifLue)
router.delete('/notifications/:id',        requirePermission('notifications:send'), adminController.supprimerNotification)

// ─── Abonnements ────────────────────────────────────────────────────────────────
router.get('/abonnements',                  requirePermission('subscriptions:list'),   adminController.listerAbonnements)
router.post('/abonnements',                 requirePermission('subscriptions:create'), adminController.creerAbonnement)
router.put('/abonnements/:id',              requirePermission('subscriptions:edit'),   adminController.updateAbonnement)
router.patch('/abonnements/:id/statut',     requirePermission('subscriptions:edit'),   adminController.updateStatutAbonnement)
router.delete('/abonnements/:id',           requirePermission('subscriptions:edit'),   adminController.supprimerAbonnement)
// Plan repas par abonné (swap individuel + validation remise)
router.put('/abonnements/:id/plan/:jour/:categorie/menu',    requirePermission('orders:preparation'), adminController.swapMenuPlanRepas)
router.put('/abonnements/:id/plan/:jour/:categorie/valider', requirePermission('orders:preparation'), adminController.validerRemisePlanRepas)

// ─── Planning hebdomadaire ────────────────────────────────────────────────────
router.get('/planning',       requirePermission('orders:preparation'), adminController.getPlanningAdmin)
router.put('/planning/bulk',  requirePermission('orders:preparation'), adminController.bulkAssignMenu)

// ─── Menu du jour public ─────────────────────────────────────────────────────
router.get('/menu-du-jour-public/range',          requirePermission('menus:list'),   adminController.getMenuDuJourPublicRange)
router.put('/menu-du-jour-public/bulk',           requirePermission('menus:edit'),   adminController.bulkSetMenuDuJourPublic)
router.get('/menu-du-jour-public',                requirePermission('menus:list'),   adminController.getMenuDuJourPublic)
router.put('/menu-du-jour-public/:categorie',     requirePermission('menus:edit'),   adminController.setMenuDuJourPublic)
router.delete('/menu-du-jour-public/:categorie',  requirePermission('menus:delete'), adminController.deleteMenuDuJourPublic)

// ─── Newsletter ─────────────────────────────────────────────────────────────────
router.get('/newsletter/abonnes',           requirePermission('newsletter:list'), newsletterController.listerAbonnes)
router.get('/newsletter/abonnes/:id',       requirePermission('newsletter:list'), newsletterController.getAbonne)
router.post('/newsletter/abonnes',          requirePermission('newsletter:send'), newsletterController.creerAbonne)
router.patch('/newsletter/abonnes/:id',     requirePermission('newsletter:send'), newsletterController.updateAbonne)
router.delete('/newsletter/abonnes/:id',    requirePermission('newsletter:delete'), newsletterController.supprimerAbonne)
router.get('/newsletter/stats',             requirePermission('newsletter:list'), newsletterController.getStats)
router.post('/newsletter/envoyer',          requirePermission('newsletter:send'), newsletterController.envoyerNewsletter)

// ─── Témoignages ──────────────────────────────────────────────────────────
router.get('/temoignages',            requirePermission('testimonials:list'),   adminController.listerTemoignagesAdmin)
router.post('/temoignages',           requirePermission('testimonials:create'), adminController.creerTemoignage)
router.put('/temoignages/:id',        requirePermission('testimonials:edit'),   adminController.updateTemoignage)
router.delete('/temoignages/:id',     requirePermission('testimonials:delete'), adminController.supprimerTemoignage)
router.post('/temoignages/upload',    requirePermission('testimonials:create'), adminController.uploadTemoignageImage)

// ─── Galerie — Statistiques ─────────────────────────────────────────────────
router.get('/galerie/stats',                requirePermission('galerie:list'),   galerieController.getGalerieStats)

// ─── Galerie — Bannières ─────────────────────────────────────────────────────
router.get('/galerie/banners',              requirePermission('galerie:list'),   galerieController.listerBannersAdmin)
router.post('/galerie/banners',             requirePermission('galerie:create'), galerieController.creerBanner)
router.get('/galerie/banners/:id',          requirePermission('galerie:list'),   galerieController.getBannerAdmin)
router.put('/galerie/banners/:id',          requirePermission('galerie:edit'),   galerieController.modifierBanner)
router.delete('/galerie/banners/:id',       requirePermission('galerie:delete'), galerieController.supprimerBanner)
router.patch('/galerie/banners/reorder',    requirePermission('galerie:edit'),   galerieController.reorderBanners)
router.post('/galerie/banners/with-media',  requirePermission('galerie:create'), galerieController.creerBannerAvecMedias)

// ─── Galerie — Upload fichiers ───────────────────────────────────────────────
router.post('/galerie/upload',              requirePermission('galerie:create'), galerieController.uploadMedias)

// ─── Galerie — Médias ────────────────────────────────────────────────────────
router.post('/galerie/banners/:bannerId/media',  requirePermission('galerie:create'), galerieController.ajouterMedia)
router.put('/galerie/media/:id',                 requirePermission('galerie:edit'),   galerieController.modifierMedia)
router.delete('/galerie/media/:id',              requirePermission('galerie:delete'), galerieController.supprimerMedia)
router.patch('/galerie/media/reorder',           requirePermission('galerie:edit'),   galerieController.reorderMedias)

export default router
