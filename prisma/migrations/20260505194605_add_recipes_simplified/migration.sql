-- CreateEnum
CREATE TYPE "RecipeMealType" AS ENUM ('PETIT_DEJ', 'DEJEUNER', 'DINER', 'SNACK', 'DESSERT', 'BOISSON');

-- CreateEnum
CREATE TYPE "RecipeStatus" AS ENUM ('DRAFT', 'PUBLISHED', 'ARCHIVED');

-- CreateEnum
CREATE TYPE "IngredientCategory" AS ENUM ('PROTEINE', 'FECULENT', 'LEGUME', 'FRUIT', 'MATIERE_GRASSE', 'CONDIMENT', 'LAITIER', 'AUTRE');

-- CreateEnum
CREATE TYPE "AbonnementStatus" AS ENUM ('ACTIF', 'EXPIRE', 'ANNULE', 'SUSPENDU');

-- CreateEnum
CREATE TYPE "CommandType" AS ENUM ('REPAS', 'PRODUIT', 'ABONNEMENT', 'MIXTE');

-- CreateEnum
CREATE TYPE "MealCategory" AS ENUM ('PETIT_DEJEUNER', 'DEJEUNER', 'DINER', 'COLLATION');

-- CreateEnum
CREATE TYPE "ModeAbonnement" AS ENUM ('AUTONOME', 'LIVRAISON');

-- CreateEnum
CREATE TYPE "NotifType" AS ENUM ('EMAIL', 'WHATSAPP', 'IN_APP');

-- CreateEnum
CREATE TYPE "OrderStatus" AS ENUM ('EN_ATTENTE', 'CONFIRME', 'EN_PREPARATION', 'LIVRE', 'ANNULE');

-- CreateEnum
CREATE TYPE "PackType" AS ENUM ('DETOX_MINCEUR', 'SANTE', 'MAINTIEN');

-- CreateEnum
CREATE TYPE "PaymentMode" AS ENUM ('ORANGE_MONEY', 'MOOV_MONEY');

-- CreateEnum
CREATE TYPE "ProductCategory" AS ENUM ('CEREALES', 'BOISSONS', 'SANTE', 'FRAIS', 'EPICES');

-- CreateEnum
CREATE TYPE "ProfileType" AS ENUM ('MINCEUR', 'RE_EQUILIBRAGE', 'SANTE', 'PRATICITE', 'MOTIVATION', 'APPRENTISSAGE', 'MAINTIEN');

-- CreateEnum
CREATE TYPE "UserRole" AS ENUM ('UTILISATEUR', 'ADMIN');

