import { OpenAPIV3 } from 'openapi-types'

const bearerAuth: OpenAPIV3.SecuritySchemeObject = {
  type: 'http',
  scheme: 'bearer',
  bearerFormat: 'JWT',
}

export const swaggerSpec: OpenAPIV3.Document = {
  openapi: '3.0.3',
  info: {
    title: 'MIAM DIET API',
    version: '1.0.0',
    description: 'API REST de la plateforme nutritionnelle MIAM DIET — Burkina Faso.',
    contact: { email: 'contact@miam-diet.com' },
  },
  servers: [
    { url: 'http://localhost:4000/api/v1', description: 'Développement local' },
  ],
  components: {
    securitySchemes: { bearerAuth },
    schemas: {
      Error: {
        type: 'object',
        properties: {
          success: { type: 'boolean', example: false },
          data: { nullable: true, example: null },
          error: {
            type: 'object',
            properties: {
              code: { type: 'string' },
              message: { type: 'string' },
            },
          },
        },
      },
      User: {
        type: 'object',
        properties: {
          id: { type: 'string' },
          email: { type: 'string', format: 'email' },
          nom: { type: 'string', nullable: true },
          telephone: { type: 'string', nullable: true },
          role: { type: 'string', enum: ['USER', 'ADMIN'] },
          photoUrl: { type: 'string', nullable: true },
          createdAt: { type: 'string', format: 'date-time' },
        },
      },
      ProfilNutritionnel: {
        type: 'object',
        properties: {
          profil: { type: 'string', enum: ['MINCEUR', 'RE_EQUILIBRAGE', 'SANTE', 'PRATICITE', 'MOTIVATION', 'APPRENTISSAGE', 'MAINTIEN'] },
          objectif: { type: 'string', nullable: true },
          pathologie: { type: 'string', nullable: true },
          taille: { type: 'number', nullable: true },
          tempsCuisine: { type: 'string', nullable: true },
        },
      },
      Produit: {
        type: 'object',
        properties: {
          id: { type: 'string' },
          nom: { type: 'string' },
          description: { type: 'string', nullable: true },
          prix: { type: 'number' },
          image: { type: 'string', nullable: true },
          categorie: { type: 'string', enum: ['CEREALES', 'BOISSONS', 'SANTE', 'FRAIS', 'EPICES'] },
          tags: { type: 'array', items: { type: 'string' } },
          stock: { type: 'integer' },
          disponible: { type: 'boolean' },
        },
      },
      Menu: {
        type: 'object',
        properties: {
          id: { type: 'string' },
          nom: { type: 'string' },
          description: { type: 'string', nullable: true },
          prix: { type: 'number' },
          image: { type: 'string', nullable: true },
          categorie: { type: 'string', enum: ['PETIT_DEJEUNER', 'DEJEUNER', 'DINER', 'COLLATION'] },
          disponible: { type: 'boolean' },
          isSpecial: { type: 'boolean' },
        },
      },
      Commande: {
        type: 'object',
        properties: {
          id: { type: 'string' },
          type: { type: 'string', enum: ['REPAS', 'PRODUIT', 'MIXTE'] },
          statut: { type: 'string', enum: ['EN_ATTENTE', 'CONFIRME', 'EN_PREPARATION', 'LIVRE', 'ANNULE'] },
          montant: { type: 'number' },
          adresseLivraison: { type: 'string', nullable: true },
          createdAt: { type: 'string', format: 'date-time' },
        },
      },
      Abonnement: {
        type: 'object',
        properties: {
          id: { type: 'string' },
          mode: { type: 'string' },
          statut: { type: 'string', enum: ['ACTIF', 'EXPIRE', 'ANNULE', 'SUSPENDU'] },
          dateDebut: { type: 'string', format: 'date-time' },
          dateFin: { type: 'string', format: 'date-time' },
          joursRestants: { type: 'integer' },
        },
      },
      Notification: {
        type: 'object',
        properties: {
          id: { type: 'string' },
          type: { type: 'string' },
          titre: { type: 'string' },
          message: { type: 'string' },
          lu: { type: 'boolean' },
          createdAt: { type: 'string', format: 'date-time' },
        },
      },
      Pack: {
        type: 'object',
        properties: {
          id: { type: 'string' },
          slug: { type: 'string' },
          nom: { type: 'string' },
          description: { type: 'string' },
          prix: { type: 'number' },
          dureeJours: { type: 'integer' },
          avantages: { type: 'array', items: { type: 'string' } },
          actif: { type: 'boolean' },
        },
      },
      Temoignage: {
        type: 'object',
        properties: {
          id: { type: 'string' },
          nom: { type: 'string' },
          texte: { type: 'string' },
          note: { type: 'integer', minimum: 1, maximum: 5 },
          profil: { type: 'string', nullable: true },
          actif: { type: 'boolean' },
        },
      },
      Article: {
        type: 'object',
        properties: {
          id: { type: 'string' },
          slug: { type: 'string' },
          titre: { type: 'string' },
          resume: { type: 'string', nullable: true },
          contenu: { type: 'string' },
          image: { type: 'string', nullable: true },
          publie: { type: 'boolean' },
          createdAt: { type: 'string', format: 'date-time' },
        },
      },
    },
  },
  paths: {
    // ── AUTH ──────────────────────────────────────────────────────────────
    '/auth/register': {
      post: {
        tags: ['Auth'],
        summary: 'Créer un compte',
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                required: ['email', 'password'],
                properties: {
                  email: { type: 'string', format: 'email' },
                  password: { type: 'string', minLength: 8 },
                  nom: { type: 'string' },
                  telephone: { type: 'string' },
                },
              },
            },
          },
        },
        responses: {
          '201': { description: 'Compte créé, tokens retournés' },
          '409': { description: 'Email déjà utilisé' },
        },
      },
    },
    '/auth/login': {
      post: {
        tags: ['Auth'],
        summary: 'Se connecter',
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                required: ['email', 'password'],
                properties: {
                  email: { type: 'string', format: 'email' },
                  password: { type: 'string' },
                },
              },
            },
          },
        },
        responses: {
          '200': { description: 'Connexion réussie, accessToken + refreshToken' },
          '401': { description: 'Identifiants invalides' },
        },
      },
    },
    '/auth/refresh': {
      post: {
        tags: ['Auth'],
        summary: 'Rafraîchir l\'accessToken',
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                required: ['refreshToken'],
                properties: { refreshToken: { type: 'string' } },
              },
            },
          },
        },
        responses: {
          '200': { description: 'Nouveau accessToken' },
          '401': { description: 'refreshToken invalide ou expiré' },
        },
      },
    },
    '/auth/logout': {
      post: {
        tags: ['Auth'],
        summary: 'Se déconnecter (révoque le refreshToken)',
        security: [{ bearerAuth: [] }],
        responses: { '200': { description: 'Session révoquée' } },
      },
    },

    // ── DIAGNOSTICS ───────────────────────────────────────────────────────
    '/diagnostics/questions': {
      get: {
        tags: ['Diagnostic'],
        summary: 'Récupérer les 25 questions du questionnaire',
        responses: {
          '200': {
            description: 'Liste des questions + hash de version',
            content: {
              'application/json': {
                schema: {
                  type: 'object',
                  properties: {
                    questions: { type: 'array', items: { type: 'object' } },
                    questionnaireVersion: { type: 'string' },
                  },
                },
              },
            },
          },
        },
      },
    },
    '/diagnostics': {
      post: {
        tags: ['Diagnostic'],
        summary: 'Soumettre le diagnostic',
        description: 'Calcule le profil nutritionnel et retourne les recommandations. Optionnellement lié à un compte si JWT fourni.',
        security: [{ bearerAuth: [] }],
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                required: ['reponses'],
                properties: {
                  reponses: {
                    type: 'array',
                    items: {
                      type: 'object',
                      required: ['questionKey', 'reponse'],
                      properties: {
                        questionKey: { type: 'string' },
                        reponse: { type: 'string' },
                      },
                    },
                  },
                  forceReevaluation: { type: 'boolean' },
                },
              },
            },
          },
        },
        responses: {
          '200': { description: 'Profil + recommandations' },
          '409': { description: 'PROFIL_EXISTANT — utiliser forceReevaluation: true' },
          '422': { description: 'Questions manquantes ou réponses invalides' },
        },
      },
    },
    '/diagnostics/leads/{id}/contact': {
      patch: {
        tags: ['Diagnostic'],
        summary: 'Ajouter un contact à un lead anonyme',
        parameters: [{ in: 'path', name: 'id', required: true, schema: { type: 'string' } }],
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                required: ['contact'],
                properties: { contact: { type: 'string' } },
              },
            },
          },
        },
        responses: {
          '200': { description: 'Contact enregistré' },
          '404': { description: 'Lead introuvable' },
        },
      },
    },

    // ── USERS (MOI) ───────────────────────────────────────────────────────
    '/users/me': {
      get: {
        tags: ['Utilisateur'],
        summary: 'Récupérer mon profil complet',
        security: [{ bearerAuth: [] }],
        responses: {
          '200': {
            description: 'Profil utilisateur avec profilNutritionnel et poids',
            content: {
              'application/json': {
                schema: { type: 'object', properties: { user: { $ref: '#/components/schemas/User' } } },
              },
            },
          },
        },
      },
      put: {
        tags: ['Utilisateur'],
        summary: 'Mettre à jour nom / téléphone',
        security: [{ bearerAuth: [] }],
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                properties: {
                  nom: { type: 'string' },
                  telephone: { type: 'string', nullable: true },
                },
              },
            },
          },
        },
        responses: { '200': { description: 'Utilisateur mis à jour' } },
      },
      delete: {
        tags: ['Utilisateur'],
        summary: 'Supprimer mon compte (RGPD)',
        security: [{ bearerAuth: [] }],
        responses: { '200': { description: 'Compte supprimé définitivement' } },
      },
    },
    '/users/me/photo': {
      patch: {
        tags: ['Utilisateur'],
        summary: 'Mettre à jour / supprimer la photo de profil',
        security: [{ bearerAuth: [] }],
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                properties: { photoUrl: { type: 'string', nullable: true, description: 'Base64 data URI ou null pour supprimer' } },
              },
            },
          },
        },
        responses: { '200': { description: 'Photo mise à jour' } },
      },
    },
    '/users/me/password': {
      patch: {
        tags: ['Utilisateur'],
        summary: 'Changer le mot de passe',
        security: [{ bearerAuth: [] }],
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                required: ['currentPassword', 'newPassword'],
                properties: {
                  currentPassword: { type: 'string' },
                  newPassword: { type: 'string', minLength: 8 },
                },
              },
            },
          },
        },
        responses: {
          '200': { description: 'Mot de passe changé' },
          '401': { description: 'Mot de passe actuel incorrect' },
        },
      },
    },
    '/users/me/dashboard': {
      get: {
        tags: ['Utilisateur'],
        summary: 'Données dashboard (commandes, abonnement, poids, profil)',
        security: [{ bearerAuth: [] }],
        responses: { '200': { description: 'Données dashboard agrégées' } },
      },
    },
    '/users/me/historique': {
      get: {
        tags: ['Utilisateur'],
        summary: 'Historique complet (diagnostic, commandes, poids)',
        security: [{ bearerAuth: [] }],
        responses: { '200': { description: 'Profil + commandes + poids' } },
      },
    },
    '/users/me/poids': {
      get: {
        tags: ['Utilisateur'],
        summary: 'Suivi du poids',
        security: [{ bearerAuth: [] }],
        responses: { '200': { description: 'Liste des pesées' } },
      },
      post: {
        tags: ['Utilisateur'],
        summary: 'Ajouter une pesée',
        security: [{ bearerAuth: [] }],
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                required: ['valeur'],
                properties: {
                  valeur: { type: 'number', minimum: 1, maximum: 999 },
                  date: { type: 'string', format: 'date-time' },
                },
              },
            },
          },
        },
        responses: { '201': { description: 'Pesée enregistrée' } },
      },
    },
    '/users/me/profil-nutritionnel': {
      patch: {
        tags: ['Utilisateur'],
        summary: 'Mettre à jour les champs du profil nutritionnel',
        security: [{ bearerAuth: [] }],
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                properties: {
                  objectif: { type: 'string' },
                  pathologie: { type: 'string' },
                  tempsCuisine: { type: 'string' },
                  taille: { type: 'number' },
                },
              },
            },
          },
        },
        responses: { '200': { description: 'Profil nutritionnel mis à jour' } },
      },
    },
    '/users/me/notifications': {
      get: {
        tags: ['Notifications'],
        summary: 'Lister mes notifications (paginées)',
        security: [{ bearerAuth: [] }],
        parameters: [
          { in: 'query', name: 'page', schema: { type: 'integer', default: 1 } },
          { in: 'query', name: 'limit', schema: { type: 'integer', default: 20 } },
        ],
        responses: { '200': { description: 'Notifications + pagination + nonLues' } },
      },
      delete: {
        tags: ['Notifications'],
        summary: 'Supprimer toutes mes notifications',
        security: [{ bearerAuth: [] }],
        responses: { '200': { description: 'Notifications supprimées' } },
      },
    },
    '/users/me/notifications/read-all': {
      patch: {
        tags: ['Notifications'],
        summary: 'Marquer toutes mes notifications comme lues',
        security: [{ bearerAuth: [] }],
        responses: { '200': { description: 'Toutes notifications marquées lues' } },
      },
    },
    '/users/me/notifications/{id}': {
      patch: {
        tags: ['Notifications'],
        summary: 'Marquer une notification comme lue',
        security: [{ bearerAuth: [] }],
        parameters: [{ in: 'path', name: 'id', required: true, schema: { type: 'string' } }],
        responses: {
          '200': { description: 'Notification mise à jour' },
          '404': { description: 'Notification introuvable' },
        },
      },
    },
    '/users/me/preferences': {
      get: {
        tags: ['Utilisateur'],
        summary: 'Récupérer mes préférences',
        security: [{ bearerAuth: [] }],
        responses: { '200': { description: 'Préférences utilisateur' } },
      },
      patch: {
        tags: ['Utilisateur'],
        summary: 'Mettre à jour mes préférences',
        security: [{ bearerAuth: [] }],
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                properties: {
                  theme: { type: 'string' },
                  langue: { type: 'string' },
                  emailActif: { type: 'boolean' },
                  whatsappActif: { type: 'boolean' },
                  inAppActif: { type: 'boolean' },
                  notifCommandes: { type: 'boolean' },
                  notifAbonnement: { type: 'boolean' },
                  notifRappelRepas: { type: 'boolean' },
                  notifNouveaux: { type: 'boolean' },
                },
              },
            },
          },
        },
        responses: { '200': { description: 'Préférences mises à jour' } },
      },
    },
    '/users/me/export': {
      get: {
        tags: ['Utilisateur'],
        summary: 'Exporter mes données personnelles (RGPD)',
        security: [{ bearerAuth: [] }],
        responses: { '200': { description: 'JSON complet des données personnelles' } },
      },
    },

    // ── PRODUITS ──────────────────────────────────────────────────────────
    '/produits': {
      get: {
        tags: ['Produits'],
        summary: 'Lister les produits',
        parameters: [
          { in: 'query', name: 'categorie', schema: { type: 'string', enum: ['CEREALES', 'BOISSONS', 'SANTE', 'FRAIS', 'EPICES'] } },
          { in: 'query', name: 'tag', schema: { type: 'string' } },
          { in: 'query', name: 'disponible', schema: { type: 'boolean' } },
          { in: 'query', name: 'search', schema: { type: 'string' } },
          { in: 'query', name: 'limit', schema: { type: 'integer', default: 20 } },
          { in: 'query', name: 'page', schema: { type: 'integer', default: 1 } },
        ],
        responses: {
          '200': {
            description: 'Liste des produits',
            content: { 'application/json': { schema: { type: 'object', properties: { items: { type: 'array', items: { $ref: '#/components/schemas/Produit' } } } } } },
          },
        },
      },
    },
    '/produits/{id}': {
      get: {
        tags: ['Produits'],
        summary: 'Détail d\'un produit',
        parameters: [{ in: 'path', name: 'id', required: true, schema: { type: 'string' } }],
        responses: {
          '200': { description: 'Produit avec avis' },
          '404': { description: 'Produit introuvable' },
        },
      },
    },
    '/produits/{id}/avis': {
      post: {
        tags: ['Produits'],
        summary: 'Déposer un avis',
        security: [{ bearerAuth: [] }],
        parameters: [{ in: 'path', name: 'id', required: true, schema: { type: 'string' } }],
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                required: ['note'],
                properties: {
                  note: { type: 'integer', minimum: 1, maximum: 5 },
                  commentaire: { type: 'string' },
                },
              },
            },
          },
        },
        responses: {
          '201': { description: 'Avis créé' },
          '409': { description: 'Avis déjà déposé pour ce produit' },
        },
      },
    },

    // ── MENUS ─────────────────────────────────────────────────────────────
    '/menus': {
      get: {
        tags: ['Menus'],
        summary: 'Lister les menus',
        parameters: [
          { in: 'query', name: 'categorie', schema: { type: 'string', enum: ['PETIT_DEJEUNER', 'DEJEUNER', 'DINER', 'COLLATION'] } },
          { in: 'query', name: 'disponible', schema: { type: 'boolean' } },
          { in: 'query', name: 'isSpecial', schema: { type: 'boolean' } },
        ],
        responses: { '200': { description: 'Liste des menus' } },
      },
    },
    '/menus/{id}': {
      get: {
        tags: ['Menus'],
        summary: 'Détail d\'un menu',
        parameters: [{ in: 'path', name: 'id', required: true, schema: { type: 'string' } }],
        responses: { '200': { description: 'Menu' }, '404': { description: 'Menu introuvable' } },
      },
    },

    // ── COMMANDES ─────────────────────────────────────────────────────────
    '/commandes': {
      get: {
        tags: ['Commandes'],
        summary: 'Mes commandes',
        security: [{ bearerAuth: [] }],
        responses: { '200': { description: 'Liste de mes commandes' } },
      },
      post: {
        tags: ['Commandes'],
        summary: 'Créer une commande',
        security: [{ bearerAuth: [] }],
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                required: ['type', 'lignes'],
                properties: {
                  type: { type: 'string', enum: ['REPAS', 'PRODUIT', 'MIXTE'] },
                  lignes: {
                    type: 'array',
                    items: {
                      type: 'object',
                      properties: {
                        produitId: { type: 'string' },
                        menuId: { type: 'string' },
                        quantite: { type: 'integer', minimum: 1 },
                      },
                    },
                  },
                  adresseLivraison: { type: 'string' },
                  noteClient: { type: 'string' },
                },
              },
            },
          },
        },
        responses: { '201': { description: 'Commande créée en statut EN_ATTENTE' } },
      },
    },
    '/commandes/{id}': {
      get: {
        tags: ['Commandes'],
        summary: 'Détail d\'une commande',
        security: [{ bearerAuth: [] }],
        parameters: [{ in: 'path', name: 'id', required: true, schema: { type: 'string' } }],
        responses: { '200': { description: 'Commande avec lignes' }, '404': { description: 'Introuvable' } },
      },
    },
    '/commandes/{id}/annuler': {
      patch: {
        tags: ['Commandes'],
        summary: 'Annuler une commande',
        security: [{ bearerAuth: [] }],
        parameters: [{ in: 'path', name: 'id', required: true, schema: { type: 'string' } }],
        responses: { '200': { description: 'Commande annulée' } },
      },
    },

    // ── ABONNEMENTS ───────────────────────────────────────────────────────
    '/abonnements': {
      get: {
        tags: ['Abonnements'],
        summary: 'Mes abonnements',
        security: [{ bearerAuth: [] }],
        responses: { '200': { description: 'Liste de mes abonnements' } },
      },
      post: {
        tags: ['Abonnements'],
        summary: 'Souscrire à un abonnement',
        security: [{ bearerAuth: [] }],
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                required: ['packId'],
                properties: {
                  packId: { type: 'string' },
                  programmeId: { type: 'string' },
                },
              },
            },
          },
        },
        responses: { '201': { description: 'Abonnement créé' } },
      },
    },
    '/abonnements/{id}/repas/{date}': {
      patch: {
        tags: ['Abonnements'],
        summary: 'Valider un repas pour une date',
        security: [{ bearerAuth: [] }],
        parameters: [
          { in: 'path', name: 'id', required: true, schema: { type: 'string' } },
          { in: 'path', name: 'date', required: true, schema: { type: 'string', format: 'date' } },
        ],
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                required: ['statut'],
                properties: { statut: { type: 'string', enum: ['CONSOMME', 'NON_CONSOMME', 'REPORT'] } },
              },
            },
          },
        },
        responses: { '200': { description: 'Validation enregistrée' } },
      },
    },

    // ── PACKS ─────────────────────────────────────────────────────────────
    '/packs': {
      get: {
        tags: ['Packs'],
        summary: 'Lister les packs actifs',
        responses: {
          '200': {
            description: 'Liste des packs',
            content: { 'application/json': { schema: { type: 'object', properties: { items: { type: 'array', items: { $ref: '#/components/schemas/Pack' } } } } } },
          },
        },
      },
    },
    '/packs/{slug}': {
      get: {
        tags: ['Packs'],
        summary: 'Détail d\'un pack par slug',
        parameters: [{ in: 'path', name: 'slug', required: true, schema: { type: 'string' } }],
        responses: { '200': { description: 'Pack' }, '404': { description: 'Pack introuvable' } },
      },
    },

    // ── ARTICLES (BLOG) ───────────────────────────────────────────────────
    '/articles': {
      get: {
        tags: ['Blog'],
        summary: 'Lister les articles publiés',
        parameters: [
          { in: 'query', name: 'page', schema: { type: 'integer', default: 1 } },
          { in: 'query', name: 'limit', schema: { type: 'integer', default: 10 } },
        ],
        responses: { '200': { description: 'Liste des articles + pagination' } },
      },
    },
    '/articles/{slug}': {
      get: {
        tags: ['Blog'],
        summary: 'Détail d\'un article par slug',
        parameters: [{ in: 'path', name: 'slug', required: true, schema: { type: 'string' } }],
        responses: { '200': { description: 'Article' }, '404': { description: 'Article introuvable' } },
      },
    },

    // ── TÉMOIGNAGES ───────────────────────────────────────────────────────
    '/temoignages': {
      get: {
        tags: ['Témoignages'],
        summary: 'Lister les témoignages actifs',
        responses: { '200': { description: 'Liste des témoignages' } },
      },
    },

    // ── CONTACT ───────────────────────────────────────────────────────────
    '/contact': {
      post: {
        tags: ['Contact'],
        summary: 'Envoyer un message de contact',
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                required: ['nom', 'email', 'message'],
                properties: {
                  nom: { type: 'string' },
                  email: { type: 'string', format: 'email' },
                  telephone: { type: 'string' },
                  message: { type: 'string' },
                },
              },
            },
          },
        },
        responses: { '200': { description: 'Message envoyé' } },
      },
    },

    // ── CONSULTATION ──────────────────────────────────────────────────────
    '/consultation': {
      post: {
        tags: ['Consultation'],
        summary: 'Demander une consultation nutritionnelle',
        security: [{ bearerAuth: [] }],
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                required: ['date', 'motif'],
                properties: {
                  date: { type: 'string', format: 'date-time' },
                  motif: { type: 'string' },
                },
              },
            },
          },
        },
        responses: { '201': { description: 'Consultation créée' } },
      },
    },

    // ── ADMIN ─────────────────────────────────────────────────────────────
    '/admin/stats': {
      get: {
        tags: ['Admin'],
        summary: 'Statistiques globales',
        security: [{ bearerAuth: [] }],
        responses: { '200': { description: 'KPIs globaux' } },
      },
    },
    '/admin/users': {
      get: {
        tags: ['Admin'],
        summary: 'Lister tous les utilisateurs',
        security: [{ bearerAuth: [] }],
        parameters: [
          { in: 'query', name: 'page', schema: { type: 'integer', default: 1 } },
          { in: 'query', name: 'search', schema: { type: 'string' } },
          { in: 'query', name: 'profil', schema: { type: 'string' } },
          { in: 'query', name: 'bloque', schema: { type: 'boolean' } },
        ],
        responses: { '200': { description: 'Liste utilisateurs + pagination' } },
      },
    },
    '/admin/users/{id}/block': {
      patch: {
        tags: ['Admin'],
        summary: 'Bloquer / débloquer un utilisateur',
        security: [{ bearerAuth: [] }],
        parameters: [{ in: 'path', name: 'id', required: true, schema: { type: 'string' } }],
        requestBody: {
          required: true,
          content: { 'application/json': { schema: { type: 'object', required: ['bloque'], properties: { bloque: { type: 'boolean' } } } } },
        },
        responses: { '200': { description: 'Statut mis à jour' } },
      },
    },
    '/admin/commandes': {
      get: {
        tags: ['Admin'],
        summary: 'Lister toutes les commandes',
        security: [{ bearerAuth: [] }],
        parameters: [
          { in: 'query', name: 'statut', schema: { type: 'string' } },
          { in: 'query', name: 'page', schema: { type: 'integer', default: 1 } },
        ],
        responses: { '200': { description: 'Commandes + pagination' } },
      },
    },
    '/admin/commandes/{id}/statut': {
      patch: {
        tags: ['Admin'],
        summary: 'Changer le statut d\'une commande',
        security: [{ bearerAuth: [] }],
        parameters: [{ in: 'path', name: 'id', required: true, schema: { type: 'string' } }],
        requestBody: {
          required: true,
          content: { 'application/json': { schema: { type: 'object', required: ['statut'], properties: { statut: { type: 'string' } } } } },
        },
        responses: { '200': { description: 'Statut mis à jour' } },
      },
    },
    '/admin/produits': {
      post: {
        tags: ['Admin'],
        summary: 'Créer un produit',
        security: [{ bearerAuth: [] }],
        requestBody: {
          required: true,
          content: { 'application/json': { schema: { $ref: '#/components/schemas/Produit' } } },
        },
        responses: { '201': { description: 'Produit créé' } },
      },
    },
    '/admin/produits/{id}': {
      put: {
        tags: ['Admin'],
        summary: 'Modifier un produit',
        security: [{ bearerAuth: [] }],
        parameters: [{ in: 'path', name: 'id', required: true, schema: { type: 'string' } }],
        requestBody: {
          required: true,
          content: { 'application/json': { schema: { $ref: '#/components/schemas/Produit' } } },
        },
        responses: { '200': { description: 'Produit mis à jour' } },
      },
      delete: {
        tags: ['Admin'],
        summary: 'Supprimer un produit',
        security: [{ bearerAuth: [] }],
        parameters: [{ in: 'path', name: 'id', required: true, schema: { type: 'string' } }],
        responses: { '200': { description: 'Produit supprimé' } },
      },
    },
    '/admin/menus': {
      post: {
        tags: ['Admin'],
        summary: 'Créer un menu',
        security: [{ bearerAuth: [] }],
        requestBody: {
          required: true,
          content: { 'application/json': { schema: { $ref: '#/components/schemas/Menu' } } },
        },
        responses: { '201': { description: 'Menu créé' } },
      },
    },
    '/admin/menus/{id}': {
      put: {
        tags: ['Admin'],
        summary: 'Modifier un menu',
        security: [{ bearerAuth: [] }],
        parameters: [{ in: 'path', name: 'id', required: true, schema: { type: 'string' } }],
        requestBody: {
          required: true,
          content: { 'application/json': { schema: { $ref: '#/components/schemas/Menu' } } },
        },
        responses: { '200': { description: 'Menu mis à jour' } },
      },
      delete: {
        tags: ['Admin'],
        summary: 'Supprimer un menu',
        security: [{ bearerAuth: [] }],
        parameters: [{ in: 'path', name: 'id', required: true, schema: { type: 'string' } }],
        responses: { '200': { description: 'Menu supprimé' } },
      },
    },
    '/admin/notifications': {
      post: {
        tags: ['Admin'],
        summary: 'Envoyer une notification à un ou tous les utilisateurs',
        security: [{ bearerAuth: [] }],
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                required: ['titre', 'message', 'type'],
                properties: {
                  titre: { type: 'string' },
                  message: { type: 'string' },
                  type: { type: 'string' },
                  userId: { type: 'string', description: 'Si absent, envoi à tous les utilisateurs' },
                },
              },
            },
          },
        },
        responses: { '201': { description: 'Notification(s) envoyée(s)' } },
      },
    },
  },
  tags: [
    { name: 'Auth', description: 'Inscription, connexion, refresh token' },
    { name: 'Diagnostic', description: 'Questionnaire nutritionnel et résultats' },
    { name: 'Utilisateur', description: 'Profil, poids, préférences' },
    { name: 'Notifications', description: 'Gestion des notifications in-app' },
    { name: 'Produits', description: 'Catalogue boutique' },
    { name: 'Menus', description: 'Menus journaliers' },
    { name: 'Commandes', description: 'Commandes repas et produits' },
    { name: 'Abonnements', description: 'Plans 21j / 30j / mensuel' },
    { name: 'Packs', description: 'Offres commerciales' },
    { name: 'Blog', description: 'Articles nutritionnels' },
    { name: 'Témoignages', description: 'Avis clients' },
    { name: 'Contact', description: 'Formulaire de contact' },
    { name: 'Consultation', description: 'Prises de rendez-vous nutritionnelles' },
    { name: 'Admin', description: 'Routes réservées aux administrateurs' },
  ],
}
