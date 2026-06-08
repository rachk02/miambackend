# MIAM DIET — Backend

Node.js v24 · Express · TypeScript · Prisma · PostgreSQL · port 4000

## Démarrage

```bash
cp .env.example .env
npm install
npx prisma db push
npx prisma db seed
npm run dev
```

## Variables d'environnement

```env
DATABASE_URL="postgresql://user:password@localhost:5432/miam_diet"
JWT_SECRET="your-jwt-secret"
JWT_EXPIRES_IN="7d"
PORT=4000
FRONTEND_URL="http://localhost:3000"
SENDGRID_API_KEY=""
WHATSAPP_SESSION_PATH="./whatsapp-sessions"
WHATSAPP_HEADLESS=true
```

## Commandes

```bash
npm run dev               # ts-node + nodemon
npm run build             # tsc → dist/
npm start                 # node dist/server.js
npm test                  # Jest
npx prisma studio         # GUI base de données
npx prisma db push        # Appliquer le schema (dev)
npx prisma migrate dev    # Créer une migration (prod)
npx prisma db seed        # Injecter les données initiales
npx tsc --noEmit          # Type-check sans build
```

## Structure

```text
src/
├── modules/
│   ├── auth/             register, login, refresh JWT
│   ├── users/            profil, poids, RGPD (export/suppression)
│   ├── diagnostic/       moteur 25 questions → 6 profils + recommandations
│   ├── orders/           commandes + paiement WhatsApp
│   ├── meals/            menus par catégorie
│   ├── products/         catalogue boutique + avis
│   ├── subscriptions/    abonnements 21j/30j/mensuel
│   └── notifications/    SendGrid (email) + WhatsApp Web
├── shared/
│   ├── config/           database.ts (Prisma singleton), env.ts
│   ├── middleware/        auth.middleware.ts, admin.middleware.ts
│   └── utils/            response.ts ({ success, data, error })
├── app.ts                Express + routes
└── server.ts             point d'entrée port 4000
```

## Endpoints principaux

Base URL : `http://localhost:4000/api/v1`

| Méthode | Route | Auth | Description |
| ------- | ----- | ---- | ----------- |
| POST | `/auth/register` | — | Inscription |
| POST | `/auth/login` | — | Connexion → JWT |
| POST | `/auth/refresh` | — | Rafraîchir le token |
| GET | `/menus` | — | Menu du jour |
| GET | `/produits` | — | Catalogue boutique |
| POST | `/diagnostics` | — | Soumettre un diagnostic |
| GET | `/packs` | — | Liste des programmes |
| GET | `/users/me` | JWT | Profil utilisateur |
| PUT | `/users/me` | JWT | Modifier profil |
| DELETE | `/users/me` | JWT | Supprimer compte (RGPD) |
| GET | `/users/me/export` | JWT | Export données (RGPD) |
| GET | `/commandes` | JWT | Commandes utilisateur |
| POST | `/commandes` | JWT | Créer une commande |
| POST | `/commandes/:id/payment` | JWT | Initier paiement WhatsApp |
| GET | `/abonnements` | JWT | Abonnements utilisateur |
| GET | `/admin/statistiques` | ADMIN | KPIs tableau de bord |
| GET | `/admin/utilisateurs` | ADMIN | Liste utilisateurs |
| GET | `/admin/commandes` | ADMIN | Toutes les commandes |

## Profils nutritionnels

Le moteur de diagnostic (`modules/diagnostic/diagnosticEngine.ts`) produit 6 profils :

| Profil | Déclencheur |
| ------ | ----------- |
| `SANTÉ` | Pathologie déclarée (diabète, hypertension, cholestérol, surpoids) |
| `MINCEUR` | Objectif perte de poids |
| `RÉÉQUILIBRAGE` | Objectif alimentation saine |
| `PRATICITÉ` | Peu de temps pour cuisiner |
| `APPRENTISSAGE` | Objectif apprendre à cuisiner |
| `MOTIVATION` | Besoin d'accompagnement + discipline |

## Conventions

- Nommage : `user.service.ts` / `user.controller.ts` / `user.routes.ts`
- Réponses API : toujours via `shared/utils/response.ts` → `{ success, data, error }`
- Routes publiques enregistrées dans `app.ts` sans middleware auth
- Routes protégées : `authMiddleware` → `adminMiddleware` pour `/admin/**`