-- CreateTable
CREATE TABLE "Abonnement" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "mode" "ModeAbonnement" NOT NULL DEFAULT 'AUTONOME',
    "statut" "AbonnementStatus" NOT NULL DEFAULT 'ACTIF',
    "dateDebut" TIMESTAMP(3) NOT NULL,
    "dateFin" TIMESTAMP(3) NOT NULL,
    "joursRestants" INTEGER NOT NULL,
    "repasValidations" JSONB NOT NULL DEFAULT '[]',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    "pack" "PackType" NOT NULL,

    CONSTRAINT "Abonnement_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Article" (
    "id" TEXT NOT NULL,
    "titre" TEXT NOT NULL,
    "slug" TEXT NOT NULL,
    "contenu" TEXT NOT NULL,
    "extrait" TEXT,
    "image" TEXT,
    "publie" BOOLEAN NOT NULL DEFAULT false,
    "auteurId" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Article_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Avis" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "produitId" TEXT NOT NULL,
    "note" INTEGER NOT NULL,
    "titre" TEXT,
    "commentaire" TEXT,
    "verifie" BOOLEAN NOT NULL DEFAULT false,
    "utilesCount" INTEGER NOT NULL DEFAULT 0,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Avis_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Commande" (
    "id" TEXT NOT NULL,
    "userId" TEXT,
    "telephoneInvite" TEXT,
    "numeroFacture" TEXT,
    "menuId" TEXT,
    "type" "CommandType" NOT NULL,
    "statut" "OrderStatus" NOT NULL DEFAULT 'EN_ATTENTE',
    "modePaiement" "PaymentMode",
    "montant" INTEGER NOT NULL,
    "items" JSONB NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Commande_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Menu" (
    "id" TEXT NOT NULL,
    "nom" TEXT NOT NULL,
    "description" TEXT,
    "categorie" "MealCategory" NOT NULL,
    "prix" INTEGER NOT NULL,
    "image" TEXT,
    "disponible" BOOLEAN NOT NULL DEFAULT true,
    "isSpecial" BOOLEAN NOT NULL DEFAULT false,
    "contenu" JSONB NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Menu_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Recette" (
    "id" TEXT NOT NULL,
    "slug" TEXT NOT NULL,
    "titre" TEXT NOT NULL,
    "sousTitre" TEXT,
    "intro" TEXT,
    "image" TEXT,
    "emoji" TEXT DEFAULT '🍲',
    "couleurFond" TEXT DEFAULT '#fff0c9',
    "typeRepas" "RecipeMealType" NOT NULL DEFAULT 'DEJEUNER',
    "cuisine" TEXT,
    "portions" INTEGER NOT NULL DEFAULT 2,
    "tempsPrepa" INTEGER,
    "tempsCuisson" INTEGER,
    "totalTemps" INTEGER,
    "difficulte" INTEGER DEFAULT 1,
    "coutEstime" INTEGER,
    "miamScore" TEXT DEFAULT 'A',
    "etapes" JSONB,
    "astuceChef" TEXT,
    "auteurId" TEXT,
    "valideParId" TEXT,
    "statut" "RecipeStatus" NOT NULL DEFAULT 'DRAFT',
    "publieLe" TIMESTAMP(3),
    "isFeatured" BOOLEAN NOT NULL DEFAULT false,
    "vues" INTEGER NOT NULL DEFAULT 0,
    "tags" TEXT[],
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Recette_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Ingredient" (
    "id" TEXT NOT NULL,
    "slug" TEXT NOT NULL,
    "nom" TEXT NOT NULL,
    "categorie" "IngredientCategory" NOT NULL DEFAULT 'AUTRE',
    "uniteParDefaut" TEXT,
    "kcal_100g" DOUBLE PRECISION,
    "proteines_100g" DOUBLE PRECISION,
    "glucides_100g" DOUBLE PRECISION,
    "lipides_100g" DOUBLE PRECISION,
    "fibres_100g" DOUBLE PRECISION,
    "isLocal" BOOLEAN NOT NULL DEFAULT false,

    CONSTRAINT "Ingredient_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "RecetteIngredient" (
    "id" TEXT NOT NULL,
    "recetteId" TEXT NOT NULL,
    "ingredientId" TEXT NOT NULL,
    "quantite" DOUBLE PRECISION,
    "unite" TEXT,
    "note" TEXT,
    "isOptionnel" BOOLEAN NOT NULL DEFAULT false,
    "groupe" TEXT,

    CONSTRAINT "RecetteIngredient_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "RecetteNutrition" (
    "recetteId" TEXT NOT NULL,
    "kcal_portion" DOUBLE PRECISION,
    "proteines" DOUBLE PRECISION,
    "glucides" DOUBLE PRECISION,
    "lipides" DOUBLE PRECISION,
    "fibres" DOUBLE PRECISION,

    CONSTRAINT "RecetteNutrition_pkey" PRIMARY KEY ("recetteId")
);

