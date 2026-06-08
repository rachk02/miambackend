# Déploiement Vercel — Deux repos séparés

> **Plateforme** : Vercel (backend + frontend), Neon PostgreSQL  
> **Architecture** : deux repos GitHub distincts, deux projets Vercel distincts  
> **Contraintes** : `WHATSAPP_ENABLED=false`, uploads via Cloudinary, timeout 10 s (Hobby) / 30 s (Pro)

---

## Vue d'ensemble

```
GitHub: miam-diet-backend   →   Vercel "miam-diet-api"
  api/index.ts                    └── Serverless Function (Express)
  vercel.json                     └── Rewrites tout vers api/index.ts

GitHub: miam-diet-frontend   →   Vercel "miam-diet"
  next.config.ts                  └── Next.js App Router

                    ↕ HTTPS / REST
              Neon PostgreSQL (cloud)
```

---

## Comparatif Vercel vs Railway

| Fonctionnalité | Vercel Serverless | Railway |
|---|---|---|
| WhatsApp / Chromium | ❌ Impossible | ✅ Possible |
| Uploads locaux | ❌ Éphémère | ✅ Persistant |
| Cron / scheduler | ⚠️ Pro uniquement | ✅ node-cron natif |
| Timeout par requête | 10 s (Hobby) / 30 s (Pro) | Illimité |
| Cold start | ~500 ms – 2 s | ~0 ms |
| Prix | Gratuit (Hobby) | $5/mois |

**Choisir ce plan** : budget zéro, WhatsApp non requis, uploads gérés par Cloudinary.

---

## Fichiers déjà appliqués dans le repo

Ces fichiers ont **déjà été créés ou modifiés** — aucune action manuelle nécessaire.

| Fichier | Changement |
|---|---|
| `api/index.ts` | Créé — point d'entrée Vercel Serverless |
| `vercel.json` | Créé — rewrites + timeout 30 s |
| `prisma/schema.prisma` | `directUrl = env("DIRECT_URL")` ajouté |
| `package.json` | `build: "prisma generate && tsc"` |
| `src/app.ts` | `express.static('/uploads')` désactivé en production |
| `src/server.ts` | Garde `WHATSAPP_ENABLED=true` avant init WhatsApp |
| `.gitignore` | `.vercel/` ajouté |

---

## Étape 1 — Séparer les repos (si pas encore fait)

Si le frontend et le backend sont dans un monorepo `diet/`, les extraire :

```bash
# Backend
cd ~/diet
git filter-repo --subdirectory-filter miam-diet-backend --force
# Pousser vers un nouveau repo GitHub : miam-diet-backend

# Frontend
cd ~/diet
git filter-repo --subdirectory-filter miam-diet-frontend --force
# Pousser vers un nouveau repo GitHub : miam-diet-frontend
```

> Si les repos sont déjà séparés, sauter cette étape.

---

## Étape 2 — Appliquer les migrations Neon

Le seed nécessite que les tables existent. Exécuter en local :

```bash
cd miam-diet-backend

# Vérifier que DATABASE_URL et DIRECT_URL pointent vers Neon dans .env
npx prisma migrate deploy

# Puis seed
npx ts-node --compiler-options '{"module":"CommonJS"}' prisma/seed.ts
```

Admin créé : `admin@miamdiet.com` / `Admin@2024!`

---

## Étape 3 — Déployer le backend sur Vercel

### 3.1 — Créer le projet