-- CreateTable
CREATE TABLE "Notification" (
    "id" TEXT NOT NULL,
    "userId" TEXT,
    "destGuest" TEXT,
    "type" "NotifType" NOT NULL,
    "categorie" TEXT,
    "titre" TEXT NOT NULL,
    "message" TEXT NOT NULL,
    "lu" BOOLEAN NOT NULL DEFAULT false,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Notification_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Pack" (
    "id" TEXT NOT NULL,
    "slug" TEXT NOT NULL,
    "nom" TEXT NOT NULL,
    "tagline" TEXT NOT NULL,
    "description" TEXT NOT NULL,
    "duree" INTEGER NOT NULL,
    "icon" TEXT NOT NULL DEFAULT '📦',
    "couleur" TEXT NOT NULL DEFAULT '#1f3817',
    "couleurFond" TEXT NOT NULL DEFAULT '#f0f7ed',
    "badge" TEXT,
    "avantages" TEXT[],
    "menuSample" TEXT[],
    "ideal" TEXT NOT NULL,
    "consultationRequise" BOOLEAN NOT NULL DEFAULT false,
    "actif" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    "options" JSONB,
    "packType" "PackType" NOT NULL,
    "prix21j" INTEGER,
    "prix30j" INTEGER,

    CONSTRAINT "Pack_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Lead" (
    "id" TEXT NOT NULL,
    "profil" "ProfileType" NOT NULL,
    "objectif" TEXT,
    "pathologie" TEXT,
    "contact" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Lead_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "PasswordResetToken" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "token" TEXT NOT NULL,
    "expiresAt" TIMESTAMP(3) NOT NULL,
    "used" BOOLEAN NOT NULL DEFAULT false,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "PasswordResetToken_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "PlanRepas" (
    "id" TEXT NOT NULL,
    "abonnementId" TEXT NOT NULL,
    "jour" INTEGER NOT NULL,
    "menuId" TEXT NOT NULL,
    "categorie" "MealCategory" NOT NULL,
    "valide" BOOLEAN NOT NULL DEFAULT false,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "PlanRepas_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Poids" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "valeur" DOUBLE PRECISION NOT NULL,
    "date" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Poids_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Produit" (
    "id" TEXT NOT NULL,
    "nom" TEXT NOT NULL,
    "description" TEXT,
    "categorie" "ProductCategory" NOT NULL,
    "tags" TEXT[],
    "prix" INTEGER NOT NULL,
    "prixPromo" INTEGER,
    "image" TEXT,
    "images" TEXT[],
    "disponible" BOOLEAN NOT NULL DEFAULT true,
    "stock" INTEGER NOT NULL DEFAULT 0,
    "valeurNutritionnelle" JSONB,
    "composition" JSONB,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Produit_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ProfilNutritionnel" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "profil" "ProfileType" NOT NULL,
    "objectif" TEXT,
    "pathologie" TEXT,
    "tempsCuisine" TEXT,
    "taille" DOUBLE PRECISION,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "ProfilNutritionnel_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ReponseQuestion" (
    "id" TEXT NOT NULL,
    "profilId" TEXT NOT NULL,
    "questionKey" TEXT NOT NULL,
    "reponse" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "ReponseQuestion_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Temoignage" (
    "id" TEXT NOT NULL,
    "nom" TEXT NOT NULL,
    "ville" TEXT NOT NULL,
    "programme" TEXT NOT NULL,
    "texte" TEXT NOT NULL,
    "initiales" TEXT NOT NULL,
    "actif" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Temoignage_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "User" (
    "id" TEXT NOT NULL,
    "email" TEXT NOT NULL,
    "password" TEXT NOT NULL,
    "nom" TEXT,
    "telephone" TEXT,
    "role" "UserRole" NOT NULL DEFAULT 'UTILISATEUR',
    "bloque" BOOLEAN NOT NULL DEFAULT false,
    "tokenVersion" INTEGER NOT NULL DEFAULT 0,
    "deletedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "User_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "UserPreferences" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "theme" TEXT NOT NULL DEFAULT 'auto',
    "unitesMesure" TEXT NOT NULL DEFAULT 'metric',
    "langue" TEXT NOT NULL DEFAULT 'fr',
    "emailActif" BOOLEAN NOT NULL DEFAULT true,
    "whatsappActif" BOOLEAN NOT NULL DEFAULT true,
    "inAppActif" BOOLEAN NOT NULL DEFAULT true,
    "notifCommandes" BOOLEAN NOT NULL DEFAULT true,
    "notifAbonnement" BOOLEAN NOT NULL DEFAULT true,
    "notifRappelRepas" BOOLEAN NOT NULL DEFAULT true,
    "notifNouveaux" BOOLEAN NOT NULL DEFAULT true,
    "consentAnalytics" BOOLEAN NOT NULL DEFAULT false,
    "consentMarketing" BOOLEAN NOT NULL DEFAULT false,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "UserPreferences_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "Abonnement_statut_idx" ON "Abonnement"("statut");

-- CreateIndex
CREATE INDEX "Abonnement_userId_idx" ON "Abonnement"("userId");

-- CreateIndex
CREATE UNIQUE INDEX "Article_slug_key" ON "Article"("slug");

-- CreateIndex
CREATE UNIQUE INDEX "Avis_userId_produitId_key" ON "Avis"("userId", "produitId");

-- CreateIndex
CREATE UNIQUE INDEX "Commande_numeroFacture_key" ON "Commande"("numeroFacture");

-- CreateIndex
CREATE INDEX "Commande_statut_idx" ON "Commande"("statut");

-- CreateIndex
CREATE INDEX "Commande_telephoneInvite_idx" ON "Commande"("telephoneInvite");

-- CreateIndex
CREATE INDEX "Commande_userId_idx" ON "Commande"("userId");

-- CreateIndex
CREATE INDEX "Menu_categorie_idx" ON "Menu"("categorie");

-- CreateIndex
CREATE INDEX "Menu_disponible_idx" ON "Menu"("disponible");

-- CreateIndex
CREATE UNIQUE INDEX "Recette_slug_key" ON "Recette"("slug");

-- CreateIndex
CREATE INDEX "Recette_typeRepas_idx" ON "Recette"("typeRepas");

-- CreateIndex
CREATE INDEX "Recette_statut_idx" ON "Recette"("statut");

-- CreateIndex
CREATE UNIQUE INDEX "Ingredient_slug_key" ON "Ingredient"("slug");

-- CreateIndex
CREATE INDEX "RecetteIngredient_recetteId_idx" ON "RecetteIngredient"("recetteId");

-- CreateIndex
CREATE INDEX "Notification_lu_idx" ON "Notification"("lu");

-- CreateIndex
CREATE INDEX "Notification_userId_idx" ON "Notification"("userId");

-- CreateIndex
CREATE INDEX "Notification_createdAt_idx" ON "Notification"("createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "Pack_slug_key" ON "Pack"("slug");

-- CreateIndex
CREATE UNIQUE INDEX "Pack_packType_key" ON "Pack"("packType");

-- CreateIndex
CREATE INDEX "Lead_createdAt_idx" ON "Lead"("createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "PasswordResetToken_token_key" ON "PasswordResetToken"("token");

-- CreateIndex
CREATE UNIQUE INDEX "PlanRepas_abonnementId_jour_categorie_key" ON "PlanRepas"("abonnementId", "jour", "categorie");

-- CreateIndex
CREATE UNIQUE INDEX "ProfilNutritionnel_userId_key" ON "ProfilNutritionnel"("userId");

-- CreateIndex
CREATE UNIQUE INDEX "User_email_key" ON "User"("email");

-- CreateIndex
CREATE UNIQUE INDEX "UserPreferences_userId_key" ON "UserPreferences"("userId");

-- AddForeignKey
ALTER TABLE "Abonnement" ADD CONSTRAINT "Abonnement_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Article" ADD CONSTRAINT "Article_auteurId_fkey" FOREIGN KEY ("auteurId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Avis" ADD CONSTRAINT "Avis_produitId_fkey" FOREIGN KEY ("produitId") REFERENCES "Produit"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Avis" ADD CONSTRAINT "Avis_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Commande" ADD CONSTRAINT "Commande_menuId_fkey" FOREIGN KEY ("menuId") REFERENCES "Menu"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Commande" ADD CONSTRAINT "Commande_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "RecetteIngredient" ADD CONSTRAINT "RecetteIngredient_recetteId_fkey" FOREIGN KEY ("recetteId") REFERENCES "Recette"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "RecetteIngredient" ADD CONSTRAINT "RecetteIngredient_ingredientId_fkey" FOREIGN KEY ("ingredientId") REFERENCES "Ingredient"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "RecetteNutrition" ADD CONSTRAINT "RecetteNutrition_recetteId_fkey" FOREIGN KEY ("recetteId") REFERENCES "Recette"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Notification" ADD CONSTRAINT "Notification_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PasswordResetToken" ADD CONSTRAINT "PasswordResetToken_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PlanRepas" ADD CONSTRAINT "PlanRepas_abonnementId_fkey" FOREIGN KEY ("abonnementId") REFERENCES "Abonnement"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PlanRepas" ADD CONSTRAINT "PlanRepas_menuId_fkey" FOREIGN KEY ("menuId") REFERENCES "Menu"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Poids" ADD CONSTRAINT "Poids_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ProfilNutritionnel" ADD CONSTRAINT "ProfilNutritionnel_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ReponseQuestion" ADD CONSTRAINT "ReponseQuestion_profilId_fkey" FOREIGN KEY ("profilId") REFERENCES "ProfilNutritionnel"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "UserPreferences" ADD CONSTRAINT "UserPreferences_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;