1. Aller sur [vercel.com/new](https://vercel.com/new)
2. Importer le repo **miam-diet-backend**
3. **Root Directory** → `.` (racine du repo)
4. **Framework Preset** → `Other`
5. **Build Command** → `npm run build`
6. **Output Directory** → laisser vide
7. **Install Command** → `npm install`

### 3.2 — Variables d'environnement backend

Saisir dans **Settings → Environment Variables** du projet Vercel :

| Variable | Valeur |
|---|---|
| `DATABASE_URL` | Neon pooled (voir format ci-dessous) |
| `DIRECT_URL` | Neon direct (sans pooler) |
| `JWT_SECRET` | `openssl rand -hex 64` |
| `JWT_EXPIRES_IN` | `7d` |
| `JWT_REFRESH_EXPIRES_IN` | `30d` |
| `NODE_ENV` | `production` |
| `FRONTEND_URL` | `https://miam-diet.vercel.app` |
| `FRONTEND_URL_ALT` | URL custom si domaine propre |
| `WHATSAPP_ENABLED` | `false` |
| `GMAIL_USER` | adresse Gmail |
| `GMAIL_APP_PASSWORD` | mot de passe app Google |
| `EMAIL_FROM` | adresse expéditeur |
| `CLOUDINARY_CLOUD_NAME` | depuis cloudinary.com |
| `CLOUDINARY_API_KEY` | depuis cloudinary.com |
| `CLOUDINARY_API_SECRET` | depuis cloudinary.com |
| `VAPID_PUBLIC_KEY` | `npx web-push generate-vapid-keys` |
| `VAPID_PRIVATE_KEY` | idem |
| `VAPID_SUBJECT` | `mailto:contact@miamdiet.com` |
| `CONSULTATION_CALENDAR_LINK` | lien Google Calendar |

### 3.3 — Format DATABASE_URL pour Prisma + Neon + Serverless

```
# DATABASE_URL — pooled, obligatoire pour les requêtes runtime
DATABASE_URL="postgresql://USER:PASS@ep-xxx-pooler.REGION.aws.neon.tech/neondb?sslmode=require&channel_binding=require&pgbouncer=true&connection_limit=1"

# DIRECT_URL — connexion directe, obligatoire pour prisma migrate
DIRECT_URL="postgresql://USER:PASS@ep-xxx.REGION.aws.neon.tech/neondb?sslmode=require&channel_binding=require"
```

> `pgbouncer=true&connection_limit=1` est critique : sans ça, chaque invocation
> serverless ouvre une nouvelle connexion PostgreSQL → la limite de 100 connexions
> Neon est atteinte rapidement sous charge.

Récupérer les deux URLs dans le dashboard Neon :
- **Dashboard → Connect → Connection pooling ON** → copier → `DATABASE_URL`
- **Dashboard → Connect → Connection pooling OFF** → copier → `DIRECT_URL`

### 3.4 — Vérifier le déploiement

```bash
curl https://miam-diet-api.vercel.app/health
# Attendu : {"status":"ok","env":"production"}

curl https://miam-diet-api.vercel.app/api/v1/packs | python3 -m json.tool
```

---

## Étape 4 — Déployer le frontend sur Vercel

### 4.1 — Créer le projet

1. Aller sur [vercel.com/new](https://vercel.com/new)
2. Importer le repo **miam-diet-frontend**
3. **Root Directory** → `.` (racine)
4. **Framework Preset** → `Next.js` (auto-détecté)
5. **Build Command** → `npm run build` (default)
6. Saisir les variables d'environnement (§4.2)
7. Cliquer **Deploy**

### 4.2 — Variables d'environnement frontend

| Variable | Valeur |
|---|---|
| `NEXT_PUBLIC_API_URL` | `https://miam-diet-api.vercel.app/api/v1` |
| `NEXTAUTH_URL` | `https://miam-diet.vercel.app` |
| `NEXTAUTH_SECRET` | `openssl rand -hex 64` |

---

## Étape 5 — Connecter les deux projets

Après les deux déploiements, synchroniser les URLs croisées :

**Dans le projet backend** (Settings → Env Vars) :
```
FRONTEND_URL = https://miam-diet.vercel.app   ← URL exacte du frontend
```

**Dans le projet frontend** (Settings → Env Vars) :
```
NEXT_PUBLIC_API_URL = https://miam-diet-api.vercel.app/api/v1   ← URL exacte du backend
```

Puis **redéployer les deux projets** (Deployments → Redeploy) pour que les nouvelles
variables soient prises en compte.

---

## Limitations connues

### WhatsApp
Désactivé sur Vercel (Chromium ~300 MB incompatible serverless).  
Contournement : commandes reçues par email (Nodemailer), réponses manuelles WhatsApp.  
Le lien `WHATSAPP_COMMUNITY_LINK` reste fonctionnel.

### Uploads / Galerie
Multer stocke en local (`/uploads/`). Le filesystem Vercel est éphémère entre les
déploiements — les fichiers uploadés via l'admin disparaissent.  
**Solution requise** : migrer vers `multer-storage-cloudinary`.

### Cron / Scheduler
`startScheduler()` n'est pas appelé sur Vercel (`server.ts` n'est pas exécuté).  
**Solution** : Vercel Cron Jobs (Pro) ou [cron-job.org](https://cron-job.org) (gratuit).

### Timeout
Les exports PDF/Excel peuvent dépasser 10 s sur Hobby.  
Passer en Pro ($20/mois) pour obtenir 30 s (déjà configuré dans `vercel.json`).

---

## Cold start — optimisation

Vercel peut mettre la fonction en veille (~500 ms – 2 s de latence à la première requête).  
Pour éviter ça sur un plan Pro : activer **Fluid Compute** dans les settings du projet.  
Sur Hobby, c'est inévitable — peu visible si le frontend gère un état de chargement.

---

## Rollback

```bash
# Via CLI Vercel
npx vercel rollback [deployment-url]

# Via dashboard
# Deployments → choisir un déploiement précédent → Promote to Production
```