--
-- PostgreSQL database dump
--

\restrict ZEG6AGWIzZcf39YGKeKdjJSqT1awVJ2dFNLB2GLS8SI93UpO6eyIhv6WfqGVfaw

-- Dumped from database version 18.4 (Ubuntu 18.4-1.pgdg24.04+1)
-- Dumped by pg_dump version 18.4 (Ubuntu 18.4-1.pgdg24.04+1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: public; Type: SCHEMA; Schema: -; Owner: -
--

-- *not* creating schema, since initdb creates it


--
-- Name: SCHEMA public; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON SCHEMA public IS '';


--
-- Name: AbonnementStatus; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public."AbonnementStatus" AS ENUM (
    'ACTIF',
    'EXPIRE',
    'ANNULE',
    'SUSPENDU'
);


--
-- Name: CommandType; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public."CommandType" AS ENUM (
    'REPAS',
    'PRODUIT',
    'ABONNEMENT',
    'MIXTE'
);


--
-- Name: GalerieTag; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public."GalerieTag" AS ENUM (
    'ATELIER_CUISINE',
    'EVENEMENT',
    'CLIENT',
    'PREPARATION',
    'EQUIPE',
    'PRESSE'
);


--
-- Name: IngredientCategory; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public."IngredientCategory" AS ENUM (
    'PROTEINE',
    'FECULENT',
    'LEGUME',
    'FRUIT',
    'MATIERE_GRASSE',
    'CONDIMENT',
    'LAITIER',
    'AUTRE'
);


--
-- Name: MealCategory; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public."MealCategory" AS ENUM (
    'PETIT_DEJEUNER',
    'DEJEUNER',
    'DINER',
    'COLLATION'
);


--
-- Name: MediaType; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public."MediaType" AS ENUM (
    'IMAGE',
    'VIDEO'
);


--
-- Name: ModeAbonnement; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public."ModeAbonnement" AS ENUM (
    'AUTONOME',
    'LIVRAISON'
);


--
-- Name: NotifType; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public."NotifType" AS ENUM (
    'EMAIL',
    'WHATSAPP',
    'IN_APP'
);


--
-- Name: OrderStatus; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public."OrderStatus" AS ENUM (
    'EN_ATTENTE',
    'CONFIRME',
    'EN_PREPARATION',
    'LIVRE',
    'ANNULE'
);


--
-- Name: PackType; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public."PackType" AS ENUM (
    'DETOX_MINCEUR',
    'SANTE',
    'MAINTIEN'
);


--
-- Name: PathologieCible; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public."PathologieCible" AS ENUM (
    'TOUS',
    'DIABETE',
    'HYPERTENSION',
    'CHOLESTEROL',
    'SURPOIDS'
);


--
-- Name: PaymentMode; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public."PaymentMode" AS ENUM (
    'ORANGE_MONEY',
    'MOOV_MONEY'
);


--
-- Name: PlateformeSource; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public."PlateformeSource" AS ENUM (
    'FACEBOOK',
    'INSTAGRAM',
    'X',
    'TIKTOK',
    'WHATSAPP_CHANNEL',
    'LINKEDIN',
    'YOUTUBE',
    'MEDIUM',
    'AUTRE'
);


--
-- Name: ProductCategory; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public."ProductCategory" AS ENUM (
    'CEREALES',
    'BOISSONS',
    'SANTE',
    'FRAIS',
    'EPICES'
);


--
-- Name: ProfileType; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public."ProfileType" AS ENUM (
    'MINCEUR',
    'RE_EQUILIBRAGE',
    'SANTE',
    'PRATICITE',
    'MOTIVATION',
    'APPRENTISSAGE',
    'MAINTIEN'
);


--
-- Name: RecipeMealType; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public."RecipeMealType" AS ENUM (
    'PETIT_DEJ',
    'DEJEUNER',
    'DINER',
    'SNACK',
    'DESSERT',
    'BOISSON'
);


--
-- Name: RecipeStatus; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public."RecipeStatus" AS ENUM (
    'DRAFT',
    'PUBLISHED',
    'ARCHIVED'
);


--
-- Name: SubscriberSource; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public."SubscriberSource" AS ENUM (
    'INSCRIPTION',
    'ADMIN',
    'COMMANDE'
);


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: Abonnement; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."Abonnement" (
    id text NOT NULL,
    "userId" text NOT NULL,
    mode public."ModeAbonnement" DEFAULT 'AUTONOME'::public."ModeAbonnement" NOT NULL,
    statut public."AbonnementStatus" DEFAULT 'ACTIF'::public."AbonnementStatus" NOT NULL,
    "dateDebut" timestamp(3) without time zone NOT NULL,
    "dateFin" timestamp(3) without time zone NOT NULL,
    "joursRestants" integer NOT NULL,
    "repasValidations" jsonb DEFAULT '[]'::jsonb NOT NULL,
    "autoRenouvellement" boolean DEFAULT false NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL,
    "programmeId" text,
    "formuleId" text,
    "regleVersion" integer DEFAULT 0 NOT NULL
);


--
-- Name: Article; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."Article" (
    id text NOT NULL,
    titre text NOT NULL,
    slug text NOT NULL,
    contenu text NOT NULL,
    extrait text,
    image text,
    publie boolean DEFAULT false NOT NULL,
    "auteurId" text NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


--
-- Name: ArticleSource; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."ArticleSource" (
    id text NOT NULL,
    "articleId" text NOT NULL,
    url text NOT NULL,
    plateforme public."PlateformeSource" NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: Avis; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."Avis" (
    id text NOT NULL,
    "userId" text NOT NULL,
    "produitId" text NOT NULL,
    note integer NOT NULL,
    titre text,
    commentaire text,
    verifie boolean DEFAULT false NOT NULL,
    "utilesCount" integer DEFAULT 0 NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: Commande; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."Commande" (
    id text NOT NULL,
    "userId" text,
    "telephoneInvite" text,
    "numeroFacture" text,
    "menuId" text,
    type public."CommandType" NOT NULL,
    statut public."OrderStatus" DEFAULT 'EN_ATTENTE'::public."OrderStatus" NOT NULL,
    notes text,
    "modePaiement" public."PaymentMode",
    montant integer NOT NULL,
    items jsonb NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


--
-- Name: DiagnosticRapide; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."DiagnosticRapide" (
    id text NOT NULL,
    pathologies jsonb NOT NULL,
    morphologie text NOT NULL,
    "eauQuotidienne" integer NOT NULL,
    "fruitsJours" integer NOT NULL,
    "legumesAssiette" integer NOT NULL,
    "sportMinutes" integer NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: FormuleMenu; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."FormuleMenu" (
    id text NOT NULL,
    "formuleId" text NOT NULL,
    "menuId" text NOT NULL,
    "pathologieCible" public."PathologieCible" DEFAULT 'TOUS'::public."PathologieCible" NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


--
-- Name: GalerieBanner; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."GalerieBanner" (
    id text NOT NULL,
    titre text NOT NULL,
    description text,
    actif boolean DEFAULT true NOT NULL,
    ordre integer DEFAULT 0 NOT NULL,
    "dateEvenement" timestamp(3) without time zone,
    lieu text,
    auteur text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


--
-- Name: GalerieMedia; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."GalerieMedia" (
    id text NOT NULL,
    type public."MediaType" NOT NULL,
    url text NOT NULL,
    thumbnail text,
    titre text,
    description text,
    tags public."GalerieTag"[],
    ordre integer DEFAULT 0 NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "bannerId" text NOT NULL
);


--
-- Name: Ingredient; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."Ingredient" (
    id text NOT NULL,
    slug text NOT NULL,
    nom text NOT NULL,
    categorie public."IngredientCategory" DEFAULT 'AUTRE'::public."IngredientCategory" NOT NULL,
    "uniteParDefaut" text,
    kcal_100g double precision,
    proteines_100g double precision,
    glucides_100g double precision,
    lipides_100g double precision,
    fibres_100g double precision,
    "isLocal" boolean DEFAULT false NOT NULL
);


--
-- Name: Lead; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."Lead" (
    id text NOT NULL,
    profil public."ProfileType" NOT NULL,
    objectif text,
    pathologie text,
    contact text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


--
-- Name: Menu; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."Menu" (
    id text NOT NULL,
    nom text NOT NULL,
    description text,
    categorie public."MealCategory" NOT NULL,
    prix integer NOT NULL,
    image text,
    disponible boolean DEFAULT true NOT NULL,
    "isSpecial" boolean DEFAULT false NOT NULL,
    contenu jsonb NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


--
-- Name: MenuDuJourAdmin; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."MenuDuJourAdmin" (
    id text NOT NULL,
    date text NOT NULL,
    categorie public."MealCategory" NOT NULL,
    "menuId" text NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


--
-- Name: NewsletterSubscriber; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."NewsletterSubscriber" (
    id text NOT NULL,
    email text NOT NULL,
    nom text,
    token text NOT NULL,
    actif boolean DEFAULT true NOT NULL,
    source public."SubscriberSource" NOT NULL,
    "userId" text,
    "desabonneLe" timestamp(3) without time zone,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


--
-- Name: Notification; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."Notification" (
    id text NOT NULL,
    "userId" text,
    "destGuest" text,
    type public."NotifType" NOT NULL,
    categorie text,
    titre text NOT NULL,
    message text NOT NULL,
    lu boolean DEFAULT false NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: Pack; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."Pack" (
    id text NOT NULL,
    slug text NOT NULL,
    nom text NOT NULL,
    tagline text NOT NULL,
    description text NOT NULL,
    icon text DEFAULT '📦'::text NOT NULL,
    couleur text DEFAULT '#1f3817'::text NOT NULL,
    "couleurFond" text DEFAULT '#f0f7ed'::text NOT NULL,
    badge text,
    avantages text[],
    "menuSample" text[],
    ideal text NOT NULL,
    "consultationRequise" boolean DEFAULT false NOT NULL,
    actif boolean DEFAULT true NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL,
    options jsonb,
    "packType" public."PackType" NOT NULL,
    "programmeId" text
);


--
-- Name: PasswordResetToken; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."PasswordResetToken" (
    id text NOT NULL,
    "userId" text NOT NULL,
    token text NOT NULL,
    "expiresAt" timestamp(3) without time zone NOT NULL,
    used boolean DEFAULT false NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: PlanRepas; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."PlanRepas" (
    id text NOT NULL,
    "abonnementId" text NOT NULL,
    jour integer NOT NULL,
    "menuId" text,
    categorie public."MealCategory" NOT NULL,
    valide boolean DEFAULT false NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "menuOriginalId" text,
    "regleAppliqueeId" text
);


--
-- Name: Poids; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."Poids" (
    id text NOT NULL,
    "userId" text NOT NULL,
    valeur double precision NOT NULL,
    date timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: Produit; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."Produit" (
    id text NOT NULL,
    nom text NOT NULL,
    description text,
    categorie public."ProductCategory" NOT NULL,
    tags text[],
    prix integer NOT NULL,
    "prixPromo" integer,
    image text,
    images text[],
    disponible boolean DEFAULT true NOT NULL,
    stock integer DEFAULT 0 NOT NULL,
    "valeurNutritionnelle" jsonb,
    composition jsonb,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


--
-- Name: ProfilNutritionnel; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."ProfilNutritionnel" (
    id text NOT NULL,
    "userId" text NOT NULL,
    profil public."ProfileType" NOT NULL,
    objectif text,
    pathologie text,
    "tempsCuisine" text,
    taille double precision,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL,
    "pathologiesCibles" text[] DEFAULT ARRAY[]::text[]
);


--
-- Name: Programme; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."Programme" (
    id text NOT NULL,
    slug text NOT NULL,
    nom text NOT NULL,
    tagline text,
    description text,
    icon text DEFAULT '📦'::text NOT NULL,
    couleur text DEFAULT '#1f3817'::text NOT NULL,
    "couleurFond" text DEFAULT '#f0f7ed'::text NOT NULL,
    badge text,
    "consultationRequise" boolean DEFAULT false NOT NULL,
    actif boolean DEFAULT true NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


--
-- Name: ProgrammeFormule; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."ProgrammeFormule" (
    id text NOT NULL,
    "programmeId" text NOT NULL,
    nom text NOT NULL,
    description text,
    duree integer NOT NULL,
    prix integer NOT NULL,
    "repasInclus" integer,
    "categoriesRepas" text[],
    "typeLivraison" text,
    "lienWhatsapp" text,
    ordre integer DEFAULT 0 NOT NULL,
    actif boolean DEFAULT true NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL,
    "pathologiesActives" boolean DEFAULT false NOT NULL,
    "pathologiesCibles" public."PathologieCible"[] DEFAULT ARRAY[]::public."PathologieCible"[]
);


--
-- Name: ProgrammeImage; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."ProgrammeImage" (
    id text NOT NULL,
    "programmeId" text NOT NULL,
    url text NOT NULL,
    leg text,
    ordre integer DEFAULT 0 NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: ProgrammeMessage; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."ProgrammeMessage" (
    id text NOT NULL,
    "programmeId" text NOT NULL,
    declencheur text NOT NULL,
    canal text NOT NULL,
    sujet text,
    corps text NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: ProgrammeRappel; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."ProgrammeRappel" (
    id text NOT NULL,
    "programmeId" text NOT NULL,
    declencheur text NOT NULL,
    canal text NOT NULL,
    "messageId" text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: PushSubscription; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."PushSubscription" (
    id text NOT NULL,
    "userId" text,
    endpoint text NOT NULL,
    p256dh text NOT NULL,
    auth text NOT NULL,
    "userAgent" text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


--
-- Name: Recette; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."Recette" (
    id text NOT NULL,
    slug text NOT NULL,
    titre text NOT NULL,
    "sousTitre" text,
    intro text,
    image text,
    emoji text DEFAULT '🍲'::text,
    "couleurFond" text DEFAULT '#fff0c9'::text,
    "typeRepas" public."RecipeMealType" DEFAULT 'DEJEUNER'::public."RecipeMealType" NOT NULL,
    cuisine text,
    portions integer DEFAULT 2 NOT NULL,
    "tempsPrepa" integer,
    "tempsCuisson" integer,
    "totalTemps" integer,
    difficulte integer DEFAULT 1,
    "coutEstime" integer,
    "miamScore" text DEFAULT 'A'::text,
    etapes jsonb,
    "astuceChef" text,
    "auteurId" text,
    "valideParId" text,
    statut public."RecipeStatus" DEFAULT 'DRAFT'::public."RecipeStatus" NOT NULL,
    "publieLe" timestamp(3) without time zone,
    "isFeatured" boolean DEFAULT false NOT NULL,
    vues integer DEFAULT 0 NOT NULL,
    tags text[],
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


--
-- Name: RecetteIngredient; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."RecetteIngredient" (
    id text NOT NULL,
    "recetteId" text NOT NULL,
    "ingredientId" text NOT NULL,
    quantite double precision,
    unite text,
    note text,
    "isOptionnel" boolean DEFAULT false NOT NULL,
    groupe text
);


--
-- Name: RecetteNutrition; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."RecetteNutrition" (
    "recetteId" text NOT NULL,
    kcal_portion double precision,
    proteines double precision,
    glucides double precision,
    lipides double precision,
    fibres double precision
);


--
-- Name: RegleSubstitutionPathologie; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."RegleSubstitutionPathologie" (
    id text NOT NULL,
    "pathologieCible" public."PathologieCible" NOT NULL,
    "menuExcluId" text NOT NULL,
    "menuSubstitueId" text,
    "formuleId" text,
    description text,
    actif boolean DEFAULT true NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL,
    version integer DEFAULT 1 NOT NULL
);


--
-- Name: ReponseQuestion; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."ReponseQuestion" (
    id text NOT NULL,
    "profilId" text NOT NULL,
    "questionKey" text NOT NULL,
    reponse text NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: Role; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."Role" (
    id text NOT NULL,
    nom text NOT NULL,
    description text,
    permissions text[],
    "isSystem" boolean DEFAULT false NOT NULL,
    couleur text DEFAULT '#1f3817'::text NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


--
-- Name: Temoignage; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."Temoignage" (
    id text NOT NULL,
    texte text,
    image text,
    actif boolean DEFAULT true NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: User; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."User" (
    id text NOT NULL,
    email text NOT NULL,
    password text NOT NULL,
    nom text,
    telephone text,
    "photoUrl" text,
    "roleId" text,
    "permissionOverlays" text[] DEFAULT ARRAY[]::text[],
    bloque boolean DEFAULT false NOT NULL,
    "tokenVersion" integer DEFAULT 0 NOT NULL,
    "deletedAt" timestamp(3) without time zone,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


--
-- Name: UserPreferences; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."UserPreferences" (
    id text NOT NULL,
    "userId" text NOT NULL,
    theme text DEFAULT 'auto'::text NOT NULL,
    "unitesMesure" text DEFAULT 'metric'::text NOT NULL,
    langue text DEFAULT 'fr'::text NOT NULL,
    "emailActif" boolean DEFAULT true NOT NULL,
    "whatsappActif" boolean DEFAULT true NOT NULL,
    "inAppActif" boolean DEFAULT true NOT NULL,
    "notifCommandes" boolean DEFAULT true NOT NULL,
    "notifAbonnement" boolean DEFAULT true NOT NULL,
    "notifRappelRepas" boolean DEFAULT true NOT NULL,
    "notifNouveaux" boolean DEFAULT true NOT NULL,
    "newsletterActif" boolean DEFAULT true NOT NULL,
    "consentAnalytics" boolean DEFAULT false NOT NULL,
    "consentMarketing" boolean DEFAULT false NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


--
-- Data for Name: Abonnement; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."Abonnement" (id, "userId", mode, statut, "dateDebut", "dateFin", "joursRestants", "repasValidations", "autoRenouvellement", "createdAt", "updatedAt", "programmeId", "formuleId", "regleVersion") FROM stdin;
cmph1e9ut007bdxqt6ndvnj8a	cmph1e9qd003idxqtjm4wiv6t	LIVRAISON	ACTIF	2026-05-22 14:50:38.975	2026-06-12 14:50:38.975	7	[]	f	2026-05-22 14:50:39.077	2026-06-05 13:35:20.671	cmph1e9220018dxqtp0l09nvm	cmph1e92h001adxqtq98dt80o	0
cmph1e9tt005sdxqt4upoof5l	cmph1e9pp003cdxqt9q5zsw1g	LIVRAISON	ACTIF	2026-05-22 14:50:38.975	2026-06-21 14:50:38.975	16	[]	f	2026-05-22 14:50:39.042	2026-06-05 13:35:20.671	cmph1e9220018dxqtp0l09nvm	cmph1e92h001adxqtq98dt80o	0
cmph1e9wd008wdxqtuctbg6c2	cmph1e9rb003rdxqt8icopbhq	AUTONOME	ACTIF	2026-05-22 14:50:38.975	2026-06-12 14:50:38.975	7	[]	f	2026-05-22 14:50:39.134	2026-06-05 13:35:20.677	cmph1e96x001zdxqtd1n1n2o7	cmph1e9730021dxqtmx1s3wnq	0
cmph1e9wq008ydxqt1tzgmw5u	cmph1e9rp003udxqtobyjv46r	LIVRAISON	ACTIF	2026-05-22 14:50:38.975	2026-06-12 14:50:38.975	7	[]	f	2026-05-22 14:50:39.146	2026-06-05 13:35:20.677	cmph1e9990028dxqta6zz0dyo	cmph1e99f002adxqtvh7rgbxv	0
cmph1e9t5003zdxqt49hiirq8	cmph1e9pf0039dxqtnrgge4q6	AUTONOME	ACTIF	2026-05-22 14:50:38.975	2026-06-12 14:50:38.975	7	[]	f	2026-05-22 14:50:39.017	2026-06-05 13:35:20.678	cmph1e9990028dxqta6zz0dyo	cmph1e99f002adxqtvh7rgbxv	0
cmph1e9vd007ydxqtc8ldtaff	cmph1e9qo003ldxqtv144jd8w	AUTONOME	ACTIF	2026-05-22 14:50:38.975	2026-06-12 14:50:38.975	7	[]	f	2026-05-22 14:50:39.097	2026-06-05 13:35:20.677	cmph1e96x001zdxqtd1n1n2o7	cmph1e9730021dxqtmx1s3wnq	0
cmph1e9ud006odxqttzpg6iah	cmph1e9q3003fdxqt0ji8nvta	AUTONOME	ACTIF	2026-05-22 14:50:38.975	2026-06-12 14:50:38.975	7	[]	f	2026-05-22 14:50:39.061	2026-06-05 13:35:20.673	cmph1e9220018dxqtp0l09nvm	cmph1e92h001adxqtq98dt80o	0
cmph1e9st003xdxqt3y0h8je1	cmph1e9ou0036dxqt2y574co4	LIVRAISON	ACTIF	2026-05-22 14:50:38.975	2026-06-21 14:50:38.975	16	[]	f	2026-05-22 14:50:39.005	2026-06-05 13:35:20.673	cmph1e96x001zdxqtd1n1n2o7	cmph1e9730021dxqtmx1s3wnq	1
cmph1e9vq0080dxqt5u0xwxsf	cmph1e9r2003odxqtbvx277nb	LIVRAISON	ACTIF	2026-05-22 14:50:38.975	2026-06-21 14:50:38.975	16	[]	f	2026-05-22 14:50:39.111	2026-06-05 13:35:20.674	cmph1e9220018dxqtp0l09nvm	cmph1e92h001adxqtq98dt80o	0
\.


--
-- Data for Name: Article; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."Article" (id, titre, slug, contenu, extrait, image, publie, "auteurId", "createdAt", "updatedAt") FROM stdin;
cmph1e90i000xdxqtujeaa155	Le fonio : la super-céréale africaine que vous ne connaissez pas encore	fonio-super-cereale-africaine	Le fonio (Digitaria exilis) est l'une des plus anciennes céréales cultivées en Afrique de l'Ouest. Au Burkina Faso, il constitue depuis des millénaires la base de nombreux repas traditionnels.\n\n**Pourquoi le fonio est exceptionnel**\n\nContrairement aux céréales modernes, le fonio présente une composition nutritionnelle remarquable :\n- **Sans gluten** : idéal pour les personnes intolérantes\n- **Acides aminés essentiels** : méthionine et cystéine, absents du blé et du riz\n- **Index glycémique bas** : énergie progressive, parfait pour les diabétiques\n- **Riche en fer et zinc** : essentiel contre l'anémie\n\n**Comment le cuisiner ?**\n\nRincez le fonio, cuisez dans 2× son volume d'eau pendant 5 minutes. Texture légèrement granuleuse, s'accompagne de sauces, légumes ou poisson.\n\nChez MIAM DIET, nous l'intégrons dans nos programmes MINCEUR et SANTÉ : bouillie au petit-déjeuner, couscous au déjeuner, soupe légère au dîner.	Cultivé depuis 5 000 ans en Afrique de l'Ouest, le fonio est bien plus qu'une céréale. Découvrez pourquoi les nutritionnistes du monde entier s'y intéressent.	\N	t	cmph1e8qb0006dxqtpzx1sefm	2026-05-22 14:50:37.986	2026-05-22 14:50:37.986
cmph1e90r000zdxqt9f9cyh73	5 recettes minceur à base de produits burkinabè	5-recettes-minceur-produits-burkinabe	La perte de poids durable repose sur un principe simple : moins de calories, suffisamment de nutriments. Voici 5 recettes minceur 100% burkinabè.\n\n**1. Smoothie bissap-gingembre (matin)**\n200ml jus de bissap non sucré, gingembre frais, citron, glaçons. 45 calories, anthocyanines qui favorisent le métabolisme.\n\n**2. Salade de fonio aux légumes verts (déjeuner)**\n150g fonio cuit, concombre, tomates, persil, citron, 1 c. huile. 320 calories, protéines complètes, fibres rassasiantes.\n\n**3. Soupe de moringa et légumes (dîner)**\nBouillon léger, 1 c. poudre de moringa, épinards, carottes. 180 calories, densité nutritionnelle maximale.\n\n**4. Noix de cajou-baobab (16h)**\n30g cajou + verre d'eau de baobab. 200 calories, coupe la faim jusqu'au dîner.\n\n**5. Tisane minceur du soir**\nCitronnelle, gingembre, moringa, citron. 0 calorie, drainage naturel.\n\nCes recettes correspondent exactement à notre programme **DÉTOX MINCEUR 21 jours**.	Perdre du poids ne rime pas avec manger fade. Ces 5 recettes utilisent des ingrédients locaux, délicieux et scientifiquement validés pour la perte de poids.	\N	t	cmph1e8qb0006dxqtpzx1sefm	2026-05-22 14:50:37.996	2026-05-22 14:50:37.996
cmph1e9110011dxqtbcz1cdr2	Diabète et alimentation au Burkina Faso : ce que votre médecin ne vous dit pas	diabete-alimentation-burkina-faso	Le diabète de type 2 est devenu une épidémie silencieuse au Burkina Faso. L'urbanisation et les aliments ultra-transformés importés en sont les principales causes.\n\n**Les aliments locaux à index glycémique bas**\n\n| Aliment | Index glycémique |\n|---------|-----------------|\n| Fonio | 58 |\n| Sorgho | 55 |\n| Haricots niébé | 42 |\n| Patate douce | 63 |\n| Riz blanc | 73 (à limiter) |\n\n**3 changements simples**\n\n1. Remplacez le riz blanc par du fonio ou du sorgho\n2. Buvez du bissap non sucré au lieu des jus industriels\n3. Ajoutez des haricots niébé à chaque repas pour ralentir l'absorption du sucre\n\nNotre programme **SANTÉ** est conçu pour les personnes diabétiques, en collaboration avec des nutritionnistes locaux.	Le diabète de type 2 touche 12% des adultes au Burkina Faso. L'alimentation locale peut être votre meilleure alliée.	\N	t	cmph1e8qb0006dxqtpzx1sefm	2026-05-22 14:50:38.005	2026-05-22 14:50:38.005
cmph1e91b0013dxqtjakxj053	Le jeûne du Ramadan : comment rompre le jeûne intelligemment	ramadan-nutrition-rompre-jeune	Le Ramadan présente des défis nutritionnels spécifiques. En Afrique de l'Ouest où les températures dépassent 40°C, ces défis sont amplifiés.\n\n**L'Iftar idéal selon MIAM DIET**\n\n1. **Dattes (2-3)** : sucres naturels pour normaliser la glycémie\n2. **Soupe légère** : réhydrate et prépare l'estomac\n3. **Protéines maigres** : poulet, poisson, légumineuses\n4. **Légumes** : fibres pour ralentir l'absorption\n5. **Glucides complexes** : fonio, mil, sorgho — pas de riz blanc\n\n**À éviter** : fritures, sucreries, sodas sucrés\n\nNotre **menu Iftar complet** est formulé par notre nutritionniste : dattes, harira, jus de tamarin, riz au poulet. 820 calories parfaitement équilibrées.	Durant le Ramadan, le corps subit des changements métaboliques importants. Voici comment bien s'alimenter à l'Iftar pour maintenir son énergie.	\N	t	cmph1e8qb0006dxqtpzx1sefm	2026-05-22 14:50:38.016	2026-05-22 14:50:38.016
cmph1e91k0015dxqtpmvz50tg	Pourquoi le moringa est l'arbre miracle de votre santé	moringa-arbre-miracle-sante	Le moringa est un arbre que vous avez probablement vu sans jamais savoir que ses feuilles constituent l'un des aliments les plus nutritifs au monde.\n\n**Composition pour 100g de feuilles fraîches**\n\n- Protéines : 9g (vs 3,5g épinards)\n- Fer : 4mg (25× plus que les épinards)\n- Vitamine C : 220mg (7× plus que l'orange)\n- Calcium : 440mg (4× plus que le lait)\n\n**Comment l'utiliser**\n\nEn poudre : 1 c. à café dans un smoothie le matin, ou dans une sauce en fin de cuisson.\nEn feuilles fraîches : soupes, salades, omelettes.\n\n**Pour qui ?**\n\nFemmes enceintes, enfants en croissance, personnes anémiques, diabétiques.\n\nNotre **poudre de moringa bio** est cueillie et séchée à basse température pour préserver tous les nutriments.	Le moringa pousse partout au Burkina Faso mais reste sous-utilisé. Sa composition nutritionnelle dépasse les "super-aliments" importés vendus à prix d'or.	\N	t	cmph1e8qb0006dxqtpzx1sefm	2026-05-22 14:50:38.024	2026-05-22 14:50:38.024
cmph1e91x0017dxqtdxlsta66	Programme rééquilibrage alimentaire 30 jours : votre plan semaine par semaine	programme-reequilibrage-alimentaire-30-jours	Le rééquilibrage alimentaire ne se concentre pas sur la restriction calorique mais sur la qualité et la régularité. Pas d'effet yoyo.\n\n**Semaine 1 — Nettoyage**\nSupprimer : sodas, biscuits, pain blanc, friture quotidienne.\nAjouter : 2L d'eau/jour, tisane de moringa matin, 1 fruit au goûter.\n\n**Semaine 2 — Rééquilibrage des macronutriments**\nLa règle de l'assiette MIAM :\n- 1/2 assiette : légumes\n- 1/4 assiette : protéines\n- 1/4 assiette : glucides complexes (fonio, sorgho, patate douce)\n\n**Semaine 3 — Gestion des fringales**\nFringales : eau, noix de cajou, fruit. Jamais de sucre blanc.\n\n**Semaine 4 — Ancrage et autonomie**\nÉvaluez vos progrès : énergie, sommeil, digestion, humeur.\n\nNotre programme **RE-ÉQUILIBRAGE 30 jours** reprend exactement ce protocole avec des menus préparés par notre équipe.	Un rééquilibrage alimentaire n'est pas un régime. C'est une transformation durable de vos habitudes. Notre protocole 30 jours adapté à la cuisine burkinabè.	\N	f	cmph1e8qb0006dxqtpzx1sefm	2026-05-22 14:50:38.037	2026-05-22 14:50:38.037
\.


--
-- Data for Name: ArticleSource; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."ArticleSource" (id, "articleId", url, plateforme, "createdAt") FROM stdin;
\.


--
-- Data for Name: Avis; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."Avis" (id, "userId", "produitId", note, titre, commentaire, verifie, "utilesCount", "createdAt") FROM stdin;
cmph1ea0300bbdxqtnj5p31yp	cmph1e9ou0036dxqt2y574co4	cmph1e8sd000cdxqthlo3sb73	5	\N	Qualité exceptionnelle, livraison rapide. Le fonio est délicieux et ma famille l'adore !	f	0	2026-05-22 14:50:39.267
cmph1ea0e00bddxqt3ud6beao	cmph1e9ou0036dxqt2y574co4	cmph1e8sj000ddxqtmwofe17r	4	\N	Très bon produit, conforme à la description. Je recommande vivement.	f	0	2026-05-22 14:50:39.279
cmph1ea1300bfdxqti8ee44ih	cmph1e9ou0036dxqt2y574co4	cmph1e8sp000edxqt8kabuqur	5	\N	Le miel est absolument parfait, on sent que c'est artisanal et authentique.	f	0	2026-05-22 14:50:39.303
cmph1ea1b00bhdxqteygss2ii	cmph1e9ou0036dxqt2y574co4	cmph1e8uc000fdxqt1x2oh11d	4	\N	L'infusion détox est efficace, je me sens plus légère depuis que je la consomme.	f	0	2026-05-22 14:50:39.311
cmph1ea1j00bjdxqtgt1ha0pw	cmph1e9pf0039dxqtnrgge4q6	cmph1e8ux000gdxqtkjwqj34s	5	\N	La poudre de moringa a transformé mon énergie matinale. Incroyable.	f	0	2026-05-22 14:50:39.319
cmph1ea1x00bldxqtmoc5q9yk	cmph1e9pf0039dxqtnrgge4q6	cmph1e8vd000hdxqtwzll7rxd	3	\N	Bon produit mais l'emballage pourrait être amélioré. Le goût est au rendez-vous.	f	0	2026-05-22 14:50:39.333
cmph1ea2400bndxqtdjh9o4xq	cmph1e9pf0039dxqtnrgge4q6	cmph1e8vs000idxqtx0gnddvs	4	\N	Le fonio bio est très bien, cuisson facile et goût authentique.	f	0	2026-05-22 14:50:39.341
cmph1ea2d00bpdxqt9t6zq9pt	cmph1e9pf0039dxqtnrgge4q6	cmph1e8w2000jdxqtgd6rdpdu	5	\N	Service client excellent. Mon programme santé avance très bien !	f	0	2026-05-22 14:50:39.35
\.


--
-- Data for Name: Commande; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."Commande" (id, "userId", "telephoneInvite", "numeroFacture", "menuId", type, statut, notes, "modePaiement", montant, items, "createdAt", "updatedAt") FROM stdin;
cmph1ea8p00dodxqtaawminbb	cmph1e9ou0036dxqt2y574co4	\N	\N	cmph1e8s0000adxqtdglpo03h	REPAS	EN_PREPARATION	Sans piment svp	ORANGE_MONEY	2500	[{"nom": "Riz sauce arachide", "quantite": 1}]	2026-05-22 14:50:38.975	2026-05-22 14:50:39.578
cmph1ea9100dqdxqtr3jsqqye	cmph1e9pf0039dxqtnrgge4q6	\N	\N	cmph1e8s5000bdxqt6lnetp0a	REPAS	CONFIRME	\N	MOOV_MONEY	3000	[{"nom": "Soupe de légumes", "quantite": 1}]	2026-05-22 14:50:38.975	2026-05-22 14:50:39.589
cmph1ea9800dsdxqt3apv4rs4	cmph1e9pp003cdxqt9q5zsw1g	\N	\N	cmph1e8re0007dxqtr6n83rfv	REPAS	EN_ATTENTE	\N	ORANGE_MONEY	1500	[{"nom": "Bouillie de mil", "quantite": 1}]	2026-05-22 14:50:38.975	2026-05-22 14:50:39.597
cmph1ea9f00dudxqtmle7ydrv	cmph1e9q3003fdxqt0ji8nvta	\N	\N	cmph1e8s0000adxqtdglpo03h	REPAS	LIVRE	Livré à domicile	ORANGE_MONEY	2500	[{"nom": "Tô sauce gombo", "quantite": 1}]	2026-05-21 14:50:38.975	2026-05-22 14:50:39.604
cmph1ea9q00dwdxqtnw07gw6u	cmph1e9ou0036dxqt2y574co4	\N	\N	\N	PRODUIT	CONFIRME	\N	ORANGE_MONEY	6300	[{"id": "cmph1e8sd000cdxqthlo3sb73", "nom": "Fonio bio du Burkina", "prix": 3500, "quantite": 2}, {"id": "cmph1e8sj000ddxqtmwofe17r", "nom": "Farine de patate douce orange", "prix": 2800, "quantite": 1}]	2026-05-20 14:50:38.975	2026-05-22 14:50:39.614
cmph1eaa000dydxqtk2r3bjit	cmph1e9qd003idxqtjm4wiv6t	\N	\N	\N	PRODUIT	LIVRE	\N	MOOV_MONEY	2200	[{"id": "cmph1e8sp000edxqt8kabuqur", "nom": "Sorgho décortiqué bio", "prix": 2200, "quantite": 1}]	2026-05-19 14:50:38.975	2026-05-22 14:50:39.624
cmph1eaa600e0dxqt82xn2d8j	cmph1e9qo003ldxqtv144jd8w	\N	\N	cmph1e8s0000adxqtdglpo03h	MIXTE	EN_PREPARATION	Commande mixte repas + produit	ORANGE_MONEY	5500	[{"nom": "Menu déjeuner", "prix": 2500, "quantite": 1}, {"id": "cmph1e8uc000fdxqt1x2oh11d", "nom": "Couscous de mil artisanal", "prix": 3000, "quantite": 2}]	2026-05-22 14:50:38.975	2026-05-22 14:50:39.631
cmph1eaaf00e2dxqtjgnsieql	\N	+22678901234	\N	cmph1e8s0000adxqtdglpo03h	REPAS	EN_ATTENTE	Client sans compte — livraison Secteur 22	\N	2500	[{"nom": "Riz sauce légumes", "quantite": 2}]	2026-05-22 11:50:38.975	2026-05-22 14:50:39.639
cmph1eaas00e4dxqtwvwzpbzz	cmph1e9r2003odxqtbvx277nb	\N	\N	\N	PRODUIT	ANNULE	Annulé par le client	ORANGE_MONEY	4500	[{"id": "cmph1e8ux000gdxqtkjwqj34s", "nom": "Café baobab bio torréfié", "prix": 4500, "quantite": 1}]	2026-05-18 14:50:38.975	2026-05-22 14:50:39.652
cmph1eab000e6dxqt48mkibgp	cmph1e9rb003rdxqt8icopbhq	\N	\N	cmph1e8re0007dxqtr6n83rfv	REPAS	LIVRE	\N	ORANGE_MONEY	1500	[{"nom": "Yaourt fruits tropicaux", "quantite": 1}]	2026-05-21 14:50:38.975	2026-05-22 14:50:39.66
cmpjf9dnr000gcp2tbpg7w117	cmph1e9ou0036dxqt2y574co4	\N	\N	cmph1e8s0000adxqtdglpo03h	REPAS	EN_PREPARATION	Sans piment svp	ORANGE_MONEY	2500	[{"nom": "Riz sauce arachide", "quantite": 1}]	2026-05-24 06:54:17.51	2026-05-24 06:54:17.703
cmpjf9do5000icp2tlqvpb4uw	cmph1e9pf0039dxqtnrgge4q6	\N	\N	cmph1e8s5000bdxqt6lnetp0a	REPAS	CONFIRME	\N	MOOV_MONEY	3000	[{"nom": "Soupe de légumes", "quantite": 1}]	2026-05-24 06:54:17.51	2026-05-24 06:54:17.718
cmpjf9dog000kcp2t231l086d	cmph1e9pp003cdxqt9q5zsw1g	\N	\N	cmph1e8re0007dxqtr6n83rfv	REPAS	EN_ATTENTE	\N	ORANGE_MONEY	1500	[{"nom": "Bouillie de mil", "quantite": 1}]	2026-05-24 06:54:17.51	2026-05-24 06:54:17.728
cmpjf9don000mcp2tqvi6j4ve	cmph1e9q3003fdxqt0ji8nvta	\N	\N	cmph1e8s0000adxqtdglpo03h	REPAS	LIVRE	Livré à domicile	ORANGE_MONEY	2500	[{"nom": "Tô sauce gombo", "quantite": 1}]	2026-05-23 06:54:17.51	2026-05-24 06:54:17.735
cmpjf9dp2000ocp2tuovu1unt	cmph1e9ou0036dxqt2y574co4	\N	\N	\N	PRODUIT	CONFIRME	\N	ORANGE_MONEY	6300	[{"id": "cmph1e8sd000cdxqthlo3sb73", "nom": "Fonio bio du Burkina", "prix": 3500, "quantite": 2}, {"id": "cmph1e8sj000ddxqtmwofe17r", "nom": "Farine de patate douce orange", "prix": 2800, "quantite": 1}]	2026-05-22 06:54:17.51	2026-05-24 06:54:17.75
cmpjf9dpc000qcp2tsk3mb3u2	cmph1e9qd003idxqtjm4wiv6t	\N	\N	\N	PRODUIT	LIVRE	\N	MOOV_MONEY	2200	[{"id": "cmph1e8sp000edxqt8kabuqur", "nom": "Sorgho décortiqué bio", "prix": 2200, "quantite": 1}]	2026-05-21 06:54:17.51	2026-05-24 06:54:17.761
cmpjf9dpp000scp2tbuwwhg0v	cmph1e9qo003ldxqtv144jd8w	\N	\N	cmph1e8s0000adxqtdglpo03h	MIXTE	EN_PREPARATION	Commande mixte repas + produit	ORANGE_MONEY	5500	[{"nom": "Menu déjeuner", "prix": 2500, "quantite": 1}, {"id": "cmph1e8uc000fdxqt1x2oh11d", "nom": "Couscous de mil artisanal", "prix": 3000, "quantite": 2}]	2026-05-24 06:54:17.51	2026-05-24 06:54:17.773
cmpjf9dq3000ucp2t7c65da7i	\N	+22678901234	\N	cmph1e8s0000adxqtdglpo03h	REPAS	EN_ATTENTE	Client sans compte — livraison Secteur 22	\N	2500	[{"nom": "Riz sauce légumes", "quantite": 2}]	2026-05-24 03:54:17.51	2026-05-24 06:54:17.785
cmpjf9dqk000wcp2tguq039nq	cmph1e9r2003odxqtbvx277nb	\N	\N	\N	PRODUIT	ANNULE	Annulé par le client	ORANGE_MONEY	4500	[{"id": "cmph1e8ux000gdxqtkjwqj34s", "nom": "Café baobab bio torréfié", "prix": 4500, "quantite": 1}]	2026-05-20 06:54:17.51	2026-05-24 06:54:17.805
cmpjf9dqt000ycp2tf2jnl6fv	cmph1e9rb003rdxqt8icopbhq	\N	\N	cmph1e8re0007dxqtr6n83rfv	REPAS	LIVRE	\N	ORANGE_MONEY	1500	[{"nom": "Yaourt fruits tropicaux", "quantite": 1}]	2026-05-23 06:54:17.51	2026-05-24 06:54:17.813
cmppdar3v00063p8zeh17looy	cmph1e9ou0036dxqt2y574co4	\N	\N	cmph1e8s0000adxqtdglpo03h	REPAS	EN_PREPARATION	Sans piment svp	ORANGE_MONEY	2500	[{"nom": "Riz sauce arachide", "quantite": 1}]	2026-05-28 10:45:59.521	2026-05-28 10:45:59.611
cmppdar4100083p8zuxkj6lfx	cmph1e9pf0039dxqtnrgge4q6	\N	\N	cmph1e8s5000bdxqt6lnetp0a	REPAS	CONFIRME	\N	MOOV_MONEY	3000	[{"nom": "Soupe de légumes", "quantite": 1}]	2026-05-28 10:45:59.521	2026-05-28 10:45:59.618
cmppdar47000a3p8zolf1k7d0	cmph1e9pp003cdxqt9q5zsw1g	\N	\N	cmph1e8re0007dxqtr6n83rfv	REPAS	EN_ATTENTE	\N	ORANGE_MONEY	1500	[{"nom": "Bouillie de mil", "quantite": 1}]	2026-05-28 10:45:59.521	2026-05-28 10:45:59.624
cmppdar4d000c3p8zijqayv1c	cmph1e9q3003fdxqt0ji8nvta	\N	\N	cmph1e8s0000adxqtdglpo03h	REPAS	LIVRE	Livré à domicile	ORANGE_MONEY	2500	[{"nom": "Tô sauce gombo", "quantite": 1}]	2026-05-27 10:45:59.521	2026-05-28 10:45:59.63
cmppdar4h000e3p8zc5qxa3dn	cmph1e9ou0036dxqt2y574co4	\N	\N	\N	PRODUIT	CONFIRME	\N	ORANGE_MONEY	6300	[{"id": "cmph1e8sd000cdxqthlo3sb73", "nom": "Fonio bio du Burkina", "prix": 3500, "quantite": 2}, {"id": "cmph1e8sj000ddxqtmwofe17r", "nom": "Farine de patate douce orange", "prix": 2800, "quantite": 1}]	2026-05-26 10:45:59.521	2026-05-28 10:45:59.633
cmppdar4n000g3p8z5wdp4bna	cmph1e9qd003idxqtjm4wiv6t	\N	\N	\N	PRODUIT	LIVRE	\N	MOOV_MONEY	2200	[{"id": "cmph1e8sp000edxqt8kabuqur", "nom": "Sorgho décortiqué bio", "prix": 2200, "quantite": 1}]	2026-05-25 10:45:59.521	2026-05-28 10:45:59.64
cmppdar4y000i3p8z3i7l2jln	cmph1e9qo003ldxqtv144jd8w	\N	\N	cmph1e8s0000adxqtdglpo03h	MIXTE	EN_PREPARATION	Commande mixte repas + produit	ORANGE_MONEY	5500	[{"nom": "Menu déjeuner", "prix": 2500, "quantite": 1}, {"id": "cmph1e8uc000fdxqt1x2oh11d", "nom": "Couscous de mil artisanal", "prix": 3000, "quantite": 2}]	2026-05-28 10:45:59.521	2026-05-28 10:45:59.65
cmppdar58000k3p8zwjqox2mt	\N	+22678901234	\N	cmph1e8s0000adxqtdglpo03h	REPAS	EN_ATTENTE	Client sans compte — livraison Secteur 22	\N	2500	[{"nom": "Riz sauce légumes", "quantite": 2}]	2026-05-28 07:45:59.521	2026-05-28 10:45:59.66
cmppdar5j000m3p8z68atqr5y	cmph1e9r2003odxqtbvx277nb	\N	\N	\N	PRODUIT	ANNULE	Annulé par le client	ORANGE_MONEY	4500	[{"id": "cmph1e8ux000gdxqtkjwqj34s", "nom": "Café baobab bio torréfié", "prix": 4500, "quantite": 1}]	2026-05-24 10:45:59.521	2026-05-28 10:45:59.672
cmppdar5p000o3p8ze4pcl4zg	cmph1e9rb003rdxqt8icopbhq	\N	\N	cmph1e8re0007dxqtr6n83rfv	REPAS	LIVRE	\N	ORANGE_MONEY	1500	[{"nom": "Yaourt fruits tropicaux", "quantite": 1}]	2026-05-27 10:45:59.521	2026-05-28 10:45:59.678
cmpy0wjm402juxsluib6g3k4y	cmph1e9ou0036dxqt2y574co4	\N	\N	cmph1e8s0000adxqtdglpo03h	REPAS	EN_PREPARATION	Sans piment svp	ORANGE_MONEY	2500	[{"nom": "Riz ou Tôt Local + Poulet / Carpe / Shinshar", "quantite": 1}]	2026-06-03 12:08:56.761	2026-06-03 12:08:56.908
cmpy0wjme02jwxslu2b4bz5w1	cmph1e9pf0039dxqtnrgge4q6	\N	\N	cmph1e8s5000bdxqt6lnetp0a	REPAS	CONFIRME	\N	MOOV_MONEY	3000	[{"nom": "Soupe Carpe ou Poulet + légumes + ¼ pain complet 1L", "quantite": 1}]	2026-06-03 12:08:56.761	2026-06-03 12:08:56.918
cmpy0wjmj02jyxslul2nrrgdd	cmph1e9pp003cdxqt9q5zsw1g	\N	\N	cmph1e8re0007dxqtr6n83rfv	REPAS	EN_ATTENTE	\N	ORANGE_MONEY	1500	[{"nom": "Petit Mil 0,5L", "quantite": 1}]	2026-06-03 12:08:56.761	2026-06-03 12:08:56.924
cmpy0wjms02k0xslujd98r55m	cmph1e9q3003fdxqt0ji8nvta	\N	\N	cmph1e8s0000adxqtdglpo03h	REPAS	LIVRE	Livré à domicile	ORANGE_MONEY	2500	[{"nom": "Riz ou Tôt Local + Poulet / Carpe / Shinshar", "quantite": 1}]	2026-06-02 12:08:56.761	2026-06-03 12:08:56.932
cmpy0wjn802k2xslu10haw2yu	cmph1e9ou0036dxqt2y574co4	\N	\N	\N	PRODUIT	CONFIRME	\N	ORANGE_MONEY	6300	[{"id": "cmph1e8sd000cdxqthlo3sb73", "nom": "Fonio bio du Burkina", "prix": 3500, "quantite": 2}, {"id": "cmph1e8sj000ddxqtmwofe17r", "nom": "Farine de patate douce orange", "prix": 2800, "quantite": 1}]	2026-06-01 12:08:56.761	2026-06-03 12:08:56.948
cmpy0wjng02k4xsluy8qwtjop	cmph1e9qd003idxqtjm4wiv6t	\N	\N	\N	PRODUIT	LIVRE	\N	MOOV_MONEY	2200	[{"id": "cmph1e8sp000edxqt8kabuqur", "nom": "Sorgho décortiqué bio", "prix": 2200, "quantite": 1}]	2026-05-31 12:08:56.761	2026-06-03 12:08:56.957
cmpy0wjno02k6xsluv2vniyf4	cmph1e9qo003ldxqtv144jd8w	\N	\N	cmph1e8s0000adxqtdglpo03h	MIXTE	EN_PREPARATION	Commande mixte repas + produit	ORANGE_MONEY	5500	[{"nom": "Riz ou Tôt Local + Poulet / Carpe / Shinshar", "prix": 2500, "quantite": 1}, {"id": "cmph1e8uc000fdxqt1x2oh11d", "nom": "Couscous de mil artisanal", "prix": 3000, "quantite": 2}]	2026-06-03 12:08:56.761	2026-06-03 12:08:56.965
cmpy0wjny02k8xslu86dduvzg	\N	+22678901234	\N	cmph1e8s0000adxqtdglpo03h	REPAS	EN_ATTENTE	Client sans compte — livraison Secteur 22	\N	2500	[{"nom": "Riz ou Tôt Local + Poulet / Carpe / Shinshar", "quantite": 2}]	2026-06-03 09:08:56.761	2026-06-03 12:08:56.975
cmpy0wjod02kaxslupk6k3idr	cmph1e9r2003odxqtbvx277nb	\N	\N	\N	PRODUIT	ANNULE	Annulé par le client	ORANGE_MONEY	4500	[{"id": "cmph1e8ux000gdxqtkjwqj34s", "nom": "Café baobab bio torréfié", "prix": 4500, "quantite": 1}]	2026-05-30 12:08:56.761	2026-06-03 12:08:56.989
cmpy0wjos02kcxslu9sdw3363	cmph1e9rb003rdxqt8icopbhq	\N	\N	cmph1e8re0007dxqtr6n83rfv	REPAS	LIVRE	\N	ORANGE_MONEY	1500	[{"nom": "Yaourt aux Fruits ou Fruits & Coco Râpée 500g", "quantite": 1}]	2026-06-02 12:08:56.761	2026-06-03 12:08:57.004
\.


--
-- Data for Name: DiagnosticRapide; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."DiagnosticRapide" (id, pathologies, morphologie, "eauQuotidienne", "fruitsJours", "legumesAssiette", "sportMinutes", "createdAt") FROM stdin;
cmpppaar70000sw7fybi7juy2	{"diabete": false, "diabeteYears": "", "hypertension": false, "hypertensionYears": ""}	NORMAL	1500	0	50	20	2026-05-28 16:21:33.811
cmpqx9x6t0001sw7fwf4r7tw9	{"diabete": false, "diabeteYears": "", "hypertension": false, "hypertensionYears": ""}	SURPOIDS	1500	2	50	20	2026-05-29 12:52:59.297
cmpsahyy20000lcv463d4dy2l	{"diabete": false, "diabeteYears": "", "hypertension": true, "hypertensionYears": "5–10 ans"}	SURPOIDS	1500	1	50	20	2026-05-30 11:50:56.018
cmpschlxj0000xjc0qbsioeg4	{"diabete": false, "diabeteYears": "", "hypertension": false, "hypertensionYears": ""}	SURPOIDS	1500	1	100	20	2026-05-30 12:46:38.306
cmpsfr03x00003ckijrdmlns8	{"diabete": false, "diabeteYears": "", "hypertension": false, "hypertensionYears": ""}	SURPOIDS	1500	2	100	60	2026-05-30 14:17:55.512
cmpsfymwp00013cki4uacyzfv	{"diabete": false, "diabeteYears": "", "hypertension": true, "hypertensionYears": ""}	OBESE	1500	2	100	20	2026-05-30 14:23:51.646
cmpsg5kv500023cki1326io7n	{"diabete": false, "diabeteYears": "", "hypertension": true, "hypertensionYears": ""}	SURPOIDS	500	2	25	0	2026-05-30 14:29:15.587
cmpsg9tj500033ckicbvrl5l0	{"diabete": false, "diabeteYears": "", "hypertension": true, "hypertensionYears": ""}	SURPOIDS	1500	2	100	20	2026-05-30 14:32:33.473
cmpu5wv3100043cki875a209w	{"diabete": false, "diabeteYears": "", "hypertension": false, "hypertensionYears": ""}	NORMAL	1500	2	100	0	2026-05-31 19:18:05.104
cmpu5xksj00053ckip1k2cd6b	{"diabete": false, "diabeteYears": "", "hypertension": false, "hypertensionYears": ""}	OBESE	1500	1	100	60	2026-05-31 19:18:38.467
cmpu80rlh00063ckio1kpdo4a	{"diabete": false, "diabeteYears": "", "hypertension": true, "hypertensionYears": "0–5 ans"}	OBESE	1500	2	100	60	2026-05-31 20:17:06.452
cmpu8c94g00073ckiui09geep	{"diabete": false, "diabeteYears": "", "hypertension": true, "hypertensionYears": "5–10 ans"}	OBESE	1500	2	100	20	2026-05-31 20:26:02.416
cmpv8orq7000apv8gigjnby36	{"diabete": false, "diabeteYears": "", "hypertension": false, "hypertensionYears": ""}	NORMAL	1500	2	100	20	2026-06-01 13:23:32.496
cmpvbh2fe000bpv8g43n4ypcc	{"diabete": false, "diabeteYears": "", "hypertension": false, "hypertensionYears": ""}	NORMAL	1500	2	100	60	2026-06-01 14:41:32.04
cmpweuib10000l3nmt5hl40cx	{"diabete": false, "diabeteYears": "", "hypertension": false, "hypertensionYears": ""}	NORMAL	1500	1	50	60	2026-06-02 09:03:44.173
cmpwewna80001l3nmxvx361mo	{"diabete": false, "diabeteYears": "", "hypertension": false, "hypertensionYears": ""}	NORMAL	1500	2	100	60	2026-06-02 09:05:23.936
cmpwf37kx0002l3nm8gprgs4e	{"diabete": false, "diabeteYears": "", "hypertension": false, "hypertensionYears": ""}	NORMAL	1500	0	100	20	2026-06-02 09:10:30.177
cmpwfn5bl0003l3nmbeoh58uv	{"diabete": false, "diabeteYears": "", "hypertension": false, "hypertensionYears": ""}	NORMAL	1500	2	100	60	2026-06-02 09:26:00.369
cmpwfu7wk0004l3nmddw42le8	{"diabete": false, "diabeteYears": "", "hypertension": false, "hypertensionYears": ""}	NORMAL	1500	2	100	60	2026-06-02 09:31:30.273
cmpwp9ijh000024sq2cnw0glz	{"diabete": false, "diabeteYears": "", "hypertension": false, "hypertensionYears": ""}	NORMAL	1500	2	100	60	2026-06-02 13:55:20.446
cmpwpec4o000124sqgd1xvj2m	{"diabete": false, "diabeteYears": "", "hypertension": false, "hypertensionYears": ""}	NORMAL	1500	2	100	60	2026-06-02 13:59:05.448
cmpwpimv9000224sqlgl33jbm	{"diabete": false, "diabeteYears": "", "hypertension": false, "hypertensionYears": ""}	NORMAL	1500	2	100	60	2026-06-02 14:02:25.971
cmpwueei6000qcb91bucm0ocn	{"diabete": false, "diabeteYears": "", "hypertension": false, "hypertensionYears": ""}	NORMAL	1500	2	100	60	2026-06-02 16:19:06.52
cmpxa9p9n0000128szqw8bhdh	{"diabete": false, "diabeteYears": "", "hypertension": false, "hypertensionYears": ""}	NORMAL	1500	2	100	0	2026-06-02 23:43:21.108
cmpxadwmv0001128s1zcv6y1s	{"diabete": false, "diabeteYears": "", "hypertension": false, "hypertensionYears": ""}	NORMAL	1500	2	100	60	2026-06-02 23:46:37.302
cmpz8z6kz0000step5tw55waz	{"diabete": false, "diabeteYears": "", "hypertension": false, "hypertensionYears": ""}	NORMAL	1500	2	100	60	2026-06-04 08:42:43.091
cmq12btlx0000sto5g9qo7dhg	{"diabete": true, "diabeteYears": "0–5 ans", "hypertension": true, "hypertensionYears": "5–10 ans"}	SURPOIDS	1500	1	100	20	2026-06-05 15:12:07.827
\.


--
-- Data for Name: FormuleMenu; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."FormuleMenu" (id, "formuleId", "menuId", "pathologieCible", "createdAt", "updatedAt") FROM stdin;
cmpi71csw00066ha8yx5gqm4u	cmph1e92r001cdxqtdwah1pb4	cmph1e8re0007dxqtr6n83rfv	TOUS	2026-05-23 10:16:20.241	2026-05-23 10:16:20.241
cmpi71ct200086ha80c655d4x	cmph1e92r001cdxqtdwah1pb4	cmph1e8rn0008dxqtusboptr5	TOUS	2026-05-23 10:16:20.246	2026-05-23 10:16:20.246
cmpi71ct5000a6ha8vvth2y7x	cmph1e92r001cdxqtdwah1pb4	cmph1e8ru0009dxqtuxbuory3	TOUS	2026-05-23 10:16:20.25	2026-05-23 10:16:20.25
cmpi71ct9000c6ha888zurxf4	cmph1e92r001cdxqtdwah1pb4	cmph1e8s0000adxqtdglpo03h	TOUS	2026-05-23 10:16:20.254	2026-05-23 10:16:20.254
cmpi71cth000e6ha8hvkzewh6	cmph1e92r001cdxqtdwah1pb4	cmph1e8s5000bdxqt6lnetp0a	TOUS	2026-05-23 10:16:20.261	2026-05-23 10:16:20.261
cmpi71cto000g6ha8fijarrda	cmph1e92u001edxqt2iz7a8eu	cmph1e8re0007dxqtr6n83rfv	TOUS	2026-05-23 10:16:20.268	2026-05-23 10:16:20.268
cmpi71ctu000i6ha89sbgjole	cmph1e92u001edxqt2iz7a8eu	cmph1e8rn0008dxqtusboptr5	TOUS	2026-05-23 10:16:20.274	2026-05-23 10:16:20.274
cmpi71cu1000k6ha8gq34qy1d	cmph1e92u001edxqt2iz7a8eu	cmph1e8ru0009dxqtuxbuory3	TOUS	2026-05-23 10:16:20.281	2026-05-23 10:16:20.281
cmpi71cu6000m6ha8ep2p1vch	cmph1e92u001edxqt2iz7a8eu	cmph1e8s0000adxqtdglpo03h	TOUS	2026-05-23 10:16:20.286	2026-05-23 10:16:20.286
cmpi71cua000o6ha8egkq979a	cmph1e92u001edxqt2iz7a8eu	cmph1e8s5000bdxqt6lnetp0a	TOUS	2026-05-23 10:16:20.29	2026-05-23 10:16:20.29
cmpi71cuh000q6ha8cpfypdue	cmph1e92z001gdxqtjoak9kyq	cmph1e8re0007dxqtr6n83rfv	TOUS	2026-05-23 10:16:20.298	2026-05-23 10:16:20.298
cmpi71cum000s6ha8rxt6o3eg	cmph1e92z001gdxqtjoak9kyq	cmph1e8rn0008dxqtusboptr5	TOUS	2026-05-23 10:16:20.303	2026-05-23 10:16:20.303
cmpi71cv0000u6ha80t8gan5m	cmph1e92z001gdxqtjoak9kyq	cmph1e8ru0009dxqtuxbuory3	TOUS	2026-05-23 10:16:20.316	2026-05-23 10:16:20.316
cmpi71cv5000w6ha8orys18a9	cmph1e92z001gdxqtjoak9kyq	cmph1e8s0000adxqtdglpo03h	TOUS	2026-05-23 10:16:20.321	2026-05-23 10:16:20.321
cmpi71cvb000y6ha85ixs3eg2	cmph1e92z001gdxqtjoak9kyq	cmph1e8s5000bdxqt6lnetp0a	TOUS	2026-05-23 10:16:20.327	2026-05-23 10:16:20.327
cmpi71cvf00106ha8qyilkw36	cmph1e939001idxqtod653edd	cmph1e8re0007dxqtr6n83rfv	TOUS	2026-05-23 10:16:20.332	2026-05-23 10:16:20.332
cmpi71cvq00126ha829f1q905	cmph1e939001idxqtod653edd	cmph1e8rn0008dxqtusboptr5	TOUS	2026-05-23 10:16:20.343	2026-05-23 10:16:20.343
cmpi71cvt00146ha8974gemrx	cmph1e939001idxqtod653edd	cmph1e8ru0009dxqtuxbuory3	TOUS	2026-05-23 10:16:20.346	2026-05-23 10:16:20.346
cmpi71cvx00166ha8zxuyciwr	cmph1e939001idxqtod653edd	cmph1e8s0000adxqtdglpo03h	TOUS	2026-05-23 10:16:20.35	2026-05-23 10:16:20.35
cmpi71cw300186ha8qbno3o95	cmph1e939001idxqtod653edd	cmph1e8s5000bdxqt6lnetp0a	TOUS	2026-05-23 10:16:20.355	2026-05-23 10:16:20.355
cmpi71cw9001a6ha8tupmn8mp	cmph1e97k0027dxqtoatbqnxi	cmph1e8re0007dxqtr6n83rfv	TOUS	2026-05-23 10:16:20.361	2026-05-23 10:16:20.361
cmpi71cwh001c6ha83owgdf0y	cmph1e97k0027dxqtoatbqnxi	cmph1e8rn0008dxqtusboptr5	TOUS	2026-05-23 10:16:20.369	2026-05-23 10:16:20.369
cmpi71cwm001e6ha8atcyamoe	cmph1e97k0027dxqtoatbqnxi	cmph1e8ru0009dxqtuxbuory3	TOUS	2026-05-23 10:16:20.375	2026-05-23 10:16:20.375
cmpi71cwt001g6ha8juvwlciy	cmph1e97k0027dxqtoatbqnxi	cmph1e8s0000adxqtdglpo03h	TOUS	2026-05-23 10:16:20.381	2026-05-23 10:16:20.381
cmpi71cwx001i6ha8eh6lf49m	cmph1e97k0027dxqtoatbqnxi	cmph1e8s5000bdxqt6lnetp0a	TOUS	2026-05-23 10:16:20.386	2026-05-23 10:16:20.386
cmpi71cx7001k6ha8zwwt7ee7	cmph1e99f002adxqtvh7rgbxv	cmph1e8re0007dxqtr6n83rfv	TOUS	2026-05-23 10:16:20.395	2026-05-23 10:16:20.395
cmpi71cxc001m6ha84z1csvsq	cmph1e99f002adxqtvh7rgbxv	cmph1e8rn0008dxqtusboptr5	TOUS	2026-05-23 10:16:20.4	2026-05-23 10:16:20.4
cmpi71cxg001o6ha8ytmtnvft	cmph1e99f002adxqtvh7rgbxv	cmph1e8ru0009dxqtuxbuory3	TOUS	2026-05-23 10:16:20.404	2026-05-23 10:16:20.404
cmpi71cxk001q6ha8l2tsnxr3	cmph1e99f002adxqtvh7rgbxv	cmph1e8s0000adxqtdglpo03h	TOUS	2026-05-23 10:16:20.408	2026-05-23 10:16:20.408
cmpi71cxo001s6ha87lf8cxrk	cmph1e99f002adxqtvh7rgbxv	cmph1e8s5000bdxqt6lnetp0a	TOUS	2026-05-23 10:16:20.413	2026-05-23 10:16:20.413
cmpi71cxy001u6ha8e27yjtyy	cmph1e99s002gdxqt2oyy2dz4	cmph1e8re0007dxqtr6n83rfv	TOUS	2026-05-23 10:16:20.422	2026-05-23 10:16:20.422
cmpi71cy2001w6ha8sjvpvs33	cmph1e99s002gdxqt2oyy2dz4	cmph1e8rn0008dxqtusboptr5	TOUS	2026-05-23 10:16:20.426	2026-05-23 10:16:20.426
cmpi71cy9001y6ha8oqtlcq8b	cmph1e99s002gdxqt2oyy2dz4	cmph1e8ru0009dxqtuxbuory3	TOUS	2026-05-23 10:16:20.433	2026-05-23 10:16:20.433
cmpi71cyk00206ha88ftoa0tv	cmph1e99s002gdxqt2oyy2dz4	cmph1e8s0000adxqtdglpo03h	TOUS	2026-05-23 10:16:20.444	2026-05-23 10:16:20.444
cmpi71cyp00226ha8e9t3592t	cmph1e99s002gdxqt2oyy2dz4	cmph1e8s5000bdxqt6lnetp0a	TOUS	2026-05-23 10:16:20.449	2026-05-23 10:16:20.449
cmpi71cyx00246ha8aljz8il8	cmph1e941001sdxqtl32ttnxl	cmph1e8re0007dxqtr6n83rfv	TOUS	2026-05-23 10:16:20.457	2026-05-23 10:16:20.457
cmpi71cz500266ha8u66naszn	cmph1e941001sdxqtl32ttnxl	cmph1e8rn0008dxqtusboptr5	TOUS	2026-05-23 10:16:20.466	2026-05-23 10:16:20.466
cmpi71cza00286ha8t8y2zhuj	cmph1e941001sdxqtl32ttnxl	cmph1e8ru0009dxqtuxbuory3	TOUS	2026-05-23 10:16:20.471	2026-05-23 10:16:20.471
cmpi71czg002a6ha8my8plq0f	cmph1e941001sdxqtl32ttnxl	cmph1e8s0000adxqtdglpo03h	TOUS	2026-05-23 10:16:20.476	2026-05-23 10:16:20.476
cmpi71czj002c6ha8tj03xr7g	cmph1e941001sdxqtl32ttnxl	cmph1e8s5000bdxqt6lnetp0a	TOUS	2026-05-23 10:16:20.48	2026-05-23 10:16:20.48
cmpi71czo002e6ha8ydwmumb8	cmph1e949001udxqt8kbqtda0	cmph1e8re0007dxqtr6n83rfv	TOUS	2026-05-23 10:16:20.484	2026-05-23 10:16:20.484
cmpi71czt002g6ha82vpbbg0k	cmph1e949001udxqt8kbqtda0	cmph1e8rn0008dxqtusboptr5	TOUS	2026-05-23 10:16:20.489	2026-05-23 10:16:20.489
cmpi71d06002i6ha8h1wicl41	cmph1e949001udxqt8kbqtda0	cmph1e8ru0009dxqtuxbuory3	TOUS	2026-05-23 10:16:20.503	2026-05-23 10:16:20.503
cmpi71d0d002k6ha8ldx71rln	cmph1e949001udxqt8kbqtda0	cmph1e8s0000adxqtdglpo03h	TOUS	2026-05-23 10:16:20.509	2026-05-23 10:16:20.509
cmpi71d0h002m6ha8vjz3mpko	cmph1e949001udxqt8kbqtda0	cmph1e8s5000bdxqt6lnetp0a	TOUS	2026-05-23 10:16:20.514	2026-05-23 10:16:20.514
cmpi71d0m002o6ha81mznd2aa	cmph1e94d001wdxqtyf8v5jh6	cmph1e8re0007dxqtr6n83rfv	TOUS	2026-05-23 10:16:20.518	2026-05-23 10:16:20.518
cmpi71d0q002q6ha86isvi69f	cmph1e94d001wdxqtyf8v5jh6	cmph1e8rn0008dxqtusboptr5	TOUS	2026-05-23 10:16:20.523	2026-05-23 10:16:20.523
cmpi71d0z002s6ha8goct9yxx	cmph1e94d001wdxqtyf8v5jh6	cmph1e8ru0009dxqtuxbuory3	TOUS	2026-05-23 10:16:20.531	2026-05-23 10:16:20.531
cmpi71d13002u6ha80o53b3sf	cmph1e94d001wdxqtyf8v5jh6	cmph1e8s0000adxqtdglpo03h	TOUS	2026-05-23 10:16:20.536	2026-05-23 10:16:20.536
cmpi71d18002w6ha88tuuhery	cmph1e94d001wdxqtyf8v5jh6	cmph1e8s5000bdxqt6lnetp0a	TOUS	2026-05-23 10:16:20.54	2026-05-23 10:16:20.54
cmpi71d1b002y6ha86xwjteqv	cmph1e94i001ydxqt154vl2rm	cmph1e8re0007dxqtr6n83rfv	TOUS	2026-05-23 10:16:20.544	2026-05-23 10:16:20.544
cmpi71d1l00306ha87n2a7dvz	cmph1e94i001ydxqt154vl2rm	cmph1e8rn0008dxqtusboptr5	TOUS	2026-05-23 10:16:20.553	2026-05-23 10:16:20.553
cmpi71d1u00326ha817qlyuri	cmph1e94i001ydxqt154vl2rm	cmph1e8ru0009dxqtuxbuory3	TOUS	2026-05-23 10:16:20.562	2026-05-23 10:16:20.562
cmpi71d1y00346ha8pjpduqc7	cmph1e94i001ydxqt154vl2rm	cmph1e8s0000adxqtdglpo03h	TOUS	2026-05-23 10:16:20.566	2026-05-23 10:16:20.566
cmpi71d2l00366ha8j2i9efza	cmph1e94i001ydxqt154vl2rm	cmph1e8s5000bdxqt6lnetp0a	TOUS	2026-05-23 10:16:20.59	2026-05-23 10:16:20.59
cmpi71d2q00386ha86yhxoly8	cmph1e93d001kdxqt93zk81a8	cmph1e8re0007dxqtr6n83rfv	TOUS	2026-05-23 10:16:20.594	2026-05-23 10:16:20.594
cmpi71d2u003a6ha8e49ro6k3	cmph1e93d001kdxqt93zk81a8	cmph1e8rn0008dxqtusboptr5	TOUS	2026-05-23 10:16:20.598	2026-05-23 10:16:20.598
cmpi71d2x003c6ha85k73vxym	cmph1e93d001kdxqt93zk81a8	cmph1e8ru0009dxqtuxbuory3	TOUS	2026-05-23 10:16:20.602	2026-05-23 10:16:20.602
cmpi71d34003e6ha8grjvjpuw	cmph1e93d001kdxqt93zk81a8	cmph1e8s0000adxqtdglpo03h	TOUS	2026-05-23 10:16:20.608	2026-05-23 10:16:20.608
cmpi71d3c003g6ha8gr93zr5y	cmph1e93d001kdxqt93zk81a8	cmph1e8s5000bdxqt6lnetp0a	TOUS	2026-05-23 10:16:20.616	2026-05-23 10:16:20.616
cmpi71d3g003i6ha81de4v8oa	cmph1e93j001mdxqt9610fl6t	cmph1e8re0007dxqtr6n83rfv	TOUS	2026-05-23 10:16:20.621	2026-05-23 10:16:20.621
cmpi71d3m003k6ha81ggq7nnu	cmph1e93j001mdxqt9610fl6t	cmph1e8rn0008dxqtusboptr5	TOUS	2026-05-23 10:16:20.626	2026-05-23 10:16:20.626
cmpi71d3p003m6ha8gh379qwj	cmph1e93j001mdxqt9610fl6t	cmph1e8ru0009dxqtuxbuory3	TOUS	2026-05-23 10:16:20.63	2026-05-23 10:16:20.63
cmpi71d3t003o6ha8em7qwlcf	cmph1e93j001mdxqt9610fl6t	cmph1e8s0000adxqtdglpo03h	TOUS	2026-05-23 10:16:20.634	2026-05-23 10:16:20.634
cmpi71d40003q6ha8z1g6nq40	cmph1e93j001mdxqt9610fl6t	cmph1e8s5000bdxqt6lnetp0a	TOUS	2026-05-23 10:16:20.64	2026-05-23 10:16:20.64
cmpi71d44003s6ha8jp4gzbs4	cmph1e93p001odxqtay7jxswd	cmph1e8re0007dxqtr6n83rfv	TOUS	2026-05-23 10:16:20.644	2026-05-23 10:16:20.644
cmpi71d4c003u6ha8fuxqsu0o	cmph1e93p001odxqtay7jxswd	cmph1e8rn0008dxqtusboptr5	TOUS	2026-05-23 10:16:20.652	2026-05-23 10:16:20.652
cmpi71d4g003w6ha8l45v0u34	cmph1e93p001odxqtay7jxswd	cmph1e8ru0009dxqtuxbuory3	TOUS	2026-05-23 10:16:20.657	2026-05-23 10:16:20.657
cmpi71d4m003y6ha89l82purv	cmph1e93p001odxqtay7jxswd	cmph1e8s0000adxqtdglpo03h	TOUS	2026-05-23 10:16:20.662	2026-05-23 10:16:20.662
cmpi71d4q00406ha8dk0q8yvo	cmph1e93p001odxqtay7jxswd	cmph1e8s5000bdxqt6lnetp0a	TOUS	2026-05-23 10:16:20.666	2026-05-23 10:16:20.666
cmpi71d4v00426ha8tmhcwfxj	cmph1e93t001qdxqty5xup0fk	cmph1e8re0007dxqtr6n83rfv	TOUS	2026-05-23 10:16:20.671	2026-05-23 10:16:20.671
cmpi71d5500446ha8gs0rlfbi	cmph1e93t001qdxqty5xup0fk	cmph1e8rn0008dxqtusboptr5	TOUS	2026-05-23 10:16:20.681	2026-05-23 10:16:20.681
cmpi71d5a00466ha8zz1n6ab5	cmph1e93t001qdxqty5xup0fk	cmph1e8ru0009dxqtuxbuory3	TOUS	2026-05-23 10:16:20.686	2026-05-23 10:16:20.686
cmpi71d5e00486ha8s4cblzep	cmph1e93t001qdxqty5xup0fk	cmph1e8s0000adxqtdglpo03h	TOUS	2026-05-23 10:16:20.69	2026-05-23 10:16:20.69
cmpi71d5h004a6ha8wwnsd3hc	cmph1e93t001qdxqty5xup0fk	cmph1e8s5000bdxqt6lnetp0a	TOUS	2026-05-23 10:16:20.694	2026-05-23 10:16:20.694
cmpi71d5r004c6ha8w8v3ao4o	cmph1e9730021dxqtmx1s3wnq	cmph1e8re0007dxqtr6n83rfv	TOUS	2026-05-23 10:16:20.703	2026-05-23 10:16:20.703
cmpi71d60004e6ha8t8mdiyw6	cmph1e9730021dxqtmx1s3wnq	cmph1e8rn0008dxqtusboptr5	TOUS	2026-05-23 10:16:20.712	2026-05-23 10:16:20.712
cmpi71d63004g6ha8zm7vp27n	cmph1e9730021dxqtmx1s3wnq	cmph1e8ru0009dxqtuxbuory3	TOUS	2026-05-23 10:16:20.716	2026-05-23 10:16:20.716
cmpi71d67004i6ha81v6s0r6b	cmph1e9730021dxqtmx1s3wnq	cmph1e8s0000adxqtdglpo03h	TOUS	2026-05-23 10:16:20.72	2026-05-23 10:16:20.72
cmpi71d6d004k6ha8w1unhcbc	cmph1e9730021dxqtmx1s3wnq	cmph1e8s5000bdxqt6lnetp0a	TOUS	2026-05-23 10:16:20.725	2026-05-23 10:16:20.725
cmpi71d6j004m6ha8vvzi5vsm	cmph1e9770023dxqtnsuhv8ln	cmph1e8re0007dxqtr6n83rfv	TOUS	2026-05-23 10:16:20.731	2026-05-23 10:16:20.731
cmpi71d8c00566ha8zhtfj1gb	cmph1e99v002idxqtixs5epw7	cmph1e8re0007dxqtr6n83rfv	TOUS	2026-05-23 10:16:20.796	2026-05-23 10:16:20.796
cmpi71d8i00586ha84ywedmno	cmph1e99v002idxqtixs5epw7	cmph1e8rn0008dxqtusboptr5	TOUS	2026-05-23 10:16:20.802	2026-05-23 10:16:20.802
cmpi71d8m005a6ha8wcu3p5k2	cmph1e99v002idxqtixs5epw7	cmph1e8ru0009dxqtuxbuory3	TOUS	2026-05-23 10:16:20.807	2026-05-23 10:16:20.807
cmpi71d8w005c6ha8qz6wppsp	cmph1e99v002idxqtixs5epw7	cmph1e8s0000adxqtdglpo03h	TOUS	2026-05-23 10:16:20.817	2026-05-23 10:16:20.817
cmpi71d92005e6ha8qokgpld7	cmph1e99v002idxqtixs5epw7	cmph1e8s5000bdxqt6lnetp0a	TOUS	2026-05-23 10:16:20.823	2026-05-23 10:16:20.823
cmpi71d98005g6ha8c1vkfk5h	cmph1e9a1002kdxqtcwjp60px	cmph1e8re0007dxqtr6n83rfv	TOUS	2026-05-23 10:16:20.828	2026-05-23 10:16:20.828
cmpi71d9e005i6ha86ousovf6	cmph1e9a1002kdxqtcwjp60px	cmph1e8rn0008dxqtusboptr5	TOUS	2026-05-23 10:16:20.834	2026-05-23 10:16:20.834
cmpi71d9i005k6ha81tu7d3jj	cmph1e9a1002kdxqtcwjp60px	cmph1e8ru0009dxqtuxbuory3	TOUS	2026-05-23 10:16:20.838	2026-05-23 10:16:20.838
cmpi71d9t005m6ha8and2h6h5	cmph1e9a1002kdxqtcwjp60px	cmph1e8s0000adxqtdglpo03h	TOUS	2026-05-23 10:16:20.849	2026-05-23 10:16:20.849
cmpi71d9y005o6ha8olm5yal7	cmph1e9a1002kdxqtcwjp60px	cmph1e8s5000bdxqt6lnetp0a	TOUS	2026-05-23 10:16:20.854	2026-05-23 10:16:20.854
cmpi71da2005q6ha88wi1nxro	cmph1e9a8002mdxqtxw5pka85	cmph1e8re0007dxqtr6n83rfv	TOUS	2026-05-23 10:16:20.858	2026-05-23 10:16:20.858
cmpi71da5005s6ha8t3d4zykh	cmph1e9a8002mdxqtxw5pka85	cmph1e8rn0008dxqtusboptr5	TOUS	2026-05-23 10:16:20.862	2026-05-23 10:16:20.862
cmpi71dab005u6ha86spumal2	cmph1e9a8002mdxqtxw5pka85	cmph1e8ru0009dxqtuxbuory3	TOUS	2026-05-23 10:16:20.867	2026-05-23 10:16:20.867
cmpi71dak005w6ha87ukv57iw	cmph1e9a8002mdxqtxw5pka85	cmph1e8s0000adxqtdglpo03h	TOUS	2026-05-23 10:16:20.877	2026-05-23 10:16:20.877
cmpi71das005y6ha8dktm8hm4	cmph1e9a8002mdxqtxw5pka85	cmph1e8s5000bdxqt6lnetp0a	TOUS	2026-05-23 10:16:20.884	2026-05-23 10:16:20.884
cmpi71dav00606ha8eoeakmjb	cmph1e9ag002odxqtr7luvx6k	cmph1e8re0007dxqtr6n83rfv	TOUS	2026-05-23 10:16:20.888	2026-05-23 10:16:20.888
cmpi71db100626ha8juvdcyr9	cmph1e9ag002odxqtr7luvx6k	cmph1e8rn0008dxqtusboptr5	TOUS	2026-05-23 10:16:20.893	2026-05-23 10:16:20.893
cmpi71db500646ha8oo91k7vx	cmph1e9ag002odxqtr7luvx6k	cmph1e8ru0009dxqtuxbuory3	TOUS	2026-05-23 10:16:20.898	2026-05-23 10:16:20.898
cmpi71dbb00666ha85br5v0ii	cmph1e9ag002odxqtr7luvx6k	cmph1e8s0000adxqtdglpo03h	TOUS	2026-05-23 10:16:20.903	2026-05-23 10:16:20.903
cmpi71dbl00686ha8oq6uivad	cmph1e9ag002odxqtr7luvx6k	cmph1e8s5000bdxqt6lnetp0a	TOUS	2026-05-23 10:16:20.913	2026-05-23 10:16:20.913
cmpi71dbs006a6ha88b82fbvv	cmph1e9aj002qdxqt1ekr6mw8	cmph1e8re0007dxqtr6n83rfv	TOUS	2026-05-23 10:16:20.92	2026-05-23 10:16:20.92
cmpi71dby006c6ha8thvf1iog	cmph1e9aj002qdxqt1ekr6mw8	cmph1e8rn0008dxqtusboptr5	TOUS	2026-05-23 10:16:20.927	2026-05-23 10:16:20.927
cmpi71dc3006e6ha8djxa7wif	cmph1e9aj002qdxqt1ekr6mw8	cmph1e8ru0009dxqtuxbuory3	TOUS	2026-05-23 10:16:20.932	2026-05-23 10:16:20.932
cmpi71dc8006g6ha8gw99doh2	cmph1e9aj002qdxqt1ekr6mw8	cmph1e8s0000adxqtdglpo03h	TOUS	2026-05-23 10:16:20.936	2026-05-23 10:16:20.936
cmpi71dcb006i6ha8wricjp78	cmph1e9aj002qdxqt1ekr6mw8	cmph1e8s5000bdxqt6lnetp0a	TOUS	2026-05-23 10:16:20.94	2026-05-23 10:16:20.94
cmpi71ddf006u6ha8sey9n4i6	cmph1e99k002cdxqtzi89sr0d	cmph1e8re0007dxqtr6n83rfv	TOUS	2026-05-23 10:16:20.979	2026-05-23 10:16:20.979
cmpi71ddl006w6ha8g8ctkjrc	cmph1e99k002cdxqtzi89sr0d	cmph1e8rn0008dxqtusboptr5	TOUS	2026-05-23 10:16:20.985	2026-05-23 10:16:20.985
cmpi71ddu006y6ha8vrom7m65	cmph1e99k002cdxqtzi89sr0d	cmph1e8ru0009dxqtuxbuory3	TOUS	2026-05-23 10:16:20.994	2026-05-23 10:16:20.994
cmpi71ddz00706ha8zo3obrar	cmph1e99k002cdxqtzi89sr0d	cmph1e8s0000adxqtdglpo03h	TOUS	2026-05-23 10:16:20.999	2026-05-23 10:16:20.999
cmpi71de400726ha85utoo1i1	cmph1e99k002cdxqtzi89sr0d	cmph1e8s5000bdxqt6lnetp0a	TOUS	2026-05-23 10:16:21.005	2026-05-23 10:16:21.005
cmpi71de800746ha8lo1bhxw1	cmph1e99n002edxqtqdhjvaxt	cmph1e8re0007dxqtr6n83rfv	TOUS	2026-05-23 10:16:21.008	2026-05-23 10:16:21.008
cmpi71dec00766ha8nqtxpafh	cmph1e99n002edxqtqdhjvaxt	cmph1e8rn0008dxqtusboptr5	TOUS	2026-05-23 10:16:21.013	2026-05-23 10:16:21.013
cmpi71des00786ha8ndgk4y6k	cmph1e99n002edxqtqdhjvaxt	cmph1e8ru0009dxqtuxbuory3	TOUS	2026-05-23 10:16:21.028	2026-05-23 10:16:21.028
cmpi71dew007a6ha8ljhdsqza	cmph1e99n002edxqtqdhjvaxt	cmph1e8s0000adxqtdglpo03h	TOUS	2026-05-23 10:16:21.032	2026-05-23 10:16:21.032
cmpi71df0007c6ha85gam2itc	cmph1e99n002edxqtqdhjvaxt	cmph1e8s5000bdxqt6lnetp0a	TOUS	2026-05-23 10:16:21.036	2026-05-23 10:16:21.036
cmpi71df4007e6ha86x97xj4c	cmph1e92h001adxqtq98dt80o	cmph1e8re0007dxqtr6n83rfv	TOUS	2026-05-23 10:16:21.04	2026-05-23 10:16:21.04
cmpi71d6o004o6ha8dykdbosq	cmph1e9770023dxqtnsuhv8ln	cmph1e8rn0008dxqtusboptr5	TOUS	2026-05-23 10:16:20.737	2026-05-23 10:16:20.737
cmpi71d6v004q6ha8mm97pxsy	cmph1e9770023dxqtnsuhv8ln	cmph1e8ru0009dxqtuxbuory3	TOUS	2026-05-23 10:16:20.742	2026-05-23 10:16:20.742
cmpi71d76004s6ha88updujon	cmph1e9770023dxqtnsuhv8ln	cmph1e8s0000adxqtdglpo03h	TOUS	2026-05-23 10:16:20.754	2026-05-23 10:16:20.754
cmpi71d7a004u6ha8c8fp870t	cmph1e9770023dxqtnsuhv8ln	cmph1e8s5000bdxqt6lnetp0a	TOUS	2026-05-23 10:16:20.758	2026-05-23 10:16:20.758
cmpi71d7d004w6ha8u66jdmzn	cmph1e97b0025dxqtsgq2uwvn	cmph1e8re0007dxqtr6n83rfv	TOUS	2026-05-23 10:16:20.762	2026-05-23 10:16:20.762
cmpi71d7i004y6ha8s8u1x0r9	cmph1e97b0025dxqtsgq2uwvn	cmph1e8rn0008dxqtusboptr5	TOUS	2026-05-23 10:16:20.766	2026-05-23 10:16:20.766
cmpi71d7r00506ha8r8ys548x	cmph1e97b0025dxqtsgq2uwvn	cmph1e8ru0009dxqtuxbuory3	TOUS	2026-05-23 10:16:20.775	2026-05-23 10:16:20.775
cmpi71d7y00526ha8kl13o0dd	cmph1e97b0025dxqtsgq2uwvn	cmph1e8s0000adxqtdglpo03h	TOUS	2026-05-23 10:16:20.782	2026-05-23 10:16:20.782
cmpi71d8800546ha8b1xhnotl	cmph1e97b0025dxqtsgq2uwvn	cmph1e8s5000bdxqt6lnetp0a	TOUS	2026-05-23 10:16:20.792	2026-05-23 10:16:20.792
cmpi71dfa007g6ha8cuxgaqav	cmph1e92h001adxqtq98dt80o	cmph1e8rn0008dxqtusboptr5	TOUS	2026-05-23 10:16:21.047	2026-05-23 10:16:21.047
cmpi71dfi007i6ha8rct8r1pq	cmph1e92h001adxqtq98dt80o	cmph1e8ru0009dxqtuxbuory3	TOUS	2026-05-23 10:16:21.055	2026-05-23 10:16:21.055
cmpi71dfs007k6ha8wh5t64cx	cmph1e92h001adxqtq98dt80o	cmph1e8s0000adxqtdglpo03h	TOUS	2026-05-23 10:16:21.06	2026-05-23 10:16:21.06
cmpi71dfy007m6ha8funy7w0l	cmph1e92h001adxqtq98dt80o	cmph1e8s5000bdxqt6lnetp0a	TOUS	2026-05-23 10:16:21.07	2026-05-23 10:16:21.07
cmpi7gl9x0001vqzm97bddnam	cmph1e97k0027dxqtoatbqnxi	cmph1e8re0007dxqtr6n83rfv	DIABETE	2026-05-23 10:28:11.061	2026-05-23 10:28:11.061
cmpi7tvtl0003vqzm5qlx9xbz	cmph1e97k0027dxqtoatbqnxi	cmph1e8rn0008dxqtusboptr5	DIABETE	2026-05-23 10:38:31.257	2026-05-23 10:38:31.257
cmpjf9d9c0006cp2txnzicfs4	cmph1e9an002sdxqt5kc5xeyy	cmph1e8re0007dxqtr6n83rfv	TOUS	2026-05-24 06:54:17.185	2026-05-24 06:54:17.185
cmpjf9d9q0008cp2tp120wzlc	cmph1e9an002sdxqt5kc5xeyy	cmph1e8rn0008dxqtusboptr5	TOUS	2026-05-24 06:54:17.198	2026-05-24 06:54:17.198
cmpjf9d9y000acp2tpxaxh9ca	cmph1e9an002sdxqt5kc5xeyy	cmph1e8ru0009dxqtuxbuory3	TOUS	2026-05-24 06:54:17.206	2026-05-24 06:54:17.206
cmpjf9da5000ccp2td0x58fg3	cmph1e9an002sdxqt5kc5xeyy	cmph1e8s0000adxqtdglpo03h	TOUS	2026-05-24 06:54:17.213	2026-05-24 06:54:17.213
cmpjf9dae000ecp2tq2zk0nrr	cmph1e9an002sdxqt5kc5xeyy	cmph1e8s5000bdxqt6lnetp0a	TOUS	2026-05-24 06:54:17.222	2026-05-24 06:54:17.222
cmpy0waps001uxslup8djnuj7	cmph1e949001udxqt8kbqtda0	cmpy0w99n0002xslupmelcajf	TOUS	2026-06-03 12:08:45.377	2026-06-03 12:08:45.377
cmpy0waq1001wxsluo83lqd9g	cmph1e949001udxqt8kbqtda0	cmpy0w99w0003xsluoyd1kgfo	TOUS	2026-06-03 12:08:45.385	2026-06-03 12:08:45.385
cmpy0waq7001yxslu3fbnqom9	cmph1e949001udxqt8kbqtda0	cmpy0w9a20004xsluaejg3vsn	TOUS	2026-06-03 12:08:45.392	2026-06-03 12:08:45.392
cmpy0waqm0020xslu4f8b0i5o	cmph1e949001udxqt8kbqtda0	cmpy0w9a90005xslug1pf2oxb	TOUS	2026-06-03 12:08:45.405	2026-06-03 12:08:45.405
cmpy0war10022xslu4659sjg2	cmph1e949001udxqt8kbqtda0	cmpy0w9ak0006xsluwokhuak0	TOUS	2026-06-03 12:08:45.421	2026-06-03 12:08:45.421
cmpy0wara0024xslu7jij19q2	cmph1e949001udxqt8kbqtda0	cmpy0w9at0007xslu5xv4ow0o	TOUS	2026-06-03 12:08:45.43	2026-06-03 12:08:45.43
cmpy0warg0026xslu6t6t9bx5	cmph1e949001udxqt8kbqtda0	cmpy0w9ay0008xsluv3m502fd	TOUS	2026-06-03 12:08:45.437	2026-06-03 12:08:45.437
cmpy0warr0028xslu4zky6kcy	cmph1e949001udxqt8kbqtda0	cmpy0w9cl0009xslua7amxxwn	TOUS	2026-06-03 12:08:45.447	2026-06-03 12:08:45.447
cmpy0was4002axslu8is7db93	cmph1e949001udxqt8kbqtda0	cmpy0w9cu000axsluk5c0v237	TOUS	2026-06-03 12:08:45.46	2026-06-03 12:08:45.46
cmpy0wasi002cxslumg5rp6ee	cmph1e949001udxqt8kbqtda0	cmpy0w9dc000bxsluycw8yl5s	TOUS	2026-06-03 12:08:45.474	2026-06-03 12:08:45.474
cmpy0wasq002exslubj41vbwa	cmph1e949001udxqt8kbqtda0	cmpy0w9dj000cxsluzph3nkz6	TOUS	2026-06-03 12:08:45.482	2026-06-03 12:08:45.482
cmpy0wasx002gxslup7hwwnin	cmph1e949001udxqt8kbqtda0	cmpy0w9dn000dxslunlq0u46r	TOUS	2026-06-03 12:08:45.489	2026-06-03 12:08:45.489
cmpy0wat7002ixslui5mjgjuu	cmph1e949001udxqt8kbqtda0	cmpy0w9ds000exslucpw8fql3	TOUS	2026-06-03 12:08:45.5	2026-06-03 12:08:45.5
cmpy0watk002kxsluzsv8ixqy	cmph1e949001udxqt8kbqtda0	cmpy0w9dx000fxsluvn7gmlzr	TOUS	2026-06-03 12:08:45.512	2026-06-03 12:08:45.512
cmpy0wats002mxsluxc78zby7	cmph1e949001udxqt8kbqtda0	cmpy0w9e9000gxslust4jrf38	TOUS	2026-06-03 12:08:45.521	2026-06-03 12:08:45.521
cmpy0waty002oxsluhnt6lbr0	cmph1e949001udxqt8kbqtda0	cmpy0w9el000hxsluo12avlw6	TOUS	2026-06-03 12:08:45.526	2026-06-03 12:08:45.526
cmpy0wau3002qxslusscrjfnk	cmph1e949001udxqt8kbqtda0	cmpy0w9eq000ixslugwzmlcbd	TOUS	2026-06-03 12:08:45.532	2026-06-03 12:08:45.532
cmpy0waua002sxslub375r842	cmph1e949001udxqt8kbqtda0	cmpy0w9ev000jxsluipqmdj1j	TOUS	2026-06-03 12:08:45.538	2026-06-03 12:08:45.538
cmpy0waug002uxsluld6ecgzp	cmph1e949001udxqt8kbqtda0	cmpy0w9f0000kxslup24xi1tw	TOUS	2026-06-03 12:08:45.545	2026-06-03 12:08:45.545
cmpy0waul002wxsluny26sbco	cmph1e949001udxqt8kbqtda0	cmpy0w9f8000lxslutq5e2dzi	TOUS	2026-06-03 12:08:45.549	2026-06-03 12:08:45.549
cmpy0wauv002yxslueerguqvm	cmph1e949001udxqt8kbqtda0	cmpy0w9fe000mxslu9ryxhepx	TOUS	2026-06-03 12:08:45.559	2026-06-03 12:08:45.559
cmpy0wav70030xslu0br7uh59	cmph1e949001udxqt8kbqtda0	cmpy0w9fn000nxsluhsgamgad	TOUS	2026-06-03 12:08:45.571	2026-06-03 12:08:45.571
cmpy0wavc0032xslu4us4jjoc	cmph1e949001udxqt8kbqtda0	cmpy0w9fw000oxslu1089s6mq	TOUS	2026-06-03 12:08:45.577	2026-06-03 12:08:45.577
cmpy0wavh0034xslups372gfr	cmph1e949001udxqt8kbqtda0	cmpy0w9g5000pxsluudo8fmb0	TOUS	2026-06-03 12:08:45.582	2026-06-03 12:08:45.582
cmpy0wavm0036xslugg1gsph1	cmph1e949001udxqt8kbqtda0	cmpy0w9gd000qxsluujsoynlw	TOUS	2026-06-03 12:08:45.587	2026-06-03 12:08:45.587
cmpy0wavq0038xsluev45mg3n	cmph1e949001udxqt8kbqtda0	cmpy0w9gj000rxslux8c25h4g	TOUS	2026-06-03 12:08:45.591	2026-06-03 12:08:45.591
cmpy0wavx003axslu87czgksb	cmph1e949001udxqt8kbqtda0	cmpy0w9gn000sxsluncommzp5	TOUS	2026-06-03 12:08:45.597	2026-06-03 12:08:45.597
cmpy0waw4003cxsluth1vl1l4	cmph1e949001udxqt8kbqtda0	cmpy0w9gw000txslu8ud5lt6v	TOUS	2026-06-03 12:08:45.605	2026-06-03 12:08:45.605
cmpy0wawb003exslui2c1pe5h	cmph1e949001udxqt8kbqtda0	cmpy0w9h6000uxsluj4nfsp30	TOUS	2026-06-03 12:08:45.611	2026-06-03 12:08:45.611
cmpy0wawi003gxsluo6sgltjb	cmph1e949001udxqt8kbqtda0	cmpy0w9hd000vxslulgrey7d6	TOUS	2026-06-03 12:08:45.618	2026-06-03 12:08:45.618
cmpy0wawq003ixsluuuc59yo1	cmph1e949001udxqt8kbqtda0	cmpy0w9hk000wxsluk03834tp	TOUS	2026-06-03 12:08:45.626	2026-06-03 12:08:45.626
cmpy0wawx003kxsluakau0xn9	cmph1e949001udxqt8kbqtda0	cmpy0w9jz0019xsluivf0qqk2	TOUS	2026-06-03 12:08:45.633	2026-06-03 12:08:45.633
cmpy0wax4003mxslusqmp4j60	cmph1e949001udxqt8kbqtda0	cmpy0w9ke001axslu3wh6gw5s	TOUS	2026-06-03 12:08:45.641	2026-06-03 12:08:45.641
cmpy0waxc003oxslukjfoo2lx	cmph1e949001udxqt8kbqtda0	cmpy0w9kq001bxsluqbi0s113	TOUS	2026-06-03 12:08:45.649	2026-06-03 12:08:45.649
cmpy0waxm003qxslu4hpxdu1l	cmph1e949001udxqt8kbqtda0	cmpy0w9ky001cxsluroone6lj	TOUS	2026-06-03 12:08:45.658	2026-06-03 12:08:45.658
cmpy0waxs003sxslunx4wygye	cmph1e949001udxqt8kbqtda0	cmpy0w9l5001dxslu0jpruskv	TOUS	2026-06-03 12:08:45.664	2026-06-03 12:08:45.664
cmpy0way0003uxslua4sphopv	cmph1e949001udxqt8kbqtda0	cmpy0w9li001exslulluylelv	TOUS	2026-06-03 12:08:45.672	2026-06-03 12:08:45.672
cmpy0way6003wxsluxu3l76jl	cmph1e949001udxqt8kbqtda0	cmpy0w9lo001fxslu3y4wt5oe	TOUS	2026-06-03 12:08:45.678	2026-06-03 12:08:45.678
cmpy0wayc003yxsluz9upr40x	cmph1e949001udxqt8kbqtda0	cmpy0w9hq000xxslua7c8egn7	TOUS	2026-06-03 12:08:45.684	2026-06-03 12:08:45.684
cmpy0wayl0040xslucs4j3eb9	cmph1e949001udxqt8kbqtda0	cmpy0w9hw000yxslu2we7l749	TOUS	2026-06-03 12:08:45.694	2026-06-03 12:08:45.694
cmpy0wayr0042xslumx5ra8ms	cmph1e949001udxqt8kbqtda0	cmpy0w9hz000zxsluqmancxqb	TOUS	2026-06-03 12:08:45.699	2026-06-03 12:08:45.699
cmpy0wayv0044xslua8cw277o	cmph1e949001udxqt8kbqtda0	cmpy0w9if0010xsluzw43ozf3	TOUS	2026-06-03 12:08:45.703	2026-06-03 12:08:45.703
cmpy0waz10046xsluoo6h9uie	cmph1e949001udxqt8kbqtda0	cmpy0w9im0011xslui9fcgqcc	TOUS	2026-06-03 12:08:45.709	2026-06-03 12:08:45.709
cmpy0wazc0048xslucltzoirj	cmph1e949001udxqt8kbqtda0	cmpy0w9is0012xslugg62a0uh	TOUS	2026-06-03 12:08:45.72	2026-06-03 12:08:45.72
cmpy0wazl004axslufc1mstf8	cmph1e949001udxqt8kbqtda0	cmpy0w9ix0013xsluza8mo7ro	TOUS	2026-06-03 12:08:45.729	2026-06-03 12:08:45.729
cmpy0wazu004cxsluhptp41q1	cmph1e949001udxqt8kbqtda0	cmpy0w9j30014xslud4zaynnv	TOUS	2026-06-03 12:08:45.738	2026-06-03 12:08:45.738
cmpy0wb01004exsluyyxi2eev	cmph1e949001udxqt8kbqtda0	cmpy0w9j80015xslu78yxtixm	TOUS	2026-06-03 12:08:45.745	2026-06-03 12:08:45.745
cmpy0wb07004gxsluapqctl7p	cmph1e949001udxqt8kbqtda0	cmpy0w9jj0016xsluz2chw1st	TOUS	2026-06-03 12:08:45.751	2026-06-03 12:08:45.751
cmpy0wb0e004ixslupn0fa0et	cmph1e949001udxqt8kbqtda0	cmpy0w9jp0017xslur7qcqyxv	TOUS	2026-06-03 12:08:45.758	2026-06-03 12:08:45.758
cmpy0wb0n004kxslu7nkxuokc	cmph1e949001udxqt8kbqtda0	cmpy0w9ju0018xslu0bq2l65n	TOUS	2026-06-03 12:08:45.767	2026-06-03 12:08:45.767
cmpy0wb0z004mxsluadek0zag	cmph1e949001udxqt8kbqtda0	cmpy0w9lu001gxslupddk8lkc	TOUS	2026-06-03 12:08:45.779	2026-06-03 12:08:45.779
cmpy0wb15004oxslubd0ddqjb	cmph1e949001udxqt8kbqtda0	cmpy0w9m0001hxslu8qmz20ff	TOUS	2026-06-03 12:08:45.785	2026-06-03 12:08:45.785
cmpy0wb1b004qxslu76n6et7m	cmph1e949001udxqt8kbqtda0	cmpy0w9m7001ixsluuzoeih31	TOUS	2026-06-03 12:08:45.791	2026-06-03 12:08:45.791
cmpy0wb1j004sxsluf76pvm0z	cmph1e949001udxqt8kbqtda0	cmpy0w9mr001jxslurh31rbcc	TOUS	2026-06-03 12:08:45.8	2026-06-03 12:08:45.8
cmpy0wb1y004uxslu1bvhfdcs	cmph1e949001udxqt8kbqtda0	cmpy0w9n5001kxsluxge1ggzv	TOUS	2026-06-03 12:08:45.814	2026-06-03 12:08:45.814
cmpy0wb25004wxsluagkv8d4x	cmph1e949001udxqt8kbqtda0	cmpy0w9nb001lxslukwj1ym04	TOUS	2026-06-03 12:08:45.821	2026-06-03 12:08:45.821
cmpy0wb2c004yxslumds282h1	cmph1e949001udxqt8kbqtda0	cmpy0w9nj001mxslu4i6t7e6h	TOUS	2026-06-03 12:08:45.828	2026-06-03 12:08:45.828
cmpy0wb2o0050xsluwooqd9uq	cmph1e949001udxqt8kbqtda0	cmpy0w9nq001nxslu7ntdepr4	TOUS	2026-06-03 12:08:45.84	2026-06-03 12:08:45.84
cmpy0wb2t0052xsluwmxsfgm1	cmph1e949001udxqt8kbqtda0	cmpy0w9ny001oxsluy7y1cdfp	TOUS	2026-06-03 12:08:45.845	2026-06-03 12:08:45.845
cmpy0wb300054xsluybjha2ab	cmph1e949001udxqt8kbqtda0	cmpy0w9o6001pxslu3k082m7c	TOUS	2026-06-03 12:08:45.852	2026-06-03 12:08:45.852
cmpy0wb3r0056xslu3kz89d03	cmph1e92z001gdxqtjoak9kyq	cmpy0w99n0002xslupmelcajf	TOUS	2026-06-03 12:08:45.879	2026-06-03 12:08:45.879
cmpy0wb3w0058xslus76zwtno	cmph1e92z001gdxqtjoak9kyq	cmpy0w99w0003xsluoyd1kgfo	TOUS	2026-06-03 12:08:45.884	2026-06-03 12:08:45.884
cmpy0wb48005axslufq97hu7g	cmph1e92z001gdxqtjoak9kyq	cmpy0w9a20004xsluaejg3vsn	TOUS	2026-06-03 12:08:45.896	2026-06-03 12:08:45.896
cmpy0wb4e005cxslujy0xovlj	cmph1e92z001gdxqtjoak9kyq	cmpy0w9a90005xslug1pf2oxb	TOUS	2026-06-03 12:08:45.903	2026-06-03 12:08:45.903
cmpy0wb6g005sxsluknoscbpk	cmph1e92z001gdxqtjoak9kyq	cmpy0w9dn000dxslunlq0u46r	TOUS	2026-06-03 12:08:45.976	2026-06-03 12:08:45.976
cmpy0wbik009gxsluf7y6jt2z	cmph1e99n002edxqtqdhjvaxt	cmpy0w9ev000jxsluipqmdj1j	TOUS	2026-06-03 12:08:46.413	2026-06-03 12:08:46.413
cmpy0wbip009ixsludkn14kp1	cmph1e99n002edxqtqdhjvaxt	cmpy0w9f0000kxslup24xi1tw	TOUS	2026-06-03 12:08:46.418	2026-06-03 12:08:46.418
cmpy0wbiu009kxslu14785bz6	cmph1e99n002edxqtqdhjvaxt	cmpy0w9f8000lxslutq5e2dzi	TOUS	2026-06-03 12:08:46.423	2026-06-03 12:08:46.423
cmpy0wbj6009mxsluet9b1ia6	cmph1e99n002edxqtqdhjvaxt	cmpy0w9fe000mxslu9ryxhepx	TOUS	2026-06-03 12:08:46.433	2026-06-03 12:08:46.433
cmpy0wbjf009oxsluoncsoa8t	cmph1e99n002edxqtqdhjvaxt	cmpy0w9fn000nxsluhsgamgad	TOUS	2026-06-03 12:08:46.443	2026-06-03 12:08:46.443
cmpy0wbjm009qxslu2a2oju9t	cmph1e99n002edxqtqdhjvaxt	cmpy0w9fw000oxslu1089s6mq	TOUS	2026-06-03 12:08:46.45	2026-06-03 12:08:46.45
cmpy0wbjr009sxslu4dnb6lyo	cmph1e99n002edxqtqdhjvaxt	cmpy0w9g5000pxsluudo8fmb0	TOUS	2026-06-03 12:08:46.455	2026-06-03 12:08:46.455
cmpy0wbjz009uxslul8o64qtu	cmph1e99n002edxqtqdhjvaxt	cmpy0w9gd000qxsluujsoynlw	TOUS	2026-06-03 12:08:46.464	2026-06-03 12:08:46.464
cmpy0wbk4009wxslu02954c68	cmph1e99n002edxqtqdhjvaxt	cmpy0w9gj000rxslux8c25h4g	TOUS	2026-06-03 12:08:46.469	2026-06-03 12:08:46.469
cmpy0wbkc009yxsluvfpqp7j1	cmph1e99n002edxqtqdhjvaxt	cmpy0w9gn000sxsluncommzp5	TOUS	2026-06-03 12:08:46.476	2026-06-03 12:08:46.476
cmpy0wbkk00a0xsluevzcsrj5	cmph1e99n002edxqtqdhjvaxt	cmpy0w9gw000txslu8ud5lt6v	TOUS	2026-06-03 12:08:46.484	2026-06-03 12:08:46.484
cmpy0wbko00a2xslu2rganbad	cmph1e99n002edxqtqdhjvaxt	cmpy0w9h6000uxsluj4nfsp30	TOUS	2026-06-03 12:08:46.489	2026-06-03 12:08:46.489
cmpy0wbkv00a4xsluxy1x81l5	cmph1e99n002edxqtqdhjvaxt	cmpy0w9hd000vxslulgrey7d6	TOUS	2026-06-03 12:08:46.496	2026-06-03 12:08:46.496
cmpy0wbl100a6xslu1xxpj49x	cmph1e99n002edxqtqdhjvaxt	cmpy0w9hk000wxsluk03834tp	TOUS	2026-06-03 12:08:46.501	2026-06-03 12:08:46.501
cmpy0wbl500a8xslurl3qi0c9	cmph1e99n002edxqtqdhjvaxt	cmpy0w9jz0019xsluivf0qqk2	TOUS	2026-06-03 12:08:46.505	2026-06-03 12:08:46.505
cmpy0wbl900aaxsluvy2d13hs	cmph1e99n002edxqtqdhjvaxt	cmpy0w9ke001axslu3wh6gw5s	TOUS	2026-06-03 12:08:46.509	2026-06-03 12:08:46.509
cmpy0wble00acxslu5yttjac2	cmph1e99n002edxqtqdhjvaxt	cmpy0w9kq001bxsluqbi0s113	TOUS	2026-06-03 12:08:46.515	2026-06-03 12:08:46.515
cmpy0wblp00aexsluku61szlx	cmph1e99n002edxqtqdhjvaxt	cmpy0w9ky001cxsluroone6lj	TOUS	2026-06-03 12:08:46.525	2026-06-03 12:08:46.525
cmpy0wblv00agxslu9gkgp97c	cmph1e99n002edxqtqdhjvaxt	cmpy0w9l5001dxslu0jpruskv	TOUS	2026-06-03 12:08:46.531	2026-06-03 12:08:46.531
cmpy0wbm000aixslu99g7idhe	cmph1e99n002edxqtqdhjvaxt	cmpy0w9li001exslulluylelv	TOUS	2026-06-03 12:08:46.536	2026-06-03 12:08:46.536
cmpy0wbm400akxsludrxwjkov	cmph1e99n002edxqtqdhjvaxt	cmpy0w9lo001fxslu3y4wt5oe	TOUS	2026-06-03 12:08:46.54	2026-06-03 12:08:46.54
cmpy0wbm900amxslusjnc6wb4	cmph1e99n002edxqtqdhjvaxt	cmpy0w9hq000xxslua7c8egn7	TOUS	2026-06-03 12:08:46.545	2026-06-03 12:08:46.545
cmpy0wbmk00aoxsluus6gvi7d	cmph1e99n002edxqtqdhjvaxt	cmpy0w9hw000yxslu2we7l749	TOUS	2026-06-03 12:08:46.556	2026-06-03 12:08:46.556
cmpy0wbmq00aqxslu2g0oyqu8	cmph1e99n002edxqtqdhjvaxt	cmpy0w9hz000zxsluqmancxqb	TOUS	2026-06-03 12:08:46.563	2026-06-03 12:08:46.563
cmpy0wbmv00asxslus9niagpz	cmph1e99n002edxqtqdhjvaxt	cmpy0w9if0010xsluzw43ozf3	TOUS	2026-06-03 12:08:46.567	2026-06-03 12:08:46.567
cmpy0wbmy00auxsluzirizoc9	cmph1e99n002edxqtqdhjvaxt	cmpy0w9im0011xslui9fcgqcc	TOUS	2026-06-03 12:08:46.57	2026-06-03 12:08:46.57
cmpy0wbn500awxsluzpi4zdqj	cmph1e99n002edxqtqdhjvaxt	cmpy0w9is0012xslugg62a0uh	TOUS	2026-06-03 12:08:46.577	2026-06-03 12:08:46.577
cmpy0wbpg00bgxslugxw7uh43	cmph1e99n002edxqtqdhjvaxt	cmpy0w9mr001jxslurh31rbcc	TOUS	2026-06-03 12:08:46.66	2026-06-03 12:08:46.66
cmpy0wbpm00bixsluq9w8x6x4	cmph1e99n002edxqtqdhjvaxt	cmpy0w9n5001kxsluxge1ggzv	TOUS	2026-06-03 12:08:46.667	2026-06-03 12:08:46.667
cmpy0wbwp00dkxsluvbg026sk	cmph1e99k002cdxqtzi89sr0d	cmpy0w9jz0019xsluivf0qqk2	TOUS	2026-06-03 12:08:46.921	2026-06-03 12:08:46.921
cmpy0wbx000dmxslukihkniio	cmph1e99k002cdxqtzi89sr0d	cmpy0w9ke001axslu3wh6gw5s	TOUS	2026-06-03 12:08:46.932	2026-06-03 12:08:46.932
cmpy0wbx800doxslui1kfntug	cmph1e99k002cdxqtzi89sr0d	cmpy0w9kq001bxsluqbi0s113	TOUS	2026-06-03 12:08:46.94	2026-06-03 12:08:46.94
cmpy0wbxc00dqxsluo4agrzjp	cmph1e99k002cdxqtzi89sr0d	cmpy0w9ky001cxsluroone6lj	TOUS	2026-06-03 12:08:46.945	2026-06-03 12:08:46.945
cmpy0wbxg00dsxslu3rfsrn4z	cmph1e99k002cdxqtzi89sr0d	cmpy0w9l5001dxslu0jpruskv	TOUS	2026-06-03 12:08:46.949	2026-06-03 12:08:46.949
cmpy0wbxl00duxslu6t0rpvh2	cmph1e99k002cdxqtzi89sr0d	cmpy0w9li001exslulluylelv	TOUS	2026-06-03 12:08:46.954	2026-06-03 12:08:46.954
cmpy0wbxs00dwxslut6umhyr7	cmph1e99k002cdxqtzi89sr0d	cmpy0w9lo001fxslu3y4wt5oe	TOUS	2026-06-03 12:08:46.96	2026-06-03 12:08:46.96
cmpy0wby400dyxslunq2s1ubq	cmph1e99k002cdxqtzi89sr0d	cmpy0w9hq000xxslua7c8egn7	TOUS	2026-06-03 12:08:46.972	2026-06-03 12:08:46.972
cmpy0wbyc00e0xsluiz5nur1q	cmph1e99k002cdxqtzi89sr0d	cmpy0w9hw000yxslu2we7l749	TOUS	2026-06-03 12:08:46.98	2026-06-03 12:08:46.98
cmpy0wbyg00e2xsluopfr01ft	cmph1e99k002cdxqtzi89sr0d	cmpy0w9hz000zxsluqmancxqb	TOUS	2026-06-03 12:08:46.985	2026-06-03 12:08:46.985
cmpy0wbyk00e4xsluykldrq0g	cmph1e99k002cdxqtzi89sr0d	cmpy0w9if0010xsluzw43ozf3	TOUS	2026-06-03 12:08:46.988	2026-06-03 12:08:46.988
cmpy0wbyr00e6xsluv1rifoq7	cmph1e99k002cdxqtzi89sr0d	cmpy0w9im0011xslui9fcgqcc	TOUS	2026-06-03 12:08:46.995	2026-06-03 12:08:46.995
cmpy0wbz000e8xsluibhq1jgx	cmph1e99k002cdxqtzi89sr0d	cmpy0w9is0012xslugg62a0uh	TOUS	2026-06-03 12:08:47.005	2026-06-03 12:08:47.005
cmpy0wbza00eaxsludu7hdqyt	cmph1e99k002cdxqtzi89sr0d	cmpy0w9ix0013xsluza8mo7ro	TOUS	2026-06-03 12:08:47.015	2026-06-03 12:08:47.015
cmpy0wbzf00ecxsluztwoaxh5	cmph1e99k002cdxqtzi89sr0d	cmpy0w9j30014xslud4zaynnv	TOUS	2026-06-03 12:08:47.019	2026-06-03 12:08:47.019
cmpy0wbzk00eexsluhqq0nzk2	cmph1e99k002cdxqtzi89sr0d	cmpy0w9j80015xslu78yxtixm	TOUS	2026-06-03 12:08:47.025	2026-06-03 12:08:47.025
cmpy0wbzq00egxslu02xlhipg	cmph1e99k002cdxqtzi89sr0d	cmpy0w9jj0016xsluz2chw1st	TOUS	2026-06-03 12:08:47.03	2026-06-03 12:08:47.03
cmpy0wb4k005exslu3ncj3a6l	cmph1e92z001gdxqtjoak9kyq	cmpy0w9ak0006xsluwokhuak0	TOUS	2026-06-03 12:08:45.908	2026-06-03 12:08:45.908
cmpy0wb4p005gxsluuxvczimy	cmph1e92z001gdxqtjoak9kyq	cmpy0w9at0007xslu5xv4ow0o	TOUS	2026-06-03 12:08:45.913	2026-06-03 12:08:45.913
cmpy0wb4y005ixsluubbcmb83	cmph1e92z001gdxqtjoak9kyq	cmpy0w9ay0008xsluv3m502fd	TOUS	2026-06-03 12:08:45.922	2026-06-03 12:08:45.922
cmpy0wb5c005kxsluumnhfy7a	cmph1e92z001gdxqtjoak9kyq	cmpy0w9cl0009xslua7amxxwn	TOUS	2026-06-03 12:08:45.936	2026-06-03 12:08:45.936
cmpy0wb5i005mxsluvo4d49nd	cmph1e92z001gdxqtjoak9kyq	cmpy0w9cu000axsluk5c0v237	TOUS	2026-06-03 12:08:45.942	2026-06-03 12:08:45.942
cmpy0wb5n005oxsluox2asm2r	cmph1e92z001gdxqtjoak9kyq	cmpy0w9dc000bxsluycw8yl5s	TOUS	2026-06-03 12:08:45.947	2026-06-03 12:08:45.947
cmpy0wb62005qxslu1ufylees	cmph1e92z001gdxqtjoak9kyq	cmpy0w9dj000cxsluzph3nkz6	TOUS	2026-06-03 12:08:45.962	2026-06-03 12:08:45.962
cmpy0wb6m005uxslugr46lg6n	cmph1e92z001gdxqtjoak9kyq	cmpy0w9ds000exslucpw8fql3	TOUS	2026-06-03 12:08:45.983	2026-06-03 12:08:45.983
cmpy0wb6u005wxsluuq6rfidk	cmph1e92z001gdxqtjoak9kyq	cmpy0w9dx000fxsluvn7gmlzr	TOUS	2026-06-03 12:08:45.99	2026-06-03 12:08:45.99
cmpy0wb70005yxslurz3updx8	cmph1e92z001gdxqtjoak9kyq	cmpy0w9e9000gxslust4jrf38	TOUS	2026-06-03 12:08:45.997	2026-06-03 12:08:45.997
cmpy0wb780060xslu1l074lq6	cmph1e92z001gdxqtjoak9kyq	cmpy0w9el000hxsluo12avlw6	TOUS	2026-06-03 12:08:46.004	2026-06-03 12:08:46.004
cmpy0wb7f0062xslu5yrxqph2	cmph1e92z001gdxqtjoak9kyq	cmpy0w9eq000ixslugwzmlcbd	TOUS	2026-06-03 12:08:46.011	2026-06-03 12:08:46.011
cmpy0wb7j0064xslutttcvtxr	cmph1e92z001gdxqtjoak9kyq	cmpy0w9ev000jxsluipqmdj1j	TOUS	2026-06-03 12:08:46.016	2026-06-03 12:08:46.016
cmpy0wb7p0066xslualmjoibb	cmph1e92z001gdxqtjoak9kyq	cmpy0w9f0000kxslup24xi1tw	TOUS	2026-06-03 12:08:46.021	2026-06-03 12:08:46.021
cmpy0wb7u0068xslurl4v4n8r	cmph1e92z001gdxqtjoak9kyq	cmpy0w9f8000lxslutq5e2dzi	TOUS	2026-06-03 12:08:46.027	2026-06-03 12:08:46.027
cmpy0wb7z006axsluxggesrc8	cmph1e92z001gdxqtjoak9kyq	cmpy0w9fe000mxslu9ryxhepx	TOUS	2026-06-03 12:08:46.032	2026-06-03 12:08:46.032
cmpy0wb8c006cxsluzkodw7fq	cmph1e92z001gdxqtjoak9kyq	cmpy0w9fn000nxsluhsgamgad	TOUS	2026-06-03 12:08:46.044	2026-06-03 12:08:46.044
cmpy0wb8h006exsluy9r77wfu	cmph1e92z001gdxqtjoak9kyq	cmpy0w9fw000oxslu1089s6mq	TOUS	2026-06-03 12:08:46.049	2026-06-03 12:08:46.049
cmpy0wb8l006gxslub3zp99uh	cmph1e92z001gdxqtjoak9kyq	cmpy0w9g5000pxsluudo8fmb0	TOUS	2026-06-03 12:08:46.053	2026-06-03 12:08:46.053
cmpy0wb8o006ixslu97wi2mfi	cmph1e92z001gdxqtjoak9kyq	cmpy0w9gd000qxsluujsoynlw	TOUS	2026-06-03 12:08:46.057	2026-06-03 12:08:46.057
cmpy0wb8u006kxsluwkjigzn2	cmph1e92z001gdxqtjoak9kyq	cmpy0w9gj000rxslux8c25h4g	TOUS	2026-06-03 12:08:46.062	2026-06-03 12:08:46.062
cmpy0wb92006mxsluxjb6ucr2	cmph1e92z001gdxqtjoak9kyq	cmpy0w9gn000sxsluncommzp5	TOUS	2026-06-03 12:08:46.071	2026-06-03 12:08:46.071
cmpy0wb97006oxsluzqb5x6k3	cmph1e92z001gdxqtjoak9kyq	cmpy0w9gw000txslu8ud5lt6v	TOUS	2026-06-03 12:08:46.075	2026-06-03 12:08:46.075
cmpy0wb9f006qxslu8sm8myur	cmph1e92z001gdxqtjoak9kyq	cmpy0w9h6000uxsluj4nfsp30	TOUS	2026-06-03 12:08:46.083	2026-06-03 12:08:46.083
cmpy0wb9r006sxsluuqdc8oc2	cmph1e92z001gdxqtjoak9kyq	cmpy0w9hd000vxslulgrey7d6	TOUS	2026-06-03 12:08:46.095	2026-06-03 12:08:46.095
cmpy0wb9z006uxsluwsvvtqoy	cmph1e92z001gdxqtjoak9kyq	cmpy0w9hk000wxsluk03834tp	TOUS	2026-06-03 12:08:46.103	2026-06-03 12:08:46.103
cmpy0wba7006wxsluuoby99u0	cmph1e92z001gdxqtjoak9kyq	cmpy0w9jz0019xsluivf0qqk2	TOUS	2026-06-03 12:08:46.111	2026-06-03 12:08:46.111
cmpy0wbab006yxslujxgtz9wg	cmph1e92z001gdxqtjoak9kyq	cmpy0w9ke001axslu3wh6gw5s	TOUS	2026-06-03 12:08:46.115	2026-06-03 12:08:46.115
cmpy0wbaf0070xsluroma0wvq	cmph1e92z001gdxqtjoak9kyq	cmpy0w9kq001bxsluqbi0s113	TOUS	2026-06-03 12:08:46.119	2026-06-03 12:08:46.119
cmpy0wbai0072xsluynkmcax1	cmph1e92z001gdxqtjoak9kyq	cmpy0w9ky001cxsluroone6lj	TOUS	2026-06-03 12:08:46.123	2026-06-03 12:08:46.123
cmpy0wbaq0074xslu8q8jd44b	cmph1e92z001gdxqtjoak9kyq	cmpy0w9l5001dxslu0jpruskv	TOUS	2026-06-03 12:08:46.13	2026-06-03 12:08:46.13
cmpy0wbb00076xslu7wg0i11x	cmph1e92z001gdxqtjoak9kyq	cmpy0w9li001exslulluylelv	TOUS	2026-06-03 12:08:46.14	2026-06-03 12:08:46.14
cmpy0wbbb0078xsluedoojo48	cmph1e92z001gdxqtjoak9kyq	cmpy0w9lo001fxslu3y4wt5oe	TOUS	2026-06-03 12:08:46.152	2026-06-03 12:08:46.152
cmpy0wbbi007axslus95bietd	cmph1e92z001gdxqtjoak9kyq	cmpy0w9hq000xxslua7c8egn7	TOUS	2026-06-03 12:08:46.158	2026-06-03 12:08:46.158
cmpy0wbbm007cxsluhlttl3vk	cmph1e92z001gdxqtjoak9kyq	cmpy0w9hw000yxslu2we7l749	TOUS	2026-06-03 12:08:46.163	2026-06-03 12:08:46.163
cmpy0wbbs007exsluwhoeauzw	cmph1e92z001gdxqtjoak9kyq	cmpy0w9hz000zxsluqmancxqb	TOUS	2026-06-03 12:08:46.168	2026-06-03 12:08:46.168
cmpy0wbc2007gxslus4zv3uxm	cmph1e92z001gdxqtjoak9kyq	cmpy0w9if0010xsluzw43ozf3	TOUS	2026-06-03 12:08:46.178	2026-06-03 12:08:46.178
cmpy0wbc6007ixslu8fvj6yy2	cmph1e92z001gdxqtjoak9kyq	cmpy0w9im0011xslui9fcgqcc	TOUS	2026-06-03 12:08:46.183	2026-06-03 12:08:46.183
cmpy0wbca007kxsluhgi3d1sf	cmph1e92z001gdxqtjoak9kyq	cmpy0w9is0012xslugg62a0uh	TOUS	2026-06-03 12:08:46.187	2026-06-03 12:08:46.187
cmpy0wbce007mxslus11us8bm	cmph1e92z001gdxqtjoak9kyq	cmpy0w9ix0013xsluza8mo7ro	TOUS	2026-06-03 12:08:46.191	2026-06-03 12:08:46.191
cmpy0wbco007oxslu0xy1sxeq	cmph1e92z001gdxqtjoak9kyq	cmpy0w9j30014xslud4zaynnv	TOUS	2026-06-03 12:08:46.201	2026-06-03 12:08:46.201
cmpy0wbcu007qxsluy055tj87	cmph1e92z001gdxqtjoak9kyq	cmpy0w9j80015xslu78yxtixm	TOUS	2026-06-03 12:08:46.206	2026-06-03 12:08:46.206
cmpy0wbd4007sxsluufedna6c	cmph1e92z001gdxqtjoak9kyq	cmpy0w9jj0016xsluz2chw1st	TOUS	2026-06-03 12:08:46.216	2026-06-03 12:08:46.216
cmpy0wbd9007uxslu89sts8if	cmph1e92z001gdxqtjoak9kyq	cmpy0w9jp0017xslur7qcqyxv	TOUS	2026-06-03 12:08:46.221	2026-06-03 12:08:46.221
cmpy0wbdf007wxslu78lsn97p	cmph1e92z001gdxqtjoak9kyq	cmpy0w9ju0018xslu0bq2l65n	TOUS	2026-06-03 12:08:46.227	2026-06-03 12:08:46.227
cmpy0wbdk007yxslurnuhqvta	cmph1e92z001gdxqtjoak9kyq	cmpy0w9lu001gxslupddk8lkc	TOUS	2026-06-03 12:08:46.233	2026-06-03 12:08:46.233
cmpy0wbdu0080xsluei0s1w60	cmph1e92z001gdxqtjoak9kyq	cmpy0w9m0001hxslu8qmz20ff	TOUS	2026-06-03 12:08:46.242	2026-06-03 12:08:46.242
cmpy0wbe10082xslur4amdv9h	cmph1e92z001gdxqtjoak9kyq	cmpy0w9m7001ixsluuzoeih31	TOUS	2026-06-03 12:08:46.25	2026-06-03 12:08:46.25
cmpy0wbea0084xsluy6clhlos	cmph1e92z001gdxqtjoak9kyq	cmpy0w9mr001jxslurh31rbcc	TOUS	2026-06-03 12:08:46.258	2026-06-03 12:08:46.258
cmpy0wbeg0086xslulky63b9k	cmph1e92z001gdxqtjoak9kyq	cmpy0w9n5001kxsluxge1ggzv	TOUS	2026-06-03 12:08:46.264	2026-06-03 12:08:46.264
cmpy0wbel0088xslupfb7u5ok	cmph1e92z001gdxqtjoak9kyq	cmpy0w9nb001lxslukwj1ym04	TOUS	2026-06-03 12:08:46.27	2026-06-03 12:08:46.27
cmpy0wber008axslu41jfqgvo	cmph1e92z001gdxqtjoak9kyq	cmpy0w9nj001mxslu4i6t7e6h	TOUS	2026-06-03 12:08:46.275	2026-06-03 12:08:46.275
cmpy0wbez008cxslu7ukk5ywn	cmph1e92z001gdxqtjoak9kyq	cmpy0w9nq001nxslu7ntdepr4	TOUS	2026-06-03 12:08:46.283	2026-06-03 12:08:46.283
cmpy0wbf9008exslu6i7rpihw	cmph1e92z001gdxqtjoak9kyq	cmpy0w9ny001oxsluy7y1cdfp	TOUS	2026-06-03 12:08:46.293	2026-06-03 12:08:46.293
cmpy0wbfh008gxslufdfhj9vv	cmph1e92z001gdxqtjoak9kyq	cmpy0w9o6001pxslu3k082m7c	TOUS	2026-06-03 12:08:46.301	2026-06-03 12:08:46.301
cmpy0wbft008ixslueaqvx6b3	cmph1e99n002edxqtqdhjvaxt	cmpy0w99n0002xslupmelcajf	TOUS	2026-06-03 12:08:46.313	2026-06-03 12:08:46.313
cmpy0wbg3008kxsluwn2j8xdb	cmph1e99n002edxqtqdhjvaxt	cmpy0w99w0003xsluoyd1kgfo	TOUS	2026-06-03 12:08:46.323	2026-06-03 12:08:46.323
cmpy0wbgg008mxslu1g2sgaov	cmph1e99n002edxqtqdhjvaxt	cmpy0w9a20004xsluaejg3vsn	TOUS	2026-06-03 12:08:46.336	2026-06-03 12:08:46.336
cmpy0wbgm008oxsluxfa52xk9	cmph1e99n002edxqtqdhjvaxt	cmpy0w9a90005xslug1pf2oxb	TOUS	2026-06-03 12:08:46.342	2026-06-03 12:08:46.342
cmpy0wbgr008qxsluv7nr51ha	cmph1e99n002edxqtqdhjvaxt	cmpy0w9ak0006xsluwokhuak0	TOUS	2026-06-03 12:08:46.347	2026-06-03 12:08:46.347
cmpy0wbgu008sxslu7pgxhtzr	cmph1e99n002edxqtqdhjvaxt	cmpy0w9at0007xslu5xv4ow0o	TOUS	2026-06-03 12:08:46.351	2026-06-03 12:08:46.351
cmpy0wbgz008uxslu1rh0hdtp	cmph1e99n002edxqtqdhjvaxt	cmpy0w9ay0008xsluv3m502fd	TOUS	2026-06-03 12:08:46.356	2026-06-03 12:08:46.356
cmpy0wbh7008wxslugfdq5pop	cmph1e99n002edxqtqdhjvaxt	cmpy0w9cl0009xslua7amxxwn	TOUS	2026-06-03 12:08:46.363	2026-06-03 12:08:46.363
cmpy0wbhb008yxslu8w7yqsrt	cmph1e99n002edxqtqdhjvaxt	cmpy0w9cu000axsluk5c0v237	TOUS	2026-06-03 12:08:46.367	2026-06-03 12:08:46.367
cmpy0wbhe0090xsluflqmg8fg	cmph1e99n002edxqtqdhjvaxt	cmpy0w9dc000bxsluycw8yl5s	TOUS	2026-06-03 12:08:46.371	2026-06-03 12:08:46.371
cmpy0wbhi0092xslupj4l0zw3	cmph1e99n002edxqtqdhjvaxt	cmpy0w9dj000cxsluzph3nkz6	TOUS	2026-06-03 12:08:46.375	2026-06-03 12:08:46.375
cmpy0wbho0094xslu28xf5eru	cmph1e99n002edxqtqdhjvaxt	cmpy0w9dn000dxslunlq0u46r	TOUS	2026-06-03 12:08:46.381	2026-06-03 12:08:46.381
cmpy0wbi10096xsluy5ood3na	cmph1e99n002edxqtqdhjvaxt	cmpy0w9ds000exslucpw8fql3	TOUS	2026-06-03 12:08:46.393	2026-06-03 12:08:46.393
cmpy0wbi50098xslujw92v4zi	cmph1e99n002edxqtqdhjvaxt	cmpy0w9dx000fxsluvn7gmlzr	TOUS	2026-06-03 12:08:46.397	2026-06-03 12:08:46.397
cmpy0wbi8009axsludagqt7cx	cmph1e99n002edxqtqdhjvaxt	cmpy0w9e9000gxslust4jrf38	TOUS	2026-06-03 12:08:46.401	2026-06-03 12:08:46.401
cmpy0wbic009cxsluhbj9320o	cmph1e99n002edxqtqdhjvaxt	cmpy0w9el000hxsluo12avlw6	TOUS	2026-06-03 12:08:46.405	2026-06-03 12:08:46.405
cmpy0wbig009exslu2m9zr4hy	cmph1e99n002edxqtqdhjvaxt	cmpy0w9eq000ixslugwzmlcbd	TOUS	2026-06-03 12:08:46.409	2026-06-03 12:08:46.409
cmpy0wbnf00ayxslur0o7h7na	cmph1e99n002edxqtqdhjvaxt	cmpy0w9ix0013xsluza8mo7ro	TOUS	2026-06-03 12:08:46.587	2026-06-03 12:08:46.587
cmpy0wbnm00b0xsluy1f3wo5m	cmph1e99n002edxqtqdhjvaxt	cmpy0w9j30014xslud4zaynnv	TOUS	2026-06-03 12:08:46.594	2026-06-03 12:08:46.594
cmpy0wbns00b2xslufwpgia91	cmph1e99n002edxqtqdhjvaxt	cmpy0w9j80015xslu78yxtixm	TOUS	2026-06-03 12:08:46.6	2026-06-03 12:08:46.6
cmpy0wbnx00b4xslu4nbsdzoy	cmph1e99n002edxqtqdhjvaxt	cmpy0w9jj0016xsluz2chw1st	TOUS	2026-06-03 12:08:46.605	2026-06-03 12:08:46.605
cmpy0wbo800b6xslusyjb876y	cmph1e99n002edxqtqdhjvaxt	cmpy0w9jp0017xslur7qcqyxv	TOUS	2026-06-03 12:08:46.617	2026-06-03 12:08:46.617
cmpy0wbol00b8xslu1f6sfrxw	cmph1e99n002edxqtqdhjvaxt	cmpy0w9ju0018xslu0bq2l65n	TOUS	2026-06-03 12:08:46.63	2026-06-03 12:08:46.63
cmpy0wbor00baxsluaqij00mr	cmph1e99n002edxqtqdhjvaxt	cmpy0w9lu001gxslupddk8lkc	TOUS	2026-06-03 12:08:46.636	2026-06-03 12:08:46.636
cmpy0wboy00bcxslu8y9qrwjc	cmph1e99n002edxqtqdhjvaxt	cmpy0w9m0001hxslu8qmz20ff	TOUS	2026-06-03 12:08:46.642	2026-06-03 12:08:46.642
cmpy0wbp500bexslunw0y4e42	cmph1e99n002edxqtqdhjvaxt	cmpy0w9m7001ixsluuzoeih31	TOUS	2026-06-03 12:08:46.649	2026-06-03 12:08:46.649
cmpy0wbpq00bkxsluabd0ihvb	cmph1e99n002edxqtqdhjvaxt	cmpy0w9nb001lxslukwj1ym04	TOUS	2026-06-03 12:08:46.671	2026-06-03 12:08:46.671
cmpy0wbpz00bmxsluttgcmr5g	cmph1e99n002edxqtqdhjvaxt	cmpy0w9nj001mxslu4i6t7e6h	TOUS	2026-06-03 12:08:46.679	2026-06-03 12:08:46.679
cmpy0wbq500boxslu0t3p44do	cmph1e99n002edxqtqdhjvaxt	cmpy0w9nq001nxslu7ntdepr4	TOUS	2026-06-03 12:08:46.685	2026-06-03 12:08:46.685
cmpy0wbqg00bqxsluodfj7a21	cmph1e99n002edxqtqdhjvaxt	cmpy0w9ny001oxsluy7y1cdfp	TOUS	2026-06-03 12:08:46.696	2026-06-03 12:08:46.696
cmpy0wbql00bsxsluov3j3q99	cmph1e99n002edxqtqdhjvaxt	cmpy0w9o6001pxslu3k082m7c	TOUS	2026-06-03 12:08:46.702	2026-06-03 12:08:46.702
cmpy0wbqz00buxslu7e1uzh5z	cmph1e99k002cdxqtzi89sr0d	cmpy0w99n0002xslupmelcajf	TOUS	2026-06-03 12:08:46.715	2026-06-03 12:08:46.715
cmpy0wbr200bwxsluw6mx7r28	cmph1e99k002cdxqtzi89sr0d	cmpy0w99w0003xsluoyd1kgfo	TOUS	2026-06-03 12:08:46.718	2026-06-03 12:08:46.718
cmpy0wbr600byxsluarwryz3m	cmph1e99k002cdxqtzi89sr0d	cmpy0w9a20004xsluaejg3vsn	TOUS	2026-06-03 12:08:46.723	2026-06-03 12:08:46.723
cmpy0wbrc00c0xsluee9ynkug	cmph1e99k002cdxqtzi89sr0d	cmpy0w9a90005xslug1pf2oxb	TOUS	2026-06-03 12:08:46.728	2026-06-03 12:08:46.728
cmpy0wbrj00c2xslusqp8ugkl	cmph1e99k002cdxqtzi89sr0d	cmpy0w9ak0006xsluwokhuak0	TOUS	2026-06-03 12:08:46.735	2026-06-03 12:08:46.735
cmpy0wbrs00c4xsluiw4daj22	cmph1e99k002cdxqtzi89sr0d	cmpy0w9at0007xslu5xv4ow0o	TOUS	2026-06-03 12:08:46.744	2026-06-03 12:08:46.744
cmpy0wbrw00c6xslujzsp733u	cmph1e99k002cdxqtzi89sr0d	cmpy0w9ay0008xsluv3m502fd	TOUS	2026-06-03 12:08:46.749	2026-06-03 12:08:46.749
cmpy0wbs000c8xslu6nsa084j	cmph1e99k002cdxqtzi89sr0d	cmpy0w9cl0009xslua7amxxwn	TOUS	2026-06-03 12:08:46.752	2026-06-03 12:08:46.752
cmpy0wbs500caxslu8n6fo9ix	cmph1e99k002cdxqtzi89sr0d	cmpy0w9cu000axsluk5c0v237	TOUS	2026-06-03 12:08:46.757	2026-06-03 12:08:46.757
cmpy0wbsf00ccxsluwet3k455	cmph1e99k002cdxqtzi89sr0d	cmpy0w9dc000bxsluycw8yl5s	TOUS	2026-06-03 12:08:46.768	2026-06-03 12:08:46.768
cmpy0wbso00cexsluu4y940zb	cmph1e99k002cdxqtzi89sr0d	cmpy0w9dj000cxsluzph3nkz6	TOUS	2026-06-03 12:08:46.776	2026-06-03 12:08:46.776
cmpy0wbst00cgxsluoaary96r	cmph1e99k002cdxqtzi89sr0d	cmpy0w9dn000dxslunlq0u46r	TOUS	2026-06-03 12:08:46.781	2026-06-03 12:08:46.781
cmpy0wbsw00cixslu9qq81ny4	cmph1e99k002cdxqtzi89sr0d	cmpy0w9ds000exslucpw8fql3	TOUS	2026-06-03 12:08:46.785	2026-06-03 12:08:46.785
cmpy0wbt300ckxslu19j85yjp	cmph1e99k002cdxqtzi89sr0d	cmpy0w9dx000fxsluvn7gmlzr	TOUS	2026-06-03 12:08:46.791	2026-06-03 12:08:46.791
cmpy0wbtb00cmxslubr3f0zw1	cmph1e99k002cdxqtzi89sr0d	cmpy0w9e9000gxslust4jrf38	TOUS	2026-06-03 12:08:46.799	2026-06-03 12:08:46.799
cmpy0wbto00coxsludcvnstfs	cmph1e99k002cdxqtzi89sr0d	cmpy0w9el000hxsluo12avlw6	TOUS	2026-06-03 12:08:46.812	2026-06-03 12:08:46.812
cmpy0wbtw00cqxslusgvgi2od	cmph1e99k002cdxqtzi89sr0d	cmpy0w9eq000ixslugwzmlcbd	TOUS	2026-06-03 12:08:46.819	2026-06-03 12:08:46.819
cmpy0wbu200csxslu2h11hxue	cmph1e99k002cdxqtzi89sr0d	cmpy0w9ev000jxsluipqmdj1j	TOUS	2026-06-03 12:08:46.826	2026-06-03 12:08:46.826
cmpy0wbu700cuxsluf5dxkr7e	cmph1e99k002cdxqtzi89sr0d	cmpy0w9f0000kxslup24xi1tw	TOUS	2026-06-03 12:08:46.831	2026-06-03 12:08:46.831
cmpy0wbub00cwxslurlvx8s65	cmph1e99k002cdxqtzi89sr0d	cmpy0w9f8000lxslutq5e2dzi	TOUS	2026-06-03 12:08:46.835	2026-06-03 12:08:46.835
cmpy0wbuj00cyxsluzqgdbbyy	cmph1e99k002cdxqtzi89sr0d	cmpy0w9fe000mxslu9ryxhepx	TOUS	2026-06-03 12:08:46.843	2026-06-03 12:08:46.843
cmpy0wbur00d0xslux2yyk2gz	cmph1e99k002cdxqtzi89sr0d	cmpy0w9fn000nxsluhsgamgad	TOUS	2026-06-03 12:08:46.851	2026-06-03 12:08:46.851
cmpy0wbuz00d2xslu4tidmu1x	cmph1e99k002cdxqtzi89sr0d	cmpy0w9fw000oxslu1089s6mq	TOUS	2026-06-03 12:08:46.86	2026-06-03 12:08:46.86
cmpy0wbv500d4xsluwyl6h6hp	cmph1e99k002cdxqtzi89sr0d	cmpy0w9g5000pxsluudo8fmb0	TOUS	2026-06-03 12:08:46.865	2026-06-03 12:08:46.865
cmpy0wbv800d6xslu7nwa3s3c	cmph1e99k002cdxqtzi89sr0d	cmpy0w9gd000qxsluujsoynlw	TOUS	2026-06-03 12:08:46.869	2026-06-03 12:08:46.869
cmpy0wbve00d8xsluqg6pir55	cmph1e99k002cdxqtzi89sr0d	cmpy0w9gj000rxslux8c25h4g	TOUS	2026-06-03 12:08:46.875	2026-06-03 12:08:46.875
cmpy0wbvp00daxslub6wy9eth	cmph1e99k002cdxqtzi89sr0d	cmpy0w9gn000sxsluncommzp5	TOUS	2026-06-03 12:08:46.885	2026-06-03 12:08:46.885
cmpy0wbvz00dcxsludrkrcwav	cmph1e99k002cdxqtzi89sr0d	cmpy0w9gw000txslu8ud5lt6v	TOUS	2026-06-03 12:08:46.896	2026-06-03 12:08:46.896
cmpy0wbw700dexsluu9msu5ow	cmph1e99k002cdxqtzi89sr0d	cmpy0w9h6000uxsluj4nfsp30	TOUS	2026-06-03 12:08:46.903	2026-06-03 12:08:46.903
cmpy0wbwb00dgxslutucbmkbh	cmph1e99k002cdxqtzi89sr0d	cmpy0w9hd000vxslulgrey7d6	TOUS	2026-06-03 12:08:46.907	2026-06-03 12:08:46.907
cmpy0wbwg00dixslujrvsrdi6	cmph1e99k002cdxqtzi89sr0d	cmpy0w9hk000wxsluk03834tp	TOUS	2026-06-03 12:08:46.912	2026-06-03 12:08:46.912
cmpy0wc0a00emxsluwkucam66	cmph1e99k002cdxqtzi89sr0d	cmpy0w9lu001gxslupddk8lkc	TOUS	2026-06-03 12:08:47.051	2026-06-03 12:08:47.051
cmpy0wc0h00eoxslucftuwo5f	cmph1e99k002cdxqtzi89sr0d	cmpy0w9m0001hxslu8qmz20ff	TOUS	2026-06-03 12:08:47.057	2026-06-03 12:08:47.057
cmpy0wc0l00eqxslu0spynd61	cmph1e99k002cdxqtzi89sr0d	cmpy0w9m7001ixsluuzoeih31	TOUS	2026-06-03 12:08:47.061	2026-06-03 12:08:47.061
cmpy0wc0o00esxslubput7f9r	cmph1e99k002cdxqtzi89sr0d	cmpy0w9mr001jxslurh31rbcc	TOUS	2026-06-03 12:08:47.065	2026-06-03 12:08:47.065
cmpy0wc0t00euxslu4i0811mn	cmph1e99k002cdxqtzi89sr0d	cmpy0w9n5001kxsluxge1ggzv	TOUS	2026-06-03 12:08:47.069	2026-06-03 12:08:47.069
cmpy0wbzw00eixsluasr7zrpu	cmph1e99k002cdxqtzi89sr0d	cmpy0w9jp0017xslur7qcqyxv	TOUS	2026-06-03 12:08:47.037	2026-06-03 12:08:47.037
cmpy0wc0300ekxsluc65knxxe	cmph1e99k002cdxqtzi89sr0d	cmpy0w9ju0018xslu0bq2l65n	TOUS	2026-06-03 12:08:47.043	2026-06-03 12:08:47.043
cmpy0wc9t00hexsluk34cb6r8	cmph1e9ag002odxqtr7luvx6k	cmpy0w9hz000zxsluqmancxqb	TOUS	2026-06-03 12:08:47.393	2026-06-03 12:08:47.393
cmpy0wca100hgxsluxswb2bbz	cmph1e9ag002odxqtr7luvx6k	cmpy0w9if0010xsluzw43ozf3	TOUS	2026-06-03 12:08:47.401	2026-06-03 12:08:47.401
cmpy0wca900hixsluemag34pg	cmph1e9ag002odxqtr7luvx6k	cmpy0w9im0011xslui9fcgqcc	TOUS	2026-06-03 12:08:47.409	2026-06-03 12:08:47.409
cmpy0wcaf00hkxslu4kikd0dn	cmph1e9ag002odxqtr7luvx6k	cmpy0w9is0012xslugg62a0uh	TOUS	2026-06-03 12:08:47.416	2026-06-03 12:08:47.416
cmpy0wcak00hmxsludnrrffk9	cmph1e9ag002odxqtr7luvx6k	cmpy0w9ix0013xsluza8mo7ro	TOUS	2026-06-03 12:08:47.42	2026-06-03 12:08:47.42
cmpy0wcaq00hoxslutcay7yn2	cmph1e9ag002odxqtr7luvx6k	cmpy0w9j30014xslud4zaynnv	TOUS	2026-06-03 12:08:47.427	2026-06-03 12:08:47.427
cmpy0wcax00hqxslu66r5sr5n	cmph1e9ag002odxqtr7luvx6k	cmpy0w9j80015xslu78yxtixm	TOUS	2026-06-03 12:08:47.433	2026-06-03 12:08:47.433
cmpy0wcl500l0xslugo6vdx1n	cmph1e93t001qdxqty5xup0fk	cmpy0w9j30014xslud4zaynnv	TOUS	2026-06-03 12:08:47.801	2026-06-03 12:08:47.801
cmpy0wclb00l2xsluykhpitk4	cmph1e93t001qdxqty5xup0fk	cmpy0w9j80015xslu78yxtixm	TOUS	2026-06-03 12:08:47.807	2026-06-03 12:08:47.807
cmpy0wclk00l4xslu4930qdfw	cmph1e93t001qdxqty5xup0fk	cmpy0w9jj0016xsluz2chw1st	TOUS	2026-06-03 12:08:47.816	2026-06-03 12:08:47.816
cmpy0wclt00l6xslu1nxiv06m	cmph1e93t001qdxqty5xup0fk	cmpy0w9jp0017xslur7qcqyxv	TOUS	2026-06-03 12:08:47.825	2026-06-03 12:08:47.825
cmpy0wcm000l8xsluu5thuz3c	cmph1e93t001qdxqty5xup0fk	cmpy0w9ju0018xslu0bq2l65n	TOUS	2026-06-03 12:08:47.833	2026-06-03 12:08:47.833
cmpy0wcm900laxslujsto0lgo	cmph1e93t001qdxqty5xup0fk	cmpy0w9lu001gxslupddk8lkc	TOUS	2026-06-03 12:08:47.841	2026-06-03 12:08:47.841
cmpy0wcmd00lcxsluyichirwj	cmph1e93t001qdxqty5xup0fk	cmpy0w9m0001hxslu8qmz20ff	TOUS	2026-06-03 12:08:47.845	2026-06-03 12:08:47.845
cmpy0wcmg00lexsluae0ftt65	cmph1e93t001qdxqty5xup0fk	cmpy0w9m7001ixsluuzoeih31	TOUS	2026-06-03 12:08:47.849	2026-06-03 12:08:47.849
cmpy0wcmm00lgxslueeaknjtv	cmph1e93t001qdxqty5xup0fk	cmpy0w9mr001jxslurh31rbcc	TOUS	2026-06-03 12:08:47.855	2026-06-03 12:08:47.855
cmpy0wcmz00lixsluie08rc63	cmph1e93t001qdxqty5xup0fk	cmpy0w9n5001kxsluxge1ggzv	TOUS	2026-06-03 12:08:47.867	2026-06-03 12:08:47.867
cmpy0wcn500lkxslugasf2bdb	cmph1e93t001qdxqty5xup0fk	cmpy0w9nb001lxslukwj1ym04	TOUS	2026-06-03 12:08:47.874	2026-06-03 12:08:47.874
cmpy0wcnc00lmxsluev67hltk	cmph1e93t001qdxqty5xup0fk	cmpy0w9nj001mxslu4i6t7e6h	TOUS	2026-06-03 12:08:47.88	2026-06-03 12:08:47.88
cmpy0wcnp00loxsluq6tgon8c	cmph1e93t001qdxqty5xup0fk	cmpy0w9nq001nxslu7ntdepr4	TOUS	2026-06-03 12:08:47.893	2026-06-03 12:08:47.893
cmpy0wcnw00lqxslus7cdem4l	cmph1e93t001qdxqty5xup0fk	cmpy0w9ny001oxsluy7y1cdfp	TOUS	2026-06-03 12:08:47.9	2026-06-03 12:08:47.9
cmpy0wco100lsxslu3w6iaccd	cmph1e93t001qdxqty5xup0fk	cmpy0w9o6001pxslu3k082m7c	TOUS	2026-06-03 12:08:47.905	2026-06-03 12:08:47.905
cmpy0wcoo00luxsluiiihojeq	cmph1e93j001mdxqt9610fl6t	cmpy0w99n0002xslupmelcajf	TOUS	2026-06-03 12:08:47.928	2026-06-03 12:08:47.928
cmpy0wcot00lwxslu2djsmvb9	cmph1e93j001mdxqt9610fl6t	cmpy0w99w0003xsluoyd1kgfo	TOUS	2026-06-03 12:08:47.933	2026-06-03 12:08:47.933
cmpy0wcoy00lyxsluxrm0jg1n	cmph1e93j001mdxqt9610fl6t	cmpy0w9a20004xsluaejg3vsn	TOUS	2026-06-03 12:08:47.939	2026-06-03 12:08:47.939
cmpy0wcp200m0xslui4o9ktfe	cmph1e93j001mdxqt9610fl6t	cmpy0w9a90005xslug1pf2oxb	TOUS	2026-06-03 12:08:47.943	2026-06-03 12:08:47.943
cmpy0wcp800m2xslur761jtx5	cmph1e93j001mdxqt9610fl6t	cmpy0w9ak0006xsluwokhuak0	TOUS	2026-06-03 12:08:47.948	2026-06-03 12:08:47.948
cmpy0wcpj00m4xslujnngx7zs	cmph1e93j001mdxqt9610fl6t	cmpy0w9at0007xslu5xv4ow0o	TOUS	2026-06-03 12:08:47.959	2026-06-03 12:08:47.959
cmpy0wcpp00m6xslu0az9wwn6	cmph1e93j001mdxqt9610fl6t	cmpy0w9ay0008xsluv3m502fd	TOUS	2026-06-03 12:08:47.966	2026-06-03 12:08:47.966
cmpy0wcpy00m8xslugvezz0td	cmph1e93j001mdxqt9610fl6t	cmpy0w9cl0009xslua7amxxwn	TOUS	2026-06-03 12:08:47.974	2026-06-03 12:08:47.974
cmpy0wcq300maxslu96atg3hx	cmph1e93j001mdxqt9610fl6t	cmpy0w9cu000axsluk5c0v237	TOUS	2026-06-03 12:08:47.98	2026-06-03 12:08:47.98
cmpy0wd1400p6xsluqvr4r8yi	cmph1e92h001adxqtq98dt80o	cmpy0w99n0002xslupmelcajf	TOUS	2026-06-03 12:08:48.376	2026-06-03 12:08:48.376
cmpy0wd1d00p8xslu7hkbga55	cmph1e92h001adxqtq98dt80o	cmpy0w99w0003xsluoyd1kgfo	TOUS	2026-06-03 12:08:48.385	2026-06-03 12:08:48.385
cmpy0wd1l00paxsluf771skxn	cmph1e92h001adxqtq98dt80o	cmpy0w9a20004xsluaejg3vsn	TOUS	2026-06-03 12:08:48.394	2026-06-03 12:08:48.394
cmpy0wd1y00pexsluh5frdlde	cmph1e92h001adxqtq98dt80o	cmpy0w9ak0006xsluwokhuak0	TOUS	2026-06-03 12:08:48.406	2026-06-03 12:08:48.406
cmpy0wd2700pgxslucyu8kiwx	cmph1e92h001adxqtq98dt80o	cmpy0w9at0007xslu5xv4ow0o	TOUS	2026-06-03 12:08:48.415	2026-06-03 12:08:48.415
cmpy0wd2k00pixsluhwdlvfkn	cmph1e92h001adxqtq98dt80o	cmpy0w9ay0008xsluv3m502fd	TOUS	2026-06-03 12:08:48.429	2026-06-03 12:08:48.429
cmpy0wd2q00pkxsluqcw6365k	cmph1e92h001adxqtq98dt80o	cmpy0w9cl0009xslua7amxxwn	TOUS	2026-06-03 12:08:48.434	2026-06-03 12:08:48.434
cmpy0wd2v00pmxsluz62iwl5f	cmph1e92h001adxqtq98dt80o	cmpy0w9cu000axsluk5c0v237	TOUS	2026-06-03 12:08:48.439	2026-06-03 12:08:48.439
cmpy0wd2z00poxslu92615ui0	cmph1e92h001adxqtq98dt80o	cmpy0w9dc000bxsluycw8yl5s	TOUS	2026-06-03 12:08:48.444	2026-06-03 12:08:48.444
cmpy0wd3500pqxsluu9go6ra2	cmph1e92h001adxqtq98dt80o	cmpy0w9dj000cxsluzph3nkz6	TOUS	2026-06-03 12:08:48.449	2026-06-03 12:08:48.449
cmpy0wd3i00psxsluybc3r48g	cmph1e92h001adxqtq98dt80o	cmpy0w9dn000dxslunlq0u46r	TOUS	2026-06-03 12:08:48.462	2026-06-03 12:08:48.462
cmpy0wd3n00puxslu7o9sjynz	cmph1e92h001adxqtq98dt80o	cmpy0w9ds000exslucpw8fql3	TOUS	2026-06-03 12:08:48.468	2026-06-03 12:08:48.468
cmpy0wd3u00pwxslupkbw844f	cmph1e92h001adxqtq98dt80o	cmpy0w9dx000fxsluvn7gmlzr	TOUS	2026-06-03 12:08:48.475	2026-06-03 12:08:48.475
cmpy0wd3y00pyxsluzohyrppa	cmph1e92h001adxqtq98dt80o	cmpy0w9e9000gxslust4jrf38	TOUS	2026-06-03 12:08:48.479	2026-06-03 12:08:48.479
cmpy0wd4300q0xslu9czl5za5	cmph1e92h001adxqtq98dt80o	cmpy0w9el000hxsluo12avlw6	TOUS	2026-06-03 12:08:48.483	2026-06-03 12:08:48.483
cmpy0wd4600q2xslugo0m9ksq	cmph1e92h001adxqtq98dt80o	cmpy0w9eq000ixslugwzmlcbd	TOUS	2026-06-03 12:08:48.487	2026-06-03 12:08:48.487
cmpy0wd4a00q4xslu2uvgvzd5	cmph1e92h001adxqtq98dt80o	cmpy0w9ev000jxsluipqmdj1j	TOUS	2026-06-03 12:08:48.491	2026-06-03 12:08:48.491
cmpy0wd4o00q6xsluf8jtjnpz	cmph1e92h001adxqtq98dt80o	cmpy0w9f0000kxslup24xi1tw	TOUS	2026-06-03 12:08:48.504	2026-06-03 12:08:48.504
cmpy0wd4t00q8xslufsn9bzef	cmph1e92h001adxqtq98dt80o	cmpy0w9f8000lxslutq5e2dzi	TOUS	2026-06-03 12:08:48.51	2026-06-03 12:08:48.51
cmpy0wd5400qaxsluvdw42ndq	cmph1e92h001adxqtq98dt80o	cmpy0w9fe000mxslu9ryxhepx	TOUS	2026-06-03 12:08:48.52	2026-06-03 12:08:48.52
cmpy0wd5c00qcxslulteyvzv9	cmph1e92h001adxqtq98dt80o	cmpy0w9fn000nxsluhsgamgad	TOUS	2026-06-03 12:08:48.529	2026-06-03 12:08:48.529
cmpy0wd5g00qexslu9y2icsqh	cmph1e92h001adxqtq98dt80o	cmpy0w9fw000oxslu1089s6mq	TOUS	2026-06-03 12:08:48.533	2026-06-03 12:08:48.533
cmpy0wd5l00qgxsluxt6gk5bu	cmph1e92h001adxqtq98dt80o	cmpy0w9g5000pxsluudo8fmb0	TOUS	2026-06-03 12:08:48.537	2026-06-03 12:08:48.537
cmpy0wd5s00qixsluutepq9po	cmph1e92h001adxqtq98dt80o	cmpy0w9gd000qxsluujsoynlw	TOUS	2026-06-03 12:08:48.545	2026-06-03 12:08:48.545
cmpy0wd6000qkxsluzg6g8y4z	cmph1e92h001adxqtq98dt80o	cmpy0w9gj000rxslux8c25h4g	TOUS	2026-06-03 12:08:48.553	2026-06-03 12:08:48.553
cmpy0wd7k00r2xslug1qbt9w5	cmph1e92h001adxqtq98dt80o	cmpy0w9ky001cxsluroone6lj	TOUS	2026-06-03 12:08:48.609	2026-06-03 12:08:48.609
cmpy0wd7p00r4xsluo4h3b7f3	cmph1e92h001adxqtq98dt80o	cmpy0w9l5001dxslu0jpruskv	TOUS	2026-06-03 12:08:48.613	2026-06-03 12:08:48.613
cmpy0wd8000r6xslu9a3jhbbn	cmph1e92h001adxqtq98dt80o	cmpy0w9li001exslulluylelv	TOUS	2026-06-03 12:08:48.624	2026-06-03 12:08:48.624
cmpy0wc1300ewxslua4rcn68z	cmph1e99k002cdxqtzi89sr0d	cmpy0w9nb001lxslukwj1ym04	TOUS	2026-06-03 12:08:47.079	2026-06-03 12:08:47.079
cmpy0wc1e00eyxsluij28243t	cmph1e99k002cdxqtzi89sr0d	cmpy0w9nj001mxslu4i6t7e6h	TOUS	2026-06-03 12:08:47.09	2026-06-03 12:08:47.09
cmpy0wc1m00f0xsluiwfobsq9	cmph1e99k002cdxqtzi89sr0d	cmpy0w9nq001nxslu7ntdepr4	TOUS	2026-06-03 12:08:47.099	2026-06-03 12:08:47.099
cmpy0wc1t00f2xslunycek4tn	cmph1e99k002cdxqtzi89sr0d	cmpy0w9ny001oxsluy7y1cdfp	TOUS	2026-06-03 12:08:47.105	2026-06-03 12:08:47.105
cmpy0wc1z00f4xslu6b5w058k	cmph1e99k002cdxqtzi89sr0d	cmpy0w9o6001pxslu3k082m7c	TOUS	2026-06-03 12:08:47.112	2026-06-03 12:08:47.112
cmpy0wc2p00f6xslugdq0p6av	cmph1e9ag002odxqtr7luvx6k	cmpy0w99n0002xslupmelcajf	TOUS	2026-06-03 12:08:47.137	2026-06-03 12:08:47.137
cmpy0wc2x00f8xsluisx1q7io	cmph1e9ag002odxqtr7luvx6k	cmpy0w99w0003xsluoyd1kgfo	TOUS	2026-06-03 12:08:47.145	2026-06-03 12:08:47.145
cmpy0wc3200faxslueg72ishg	cmph1e9ag002odxqtr7luvx6k	cmpy0w9a20004xsluaejg3vsn	TOUS	2026-06-03 12:08:47.15	2026-06-03 12:08:47.15
cmpy0wc3800fcxsluuug7lytp	cmph1e9ag002odxqtr7luvx6k	cmpy0w9a90005xslug1pf2oxb	TOUS	2026-06-03 12:08:47.157	2026-06-03 12:08:47.157
cmpy0wc3d00fexsluvu0qkc3m	cmph1e9ag002odxqtr7luvx6k	cmpy0w9ak0006xsluwokhuak0	TOUS	2026-06-03 12:08:47.161	2026-06-03 12:08:47.161
cmpy0wc3r00fgxsluw6kpkove	cmph1e9ag002odxqtr7luvx6k	cmpy0w9at0007xslu5xv4ow0o	TOUS	2026-06-03 12:08:47.175	2026-06-03 12:08:47.175
cmpy0wc3x00fixsluoi8b71nx	cmph1e9ag002odxqtr7luvx6k	cmpy0w9ay0008xsluv3m502fd	TOUS	2026-06-03 12:08:47.181	2026-06-03 12:08:47.181
cmpy0wc4000fkxsluexb5291d	cmph1e9ag002odxqtr7luvx6k	cmpy0w9cl0009xslua7amxxwn	TOUS	2026-06-03 12:08:47.185	2026-06-03 12:08:47.185
cmpy0wc4400fmxslu45t8uwl0	cmph1e9ag002odxqtr7luvx6k	cmpy0w9cu000axsluk5c0v237	TOUS	2026-06-03 12:08:47.189	2026-06-03 12:08:47.189
cmpy0wc4a00foxslu91k9kdvq	cmph1e9ag002odxqtr7luvx6k	cmpy0w9dc000bxsluycw8yl5s	TOUS	2026-06-03 12:08:47.194	2026-06-03 12:08:47.194
cmpy0wc4m00fqxslucv1jigri	cmph1e9ag002odxqtr7luvx6k	cmpy0w9dj000cxsluzph3nkz6	TOUS	2026-06-03 12:08:47.206	2026-06-03 12:08:47.206
cmpy0wc4u00fsxslu1e5p930x	cmph1e9ag002odxqtr7luvx6k	cmpy0w9dn000dxslunlq0u46r	TOUS	2026-06-03 12:08:47.214	2026-06-03 12:08:47.214
cmpy0wc4z00fuxsluzdslpxb2	cmph1e9ag002odxqtr7luvx6k	cmpy0w9ds000exslucpw8fql3	TOUS	2026-06-03 12:08:47.219	2026-06-03 12:08:47.219
cmpy0wc5200fwxslu3fl0o9j9	cmph1e9ag002odxqtr7luvx6k	cmpy0w9dx000fxsluvn7gmlzr	TOUS	2026-06-03 12:08:47.223	2026-06-03 12:08:47.223
cmpy0wc5800fyxslu1pw6c5t3	cmph1e9ag002odxqtr7luvx6k	cmpy0w9e9000gxslust4jrf38	TOUS	2026-06-03 12:08:47.228	2026-06-03 12:08:47.228
cmpy0wc5g00g0xsluiwv8xhsp	cmph1e9ag002odxqtr7luvx6k	cmpy0w9el000hxsluo12avlw6	TOUS	2026-06-03 12:08:47.236	2026-06-03 12:08:47.236
cmpy0wc5p00g2xslut5mfsrmq	cmph1e9ag002odxqtr7luvx6k	cmpy0w9eq000ixslugwzmlcbd	TOUS	2026-06-03 12:08:47.246	2026-06-03 12:08:47.246
cmpy0wc5z00g4xsluahqkmvhy	cmph1e9ag002odxqtr7luvx6k	cmpy0w9ev000jxsluipqmdj1j	TOUS	2026-06-03 12:08:47.256	2026-06-03 12:08:47.256
cmpy0wc6500g6xslub9pdvm1a	cmph1e9ag002odxqtr7luvx6k	cmpy0w9f0000kxslup24xi1tw	TOUS	2026-06-03 12:08:47.261	2026-06-03 12:08:47.261
cmpy0wc6800g8xsluygg6bl2y	cmph1e9ag002odxqtr7luvx6k	cmpy0w9f8000lxslutq5e2dzi	TOUS	2026-06-03 12:08:47.265	2026-06-03 12:08:47.265
cmpy0wc6f00gaxslu3f4en5um	cmph1e9ag002odxqtr7luvx6k	cmpy0w9fe000mxslu9ryxhepx	TOUS	2026-06-03 12:08:47.271	2026-06-03 12:08:47.271
cmpy0wc6o00gcxsluqx70b7ol	cmph1e9ag002odxqtr7luvx6k	cmpy0w9fn000nxsluhsgamgad	TOUS	2026-06-03 12:08:47.281	2026-06-03 12:08:47.281
cmpy0wc6w00gexslu2e77oveb	cmph1e9ag002odxqtr7luvx6k	cmpy0w9fw000oxslu1089s6mq	TOUS	2026-06-03 12:08:47.288	2026-06-03 12:08:47.288
cmpy0wc7100ggxslu15o3m1xs	cmph1e9ag002odxqtr7luvx6k	cmpy0w9g5000pxsluudo8fmb0	TOUS	2026-06-03 12:08:47.293	2026-06-03 12:08:47.293
cmpy0wc7900gixsluw145mxub	cmph1e9ag002odxqtr7luvx6k	cmpy0w9gd000qxsluujsoynlw	TOUS	2026-06-03 12:08:47.302	2026-06-03 12:08:47.302
cmpy0wc7e00gkxsluju2rxf0t	cmph1e9ag002odxqtr7luvx6k	cmpy0w9gj000rxslux8c25h4g	TOUS	2026-06-03 12:08:47.307	2026-06-03 12:08:47.307
cmpy0wc7i00gmxslujx2k0g7q	cmph1e9ag002odxqtr7luvx6k	cmpy0w9gn000sxsluncommzp5	TOUS	2026-06-03 12:08:47.311	2026-06-03 12:08:47.311
cmpy0wc7n00goxslucq9dq3kb	cmph1e9ag002odxqtr7luvx6k	cmpy0w9gw000txslu8ud5lt6v	TOUS	2026-06-03 12:08:47.315	2026-06-03 12:08:47.315
cmpy0wc7s00gqxsluemrckzn9	cmph1e9ag002odxqtr7luvx6k	cmpy0w9h6000uxsluj4nfsp30	TOUS	2026-06-03 12:08:47.321	2026-06-03 12:08:47.321
cmpy0wc7z00gsxslumycik6uc	cmph1e9ag002odxqtr7luvx6k	cmpy0w9hd000vxslulgrey7d6	TOUS	2026-06-03 12:08:47.328	2026-06-03 12:08:47.328
cmpy0wc8500guxslusw0wrjp0	cmph1e9ag002odxqtr7luvx6k	cmpy0w9hk000wxsluk03834tp	TOUS	2026-06-03 12:08:47.333	2026-06-03 12:08:47.333
cmpy0wc8900gwxslu8p3p29bi	cmph1e9ag002odxqtr7luvx6k	cmpy0w9jz0019xsluivf0qqk2	TOUS	2026-06-03 12:08:47.337	2026-06-03 12:08:47.337
cmpy0wc8d00gyxsluszqaofhs	cmph1e9ag002odxqtr7luvx6k	cmpy0w9ke001axslu3wh6gw5s	TOUS	2026-06-03 12:08:47.342	2026-06-03 12:08:47.342
cmpy0wc8p00h0xsluhq3q9yhk	cmph1e9ag002odxqtr7luvx6k	cmpy0w9kq001bxsluqbi0s113	TOUS	2026-06-03 12:08:47.353	2026-06-03 12:08:47.353
cmpy0wc8y00h2xslus3jbjy2b	cmph1e9ag002odxqtr7luvx6k	cmpy0w9ky001cxsluroone6lj	TOUS	2026-06-03 12:08:47.362	2026-06-03 12:08:47.362
cmpy0wc9300h4xslugct8e4af	cmph1e9ag002odxqtr7luvx6k	cmpy0w9l5001dxslu0jpruskv	TOUS	2026-06-03 12:08:47.367	2026-06-03 12:08:47.367
cmpy0wc9800h6xsluolhcu455	cmph1e9ag002odxqtr7luvx6k	cmpy0w9li001exslulluylelv	TOUS	2026-06-03 12:08:47.373	2026-06-03 12:08:47.373
cmpy0wc9c00h8xslu7n8xs45s	cmph1e9ag002odxqtr7luvx6k	cmpy0w9lo001fxslu3y4wt5oe	TOUS	2026-06-03 12:08:47.377	2026-06-03 12:08:47.377
cmpy0wc9h00haxsluk4zatt01	cmph1e9ag002odxqtr7luvx6k	cmpy0w9hq000xxslua7c8egn7	TOUS	2026-06-03 12:08:47.382	2026-06-03 12:08:47.382
cmpy0wc9o00hcxslulp7dvb7a	cmph1e9ag002odxqtr7luvx6k	cmpy0w9hw000yxslu2we7l749	TOUS	2026-06-03 12:08:47.388	2026-06-03 12:08:47.388
cmpy0wcb400hsxsludvkbufdc	cmph1e9ag002odxqtr7luvx6k	cmpy0w9jj0016xsluz2chw1st	TOUS	2026-06-03 12:08:47.44	2026-06-03 12:08:47.44
cmpy0wcbb00huxsluquo1efcf	cmph1e9ag002odxqtr7luvx6k	cmpy0w9jp0017xslur7qcqyxv	TOUS	2026-06-03 12:08:47.447	2026-06-03 12:08:47.447
cmpy0wcbe00hwxsluh5wo27l9	cmph1e9ag002odxqtr7luvx6k	cmpy0w9ju0018xslu0bq2l65n	TOUS	2026-06-03 12:08:47.45	2026-06-03 12:08:47.45
cmpy0wcbk00hyxslu9efrnh7t	cmph1e9ag002odxqtr7luvx6k	cmpy0w9lu001gxslupddk8lkc	TOUS	2026-06-03 12:08:47.456	2026-06-03 12:08:47.456
cmpy0wcbq00i0xslujxolq029	cmph1e9ag002odxqtr7luvx6k	cmpy0w9m0001hxslu8qmz20ff	TOUS	2026-06-03 12:08:47.462	2026-06-03 12:08:47.462
cmpy0wcbu00i2xslu7du5oqsx	cmph1e9ag002odxqtr7luvx6k	cmpy0w9m7001ixsluuzoeih31	TOUS	2026-06-03 12:08:47.467	2026-06-03 12:08:47.467
cmpy0wcby00i4xslupfatczui	cmph1e9ag002odxqtr7luvx6k	cmpy0w9mr001jxslurh31rbcc	TOUS	2026-06-03 12:08:47.471	2026-06-03 12:08:47.471
cmpy0wcc200i6xslujpgo1a5l	cmph1e9ag002odxqtr7luvx6k	cmpy0w9n5001kxsluxge1ggzv	TOUS	2026-06-03 12:08:47.474	2026-06-03 12:08:47.474
cmpy0wccb00i8xsluxq62l6cy	cmph1e9ag002odxqtr7luvx6k	cmpy0w9nb001lxslukwj1ym04	TOUS	2026-06-03 12:08:47.483	2026-06-03 12:08:47.483
cmpy0wcck00iaxsluq1g1wu8n	cmph1e9ag002odxqtr7luvx6k	cmpy0w9nj001mxslu4i6t7e6h	TOUS	2026-06-03 12:08:47.493	2026-06-03 12:08:47.493
cmpy0wccp00icxslu7qog9hu0	cmph1e9ag002odxqtr7luvx6k	cmpy0w9nq001nxslu7ntdepr4	TOUS	2026-06-03 12:08:47.497	2026-06-03 12:08:47.497
cmpy0wccs00iexsluzb8grriw	cmph1e9ag002odxqtr7luvx6k	cmpy0w9ny001oxsluy7y1cdfp	TOUS	2026-06-03 12:08:47.501	2026-06-03 12:08:47.501
cmpy0wccw00igxsluawtbc23p	cmph1e9ag002odxqtr7luvx6k	cmpy0w9o6001pxslu3k082m7c	TOUS	2026-06-03 12:08:47.505	2026-06-03 12:08:47.505
cmpy0wcdg00iixslubeimupjd	cmph1e93t001qdxqty5xup0fk	cmpy0w99n0002xslupmelcajf	TOUS	2026-06-03 12:08:47.524	2026-06-03 12:08:47.524
cmpy0wcdo00ikxslusvaxarld	cmph1e93t001qdxqty5xup0fk	cmpy0w99w0003xsluoyd1kgfo	TOUS	2026-06-03 12:08:47.532	2026-06-03 12:08:47.532
cmpy0wcdt00imxslunpibrftk	cmph1e93t001qdxqty5xup0fk	cmpy0w9a20004xsluaejg3vsn	TOUS	2026-06-03 12:08:47.537	2026-06-03 12:08:47.537
cmpy0wce000ioxslul7qqfc1p	cmph1e93t001qdxqty5xup0fk	cmpy0w9a90005xslug1pf2oxb	TOUS	2026-06-03 12:08:47.545	2026-06-03 12:08:47.545
cmpy0wce700iqxsluw3cvugjz	cmph1e93t001qdxqty5xup0fk	cmpy0w9ak0006xsluwokhuak0	TOUS	2026-06-03 12:08:47.551	2026-06-03 12:08:47.551
cmpy0wcec00isxslu8fwf092w	cmph1e93t001qdxqty5xup0fk	cmpy0w9at0007xslu5xv4ow0o	TOUS	2026-06-03 12:08:47.557	2026-06-03 12:08:47.557
cmpy0wceh00iuxsluhc5p858z	cmph1e93t001qdxqty5xup0fk	cmpy0w9ay0008xsluv3m502fd	TOUS	2026-06-03 12:08:47.561	2026-06-03 12:08:47.561
cmpy0wcem00iwxslu4uku978d	cmph1e93t001qdxqty5xup0fk	cmpy0w9cl0009xslua7amxxwn	TOUS	2026-06-03 12:08:47.566	2026-06-03 12:08:47.566
cmpy0wcer00iyxslubo0n1vha	cmph1e93t001qdxqty5xup0fk	cmpy0w9cu000axsluk5c0v237	TOUS	2026-06-03 12:08:47.571	2026-06-03 12:08:47.571
cmpy0wcey00j0xslu1wjdf4c3	cmph1e93t001qdxqty5xup0fk	cmpy0w9dc000bxsluycw8yl5s	TOUS	2026-06-03 12:08:47.579	2026-06-03 12:08:47.579
cmpy0wcf400j2xsluajmoe0id	cmph1e93t001qdxqty5xup0fk	cmpy0w9dj000cxsluzph3nkz6	TOUS	2026-06-03 12:08:47.585	2026-06-03 12:08:47.585
cmpy0wcf900j4xsluoe37s3hs	cmph1e93t001qdxqty5xup0fk	cmpy0w9dn000dxslunlq0u46r	TOUS	2026-06-03 12:08:47.59	2026-06-03 12:08:47.59
cmpy0wcfe00j6xsluof0ssxxl	cmph1e93t001qdxqty5xup0fk	cmpy0w9ds000exslucpw8fql3	TOUS	2026-06-03 12:08:47.595	2026-06-03 12:08:47.595
cmpy0wcfi00j8xslu93gdnriq	cmph1e93t001qdxqty5xup0fk	cmpy0w9dx000fxsluvn7gmlzr	TOUS	2026-06-03 12:08:47.599	2026-06-03 12:08:47.599
cmpy0wcfn00jaxslury31pvl8	cmph1e93t001qdxqty5xup0fk	cmpy0w9e9000gxslust4jrf38	TOUS	2026-06-03 12:08:47.603	2026-06-03 12:08:47.603
cmpy0wcfy00jcxsluhkmd1tsz	cmph1e93t001qdxqty5xup0fk	cmpy0w9el000hxsluo12avlw6	TOUS	2026-06-03 12:08:47.615	2026-06-03 12:08:47.615
cmpy0wcg300jexsluk4g2cy1w	cmph1e93t001qdxqty5xup0fk	cmpy0w9eq000ixslugwzmlcbd	TOUS	2026-06-03 12:08:47.619	2026-06-03 12:08:47.619
cmpy0wcg700jgxslupr1qglrg	cmph1e93t001qdxqty5xup0fk	cmpy0w9ev000jxsluipqmdj1j	TOUS	2026-06-03 12:08:47.623	2026-06-03 12:08:47.623
cmpy0wcgc00jixslu88zrhdwn	cmph1e93t001qdxqty5xup0fk	cmpy0w9f0000kxslup24xi1tw	TOUS	2026-06-03 12:08:47.629	2026-06-03 12:08:47.629
cmpy0wcgi00jkxsluakpkqmbt	cmph1e93t001qdxqty5xup0fk	cmpy0w9f8000lxslutq5e2dzi	TOUS	2026-06-03 12:08:47.634	2026-06-03 12:08:47.634
cmpy0wcgp00jmxslubyjhmmvk	cmph1e93t001qdxqty5xup0fk	cmpy0w9fe000mxslu9ryxhepx	TOUS	2026-06-03 12:08:47.641	2026-06-03 12:08:47.641
cmpy0wcgx00joxsluekz1fc53	cmph1e93t001qdxqty5xup0fk	cmpy0w9fn000nxsluhsgamgad	TOUS	2026-06-03 12:08:47.649	2026-06-03 12:08:47.649
cmpy0wch400jqxslu0mimseab	cmph1e93t001qdxqty5xup0fk	cmpy0w9fw000oxslu1089s6mq	TOUS	2026-06-03 12:08:47.656	2026-06-03 12:08:47.656
cmpy0wch900jsxslujvg94k8u	cmph1e93t001qdxqty5xup0fk	cmpy0w9g5000pxsluudo8fmb0	TOUS	2026-06-03 12:08:47.662	2026-06-03 12:08:47.662
cmpy0wchf00juxsluo38i14h5	cmph1e93t001qdxqty5xup0fk	cmpy0w9gd000qxsluujsoynlw	TOUS	2026-06-03 12:08:47.667	2026-06-03 12:08:47.667
cmpy0wchk00jwxsluwcx7higi	cmph1e93t001qdxqty5xup0fk	cmpy0w9gj000rxslux8c25h4g	TOUS	2026-06-03 12:08:47.672	2026-06-03 12:08:47.672
cmpy0wcht00jyxslu974kfw2y	cmph1e93t001qdxqty5xup0fk	cmpy0w9gn000sxsluncommzp5	TOUS	2026-06-03 12:08:47.681	2026-06-03 12:08:47.681
cmpy0wci100k0xslu8k23c7ug	cmph1e93t001qdxqty5xup0fk	cmpy0w9gw000txslu8ud5lt6v	TOUS	2026-06-03 12:08:47.689	2026-06-03 12:08:47.689
cmpy0wci700k2xsluo63pdjp5	cmph1e93t001qdxqty5xup0fk	cmpy0w9h6000uxsluj4nfsp30	TOUS	2026-06-03 12:08:47.695	2026-06-03 12:08:47.695
cmpy0wcia00k4xsluvkcau5su	cmph1e93t001qdxqty5xup0fk	cmpy0w9hd000vxslulgrey7d6	TOUS	2026-06-03 12:08:47.699	2026-06-03 12:08:47.699
cmpy0wcig00k6xslu0muznepi	cmph1e93t001qdxqty5xup0fk	cmpy0w9hk000wxsluk03834tp	TOUS	2026-06-03 12:08:47.704	2026-06-03 12:08:47.704
cmpy0wcir00k8xslubz86e1qp	cmph1e93t001qdxqty5xup0fk	cmpy0w9jz0019xsluivf0qqk2	TOUS	2026-06-03 12:08:47.715	2026-06-03 12:08:47.715
cmpy0wciv00kaxsluz3bpfozi	cmph1e93t001qdxqty5xup0fk	cmpy0w9ke001axslu3wh6gw5s	TOUS	2026-06-03 12:08:47.719	2026-06-03 12:08:47.719
cmpy0wcj100kcxslu74gf6zg4	cmph1e93t001qdxqty5xup0fk	cmpy0w9kq001bxsluqbi0s113	TOUS	2026-06-03 12:08:47.726	2026-06-03 12:08:47.726
cmpy0wcj600kexslum606sw1w	cmph1e93t001qdxqty5xup0fk	cmpy0w9ky001cxsluroone6lj	TOUS	2026-06-03 12:08:47.731	2026-06-03 12:08:47.731
cmpy0wcjc00kgxslusjqvx0ak	cmph1e93t001qdxqty5xup0fk	cmpy0w9l5001dxslu0jpruskv	TOUS	2026-06-03 12:08:47.736	2026-06-03 12:08:47.736
cmpy0wcjk00kixslunrafd0ge	cmph1e93t001qdxqty5xup0fk	cmpy0w9li001exslulluylelv	TOUS	2026-06-03 12:08:47.745	2026-06-03 12:08:47.745
cmpy0wcjq00kkxsluscst0w37	cmph1e93t001qdxqty5xup0fk	cmpy0w9lo001fxslu3y4wt5oe	TOUS	2026-06-03 12:08:47.75	2026-06-03 12:08:47.75
cmpy0wcjw00kmxsluru0otuzw	cmph1e93t001qdxqty5xup0fk	cmpy0w9hq000xxslua7c8egn7	TOUS	2026-06-03 12:08:47.756	2026-06-03 12:08:47.756
cmpy0wck500koxslu1s65f9al	cmph1e93t001qdxqty5xup0fk	cmpy0w9hw000yxslu2we7l749	TOUS	2026-06-03 12:08:47.765	2026-06-03 12:08:47.765
cmpy0wckc00kqxslucpj2n07l	cmph1e93t001qdxqty5xup0fk	cmpy0w9hz000zxsluqmancxqb	TOUS	2026-06-03 12:08:47.772	2026-06-03 12:08:47.772
cmpy0wckh00ksxslup8b0lkeo	cmph1e93t001qdxqty5xup0fk	cmpy0w9if0010xsluzw43ozf3	TOUS	2026-06-03 12:08:47.777	2026-06-03 12:08:47.777
cmpy0wckk00kuxsluw0gcz47x	cmph1e93t001qdxqty5xup0fk	cmpy0w9im0011xslui9fcgqcc	TOUS	2026-06-03 12:08:47.781	2026-06-03 12:08:47.781
cmpy0wckp00kwxsluoc54jctj	cmph1e93t001qdxqty5xup0fk	cmpy0w9is0012xslugg62a0uh	TOUS	2026-06-03 12:08:47.785	2026-06-03 12:08:47.785
cmpy0wcky00kyxsluzwskwyy6	cmph1e93t001qdxqty5xup0fk	cmpy0w9ix0013xsluza8mo7ro	TOUS	2026-06-03 12:08:47.794	2026-06-03 12:08:47.794
cmpy0wcqa00mcxslu30w6nce6	cmph1e93j001mdxqt9610fl6t	cmpy0w9dc000bxsluycw8yl5s	TOUS	2026-06-03 12:08:47.986	2026-06-03 12:08:47.986
cmpy0wcqh00mexsluxpwsv2yc	cmph1e93j001mdxqt9610fl6t	cmpy0w9dj000cxsluzph3nkz6	TOUS	2026-06-03 12:08:47.993	2026-06-03 12:08:47.993
cmpy0wcqm00mgxslu0t8nr6n9	cmph1e93j001mdxqt9610fl6t	cmpy0w9dn000dxslunlq0u46r	TOUS	2026-06-03 12:08:47.998	2026-06-03 12:08:47.998
cmpy0wcqr00mixslur4tvn8dd	cmph1e93j001mdxqt9610fl6t	cmpy0w9ds000exslucpw8fql3	TOUS	2026-06-03 12:08:48.003	2026-06-03 12:08:48.003
cmpy0wcqw00mkxsluh1kjpzar	cmph1e93j001mdxqt9610fl6t	cmpy0w9dx000fxsluvn7gmlzr	TOUS	2026-06-03 12:08:48.009	2026-06-03 12:08:48.009
cmpy0wcr300mmxsludc09eeiy	cmph1e93j001mdxqt9610fl6t	cmpy0w9e9000gxslust4jrf38	TOUS	2026-06-03 12:08:48.015	2026-06-03 12:08:48.015
cmpy0wcri00moxslukw6e1j61	cmph1e93j001mdxqt9610fl6t	cmpy0w9el000hxsluo12avlw6	TOUS	2026-06-03 12:08:48.029	2026-06-03 12:08:48.029
cmpy0wcrt00mqxslukl2yjabf	cmph1e93j001mdxqt9610fl6t	cmpy0w9eq000ixslugwzmlcbd	TOUS	2026-06-03 12:08:48.041	2026-06-03 12:08:48.041
cmpy0wcrz00msxslubaywg3j5	cmph1e93j001mdxqt9610fl6t	cmpy0w9ev000jxsluipqmdj1j	TOUS	2026-06-03 12:08:48.047	2026-06-03 12:08:48.047
cmpy0wcs300muxsludx4fyqke	cmph1e93j001mdxqt9610fl6t	cmpy0w9f0000kxslup24xi1tw	TOUS	2026-06-03 12:08:48.051	2026-06-03 12:08:48.051
cmpy0wcs800mwxsluf7cqypuz	cmph1e93j001mdxqt9610fl6t	cmpy0w9f8000lxslutq5e2dzi	TOUS	2026-06-03 12:08:48.056	2026-06-03 12:08:48.056
cmpy0wcsf00myxslu99d3a6sg	cmph1e93j001mdxqt9610fl6t	cmpy0w9fe000mxslu9ryxhepx	TOUS	2026-06-03 12:08:48.063	2026-06-03 12:08:48.063
cmpy0wcsn00n0xsluctab1imf	cmph1e93j001mdxqt9610fl6t	cmpy0w9fn000nxsluhsgamgad	TOUS	2026-06-03 12:08:48.072	2026-06-03 12:08:48.072
cmpy0wcsv00n2xslueflsd1e4	cmph1e93j001mdxqt9610fl6t	cmpy0w9fw000oxslu1089s6mq	TOUS	2026-06-03 12:08:48.08	2026-06-03 12:08:48.08
cmpy0wct300n4xslugqrf43b1	cmph1e93j001mdxqt9610fl6t	cmpy0w9g5000pxsluudo8fmb0	TOUS	2026-06-03 12:08:48.088	2026-06-03 12:08:48.088
cmpy0wct900n6xslu84bzeimr	cmph1e93j001mdxqt9610fl6t	cmpy0w9gd000qxsluujsoynlw	TOUS	2026-06-03 12:08:48.093	2026-06-03 12:08:48.093
cmpy0wctf00n8xsluhnns1yr7	cmph1e93j001mdxqt9610fl6t	cmpy0w9gj000rxslux8c25h4g	TOUS	2026-06-03 12:08:48.1	2026-06-03 12:08:48.1
cmpy0wcto00naxslur9lzo0uf	cmph1e93j001mdxqt9610fl6t	cmpy0w9gn000sxsluncommzp5	TOUS	2026-06-03 12:08:48.108	2026-06-03 12:08:48.108
cmpy0wctv00ncxslugesulhrs	cmph1e93j001mdxqt9610fl6t	cmpy0w9gw000txslu8ud5lt6v	TOUS	2026-06-03 12:08:48.115	2026-06-03 12:08:48.115
cmpy0wctz00nexsluplp9paqn	cmph1e93j001mdxqt9610fl6t	cmpy0w9h6000uxsluj4nfsp30	TOUS	2026-06-03 12:08:48.119	2026-06-03 12:08:48.119
cmpy0wcu700ngxslu7um4nviy	cmph1e93j001mdxqt9610fl6t	cmpy0w9hd000vxslulgrey7d6	TOUS	2026-06-03 12:08:48.127	2026-06-03 12:08:48.127
cmpy0wcul00nixslu1h5j2h0a	cmph1e93j001mdxqt9610fl6t	cmpy0w9hk000wxsluk03834tp	TOUS	2026-06-03 12:08:48.141	2026-06-03 12:08:48.141
cmpy0wcur00nkxsluhe66i6zc	cmph1e93j001mdxqt9610fl6t	cmpy0w9jz0019xsluivf0qqk2	TOUS	2026-06-03 12:08:48.147	2026-06-03 12:08:48.147
cmpy0wcv200nmxslu9vx8gk8h	cmph1e93j001mdxqt9610fl6t	cmpy0w9ke001axslu3wh6gw5s	TOUS	2026-06-03 12:08:48.158	2026-06-03 12:08:48.158
cmpy0wcv700noxsluc98f6l0m	cmph1e93j001mdxqt9610fl6t	cmpy0w9kq001bxsluqbi0s113	TOUS	2026-06-03 12:08:48.163	2026-06-03 12:08:48.163
cmpy0wcva00nqxsluxpq4to5m	cmph1e93j001mdxqt9610fl6t	cmpy0w9ky001cxsluroone6lj	TOUS	2026-06-03 12:08:48.167	2026-06-03 12:08:48.167
cmpy0wcvf00nsxsluu6sd7zeb	cmph1e93j001mdxqt9610fl6t	cmpy0w9l5001dxslu0jpruskv	TOUS	2026-06-03 12:08:48.171	2026-06-03 12:08:48.171
cmpy0wcvr00nuxslup4jmcrtr	cmph1e93j001mdxqt9610fl6t	cmpy0w9li001exslulluylelv	TOUS	2026-06-03 12:08:48.183	2026-06-03 12:08:48.183
cmpy0wcvz00nwxsluf590e36p	cmph1e93j001mdxqt9610fl6t	cmpy0w9lo001fxslu3y4wt5oe	TOUS	2026-06-03 12:08:48.191	2026-06-03 12:08:48.191
cmpy0wcw400nyxslu71s0g1ie	cmph1e93j001mdxqt9610fl6t	cmpy0w9hq000xxslua7c8egn7	TOUS	2026-06-03 12:08:48.197	2026-06-03 12:08:48.197
cmpy0wcw800o0xslu6r94p2op	cmph1e93j001mdxqt9610fl6t	cmpy0w9hw000yxslu2we7l749	TOUS	2026-06-03 12:08:48.201	2026-06-03 12:08:48.201
cmpy0wcwd00o2xsluouljwtsi	cmph1e93j001mdxqt9610fl6t	cmpy0w9hz000zxsluqmancxqb	TOUS	2026-06-03 12:08:48.205	2026-06-03 12:08:48.205
cmpy0wcwk00o4xslu5hu4mxr2	cmph1e93j001mdxqt9610fl6t	cmpy0w9if0010xsluzw43ozf3	TOUS	2026-06-03 12:08:48.212	2026-06-03 12:08:48.212
cmpy0wcwt00o6xslus07wuh1p	cmph1e93j001mdxqt9610fl6t	cmpy0w9im0011xslui9fcgqcc	TOUS	2026-06-03 12:08:48.221	2026-06-03 12:08:48.221
cmpy0wcx300o8xslu8wtaxzg9	cmph1e93j001mdxqt9610fl6t	cmpy0w9is0012xslugg62a0uh	TOUS	2026-06-03 12:08:48.231	2026-06-03 12:08:48.231
cmpy0wcxa00oaxslu81dt0d0q	cmph1e93j001mdxqt9610fl6t	cmpy0w9ix0013xsluza8mo7ro	TOUS	2026-06-03 12:08:48.238	2026-06-03 12:08:48.238
cmpy0wcxf00ocxslum16cz83r	cmph1e93j001mdxqt9610fl6t	cmpy0w9j30014xslud4zaynnv	TOUS	2026-06-03 12:08:48.243	2026-06-03 12:08:48.243
cmpy0wcxk00oexslumyu08vr9	cmph1e93j001mdxqt9610fl6t	cmpy0w9j80015xslu78yxtixm	TOUS	2026-06-03 12:08:48.248	2026-06-03 12:08:48.248
cmpy0wcxr00ogxsluokjue5pb	cmph1e93j001mdxqt9610fl6t	cmpy0w9jj0016xsluz2chw1st	TOUS	2026-06-03 12:08:48.256	2026-06-03 12:08:48.256
cmpy0wcy400oixslu6giftlrw	cmph1e93j001mdxqt9610fl6t	cmpy0w9jp0017xslur7qcqyxv	TOUS	2026-06-03 12:08:48.268	2026-06-03 12:08:48.268
cmpy0wcye00okxslub1yawk5t	cmph1e93j001mdxqt9610fl6t	cmpy0w9ju0018xslu0bq2l65n	TOUS	2026-06-03 12:08:48.279	2026-06-03 12:08:48.279
cmpy0wcyj00omxsluvtczpa0y	cmph1e93j001mdxqt9610fl6t	cmpy0w9lu001gxslupddk8lkc	TOUS	2026-06-03 12:08:48.283	2026-06-03 12:08:48.283
cmpy0wcyu00ooxslu8du7l631	cmph1e93j001mdxqt9610fl6t	cmpy0w9m0001hxslu8qmz20ff	TOUS	2026-06-03 12:08:48.295	2026-06-03 12:08:48.295
cmpy0wcz000oqxsluy3uq78oe	cmph1e93j001mdxqt9610fl6t	cmpy0w9m7001ixsluuzoeih31	TOUS	2026-06-03 12:08:48.301	2026-06-03 12:08:48.301
cmpy0wczc00osxsluxddyo39e	cmph1e93j001mdxqt9610fl6t	cmpy0w9mr001jxslurh31rbcc	TOUS	2026-06-03 12:08:48.313	2026-06-03 12:08:48.313
cmpy0wczm00ouxsluv64nek3n	cmph1e93j001mdxqt9610fl6t	cmpy0w9n5001kxsluxge1ggzv	TOUS	2026-06-03 12:08:48.322	2026-06-03 12:08:48.322
cmpy0wczu00owxslunox1nvr1	cmph1e93j001mdxqt9610fl6t	cmpy0w9nb001lxslukwj1ym04	TOUS	2026-06-03 12:08:48.33	2026-06-03 12:08:48.33
cmpy0wczz00oyxsluy1lqloin	cmph1e93j001mdxqt9610fl6t	cmpy0w9nj001mxslu4i6t7e6h	TOUS	2026-06-03 12:08:48.335	2026-06-03 12:08:48.335
cmpy0wd0400p0xslu81qs96xw	cmph1e93j001mdxqt9610fl6t	cmpy0w9nq001nxslu7ntdepr4	TOUS	2026-06-03 12:08:48.34	2026-06-03 12:08:48.34
cmpy0wd0a00p2xslue8vx8cgx	cmph1e93j001mdxqt9610fl6t	cmpy0w9ny001oxsluy7y1cdfp	TOUS	2026-06-03 12:08:48.346	2026-06-03 12:08:48.346
cmpy0wd0q00p4xsluln4ungw0	cmph1e93j001mdxqt9610fl6t	cmpy0w9o6001pxslu3k082m7c	TOUS	2026-06-03 12:08:48.362	2026-06-03 12:08:48.362
cmpy0wd1r00pcxsluiibouuee	cmph1e92h001adxqtq98dt80o	cmpy0w9a90005xslug1pf2oxb	TOUS	2026-06-03 12:08:48.4	2026-06-03 12:08:48.4
cmpy0wd6700qmxslusqzk1ner	cmph1e92h001adxqtq98dt80o	cmpy0w9gn000sxsluncommzp5	TOUS	2026-06-03 12:08:48.56	2026-06-03 12:08:48.56
cmpy0wd6c00qoxslur2hncpop	cmph1e92h001adxqtq98dt80o	cmpy0w9gw000txslu8ud5lt6v	TOUS	2026-06-03 12:08:48.565	2026-06-03 12:08:48.565
cmpy0wd6g00qqxsluezn997s5	cmph1e92h001adxqtq98dt80o	cmpy0w9h6000uxsluj4nfsp30	TOUS	2026-06-03 12:08:48.569	2026-06-03 12:08:48.569
cmpy0wd6k00qsxslu7pixbhsr	cmph1e92h001adxqtq98dt80o	cmpy0w9hd000vxslulgrey7d6	TOUS	2026-06-03 12:08:48.573	2026-06-03 12:08:48.573
cmpy0wd6x00quxslu3sh9hp1z	cmph1e92h001adxqtq98dt80o	cmpy0w9hk000wxsluk03834tp	TOUS	2026-06-03 12:08:48.585	2026-06-03 12:08:48.585
cmpy0wd7300qwxslua8byqm9o	cmph1e92h001adxqtq98dt80o	cmpy0w9jz0019xsluivf0qqk2	TOUS	2026-06-03 12:08:48.591	2026-06-03 12:08:48.591
cmpy0wd7900qyxslukw7doef6	cmph1e92h001adxqtq98dt80o	cmpy0w9ke001axslu3wh6gw5s	TOUS	2026-06-03 12:08:48.597	2026-06-03 12:08:48.597
cmpy0wd7d00r0xsluz8p4240b	cmph1e92h001adxqtq98dt80o	cmpy0w9kq001bxsluqbi0s113	TOUS	2026-06-03 12:08:48.601	2026-06-03 12:08:48.601
cmpy0wdh300tkxslu76e73iuw	cmph1e92r001cdxqtdwah1pb4	cmpy0w9f8000lxslutq5e2dzi	TOUS	2026-06-03 12:08:48.951	2026-06-03 12:08:48.951
cmpy0wdh900tmxslutjfnyhbx	cmph1e92r001cdxqtdwah1pb4	cmpy0w9fe000mxslu9ryxhepx	TOUS	2026-06-03 12:08:48.957	2026-06-03 12:08:48.957
cmpy0wdhm00toxsluz95pfdi5	cmph1e92r001cdxqtdwah1pb4	cmpy0w9fn000nxsluhsgamgad	TOUS	2026-06-03 12:08:48.971	2026-06-03 12:08:48.971
cmpy0wdhr00tqxslu6jk9m512	cmph1e92r001cdxqtdwah1pb4	cmpy0w9fw000oxslu1089s6mq	TOUS	2026-06-03 12:08:48.976	2026-06-03 12:08:48.976
cmpy0wdhw00tsxsluuj8yfktj	cmph1e92r001cdxqtdwah1pb4	cmpy0w9g5000pxsluudo8fmb0	TOUS	2026-06-03 12:08:48.981	2026-06-03 12:08:48.981
cmpy0wdi100tuxsluzlf24mf3	cmph1e92r001cdxqtdwah1pb4	cmpy0w9gd000qxsluujsoynlw	TOUS	2026-06-03 12:08:48.986	2026-06-03 12:08:48.986
cmpy0wdi800twxsluba08rxmy	cmph1e92r001cdxqtdwah1pb4	cmpy0w9gj000rxslux8c25h4g	TOUS	2026-06-03 12:08:48.993	2026-06-03 12:08:48.993
cmpy0wdjb00uaxsluzff7n8as	cmph1e92r001cdxqtdwah1pb4	cmpy0w9ke001axslu3wh6gw5s	TOUS	2026-06-03 12:08:49.031	2026-06-03 12:08:49.031
cmpy0wdjf00ucxslugu5loqqx	cmph1e92r001cdxqtdwah1pb4	cmpy0w9kq001bxsluqbi0s113	TOUS	2026-06-03 12:08:49.035	2026-06-03 12:08:49.035
cmpy0wdjk00uexslupov5r22i	cmph1e92r001cdxqtdwah1pb4	cmpy0w9ky001cxsluroone6lj	TOUS	2026-06-03 12:08:49.041	2026-06-03 12:08:49.041
cmpy0wdjq00ugxslucnhgkgqz	cmph1e92r001cdxqtdwah1pb4	cmpy0w9l5001dxslu0jpruskv	TOUS	2026-06-03 12:08:49.047	2026-06-03 12:08:49.047
cmpy0wdk000uixsluk9fgs75c	cmph1e92r001cdxqtdwah1pb4	cmpy0w9li001exslulluylelv	TOUS	2026-06-03 12:08:49.056	2026-06-03 12:08:49.056
cmpy0wdk500ukxslu9d2i8h5c	cmph1e92r001cdxqtdwah1pb4	cmpy0w9lo001fxslu3y4wt5oe	TOUS	2026-06-03 12:08:49.061	2026-06-03 12:08:49.061
cmpy0wdkd00umxslu0gv29uj4	cmph1e92r001cdxqtdwah1pb4	cmpy0w9hq000xxslua7c8egn7	TOUS	2026-06-03 12:08:49.07	2026-06-03 12:08:49.07
cmpy0wdkm00uoxslur5wyldpa	cmph1e92r001cdxqtdwah1pb4	cmpy0w9hw000yxslu2we7l749	TOUS	2026-06-03 12:08:49.078	2026-06-03 12:08:49.078
cmpy0wdks00uqxsluu7ptcdoz	cmph1e92r001cdxqtdwah1pb4	cmpy0w9hz000zxsluqmancxqb	TOUS	2026-06-03 12:08:49.085	2026-06-03 12:08:49.085
cmpy0wdkx00usxsluapx6kpwe	cmph1e92r001cdxqtdwah1pb4	cmpy0w9if0010xsluzw43ozf3	TOUS	2026-06-03 12:08:49.09	2026-06-03 12:08:49.09
cmpy0wdl400uuxslubwzmvnnk	cmph1e92r001cdxqtdwah1pb4	cmpy0w9im0011xslui9fcgqcc	TOUS	2026-06-03 12:08:49.097	2026-06-03 12:08:49.097
cmpy0wdla00uwxsluhxm92s33	cmph1e92r001cdxqtdwah1pb4	cmpy0w9is0012xslugg62a0uh	TOUS	2026-06-03 12:08:49.102	2026-06-03 12:08:49.102
cmpy0wdlf00uyxslue0f664up	cmph1e92r001cdxqtdwah1pb4	cmpy0w9ix0013xsluza8mo7ro	TOUS	2026-06-03 12:08:49.108	2026-06-03 12:08:49.108
cmpy0wd8900r8xslucou2y989	cmph1e92h001adxqtq98dt80o	cmpy0w9lo001fxslu3y4wt5oe	TOUS	2026-06-03 12:08:48.633	2026-06-03 12:08:48.633
cmpy0wd8f00raxsluhi9t55ja	cmph1e92h001adxqtq98dt80o	cmpy0w9hq000xxslua7c8egn7	TOUS	2026-06-03 12:08:48.639	2026-06-03 12:08:48.639
cmpy0wd8m00rcxsluf23d9x4e	cmph1e92h001adxqtq98dt80o	cmpy0w9hw000yxslu2we7l749	TOUS	2026-06-03 12:08:48.647	2026-06-03 12:08:48.647
cmpy0wd8t00rexslu4cd35iik	cmph1e92h001adxqtq98dt80o	cmpy0w9hz000zxsluqmancxqb	TOUS	2026-06-03 12:08:48.653	2026-06-03 12:08:48.653
cmpy0wd8y00rgxslu4l7ex4qk	cmph1e92h001adxqtq98dt80o	cmpy0w9if0010xsluzw43ozf3	TOUS	2026-06-03 12:08:48.659	2026-06-03 12:08:48.659
cmpy0wd9400rixslu04o54wrb	cmph1e92h001adxqtq98dt80o	cmpy0w9im0011xslui9fcgqcc	TOUS	2026-06-03 12:08:48.665	2026-06-03 12:08:48.665
cmpy0wd9d00rkxslu0asftc1n	cmph1e92h001adxqtq98dt80o	cmpy0w9is0012xslugg62a0uh	TOUS	2026-06-03 12:08:48.674	2026-06-03 12:08:48.674
cmpy0wd9k00rmxslujwto16be	cmph1e92h001adxqtq98dt80o	cmpy0w9ix0013xsluza8mo7ro	TOUS	2026-06-03 12:08:48.68	2026-06-03 12:08:48.68
cmpy0wd9p00roxslupvq3r49h	cmph1e92h001adxqtq98dt80o	cmpy0w9j30014xslud4zaynnv	TOUS	2026-06-03 12:08:48.686	2026-06-03 12:08:48.686
cmpy0wd9v00rqxslu0116u0g8	cmph1e92h001adxqtq98dt80o	cmpy0w9j80015xslu78yxtixm	TOUS	2026-06-03 12:08:48.691	2026-06-03 12:08:48.691
cmpy0wda000rsxsluongn4lfv	cmph1e92h001adxqtq98dt80o	cmpy0w9jj0016xsluz2chw1st	TOUS	2026-06-03 12:08:48.697	2026-06-03 12:08:48.697
cmpy0wda800ruxsluw1lj4xv6	cmph1e92h001adxqtq98dt80o	cmpy0w9jp0017xslur7qcqyxv	TOUS	2026-06-03 12:08:48.704	2026-06-03 12:08:48.704
cmpy0wdae00rwxslushkqwr4i	cmph1e92h001adxqtq98dt80o	cmpy0w9ju0018xslu0bq2l65n	TOUS	2026-06-03 12:08:48.71	2026-06-03 12:08:48.71
cmpy0wdak00ryxsluv6g04uge	cmph1e92h001adxqtq98dt80o	cmpy0w9lu001gxslupddk8lkc	TOUS	2026-06-03 12:08:48.716	2026-06-03 12:08:48.716
cmpy0wdat00s0xsluy5ygp2xy	cmph1e92h001adxqtq98dt80o	cmpy0w9m0001hxslu8qmz20ff	TOUS	2026-06-03 12:08:48.726	2026-06-03 12:08:48.726
cmpy0wdb200s2xslu9uzenc2c	cmph1e92h001adxqtq98dt80o	cmpy0w9m7001ixsluuzoeih31	TOUS	2026-06-03 12:08:48.734	2026-06-03 12:08:48.734
cmpy0wdbb00s4xsludrr34s4u	cmph1e92h001adxqtq98dt80o	cmpy0w9mr001jxslurh31rbcc	TOUS	2026-06-03 12:08:48.743	2026-06-03 12:08:48.743
cmpy0wdbe00s6xsluctlqqk6x	cmph1e92h001adxqtq98dt80o	cmpy0w9n5001kxsluxge1ggzv	TOUS	2026-06-03 12:08:48.747	2026-06-03 12:08:48.747
cmpy0wdbk00s8xsluywduhccd	cmph1e92h001adxqtq98dt80o	cmpy0w9nb001lxslukwj1ym04	TOUS	2026-06-03 12:08:48.752	2026-06-03 12:08:48.752
cmpy0wdby00saxslupul3m212	cmph1e92h001adxqtq98dt80o	cmpy0w9nj001mxslu4i6t7e6h	TOUS	2026-06-03 12:08:48.766	2026-06-03 12:08:48.766
cmpy0wdc500scxslulozgzd3c	cmph1e92h001adxqtq98dt80o	cmpy0w9nq001nxslu7ntdepr4	TOUS	2026-06-03 12:08:48.773	2026-06-03 12:08:48.773
cmpy0wdc900sexslueobemiv2	cmph1e92h001adxqtq98dt80o	cmpy0w9ny001oxsluy7y1cdfp	TOUS	2026-06-03 12:08:48.777	2026-06-03 12:08:48.777
cmpy0wdcg00sgxslu94h6qih5	cmph1e92h001adxqtq98dt80o	cmpy0w9o6001pxslu3k082m7c	TOUS	2026-06-03 12:08:48.785	2026-06-03 12:08:48.785
cmpy0wdd000sixslu5swvchty	cmph1e92r001cdxqtdwah1pb4	cmpy0w99n0002xslupmelcajf	TOUS	2026-06-03 12:08:48.804	2026-06-03 12:08:48.804
cmpy0wddc00skxsluyivxkbdy	cmph1e92r001cdxqtdwah1pb4	cmpy0w99w0003xsluoyd1kgfo	TOUS	2026-06-03 12:08:48.816	2026-06-03 12:08:48.816
cmpy0wddl00smxsluxs3nvp2u	cmph1e92r001cdxqtdwah1pb4	cmpy0w9a20004xsluaejg3vsn	TOUS	2026-06-03 12:08:48.825	2026-06-03 12:08:48.825
cmpy0wddt00soxslusb8t7h9l	cmph1e92r001cdxqtdwah1pb4	cmpy0w9a90005xslug1pf2oxb	TOUS	2026-06-03 12:08:48.833	2026-06-03 12:08:48.833
cmpy0wddx00sqxsluozf4hkm8	cmph1e92r001cdxqtdwah1pb4	cmpy0w9ak0006xsluwokhuak0	TOUS	2026-06-03 12:08:48.837	2026-06-03 12:08:48.837
cmpy0wde200ssxsluzy9fyqq6	cmph1e92r001cdxqtdwah1pb4	cmpy0w9at0007xslu5xv4ow0o	TOUS	2026-06-03 12:08:48.843	2026-06-03 12:08:48.843
cmpy0wdei00suxsluytdeiiah	cmph1e92r001cdxqtdwah1pb4	cmpy0w9ay0008xsluv3m502fd	TOUS	2026-06-03 12:08:48.859	2026-06-03 12:08:48.859
cmpy0wdep00swxsluckkndm25	cmph1e92r001cdxqtdwah1pb4	cmpy0w9cl0009xslua7amxxwn	TOUS	2026-06-03 12:08:48.864	2026-06-03 12:08:48.864
cmpy0wdew00syxslu8c6wp62f	cmph1e92r001cdxqtdwah1pb4	cmpy0w9cu000axsluk5c0v237	TOUS	2026-06-03 12:08:48.872	2026-06-03 12:08:48.872
cmpy0wdf500t0xslug2js34ne	cmph1e92r001cdxqtdwah1pb4	cmpy0w9dc000bxsluycw8yl5s	TOUS	2026-06-03 12:08:48.881	2026-06-03 12:08:48.881
cmpy0wdfd00t2xslu41ncr9bq	cmph1e92r001cdxqtdwah1pb4	cmpy0w9dj000cxsluzph3nkz6	TOUS	2026-06-03 12:08:48.889	2026-06-03 12:08:48.889
cmpy0wdfj00t4xslukuljg06p	cmph1e92r001cdxqtdwah1pb4	cmpy0w9dn000dxslunlq0u46r	TOUS	2026-06-03 12:08:48.896	2026-06-03 12:08:48.896
cmpy0wdfq00t6xslut8nklgx1	cmph1e92r001cdxqtdwah1pb4	cmpy0w9ds000exslucpw8fql3	TOUS	2026-06-03 12:08:48.902	2026-06-03 12:08:48.902
cmpy0wdfv00t8xsluos8q583t	cmph1e92r001cdxqtdwah1pb4	cmpy0w9dx000fxsluvn7gmlzr	TOUS	2026-06-03 12:08:48.908	2026-06-03 12:08:48.908
cmpy0wdg400taxslubzpo86tz	cmph1e92r001cdxqtdwah1pb4	cmpy0w9e9000gxslust4jrf38	TOUS	2026-06-03 12:08:48.917	2026-06-03 12:08:48.917
cmpy0wdge00tcxslueagol98j	cmph1e92r001cdxqtdwah1pb4	cmpy0w9el000hxsluo12avlw6	TOUS	2026-06-03 12:08:48.927	2026-06-03 12:08:48.927
cmpy0wdgm00texslucvcs5sgq	cmph1e92r001cdxqtdwah1pb4	cmpy0w9eq000ixslugwzmlcbd	TOUS	2026-06-03 12:08:48.934	2026-06-03 12:08:48.934
cmpy0wdgr00tgxsluugvlwwzt	cmph1e92r001cdxqtdwah1pb4	cmpy0w9ev000jxsluipqmdj1j	TOUS	2026-06-03 12:08:48.94	2026-06-03 12:08:48.94
cmpy0wdgx00tixsluaxy4cph8	cmph1e92r001cdxqtdwah1pb4	cmpy0w9f0000kxslup24xi1tw	TOUS	2026-06-03 12:08:48.945	2026-06-03 12:08:48.945
cmpy0wdig00tyxslufy0gg0cl	cmph1e92r001cdxqtdwah1pb4	cmpy0w9gn000sxsluncommzp5	TOUS	2026-06-03 12:08:49	2026-06-03 12:08:49
cmpy0wdil00u0xslu92nna1gf	cmph1e92r001cdxqtdwah1pb4	cmpy0w9gw000txslu8ud5lt6v	TOUS	2026-06-03 12:08:49.005	2026-06-03 12:08:49.005
cmpy0wdio00u2xslusmxl9wg7	cmph1e92r001cdxqtdwah1pb4	cmpy0w9h6000uxsluj4nfsp30	TOUS	2026-06-03 12:08:49.009	2026-06-03 12:08:49.009
cmpy0wdis00u4xslu3zxe4wkd	cmph1e92r001cdxqtdwah1pb4	cmpy0w9hd000vxslulgrey7d6	TOUS	2026-06-03 12:08:49.013	2026-06-03 12:08:49.013
cmpy0wdix00u6xsluhjlz4bbi	cmph1e92r001cdxqtdwah1pb4	cmpy0w9hk000wxsluk03834tp	TOUS	2026-06-03 12:08:49.018	2026-06-03 12:08:49.018
cmpy0wdj600u8xslurd6kdnja	cmph1e92r001cdxqtdwah1pb4	cmpy0w9jz0019xsluivf0qqk2	TOUS	2026-06-03 12:08:49.027	2026-06-03 12:08:49.027
cmpy0wdro00woxsluu2smf1j7	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9el000hxsluo12avlw6	TOUS	2026-06-03 12:08:49.332	2026-06-03 12:08:49.332
cmpy0wdrt00wqxsluyyjww969	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9eq000ixslugwzmlcbd	TOUS	2026-06-03 12:08:49.337	2026-06-03 12:08:49.337
cmpy0wdry00wsxslu4mm3zfbn	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9ev000jxsluipqmdj1j	TOUS	2026-06-03 12:08:49.342	2026-06-03 12:08:49.342
cmpy0wds900wuxsluh5zwsr1f	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9f0000kxslup24xi1tw	TOUS	2026-06-03 12:08:49.354	2026-06-03 12:08:49.354
cmpy0wdsg00wwxslutkgfsng8	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9f8000lxslutq5e2dzi	TOUS	2026-06-03 12:08:49.36	2026-06-03 12:08:49.36
cmpy0wdsn00wyxslu84xsuizm	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9fe000mxslu9ryxhepx	TOUS	2026-06-03 12:08:49.367	2026-06-03 12:08:49.367
cmpy0wdst00x0xslu828mym9c	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9fn000nxsluhsgamgad	TOUS	2026-06-03 12:08:49.373	2026-06-03 12:08:49.373
cmpy0wdsx00x2xslup866v7bu	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9fw000oxslu1089s6mq	TOUS	2026-06-03 12:08:49.377	2026-06-03 12:08:49.377
cmpy0wdt100x4xslu8go4zj99	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9g5000pxsluudo8fmb0	TOUS	2026-06-03 12:08:49.381	2026-06-03 12:08:49.381
cmpy0wdt400x6xslu53s5m4qe	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9gd000qxsluujsoynlw	TOUS	2026-06-03 12:08:49.384	2026-06-03 12:08:49.384
cmpy0wdta00x8xslutdrg98c9	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9gj000rxslux8c25h4g	TOUS	2026-06-03 12:08:49.391	2026-06-03 12:08:49.391
cmpy0wdth00xaxslul7vpgowf	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9gn000sxsluncommzp5	TOUS	2026-06-03 12:08:49.398	2026-06-03 12:08:49.398
cmpy0wdtn00xcxslu1wh1byc7	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9gw000txslu8ud5lt6v	TOUS	2026-06-03 12:08:49.403	2026-06-03 12:08:49.403
cmpy0wdlp00v0xsluxod7p6am	cmph1e92r001cdxqtdwah1pb4	cmpy0w9j30014xslud4zaynnv	TOUS	2026-06-03 12:08:49.118	2026-06-03 12:08:49.118
cmpy0wdlw00v2xslumkinv0zx	cmph1e92r001cdxqtdwah1pb4	cmpy0w9j80015xslu78yxtixm	TOUS	2026-06-03 12:08:49.124	2026-06-03 12:08:49.124
cmpy0wdm100v4xslu7zohwt5w	cmph1e92r001cdxqtdwah1pb4	cmpy0w9jj0016xsluz2chw1st	TOUS	2026-06-03 12:08:49.129	2026-06-03 12:08:49.129
cmpy0wdm600v6xsluz2apzrx6	cmph1e92r001cdxqtdwah1pb4	cmpy0w9jp0017xslur7qcqyxv	TOUS	2026-06-03 12:08:49.134	2026-06-03 12:08:49.134
cmpy0wdmb00v8xsluyz1d42u1	cmph1e92r001cdxqtdwah1pb4	cmpy0w9ju0018xslu0bq2l65n	TOUS	2026-06-03 12:08:49.139	2026-06-03 12:08:49.139
cmpy0wdmk00vaxslu91as1h7y	cmph1e92r001cdxqtdwah1pb4	cmpy0w9lu001gxslupddk8lkc	TOUS	2026-06-03 12:08:49.148	2026-06-03 12:08:49.148
cmpy0wdmp00vcxslu6jdww8an	cmph1e92r001cdxqtdwah1pb4	cmpy0w9m0001hxslu8qmz20ff	TOUS	2026-06-03 12:08:49.153	2026-06-03 12:08:49.153
cmpy0wdmu00vexslu6fr4fay5	cmph1e92r001cdxqtdwah1pb4	cmpy0w9m7001ixsluuzoeih31	TOUS	2026-06-03 12:08:49.158	2026-06-03 12:08:49.158
cmpy0wdn100vgxsluddscmiwj	cmph1e92r001cdxqtdwah1pb4	cmpy0w9mr001jxslurh31rbcc	TOUS	2026-06-03 12:08:49.165	2026-06-03 12:08:49.165
cmpy0wdna00vixsluxn4xktel	cmph1e92r001cdxqtdwah1pb4	cmpy0w9n5001kxsluxge1ggzv	TOUS	2026-06-03 12:08:49.174	2026-06-03 12:08:49.174
cmpy0wdnh00vkxslucp8irqyi	cmph1e92r001cdxqtdwah1pb4	cmpy0w9nb001lxslukwj1ym04	TOUS	2026-06-03 12:08:49.181	2026-06-03 12:08:49.181
cmpy0wdnn00vmxslu6nsef108	cmph1e92r001cdxqtdwah1pb4	cmpy0w9nj001mxslu4i6t7e6h	TOUS	2026-06-03 12:08:49.188	2026-06-03 12:08:49.188
cmpy0wdnv00voxslu4v9brvbw	cmph1e92r001cdxqtdwah1pb4	cmpy0w9nq001nxslu7ntdepr4	TOUS	2026-06-03 12:08:49.195	2026-06-03 12:08:49.195
cmpy0wdo500vqxslu816zrts8	cmph1e92r001cdxqtdwah1pb4	cmpy0w9ny001oxsluy7y1cdfp	TOUS	2026-06-03 12:08:49.206	2026-06-03 12:08:49.206
cmpy0wdoe00vsxslu81ma4xa0	cmph1e92r001cdxqtdwah1pb4	cmpy0w9o6001pxslu3k082m7c	TOUS	2026-06-03 12:08:49.214	2026-06-03 12:08:49.214
cmpy0wdp100vuxslu8glcmppk	cmph1e94d001wdxqtyf8v5jh6	cmpy0w99n0002xslupmelcajf	TOUS	2026-06-03 12:08:49.237	2026-06-03 12:08:49.237
cmpy0wdpa00vwxslug9ibrw0b	cmph1e94d001wdxqtyf8v5jh6	cmpy0w99w0003xsluoyd1kgfo	TOUS	2026-06-03 12:08:49.246	2026-06-03 12:08:49.246
cmpy0wdpf00vyxslu28cvir8c	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9a20004xsluaejg3vsn	TOUS	2026-06-03 12:08:49.251	2026-06-03 12:08:49.251
cmpy0wdpm00w0xsluqtf8efu6	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9a90005xslug1pf2oxb	TOUS	2026-06-03 12:08:49.258	2026-06-03 12:08:49.258
cmpy0wdpr00w2xsluz06i376n	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9ak0006xsluwokhuak0	TOUS	2026-06-03 12:08:49.263	2026-06-03 12:08:49.263
cmpy0wdpv00w4xsluli2xbndg	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9at0007xslu5xv4ow0o	TOUS	2026-06-03 12:08:49.267	2026-06-03 12:08:49.267
cmpy0wdq600w6xslupkgkpjcr	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9ay0008xsluv3m502fd	TOUS	2026-06-03 12:08:49.279	2026-06-03 12:08:49.279
cmpy0wdqb00w8xslujb0o4bzv	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9cl0009xslua7amxxwn	TOUS	2026-06-03 12:08:49.283	2026-06-03 12:08:49.283
cmpy0wdqf00waxslu3c41rhti	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9cu000axsluk5c0v237	TOUS	2026-06-03 12:08:49.288	2026-06-03 12:08:49.288
cmpy0wdqk00wcxslufyy690ao	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9dc000bxsluycw8yl5s	TOUS	2026-06-03 12:08:49.293	2026-06-03 12:08:49.293
cmpy0wdqs00wexsluaqtm8nhf	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9dj000cxsluzph3nkz6	TOUS	2026-06-03 12:08:49.3	2026-06-03 12:08:49.3
cmpy0wdr000wgxsluanulnu7t	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9dn000dxslunlq0u46r	TOUS	2026-06-03 12:08:49.308	2026-06-03 12:08:49.308
cmpy0wdr500wixslukb1iwm2w	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9ds000exslucpw8fql3	TOUS	2026-06-03 12:08:49.313	2026-06-03 12:08:49.313
cmpy0wdre00wkxslu1ckv8c90	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9dx000fxsluvn7gmlzr	TOUS	2026-06-03 12:08:49.322	2026-06-03 12:08:49.322
cmpy0wdrj00wmxsluzv172rhs	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9e9000gxslust4jrf38	TOUS	2026-06-03 12:08:49.327	2026-06-03 12:08:49.327
cmpy0wdxb00ymxslugq9teetq	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9lu001gxslupddk8lkc	TOUS	2026-06-03 12:08:49.536	2026-06-03 12:08:49.536
cmpy0wdxh00yoxslu80d9k9f4	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9m0001hxslu8qmz20ff	TOUS	2026-06-03 12:08:49.541	2026-06-03 12:08:49.541
cmpy0wdxl00yqxsluf2tqmqm9	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9m7001ixsluuzoeih31	TOUS	2026-06-03 12:08:49.545	2026-06-03 12:08:49.545
cmpy0wdxo00ysxslun52xae53	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9mr001jxslurh31rbcc	TOUS	2026-06-03 12:08:49.549	2026-06-03 12:08:49.549
cmpy0wdxt00yuxslua80l1dwo	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9n5001kxsluxge1ggzv	TOUS	2026-06-03 12:08:49.554	2026-06-03 12:08:49.554
cmpy0wdy600ywxsluii8i1xvw	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9nb001lxslukwj1ym04	TOUS	2026-06-03 12:08:49.566	2026-06-03 12:08:49.566
cmpy0wdyc00yyxslucrb5rzdj	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9nj001mxslu4i6t7e6h	TOUS	2026-06-03 12:08:49.572	2026-06-03 12:08:49.572
cmpy0wdyg00z0xsluzuqss2y8	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9nq001nxslu7ntdepr4	TOUS	2026-06-03 12:08:49.577	2026-06-03 12:08:49.577
cmpy0wdyl00z2xslubu5asf55	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9ny001oxsluy7y1cdfp	TOUS	2026-06-03 12:08:49.581	2026-06-03 12:08:49.581
cmpy0wdyp00z4xsluqfi6v2tf	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9o6001pxslu3k082m7c	TOUS	2026-06-03 12:08:49.586	2026-06-03 12:08:49.586
cmpy0wdz700z6xslujt59ota7	cmph1e9770023dxqtnsuhv8ln	cmpy0w99n0002xslupmelcajf	TOUS	2026-06-03 12:08:49.603	2026-06-03 12:08:49.603
cmpy0wdzc00z8xsluarq3mheb	cmph1e9770023dxqtnsuhv8ln	cmpy0w99w0003xsluoyd1kgfo	TOUS	2026-06-03 12:08:49.609	2026-06-03 12:08:49.609
cmpy0wdzp00zaxslu5y3j7vab	cmph1e9770023dxqtnsuhv8ln	cmpy0w9a20004xsluaejg3vsn	TOUS	2026-06-03 12:08:49.621	2026-06-03 12:08:49.621
cmpy0wdzy00zcxslu6ulbzs22	cmph1e9770023dxqtnsuhv8ln	cmpy0w9a90005xslug1pf2oxb	TOUS	2026-06-03 12:08:49.631	2026-06-03 12:08:49.631
cmpy0we0800zexsluy538uedu	cmph1e9770023dxqtnsuhv8ln	cmpy0w9ak0006xsluwokhuak0	TOUS	2026-06-03 12:08:49.64	2026-06-03 12:08:49.64
cmpy0we0d00zgxslurihslr7k	cmph1e9770023dxqtnsuhv8ln	cmpy0w9at0007xslu5xv4ow0o	TOUS	2026-06-03 12:08:49.645	2026-06-03 12:08:49.645
cmpy0we0l00zixslu5a0y2bht	cmph1e9770023dxqtnsuhv8ln	cmpy0w9ay0008xsluv3m502fd	TOUS	2026-06-03 12:08:49.654	2026-06-03 12:08:49.654
cmpy0we0u00zkxsluoythg81q	cmph1e9770023dxqtnsuhv8ln	cmpy0w9cl0009xslua7amxxwn	TOUS	2026-06-03 12:08:49.662	2026-06-03 12:08:49.662
cmpy0we1000zmxslucauu62kv	cmph1e9770023dxqtnsuhv8ln	cmpy0w9cu000axsluk5c0v237	TOUS	2026-06-03 12:08:49.668	2026-06-03 12:08:49.668
cmpy0we1800zoxsluginwa8vp	cmph1e9770023dxqtnsuhv8ln	cmpy0w9dc000bxsluycw8yl5s	TOUS	2026-06-03 12:08:49.676	2026-06-03 12:08:49.676
cmpy0we1d00zqxslul55f4r10	cmph1e9770023dxqtnsuhv8ln	cmpy0w9dj000cxsluzph3nkz6	TOUS	2026-06-03 12:08:49.682	2026-06-03 12:08:49.682
cmpy0we1j00zsxsluboh8nfo1	cmph1e9770023dxqtnsuhv8ln	cmpy0w9dn000dxslunlq0u46r	TOUS	2026-06-03 12:08:49.687	2026-06-03 12:08:49.687
cmpy0we1r00zuxsluo7zjuvm8	cmph1e9770023dxqtnsuhv8ln	cmpy0w9ds000exslucpw8fql3	TOUS	2026-06-03 12:08:49.695	2026-06-03 12:08:49.695
cmpy0we1v00zwxslu72j67kce	cmph1e9770023dxqtnsuhv8ln	cmpy0w9dx000fxsluvn7gmlzr	TOUS	2026-06-03 12:08:49.699	2026-06-03 12:08:49.699
cmpy0we2000zyxsluz6aptwso	cmph1e9770023dxqtnsuhv8ln	cmpy0w9e9000gxslust4jrf38	TOUS	2026-06-03 12:08:49.704	2026-06-03 12:08:49.704
cmpy0we2a0100xslunmv6cwhl	cmph1e9770023dxqtnsuhv8ln	cmpy0w9el000hxsluo12avlw6	TOUS	2026-06-03 12:08:49.715	2026-06-03 12:08:49.715
cmpy0we2f0102xslu2fw8z9a2	cmph1e9770023dxqtnsuhv8ln	cmpy0w9eq000ixslugwzmlcbd	TOUS	2026-06-03 12:08:49.719	2026-06-03 12:08:49.719
cmpy0we2j0104xsluuewfqart	cmph1e9770023dxqtnsuhv8ln	cmpy0w9ev000jxsluipqmdj1j	TOUS	2026-06-03 12:08:49.723	2026-06-03 12:08:49.723
cmpy0we2n0106xslu54uzyjym	cmph1e9770023dxqtnsuhv8ln	cmpy0w9f0000kxslup24xi1tw	TOUS	2026-06-03 12:08:49.727	2026-06-03 12:08:49.727
cmpy0we2s0108xslufn06rr1g	cmph1e9770023dxqtnsuhv8ln	cmpy0w9f8000lxslutq5e2dzi	TOUS	2026-06-03 12:08:49.733	2026-06-03 12:08:49.733
cmpy0we7t011mxslu9fpnpwji	cmph1e9770023dxqtnsuhv8ln	cmpy0w9ix0013xsluza8mo7ro	TOUS	2026-06-03 12:08:49.913	2026-06-03 12:08:49.913
cmpy0wdts00xexslukw9lx4k9	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9h6000uxsluj4nfsp30	TOUS	2026-06-03 12:08:49.409	2026-06-03 12:08:49.409
cmpy0wdtx00xgxslueax0tinp	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9hd000vxslulgrey7d6	TOUS	2026-06-03 12:08:49.413	2026-06-03 12:08:49.413
cmpy0wdu300xixslu8rm2aik4	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9hk000wxsluk03834tp	TOUS	2026-06-03 12:08:49.419	2026-06-03 12:08:49.419
cmpy0wdu900xkxslueiyo83hd	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9jz0019xsluivf0qqk2	TOUS	2026-06-03 12:08:49.426	2026-06-03 12:08:49.426
cmpy0wduf00xmxsluyipkpw3i	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9ke001axslu3wh6gw5s	TOUS	2026-06-03 12:08:49.431	2026-06-03 12:08:49.431
cmpy0wdui00xoxslu2uqbapwx	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9kq001bxsluqbi0s113	TOUS	2026-06-03 12:08:49.435	2026-06-03 12:08:49.435
cmpy0wduo00xqxslu2matbnq4	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9ky001cxsluroone6lj	TOUS	2026-06-03 12:08:49.44	2026-06-03 12:08:49.44
cmpy0wdux00xsxslu44ubdv6x	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9l5001dxslu0jpruskv	TOUS	2026-06-03 12:08:49.449	2026-06-03 12:08:49.449
cmpy0wdv400xuxslulng55plb	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9li001exslulluylelv	TOUS	2026-06-03 12:08:49.456	2026-06-03 12:08:49.456
cmpy0wdv800xwxslusmkiz897	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9lo001fxslu3y4wt5oe	TOUS	2026-06-03 12:08:49.461	2026-06-03 12:08:49.461
cmpy0wdvd00xyxsluvclgip6i	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9hq000xxslua7c8egn7	TOUS	2026-06-03 12:08:49.466	2026-06-03 12:08:49.466
cmpy0wdvj00y0xsluewbxfqea	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9hw000yxslu2we7l749	TOUS	2026-06-03 12:08:49.471	2026-06-03 12:08:49.471
cmpy0wdvs00y2xslut74zu34x	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9hz000zxsluqmancxqb	TOUS	2026-06-03 12:08:49.48	2026-06-03 12:08:49.48
cmpy0wdvw00y4xslupcstljas	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9if0010xsluzw43ozf3	TOUS	2026-06-03 12:08:49.485	2026-06-03 12:08:49.485
cmpy0wdw100y6xsluil1bqfr5	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9im0011xslui9fcgqcc	TOUS	2026-06-03 12:08:49.489	2026-06-03 12:08:49.489
cmpy0wdw500y8xslulonjggmp	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9is0012xslugg62a0uh	TOUS	2026-06-03 12:08:49.493	2026-06-03 12:08:49.493
cmpy0wdwa00yaxslutfw2ouvy	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9ix0013xsluza8mo7ro	TOUS	2026-06-03 12:08:49.498	2026-06-03 12:08:49.498
cmpy0wdwe00ycxslung053fob	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9j30014xslud4zaynnv	TOUS	2026-06-03 12:08:49.503	2026-06-03 12:08:49.503
cmpy0wdwj00yexsluns6z9x6c	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9j80015xslu78yxtixm	TOUS	2026-06-03 12:08:49.508	2026-06-03 12:08:49.508
cmpy0wdwr00ygxslubct1k0qe	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9jj0016xsluz2chw1st	TOUS	2026-06-03 12:08:49.515	2026-06-03 12:08:49.515
cmpy0wdwx00yixslulwk7e5ll	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9jp0017xslur7qcqyxv	TOUS	2026-06-03 12:08:49.522	2026-06-03 12:08:49.522
cmpy0wdx400ykxsluwtubb4yl	cmph1e94d001wdxqtyf8v5jh6	cmpy0w9ju0018xslu0bq2l65n	TOUS	2026-06-03 12:08:49.528	2026-06-03 12:08:49.528
cmpy0we2z010axslugyhoc75u	cmph1e9770023dxqtnsuhv8ln	cmpy0w9fe000mxslu9ryxhepx	TOUS	2026-06-03 12:08:49.739	2026-06-03 12:08:49.739
cmpy0we38010cxsluq8u6nco6	cmph1e9770023dxqtnsuhv8ln	cmpy0w9fn000nxsluhsgamgad	TOUS	2026-06-03 12:08:49.748	2026-06-03 12:08:49.748
cmpy0we3d010exsluuvov6oes	cmph1e9770023dxqtnsuhv8ln	cmpy0w9fw000oxslu1089s6mq	TOUS	2026-06-03 12:08:49.753	2026-06-03 12:08:49.753
cmpy0we3k010gxslugg6kawpj	cmph1e9770023dxqtnsuhv8ln	cmpy0w9g5000pxsluudo8fmb0	TOUS	2026-06-03 12:08:49.761	2026-06-03 12:08:49.761
cmpy0we3p010ixsluc7iuefto	cmph1e9770023dxqtnsuhv8ln	cmpy0w9gd000qxsluujsoynlw	TOUS	2026-06-03 12:08:49.765	2026-06-03 12:08:49.765
cmpy0we3t010kxslul63e77ej	cmph1e9770023dxqtnsuhv8ln	cmpy0w9gj000rxslux8c25h4g	TOUS	2026-06-03 12:08:49.769	2026-06-03 12:08:49.769
cmpy0we44010mxslu3jcl4zhw	cmph1e9770023dxqtnsuhv8ln	cmpy0w9gn000sxsluncommzp5	TOUS	2026-06-03 12:08:49.78	2026-06-03 12:08:49.78
cmpy0we4f010oxslur06u1skz	cmph1e9770023dxqtnsuhv8ln	cmpy0w9gw000txslu8ud5lt6v	TOUS	2026-06-03 12:08:49.791	2026-06-03 12:08:49.791
cmpy0we4l010qxsluakksmrz7	cmph1e9770023dxqtnsuhv8ln	cmpy0w9h6000uxsluj4nfsp30	TOUS	2026-06-03 12:08:49.797	2026-06-03 12:08:49.797
cmpy0we4r010sxslua8jqeh17	cmph1e9770023dxqtnsuhv8ln	cmpy0w9hd000vxslulgrey7d6	TOUS	2026-06-03 12:08:49.803	2026-06-03 12:08:49.803
cmpy0we4w010uxslu1atldx7h	cmph1e9770023dxqtnsuhv8ln	cmpy0w9hk000wxsluk03834tp	TOUS	2026-06-03 12:08:49.808	2026-06-03 12:08:49.808
cmpy0we55010wxslu08c91pmm	cmph1e9770023dxqtnsuhv8ln	cmpy0w9jz0019xsluivf0qqk2	TOUS	2026-06-03 12:08:49.818	2026-06-03 12:08:49.818
cmpy0we5e010yxslukr880ft0	cmph1e9770023dxqtnsuhv8ln	cmpy0w9ke001axslu3wh6gw5s	TOUS	2026-06-03 12:08:49.826	2026-06-03 12:08:49.826
cmpy0we5j0110xslulnj8uji9	cmph1e9770023dxqtnsuhv8ln	cmpy0w9kq001bxsluqbi0s113	TOUS	2026-06-03 12:08:49.831	2026-06-03 12:08:49.831
cmpy0we5n0112xsluhz2ybe83	cmph1e9770023dxqtnsuhv8ln	cmpy0w9ky001cxsluroone6lj	TOUS	2026-06-03 12:08:49.835	2026-06-03 12:08:49.835
cmpy0we5u0114xsluxyrgtqoa	cmph1e9770023dxqtnsuhv8ln	cmpy0w9l5001dxslu0jpruskv	TOUS	2026-06-03 12:08:49.842	2026-06-03 12:08:49.842
cmpy0we640116xslu51sqh0lp	cmph1e9770023dxqtnsuhv8ln	cmpy0w9li001exslulluylelv	TOUS	2026-06-03 12:08:49.852	2026-06-03 12:08:49.852
cmpy0we6c0118xslu88437czp	cmph1e9770023dxqtnsuhv8ln	cmpy0w9lo001fxslu3y4wt5oe	TOUS	2026-06-03 12:08:49.86	2026-06-03 12:08:49.86
cmpy0we6h011axslu5xlbzufe	cmph1e9770023dxqtnsuhv8ln	cmpy0w9hq000xxslua7c8egn7	TOUS	2026-06-03 12:08:49.865	2026-06-03 12:08:49.865
cmpy0we6s011cxslu83sz6q9i	cmph1e9770023dxqtnsuhv8ln	cmpy0w9hw000yxslu2we7l749	TOUS	2026-06-03 12:08:49.876	2026-06-03 12:08:49.876
cmpy0we6z011exslu25l19ovh	cmph1e9770023dxqtnsuhv8ln	cmpy0w9hz000zxsluqmancxqb	TOUS	2026-06-03 12:08:49.884	2026-06-03 12:08:49.884
cmpy0we79011gxslu9oh92uxo	cmph1e9770023dxqtnsuhv8ln	cmpy0w9if0010xsluzw43ozf3	TOUS	2026-06-03 12:08:49.894	2026-06-03 12:08:49.894
cmpy0we7f011ixsludwi84o90	cmph1e9770023dxqtnsuhv8ln	cmpy0w9im0011xslui9fcgqcc	TOUS	2026-06-03 12:08:49.899	2026-06-03 12:08:49.899
cmpy0we7k011kxslufafq1le9	cmph1e9770023dxqtnsuhv8ln	cmpy0w9is0012xslugg62a0uh	TOUS	2026-06-03 12:08:49.904	2026-06-03 12:08:49.904
cmpy0we950120xsluefenqajt	cmph1e9770023dxqtnsuhv8ln	cmpy0w9m0001hxslu8qmz20ff	TOUS	2026-06-03 12:08:49.962	2026-06-03 12:08:49.962
cmpy0wea9012cxsluwlnxhk6p	cmph1e9770023dxqtnsuhv8ln	cmpy0w9nq001nxslu7ntdepr4	TOUS	2026-06-03 12:08:50.001	2026-06-03 12:08:50.001
cmpy0wec9012sxsluq6v1g61g	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9at0007xslu5xv4ow0o	TOUS	2026-06-03 12:08:50.073	2026-06-03 12:08:50.073
cmpy0wecf012uxsluhkqso7i2	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9ay0008xsluv3m502fd	TOUS	2026-06-03 12:08:50.079	2026-06-03 12:08:50.079
cmpy0wecn012wxslupc6ipl16	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9cl0009xslua7amxxwn	TOUS	2026-06-03 12:08:50.087	2026-06-03 12:08:50.087
cmpy0wecv012yxslutxr52wjt	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9cu000axsluk5c0v237	TOUS	2026-06-03 12:08:50.096	2026-06-03 12:08:50.096
cmpy0wed80130xslusqm2yk7b	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9dc000bxsluycw8yl5s	TOUS	2026-06-03 12:08:50.108	2026-06-03 12:08:50.108
cmpy0wedf0132xsluyorkr17z	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9dj000cxsluzph3nkz6	TOUS	2026-06-03 12:08:50.115	2026-06-03 12:08:50.115
cmpy0wedl0134xslusri0j4jr	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9dn000dxslunlq0u46r	TOUS	2026-06-03 12:08:50.121	2026-06-03 12:08:50.121
cmpy0wedo0136xsluqlvghi9k	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9ds000exslucpw8fql3	TOUS	2026-06-03 12:08:50.125	2026-06-03 12:08:50.125
cmpy0wedw0138xslucxafx3mg	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9dx000fxsluvn7gmlzr	TOUS	2026-06-03 12:08:50.131	2026-06-03 12:08:50.131
cmpy0wee8013axslu2yuq0hri	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9e9000gxslust4jrf38	TOUS	2026-06-03 12:08:50.144	2026-06-03 12:08:50.144
cmpy0weed013cxsluj6mlspdp	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9el000hxsluo12avlw6	TOUS	2026-06-03 12:08:50.149	2026-06-03 12:08:50.149
cmpy0wef9013oxslunqe5zaex	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9fn000nxsluhsgamgad	TOUS	2026-06-03 12:08:50.181	2026-06-03 12:08:50.181
cmpy0wefg013qxsluxgxg62kn	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9fw000oxslu1089s6mq	TOUS	2026-06-03 12:08:50.188	2026-06-03 12:08:50.188
cmpy0we7z011oxslude3pjop8	cmph1e9770023dxqtnsuhv8ln	cmpy0w9j30014xslud4zaynnv	TOUS	2026-06-03 12:08:49.92	2026-06-03 12:08:49.92
cmpy0we87011qxsluka6ans89	cmph1e9770023dxqtnsuhv8ln	cmpy0w9j80015xslu78yxtixm	TOUS	2026-06-03 12:08:49.927	2026-06-03 12:08:49.927
cmpy0we8d011sxslukyemgqz6	cmph1e9770023dxqtnsuhv8ln	cmpy0w9jj0016xsluz2chw1st	TOUS	2026-06-03 12:08:49.933	2026-06-03 12:08:49.933
cmpy0we8l011uxsluz25i9yqa	cmph1e9770023dxqtnsuhv8ln	cmpy0w9jp0017xslur7qcqyxv	TOUS	2026-06-03 12:08:49.942	2026-06-03 12:08:49.942
cmpy0we8s011wxslu00n6c6cy	cmph1e9770023dxqtnsuhv8ln	cmpy0w9ju0018xslu0bq2l65n	TOUS	2026-06-03 12:08:49.948	2026-06-03 12:08:49.948
cmpy0we8z011yxslu6n8cguls	cmph1e9770023dxqtnsuhv8ln	cmpy0w9lu001gxslupddk8lkc	TOUS	2026-06-03 12:08:49.955	2026-06-03 12:08:49.955
cmpy0we9b0122xslu5wso67ff	cmph1e9770023dxqtnsuhv8ln	cmpy0w9m7001ixsluuzoeih31	TOUS	2026-06-03 12:08:49.967	2026-06-03 12:08:49.967
cmpy0we9g0124xslu5b8gajqx	cmph1e9770023dxqtnsuhv8ln	cmpy0w9mr001jxslurh31rbcc	TOUS	2026-06-03 12:08:49.972	2026-06-03 12:08:49.972
cmpy0we9q0126xslu06dblke2	cmph1e9770023dxqtnsuhv8ln	cmpy0w9n5001kxsluxge1ggzv	TOUS	2026-06-03 12:08:49.982	2026-06-03 12:08:49.982
cmpy0we9x0128xsluahg14824	cmph1e9770023dxqtnsuhv8ln	cmpy0w9nb001lxslukwj1ym04	TOUS	2026-06-03 12:08:49.989	2026-06-03 12:08:49.989
cmpy0wea3012axsluralz9du0	cmph1e9770023dxqtnsuhv8ln	cmpy0w9nj001mxslu4i6t7e6h	TOUS	2026-06-03 12:08:49.995	2026-06-03 12:08:49.995
cmpy0weae012exslusnak952l	cmph1e9770023dxqtnsuhv8ln	cmpy0w9ny001oxsluy7y1cdfp	TOUS	2026-06-03 12:08:50.006	2026-06-03 12:08:50.006
cmpy0weal012gxslu3d9ubiuu	cmph1e9770023dxqtnsuhv8ln	cmpy0w9o6001pxslu3k082m7c	TOUS	2026-06-03 12:08:50.013	2026-06-03 12:08:50.013
cmpy0web8012ixslu3aatijce	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w99n0002xslupmelcajf	TOUS	2026-06-03 12:08:50.036	2026-06-03 12:08:50.036
cmpy0webe012kxslucddpuk7e	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w99w0003xsluoyd1kgfo	TOUS	2026-06-03 12:08:50.042	2026-06-03 12:08:50.042
cmpy0webj012mxsluj2o0xh8h	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9a20004xsluaejg3vsn	TOUS	2026-06-03 12:08:50.047	2026-06-03 12:08:50.047
cmpy0webn012oxsluu50oktpm	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9a90005xslug1pf2oxb	TOUS	2026-06-03 12:08:50.051	2026-06-03 12:08:50.051
cmpy0webz012qxslu2cf4iacn	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9ak0006xsluwokhuak0	TOUS	2026-06-03 12:08:50.063	2026-06-03 12:08:50.063
cmpy0weei013exslud984kujh	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9eq000ixslugwzmlcbd	TOUS	2026-06-03 12:08:50.155	2026-06-03 12:08:50.155
cmpy0weem013gxslulxrc7wxc	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9ev000jxsluipqmdj1j	TOUS	2026-06-03 12:08:50.159	2026-06-03 12:08:50.159
cmpy0wees013ixslukz0rc27t	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9f0000kxslup24xi1tw	TOUS	2026-06-03 12:08:50.164	2026-06-03 12:08:50.164
cmpy0weey013kxslueq1hglkz	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9f8000lxslutq5e2dzi	TOUS	2026-06-03 12:08:50.17	2026-06-03 12:08:50.17
cmpy0wef4013mxslucf3f54rk	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9fe000mxslu9ryxhepx	TOUS	2026-06-03 12:08:50.177	2026-06-03 12:08:50.177
cmpy0wehy014ixslux00v8crp	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9li001exslulluylelv	TOUS	2026-06-03 12:08:50.278	2026-06-03 12:08:50.278
cmpy0wei4014kxslu1zpnbs0k	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9lo001fxslu3y4wt5oe	TOUS	2026-06-03 12:08:50.285	2026-06-03 12:08:50.285
cmpy0weif014mxslufx065ej6	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9hq000xxslua7c8egn7	TOUS	2026-06-03 12:08:50.295	2026-06-03 12:08:50.295
cmpy0wein014oxsluqy0ilrdh	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9hw000yxslu2we7l749	TOUS	2026-06-03 12:08:50.303	2026-06-03 12:08:50.303
cmpy0wejw0156xslucfhtn7dx	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9jp0017xslur7qcqyxv	TOUS	2026-06-03 12:08:50.348	2026-06-03 12:08:50.348
cmpy0wek70158xslur3p4ebh1	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9ju0018xslu0bq2l65n	TOUS	2026-06-03 12:08:50.359	2026-06-03 12:08:50.359
cmpy0weke015axsluu22fyab7	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9lu001gxslupddk8lkc	TOUS	2026-06-03 12:08:50.366	2026-06-03 12:08:50.366
cmpy0wekj015cxsluus06zmo6	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9m0001hxslu8qmz20ff	TOUS	2026-06-03 12:08:50.371	2026-06-03 12:08:50.371
cmpy0wekn015exsluguu7v7pi	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9m7001ixsluuzoeih31	TOUS	2026-06-03 12:08:50.375	2026-06-03 12:08:50.375
cmpy0wekq015gxslumhj4ixwz	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9mr001jxslurh31rbcc	TOUS	2026-06-03 12:08:50.379	2026-06-03 12:08:50.379
cmpy0wekz015ixslui8xnqsik	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9n5001kxsluxge1ggzv	TOUS	2026-06-03 12:08:50.385	2026-06-03 12:08:50.385
cmpy0wela015kxslub2oc5kgq	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9nb001lxslukwj1ym04	TOUS	2026-06-03 12:08:50.398	2026-06-03 12:08:50.398
cmpy0welg015mxsluh4bjh82u	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9nj001mxslu4i6t7e6h	TOUS	2026-06-03 12:08:50.404	2026-06-03 12:08:50.404
cmpy0well015oxslujy4l57kz	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9nq001nxslu7ntdepr4	TOUS	2026-06-03 12:08:50.409	2026-06-03 12:08:50.409
cmpy0welt015qxsluo7gjzaru	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9ny001oxsluy7y1cdfp	TOUS	2026-06-03 12:08:50.417	2026-06-03 12:08:50.417
cmpy0wem4015sxslu4a67kqye	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9o6001pxslu3k082m7c	TOUS	2026-06-03 12:08:50.428	2026-06-03 12:08:50.428
cmpy0wemi015uxsluk35eedep	cmph1e97b0025dxqtsgq2uwvn	cmpy0w99n0002xslupmelcajf	TOUS	2026-06-03 12:08:50.442	2026-06-03 12:08:50.442
cmpy0wemq015wxslu7quniomb	cmph1e97b0025dxqtsgq2uwvn	cmpy0w99w0003xsluoyd1kgfo	TOUS	2026-06-03 12:08:50.451	2026-06-03 12:08:50.451
cmpy0wemx015yxslu50p1huc2	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9a20004xsluaejg3vsn	TOUS	2026-06-03 12:08:50.457	2026-06-03 12:08:50.457
cmpy0wen70160xsluc8tcccn8	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9a90005xslug1pf2oxb	TOUS	2026-06-03 12:08:50.467	2026-06-03 12:08:50.467
cmpy0wend0162xsluhxziop5a	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9ak0006xsluwokhuak0	TOUS	2026-06-03 12:08:50.473	2026-06-03 12:08:50.473
cmpy0weng0164xsluqk47na69	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9at0007xslu5xv4ow0o	TOUS	2026-06-03 12:08:50.477	2026-06-03 12:08:50.477
cmpy0weny0166xsluu0qrnxjd	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9ay0008xsluv3m502fd	TOUS	2026-06-03 12:08:50.494	2026-06-03 12:08:50.494
cmpy0weo40168xsluu65qtqmw	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9cl0009xslua7amxxwn	TOUS	2026-06-03 12:08:50.501	2026-06-03 12:08:50.501
cmpy0weo9016axslud29s91al	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9cu000axsluk5c0v237	TOUS	2026-06-03 12:08:50.506	2026-06-03 12:08:50.506
cmpy0weog016cxslua17ax0sr	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9dc000bxsluycw8yl5s	TOUS	2026-06-03 12:08:50.512	2026-06-03 12:08:50.512
cmpy0weop016exsluzkhljf17	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9dj000cxsluzph3nkz6	TOUS	2026-06-03 12:08:50.522	2026-06-03 12:08:50.522
cmpy0weov016gxslurjeubp2p	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9dn000dxslunlq0u46r	TOUS	2026-06-03 12:08:50.527	2026-06-03 12:08:50.527
cmpy0weoz016ixslu2rhgxx7l	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9ds000exslucpw8fql3	TOUS	2026-06-03 12:08:50.531	2026-06-03 12:08:50.531
cmpy0wep9016kxslujncv7er0	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9dx000fxsluvn7gmlzr	TOUS	2026-06-03 12:08:50.541	2026-06-03 12:08:50.541
cmpy0wepo016mxslu9spse927	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9e9000gxslust4jrf38	TOUS	2026-06-03 12:08:50.554	2026-06-03 12:08:50.554
cmpy0wepx016oxslu3mfin2n1	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9el000hxsluo12avlw6	TOUS	2026-06-03 12:08:50.566	2026-06-03 12:08:50.566
cmpy0weq4016qxslumnod2jpn	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9eq000ixslugwzmlcbd	TOUS	2026-06-03 12:08:50.572	2026-06-03 12:08:50.572
cmpy0weqe016sxsluso8kq8pl	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9ev000jxsluipqmdj1j	TOUS	2026-06-03 12:08:50.582	2026-06-03 12:08:50.582
cmpy0weqv016yxslul7k2c0ic	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9fe000mxslu9ryxhepx	TOUS	2026-06-03 12:08:50.599	2026-06-03 12:08:50.599
cmpy0wer00170xsluyvv0rjzj	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9fn000nxsluhsgamgad	TOUS	2026-06-03 12:08:50.604	2026-06-03 12:08:50.604
cmpy0wera0172xsluy5gip7nr	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9fw000oxslu1089s6mq	TOUS	2026-06-03 12:08:50.614	2026-06-03 12:08:50.614
cmpy0werj0174xslul7bjhmmh	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9g5000pxsluudo8fmb0	TOUS	2026-06-03 12:08:50.623	2026-06-03 12:08:50.623
cmpy0wefo013sxslubbu0c31f	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9g5000pxsluudo8fmb0	TOUS	2026-06-03 12:08:50.197	2026-06-03 12:08:50.197
cmpy0weft013uxslun8a3jhyh	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9gd000qxsluujsoynlw	TOUS	2026-06-03 12:08:50.202	2026-06-03 12:08:50.202
cmpy0wefy013wxslul8m1e1el	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9gj000rxslux8c25h4g	TOUS	2026-06-03 12:08:50.207	2026-06-03 12:08:50.207
cmpy0weg4013yxslubl77wmcv	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9gn000sxsluncommzp5	TOUS	2026-06-03 12:08:50.212	2026-06-03 12:08:50.212
cmpy0wegd0140xslu6qczjebt	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9gw000txslu8ud5lt6v	TOUS	2026-06-03 12:08:50.221	2026-06-03 12:08:50.221
cmpy0wegk0142xslu8v6vkdn8	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9h6000uxsluj4nfsp30	TOUS	2026-06-03 12:08:50.228	2026-06-03 12:08:50.228
cmpy0wegp0144xslu2u4ae9wz	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9hd000vxslulgrey7d6	TOUS	2026-06-03 12:08:50.233	2026-06-03 12:08:50.233
cmpy0wegs0146xslu7ivh5nvl	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9hk000wxsluk03834tp	TOUS	2026-06-03 12:08:50.237	2026-06-03 12:08:50.237
cmpy0weh20148xslu0dl3pa9f	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9jz0019xsluivf0qqk2	TOUS	2026-06-03 12:08:50.246	2026-06-03 12:08:50.246
cmpy0weh8014axslu5p67lztj	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9ke001axslu3wh6gw5s	TOUS	2026-06-03 12:08:50.252	2026-06-03 12:08:50.252
cmpy0wehg014cxslunik4b40o	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9kq001bxsluqbi0s113	TOUS	2026-06-03 12:08:50.261	2026-06-03 12:08:50.261
cmpy0wehl014exslush382rzh	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9ky001cxsluroone6lj	TOUS	2026-06-03 12:08:50.265	2026-06-03 12:08:50.265
cmpy0wehp014gxsluzcw0rlt9	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9l5001dxslu0jpruskv	TOUS	2026-06-03 12:08:50.269	2026-06-03 12:08:50.269
cmpy0weit014qxslupcjpu2xu	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9hz000zxsluqmancxqb	TOUS	2026-06-03 12:08:50.309	2026-06-03 12:08:50.309
cmpy0weiw014sxsluhoc2qnl4	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9if0010xsluzw43ozf3	TOUS	2026-06-03 12:08:50.313	2026-06-03 12:08:50.313
cmpy0wej1014uxslukqj18qiz	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9im0011xslui9fcgqcc	TOUS	2026-06-03 12:08:50.317	2026-06-03 12:08:50.317
cmpy0wej5014wxsluvyw5uioq	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9is0012xslugg62a0uh	TOUS	2026-06-03 12:08:50.321	2026-06-03 12:08:50.321
cmpy0wej9014yxslubyjbn221	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9ix0013xsluza8mo7ro	TOUS	2026-06-03 12:08:50.325	2026-06-03 12:08:50.325
cmpy0wejd0150xsluo7nkp9yq	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9j30014xslud4zaynnv	TOUS	2026-06-03 12:08:50.33	2026-06-03 12:08:50.33
cmpy0wejk0152xslu1dfn9bd1	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9j80015xslu78yxtixm	TOUS	2026-06-03 12:08:50.336	2026-06-03 12:08:50.336
cmpy0wejr0154xsluw296hwdu	cmph1e9aj002qdxqt1ekr6mw8	cmpy0w9jj0016xsluz2chw1st	TOUS	2026-06-03 12:08:50.343	2026-06-03 12:08:50.343
cmpy0weqj016uxslu2tdeuaya	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9f0000kxslup24xi1tw	TOUS	2026-06-03 12:08:50.588	2026-06-03 12:08:50.588
cmpy0weqp016wxsluk4pikbaa	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9f8000lxslutq5e2dzi	TOUS	2026-06-03 12:08:50.593	2026-06-03 12:08:50.593
cmpy0wf0y019uxsludld9x6qi	cmph1e97k0027dxqtoatbqnxi	cmpy0w9ds000exslucpw8fql3	TOUS	2026-06-03 12:08:50.962	2026-06-03 12:08:50.962
cmpy0wf16019wxsluo6i55zmf	cmph1e97k0027dxqtoatbqnxi	cmpy0w9dx000fxsluvn7gmlzr	TOUS	2026-06-03 12:08:50.97	2026-06-03 12:08:50.97
cmpy0wf1a019yxslucfkcc8om	cmph1e97k0027dxqtoatbqnxi	cmpy0w9e9000gxslust4jrf38	TOUS	2026-06-03 12:08:50.975	2026-06-03 12:08:50.975
cmpy0wf1e01a0xslu2mzdilt2	cmph1e97k0027dxqtoatbqnxi	cmpy0w9el000hxsluo12avlw6	TOUS	2026-06-03 12:08:50.979	2026-06-03 12:08:50.979
cmpy0wf1w01a2xsluc0xksyr3	cmph1e97k0027dxqtoatbqnxi	cmpy0w9eq000ixslugwzmlcbd	TOUS	2026-06-03 12:08:50.996	2026-06-03 12:08:50.996
cmpy0wf2501a4xsluguz4z65c	cmph1e97k0027dxqtoatbqnxi	cmpy0w9ev000jxsluipqmdj1j	TOUS	2026-06-03 12:08:51.005	2026-06-03 12:08:51.005
cmpy0wf2c01a6xsluy22369vo	cmph1e97k0027dxqtoatbqnxi	cmpy0w9f0000kxslup24xi1tw	TOUS	2026-06-03 12:08:51.012	2026-06-03 12:08:51.012
cmpy0wf2h01a8xslu56uz6ng2	cmph1e97k0027dxqtoatbqnxi	cmpy0w9f8000lxslutq5e2dzi	TOUS	2026-06-03 12:08:51.017	2026-06-03 12:08:51.017
cmpy0wf2q01aaxslulw072f42	cmph1e97k0027dxqtoatbqnxi	cmpy0w9fe000mxslu9ryxhepx	TOUS	2026-06-03 12:08:51.026	2026-06-03 12:08:51.026
cmpy0wf3301acxslu2ztj5shw	cmph1e97k0027dxqtoatbqnxi	cmpy0w9fn000nxsluhsgamgad	TOUS	2026-06-03 12:08:51.04	2026-06-03 12:08:51.04
cmpy0wf3d01aexslul0robab5	cmph1e97k0027dxqtoatbqnxi	cmpy0w9fw000oxslu1089s6mq	TOUS	2026-06-03 12:08:51.048	2026-06-03 12:08:51.048
cmpy0wf3k01agxslupi6tw8f0	cmph1e97k0027dxqtoatbqnxi	cmpy0w9g5000pxsluudo8fmb0	TOUS	2026-06-03 12:08:51.057	2026-06-03 12:08:51.057
cmpy0wf3u01aixsluo415ogrn	cmph1e97k0027dxqtoatbqnxi	cmpy0w9gd000qxsluujsoynlw	TOUS	2026-06-03 12:08:51.066	2026-06-03 12:08:51.066
cmpy0wf4b01akxsludauak22w	cmph1e97k0027dxqtoatbqnxi	cmpy0w9gj000rxslux8c25h4g	TOUS	2026-06-03 12:08:51.083	2026-06-03 12:08:51.083
cmpy0wf4p01amxslubalx9ogz	cmph1e97k0027dxqtoatbqnxi	cmpy0w9gn000sxsluncommzp5	TOUS	2026-06-03 12:08:51.097	2026-06-03 12:08:51.097
cmpy0wf5201aoxslu0ctaffop	cmph1e97k0027dxqtoatbqnxi	cmpy0w9gw000txslu8ud5lt6v	TOUS	2026-06-03 12:08:51.109	2026-06-03 12:08:51.109
cmpy0wf5b01aqxsluzm6n3blq	cmph1e97k0027dxqtoatbqnxi	cmpy0w9h6000uxsluj4nfsp30	TOUS	2026-06-03 12:08:51.119	2026-06-03 12:08:51.119
cmpy0wf5o01asxsluiyhi1ycs	cmph1e97k0027dxqtoatbqnxi	cmpy0w9hd000vxslulgrey7d6	TOUS	2026-06-03 12:08:51.132	2026-06-03 12:08:51.132
cmpy0wf5w01auxslu26qsmdxe	cmph1e97k0027dxqtoatbqnxi	cmpy0w9hk000wxsluk03834tp	TOUS	2026-06-03 12:08:51.14	2026-06-03 12:08:51.14
cmpy0wf6501awxsluibta6tue	cmph1e97k0027dxqtoatbqnxi	cmpy0w9jz0019xsluivf0qqk2	TOUS	2026-06-03 12:08:51.149	2026-06-03 12:08:51.149
cmpy0wf6g01ayxslug4ssaj0p	cmph1e97k0027dxqtoatbqnxi	cmpy0w9ke001axslu3wh6gw5s	TOUS	2026-06-03 12:08:51.161	2026-06-03 12:08:51.161
cmpy0wf6p01b0xslunmzsux4b	cmph1e97k0027dxqtoatbqnxi	cmpy0w9kq001bxsluqbi0s113	TOUS	2026-06-03 12:08:51.169	2026-06-03 12:08:51.169
cmpy0wf6x01b2xslu71otbrcs	cmph1e97k0027dxqtoatbqnxi	cmpy0w9ky001cxsluroone6lj	TOUS	2026-06-03 12:08:51.177	2026-06-03 12:08:51.177
cmpy0wf7a01b4xslux5pg47yg	cmph1e97k0027dxqtoatbqnxi	cmpy0w9l5001dxslu0jpruskv	TOUS	2026-06-03 12:08:51.19	2026-06-03 12:08:51.19
cmpy0wf7k01b6xslucli2nx9g	cmph1e97k0027dxqtoatbqnxi	cmpy0w9li001exslulluylelv	TOUS	2026-06-03 12:08:51.2	2026-06-03 12:08:51.2
cmpy0wf7p01b8xsluebo2euva	cmph1e97k0027dxqtoatbqnxi	cmpy0w9lo001fxslu3y4wt5oe	TOUS	2026-06-03 12:08:51.206	2026-06-03 12:08:51.206
cmpy0wfan01baxsluk7mjs9yn	cmph1e97k0027dxqtoatbqnxi	cmpy0w9hq000xxslua7c8egn7	TOUS	2026-06-03 12:08:51.311	2026-06-03 12:08:51.311
cmpy0wfaw01bcxslup7m5jufg	cmph1e97k0027dxqtoatbqnxi	cmpy0w9hw000yxslu2we7l749	TOUS	2026-06-03 12:08:51.32	2026-06-03 12:08:51.32
cmpy0wfb301bexsluopoh26ku	cmph1e97k0027dxqtoatbqnxi	cmpy0w9hz000zxsluqmancxqb	TOUS	2026-06-03 12:08:51.327	2026-06-03 12:08:51.327
cmpy0wfb901bgxslutamprtwn	cmph1e97k0027dxqtoatbqnxi	cmpy0w9if0010xsluzw43ozf3	TOUS	2026-06-03 12:08:51.333	2026-06-03 12:08:51.333
cmpy0wfbg01bixsluyor01cg1	cmph1e97k0027dxqtoatbqnxi	cmpy0w9im0011xslui9fcgqcc	TOUS	2026-06-03 12:08:51.34	2026-06-03 12:08:51.34
cmpy0wfbl01bkxslussszdcj4	cmph1e97k0027dxqtoatbqnxi	cmpy0w9is0012xslugg62a0uh	TOUS	2026-06-03 12:08:51.346	2026-06-03 12:08:51.346
cmpy0wfbr01bmxsluwv4zdzdv	cmph1e97k0027dxqtoatbqnxi	cmpy0w9ix0013xsluza8mo7ro	TOUS	2026-06-03 12:08:51.351	2026-06-03 12:08:51.351
cmpy0wfbz01boxsluzz5tqw0t	cmph1e97k0027dxqtoatbqnxi	cmpy0w9j30014xslud4zaynnv	TOUS	2026-06-03 12:08:51.36	2026-06-03 12:08:51.36
cmpy0wfc501bqxslujlr2zs7r	cmph1e97k0027dxqtoatbqnxi	cmpy0w9j80015xslu78yxtixm	TOUS	2026-06-03 12:08:51.365	2026-06-03 12:08:51.365
cmpy0wfd801c2xsluy8bhham7	cmph1e97k0027dxqtoatbqnxi	cmpy0w9m7001ixsluuzoeih31	TOUS	2026-06-03 12:08:51.405	2026-06-03 12:08:51.405
cmpy0wfdc01c4xsluaufwv8jp	cmph1e97k0027dxqtoatbqnxi	cmpy0w9mr001jxslurh31rbcc	TOUS	2026-06-03 12:08:51.409	2026-06-03 12:08:51.409
cmpy0wfdg01c6xslu27wuzt44	cmph1e97k0027dxqtoatbqnxi	cmpy0w9n5001kxsluxge1ggzv	TOUS	2026-06-03 12:08:51.413	2026-06-03 12:08:51.413
cmpy0wern0176xsluy4ldjln4	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9gd000qxsluujsoynlw	TOUS	2026-06-03 12:08:50.628	2026-06-03 12:08:50.628
cmpy0weru0178xsluflsg7mkp	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9gj000rxslux8c25h4g	TOUS	2026-06-03 12:08:50.634	2026-06-03 12:08:50.634
cmpy0wes2017axslu2utmcu61	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9gn000sxsluncommzp5	TOUS	2026-06-03 12:08:50.642	2026-06-03 12:08:50.642
cmpy0wes9017cxslu1ghiosqg	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9gw000txslu8ud5lt6v	TOUS	2026-06-03 12:08:50.649	2026-06-03 12:08:50.649
cmpy0wesh017exsluhmvhqdsi	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9h6000uxsluj4nfsp30	TOUS	2026-06-03 12:08:50.658	2026-06-03 12:08:50.658
cmpy0wesp017gxslukqm0xs9p	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9hd000vxslulgrey7d6	TOUS	2026-06-03 12:08:50.665	2026-06-03 12:08:50.665
cmpy0wesu017ixsluscbaelr6	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9hk000wxsluk03834tp	TOUS	2026-06-03 12:08:50.671	2026-06-03 12:08:50.671
cmpy0wet5017kxslumqfx7ccr	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9jz0019xsluivf0qqk2	TOUS	2026-06-03 12:08:50.682	2026-06-03 12:08:50.682
cmpy0wetf017mxslu4jpi82bl	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9ke001axslu3wh6gw5s	TOUS	2026-06-03 12:08:50.692	2026-06-03 12:08:50.692
cmpy0wetl017oxsluwbjjvwat	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9kq001bxsluqbi0s113	TOUS	2026-06-03 12:08:50.697	2026-06-03 12:08:50.697
cmpy0wets017qxslu69ahwsfu	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9ky001cxsluroone6lj	TOUS	2026-06-03 12:08:50.704	2026-06-03 12:08:50.704
cmpy0wetx017sxslualczu0pf	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9l5001dxslu0jpruskv	TOUS	2026-06-03 12:08:50.709	2026-06-03 12:08:50.709
cmpy0weu2017uxsluh5jqxdyk	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9li001exslulluylelv	TOUS	2026-06-03 12:08:50.714	2026-06-03 12:08:50.714
cmpy0weuc017wxsluh00tv655	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9lo001fxslu3y4wt5oe	TOUS	2026-06-03 12:08:50.724	2026-06-03 12:08:50.724
cmpy0weuk017yxsluc7q3lpjf	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9hq000xxslua7c8egn7	TOUS	2026-06-03 12:08:50.732	2026-06-03 12:08:50.732
cmpy0weuq0180xsluuyo7uy1q	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9hw000yxslu2we7l749	TOUS	2026-06-03 12:08:50.739	2026-06-03 12:08:50.739
cmpy0weuv0182xslu2sdp409d	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9hz000zxsluqmancxqb	TOUS	2026-06-03 12:08:50.743	2026-06-03 12:08:50.743
cmpy0wev10184xsluv87od3gr	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9if0010xsluzw43ozf3	TOUS	2026-06-03 12:08:50.749	2026-06-03 12:08:50.749
cmpy0wevg0186xslu7lwhr5n6	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9im0011xslui9fcgqcc	TOUS	2026-06-03 12:08:50.764	2026-06-03 12:08:50.764
cmpy0wevn0188xslu35fh25ke	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9is0012xslugg62a0uh	TOUS	2026-06-03 12:08:50.771	2026-06-03 12:08:50.771
cmpy0wevs018axsluh3fmvcn1	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9ix0013xsluza8mo7ro	TOUS	2026-06-03 12:08:50.776	2026-06-03 12:08:50.776
cmpy0wevx018cxslu1tv2z9o0	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9j30014xslud4zaynnv	TOUS	2026-06-03 12:08:50.781	2026-06-03 12:08:50.781
cmpy0wew2018exslurp99f7j4	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9j80015xslu78yxtixm	TOUS	2026-06-03 12:08:50.786	2026-06-03 12:08:50.786
cmpy0wew9018gxsluhfaklsx7	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9jj0016xsluz2chw1st	TOUS	2026-06-03 12:08:50.793	2026-06-03 12:08:50.793
cmpy0wewd018ixslumimijep7	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9jp0017xslur7qcqyxv	TOUS	2026-06-03 12:08:50.797	2026-06-03 12:08:50.797
cmpy0wewj018kxsluajslx2v1	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9ju0018xslu0bq2l65n	TOUS	2026-06-03 12:08:50.803	2026-06-03 12:08:50.803
cmpy0wewn018mxsluqhzw0fpc	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9lu001gxslupddk8lkc	TOUS	2026-06-03 12:08:50.808	2026-06-03 12:08:50.808
cmpy0wewz018oxslul0q4pjez	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9m0001hxslu8qmz20ff	TOUS	2026-06-03 12:08:50.82	2026-06-03 12:08:50.82
cmpy0wex6018qxsluboeiua0y	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9m7001ixsluuzoeih31	TOUS	2026-06-03 12:08:50.826	2026-06-03 12:08:50.826
cmpy0wexc018sxsluq1n7i9vr	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9mr001jxslurh31rbcc	TOUS	2026-06-03 12:08:50.832	2026-06-03 12:08:50.832
cmpy0wexh018uxslun2sfwb61	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9n5001kxsluxge1ggzv	TOUS	2026-06-03 12:08:50.837	2026-06-03 12:08:50.837
cmpy0wexk018wxslu65bo216z	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9nb001lxslukwj1ym04	TOUS	2026-06-03 12:08:50.841	2026-06-03 12:08:50.841
cmpy0wexs018yxsluy41a9lot	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9nj001mxslu4i6t7e6h	TOUS	2026-06-03 12:08:50.848	2026-06-03 12:08:50.848
cmpy0wexx0190xslu0bxg7983	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9nq001nxslu7ntdepr4	TOUS	2026-06-03 12:08:50.853	2026-06-03 12:08:50.853
cmpy0wey10192xslunqnqniyd	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9ny001oxsluy7y1cdfp	TOUS	2026-06-03 12:08:50.857	2026-06-03 12:08:50.857
cmpy0wey50194xslu32bu9500	cmph1e97b0025dxqtsgq2uwvn	cmpy0w9o6001pxslu3k082m7c	TOUS	2026-06-03 12:08:50.861	2026-06-03 12:08:50.861
cmpy0weyo0196xsluzwux2dim	cmph1e97k0027dxqtoatbqnxi	cmpy0w99n0002xslupmelcajf	TOUS	2026-06-03 12:08:50.88	2026-06-03 12:08:50.88
cmpy0weyv0198xsluqiq9n0gn	cmph1e97k0027dxqtoatbqnxi	cmpy0w99w0003xsluoyd1kgfo	TOUS	2026-06-03 12:08:50.887	2026-06-03 12:08:50.887
cmpy0wez0019axslubf12i8zz	cmph1e97k0027dxqtoatbqnxi	cmpy0w9a20004xsluaejg3vsn	TOUS	2026-06-03 12:08:50.892	2026-06-03 12:08:50.892
cmpy0wez5019cxsluhs6e0qym	cmph1e97k0027dxqtoatbqnxi	cmpy0w9a90005xslug1pf2oxb	TOUS	2026-06-03 12:08:50.897	2026-06-03 12:08:50.897
cmpy0wez8019exslu3jxtn7v0	cmph1e97k0027dxqtoatbqnxi	cmpy0w9ak0006xsluwokhuak0	TOUS	2026-06-03 12:08:50.901	2026-06-03 12:08:50.901
cmpy0wezh019gxsluqhy88h0t	cmph1e97k0027dxqtoatbqnxi	cmpy0w9at0007xslu5xv4ow0o	TOUS	2026-06-03 12:08:50.909	2026-06-03 12:08:50.909
cmpy0wezo019ixsluzqmuq0kw	cmph1e97k0027dxqtoatbqnxi	cmpy0w9ay0008xsluv3m502fd	TOUS	2026-06-03 12:08:50.916	2026-06-03 12:08:50.916
cmpy0wezt019kxsludaef095i	cmph1e97k0027dxqtoatbqnxi	cmpy0w9cl0009xslua7amxxwn	TOUS	2026-06-03 12:08:50.922	2026-06-03 12:08:50.922
cmpy0wf03019mxslublt9cmqx	cmph1e97k0027dxqtoatbqnxi	cmpy0w9cu000axsluk5c0v237	TOUS	2026-06-03 12:08:50.931	2026-06-03 12:08:50.931
cmpy0wf0c019oxslupyg7sqxm	cmph1e97k0027dxqtoatbqnxi	cmpy0w9dc000bxsluycw8yl5s	TOUS	2026-06-03 12:08:50.94	2026-06-03 12:08:50.94
cmpy0wf0l019qxsluw1945kss	cmph1e97k0027dxqtoatbqnxi	cmpy0w9dj000cxsluzph3nkz6	TOUS	2026-06-03 12:08:50.949	2026-06-03 12:08:50.949
cmpy0wf0q019sxsluhmjrldto	cmph1e97k0027dxqtoatbqnxi	cmpy0w9dn000dxslunlq0u46r	TOUS	2026-06-03 12:08:50.954	2026-06-03 12:08:50.954
cmpy0wfc901bsxsluvowrvmko	cmph1e97k0027dxqtoatbqnxi	cmpy0w9jj0016xsluz2chw1st	TOUS	2026-06-03 12:08:51.369	2026-06-03 12:08:51.369
cmpy0wfcc01buxslu1qoq8i80	cmph1e97k0027dxqtoatbqnxi	cmpy0w9jp0017xslur7qcqyxv	TOUS	2026-06-03 12:08:51.373	2026-06-03 12:08:51.373
cmpy0wfci01bwxsluv9jbcs0o	cmph1e97k0027dxqtoatbqnxi	cmpy0w9ju0018xslu0bq2l65n	TOUS	2026-06-03 12:08:51.379	2026-06-03 12:08:51.379
cmpy0wfcx01byxsluz5bv2l7y	cmph1e97k0027dxqtoatbqnxi	cmpy0w9lu001gxslupddk8lkc	TOUS	2026-06-03 12:08:51.394	2026-06-03 12:08:51.394
cmpy0wfd501c0xslu8rsnqt7d	cmph1e97k0027dxqtoatbqnxi	cmpy0w9m0001hxslu8qmz20ff	TOUS	2026-06-03 12:08:51.401	2026-06-03 12:08:51.401
cmpy0wfxt01i8xsluh80cjzde	cmph1e99f002adxqtvh7rgbxv	cmpy0w9is0012xslugg62a0uh	TOUS	2026-06-03 12:08:52.145	2026-06-03 12:08:52.145
cmpy0wfxz01iaxslucucv7gul	cmph1e99f002adxqtvh7rgbxv	cmpy0w9ix0013xsluza8mo7ro	TOUS	2026-06-03 12:08:52.151	2026-06-03 12:08:52.151
cmpy0wfy301icxsluz33pw9ip	cmph1e99f002adxqtvh7rgbxv	cmpy0w9j30014xslud4zaynnv	TOUS	2026-06-03 12:08:52.155	2026-06-03 12:08:52.155
cmpy0wfy701iexsluih5mmlh4	cmph1e99f002adxqtvh7rgbxv	cmpy0w9j80015xslu78yxtixm	TOUS	2026-06-03 12:08:52.159	2026-06-03 12:08:52.159
cmpy0wfyd01igxsluwia1paql	cmph1e99f002adxqtvh7rgbxv	cmpy0w9jj0016xsluz2chw1st	TOUS	2026-06-03 12:08:52.166	2026-06-03 12:08:52.166
cmpy0wfyj01iixsluds44on9c	cmph1e99f002adxqtvh7rgbxv	cmpy0w9jp0017xslur7qcqyxv	TOUS	2026-06-03 12:08:52.171	2026-06-03 12:08:52.171
cmpy0wfym01ikxslug0dajn9t	cmph1e99f002adxqtvh7rgbxv	cmpy0w9ju0018xslu0bq2l65n	TOUS	2026-06-03 12:08:52.175	2026-06-03 12:08:52.175
cmpy0wfyr01imxsluy0aa5jpe	cmph1e99f002adxqtvh7rgbxv	cmpy0w9lu001gxslupddk8lkc	TOUS	2026-06-03 12:08:52.179	2026-06-03 12:08:52.179
cmpy0wfdn01c8xslul7yigbwh	cmph1e97k0027dxqtoatbqnxi	cmpy0w9nb001lxslukwj1ym04	TOUS	2026-06-03 12:08:51.419	2026-06-03 12:08:51.419
cmpy0wfdq01caxslu26lo69pb	cmph1e97k0027dxqtoatbqnxi	cmpy0w9nj001mxslu4i6t7e6h	TOUS	2026-06-03 12:08:51.423	2026-06-03 12:08:51.423
cmpy0wfdx01ccxsluyj7pl8zs	cmph1e97k0027dxqtoatbqnxi	cmpy0w9nq001nxslu7ntdepr4	TOUS	2026-06-03 12:08:51.429	2026-06-03 12:08:51.429
cmpy0wfe501cexsluo9iam6nl	cmph1e97k0027dxqtoatbqnxi	cmpy0w9ny001oxsluy7y1cdfp	TOUS	2026-06-03 12:08:51.438	2026-06-03 12:08:51.438
cmpy0wfed01cgxsluzs3zo2w1	cmph1e97k0027dxqtoatbqnxi	cmpy0w9o6001pxslu3k082m7c	TOUS	2026-06-03 12:08:51.445	2026-06-03 12:08:51.445
cmpy0wfez01cixslul9h8gfg3	cmph1e9730021dxqtmx1s3wnq	cmpy0w99n0002xslupmelcajf	TOUS	2026-06-03 12:08:51.467	2026-06-03 12:08:51.467
cmpy0wff301ckxsluyjnlhwm9	cmph1e9730021dxqtmx1s3wnq	cmpy0w99w0003xsluoyd1kgfo	TOUS	2026-06-03 12:08:51.471	2026-06-03 12:08:51.471
cmpy0wff701cmxslujx5a2pc6	cmph1e9730021dxqtmx1s3wnq	cmpy0w9a20004xsluaejg3vsn	TOUS	2026-06-03 12:08:51.475	2026-06-03 12:08:51.475
cmpy0wffb01coxslutozttvbg	cmph1e9730021dxqtmx1s3wnq	cmpy0w9a90005xslug1pf2oxb	TOUS	2026-06-03 12:08:51.479	2026-06-03 12:08:51.479
cmpy0wffi01cqxslu8195n97k	cmph1e9730021dxqtmx1s3wnq	cmpy0w9ak0006xsluwokhuak0	TOUS	2026-06-03 12:08:51.486	2026-06-03 12:08:51.486
cmpy0wffq01csxslu1pjt81y8	cmph1e9730021dxqtmx1s3wnq	cmpy0w9at0007xslu5xv4ow0o	TOUS	2026-06-03 12:08:51.494	2026-06-03 12:08:51.494
cmpy0wfg201cuxslugpcxtz9k	cmph1e9730021dxqtmx1s3wnq	cmpy0w9ay0008xsluv3m502fd	TOUS	2026-06-03 12:08:51.506	2026-06-03 12:08:51.506
cmpy0wfg701cwxslu28lhyqb6	cmph1e9730021dxqtmx1s3wnq	cmpy0w9cl0009xslua7amxxwn	TOUS	2026-06-03 12:08:51.511	2026-06-03 12:08:51.511
cmpy0wfgd01cyxsluzgmnboxy	cmph1e9730021dxqtmx1s3wnq	cmpy0w9cu000axsluk5c0v237	TOUS	2026-06-03 12:08:51.517	2026-06-03 12:08:51.517
cmpy0wfgi01d0xslu1yw2im8i	cmph1e9730021dxqtmx1s3wnq	cmpy0w9dc000bxsluycw8yl5s	TOUS	2026-06-03 12:08:51.522	2026-06-03 12:08:51.522
cmpy0wfgn01d2xslupl05ij6b	cmph1e9730021dxqtmx1s3wnq	cmpy0w9dj000cxsluzph3nkz6	TOUS	2026-06-03 12:08:51.527	2026-06-03 12:08:51.527
cmpy0wfgu01d4xsluse3i1cds	cmph1e9730021dxqtmx1s3wnq	cmpy0w9dn000dxslunlq0u46r	TOUS	2026-06-03 12:08:51.534	2026-06-03 12:08:51.534
cmpy0wfh001d6xslu3bfycyd0	cmph1e9730021dxqtmx1s3wnq	cmpy0w9ds000exslucpw8fql3	TOUS	2026-06-03 12:08:51.541	2026-06-03 12:08:51.541
cmpy0wfh501d8xsluwv8zp5o8	cmph1e9730021dxqtmx1s3wnq	cmpy0w9dx000fxsluvn7gmlzr	TOUS	2026-06-03 12:08:51.545	2026-06-03 12:08:51.545
cmpy0wfhb01daxsluzt9i0m48	cmph1e9730021dxqtmx1s3wnq	cmpy0w9e9000gxslust4jrf38	TOUS	2026-06-03 12:08:51.552	2026-06-03 12:08:51.552
cmpy0wfhh01dcxsluoiiu3bcw	cmph1e9730021dxqtmx1s3wnq	cmpy0w9el000hxsluo12avlw6	TOUS	2026-06-03 12:08:51.557	2026-06-03 12:08:51.557
cmpy0wfhn01dexslujugik2cm	cmph1e9730021dxqtmx1s3wnq	cmpy0w9eq000ixslugwzmlcbd	TOUS	2026-06-03 12:08:51.563	2026-06-03 12:08:51.563
cmpy0wfhq01dgxsluysztz1c4	cmph1e9730021dxqtmx1s3wnq	cmpy0w9ev000jxsluipqmdj1j	TOUS	2026-06-03 12:08:51.567	2026-06-03 12:08:51.567
cmpy0wfhv01dixslu5yltklll	cmph1e9730021dxqtmx1s3wnq	cmpy0w9f0000kxslup24xi1tw	TOUS	2026-06-03 12:08:51.572	2026-06-03 12:08:51.572
cmpy0wfi101dkxslui6zgegxu	cmph1e9730021dxqtmx1s3wnq	cmpy0w9f8000lxslutq5e2dzi	TOUS	2026-06-03 12:08:51.577	2026-06-03 12:08:51.577
cmpy0wfi701dmxslufz9sekle	cmph1e9730021dxqtmx1s3wnq	cmpy0w9fe000mxslu9ryxhepx	TOUS	2026-06-03 12:08:51.583	2026-06-03 12:08:51.583
cmpy0wfie01doxsluxhivt83b	cmph1e9730021dxqtmx1s3wnq	cmpy0w9fn000nxsluhsgamgad	TOUS	2026-06-03 12:08:51.591	2026-06-03 12:08:51.591
cmpy0wfij01dqxslud83sl48l	cmph1e9730021dxqtmx1s3wnq	cmpy0w9fw000oxslu1089s6mq	TOUS	2026-06-03 12:08:51.595	2026-06-03 12:08:51.595
cmpy0wfit01dsxsluzeo19ys1	cmph1e9730021dxqtmx1s3wnq	cmpy0w9g5000pxsluudo8fmb0	TOUS	2026-06-03 12:08:51.605	2026-06-03 12:08:51.605
cmpy0wfj101duxsluy0411wfr	cmph1e9730021dxqtmx1s3wnq	cmpy0w9gd000qxsluujsoynlw	TOUS	2026-06-03 12:08:51.613	2026-06-03 12:08:51.613
cmpy0wfj501dwxslukyl49qyt	cmph1e9730021dxqtmx1s3wnq	cmpy0w9gj000rxslux8c25h4g	TOUS	2026-06-03 12:08:51.617	2026-06-03 12:08:51.617
cmpy0wfj801dyxslutae7mw74	cmph1e9730021dxqtmx1s3wnq	cmpy0w9gn000sxsluncommzp5	TOUS	2026-06-03 12:08:51.621	2026-06-03 12:08:51.621
cmpy0wfje01e0xsluvli8isyw	cmph1e9730021dxqtmx1s3wnq	cmpy0w9gw000txslu8ud5lt6v	TOUS	2026-06-03 12:08:51.626	2026-06-03 12:08:51.626
cmpy0wfjo01e2xslua8mrho94	cmph1e9730021dxqtmx1s3wnq	cmpy0w9h6000uxsluj4nfsp30	TOUS	2026-06-03 12:08:51.637	2026-06-03 12:08:51.637
cmpy0wfjy01e4xslug7tzdwac	cmph1e9730021dxqtmx1s3wnq	cmpy0w9hd000vxslulgrey7d6	TOUS	2026-06-03 12:08:51.646	2026-06-03 12:08:51.646
cmpy0wfk401e6xsluy4zp8fzw	cmph1e9730021dxqtmx1s3wnq	cmpy0w9hk000wxsluk03834tp	TOUS	2026-06-03 12:08:51.652	2026-06-03 12:08:51.652
cmpy0wfk801e8xslugvz7jltm	cmph1e9730021dxqtmx1s3wnq	cmpy0w9jz0019xsluivf0qqk2	TOUS	2026-06-03 12:08:51.657	2026-06-03 12:08:51.657
cmpy0wfkd01eaxsluo7331vpz	cmph1e9730021dxqtmx1s3wnq	cmpy0w9ke001axslu3wh6gw5s	TOUS	2026-06-03 12:08:51.661	2026-06-03 12:08:51.661
cmpy0wfkh01ecxsluyvn06ot8	cmph1e9730021dxqtmx1s3wnq	cmpy0w9kq001bxsluqbi0s113	TOUS	2026-06-03 12:08:51.666	2026-06-03 12:08:51.666
cmpy0wfko01eexslutc9w4txx	cmph1e9730021dxqtmx1s3wnq	cmpy0w9ky001cxsluroone6lj	TOUS	2026-06-03 12:08:51.673	2026-06-03 12:08:51.673
cmpy0wfkt01egxslu0zinywgg	cmph1e9730021dxqtmx1s3wnq	cmpy0w9l5001dxslu0jpruskv	TOUS	2026-06-03 12:08:51.678	2026-06-03 12:08:51.678
cmpy0wfkz01eixslu8af1ya0h	cmph1e9730021dxqtmx1s3wnq	cmpy0w9li001exslulluylelv	TOUS	2026-06-03 12:08:51.683	2026-06-03 12:08:51.683
cmpy0wfl801ekxslub3qlcs6g	cmph1e9730021dxqtmx1s3wnq	cmpy0w9lo001fxslu3y4wt5oe	TOUS	2026-06-03 12:08:51.693	2026-06-03 12:08:51.693
cmpy0wfll01emxslu6d6id1om	cmph1e9730021dxqtmx1s3wnq	cmpy0w9hq000xxslua7c8egn7	TOUS	2026-06-03 12:08:51.706	2026-06-03 12:08:51.706
cmpy0wflu01eoxslubk76rzlx	cmph1e9730021dxqtmx1s3wnq	cmpy0w9hw000yxslu2we7l749	TOUS	2026-06-03 12:08:51.714	2026-06-03 12:08:51.714
cmpy0wfm101eqxslurz2j4prc	cmph1e9730021dxqtmx1s3wnq	cmpy0w9hz000zxsluqmancxqb	TOUS	2026-06-03 12:08:51.721	2026-06-03 12:08:51.721
cmpy0wfm501esxsluawp9glsi	cmph1e9730021dxqtmx1s3wnq	cmpy0w9if0010xsluzw43ozf3	TOUS	2026-06-03 12:08:51.725	2026-06-03 12:08:51.725
cmpy0wfm801euxsluiwse90to	cmph1e9730021dxqtmx1s3wnq	cmpy0w9im0011xslui9fcgqcc	TOUS	2026-06-03 12:08:51.729	2026-06-03 12:08:51.729
cmpy0wfme01ewxslug5a4earz	cmph1e9730021dxqtmx1s3wnq	cmpy0w9is0012xslugg62a0uh	TOUS	2026-06-03 12:08:51.734	2026-06-03 12:08:51.734
cmpy0wfml01eyxslunm382hw6	cmph1e9730021dxqtmx1s3wnq	cmpy0w9ix0013xsluza8mo7ro	TOUS	2026-06-03 12:08:51.742	2026-06-03 12:08:51.742
cmpy0wfmy01f0xslup55g2qf2	cmph1e9730021dxqtmx1s3wnq	cmpy0w9j30014xslud4zaynnv	TOUS	2026-06-03 12:08:51.755	2026-06-03 12:08:51.755
cmpy0wfn401f2xslux70g6oh6	cmph1e9730021dxqtmx1s3wnq	cmpy0w9j80015xslu78yxtixm	TOUS	2026-06-03 12:08:51.76	2026-06-03 12:08:51.76
cmpy0wfn901f4xslunmi6zjqm	cmph1e9730021dxqtmx1s3wnq	cmpy0w9jj0016xsluz2chw1st	TOUS	2026-06-03 12:08:51.765	2026-06-03 12:08:51.765
cmpy0wfnc01f6xslunyn7v6jc	cmph1e9730021dxqtmx1s3wnq	cmpy0w9jp0017xslur7qcqyxv	TOUS	2026-06-03 12:08:51.769	2026-06-03 12:08:51.769
cmpy0wfnj01f8xslu55rq3w1u	cmph1e9730021dxqtmx1s3wnq	cmpy0w9ju0018xslu0bq2l65n	TOUS	2026-06-03 12:08:51.776	2026-06-03 12:08:51.776
cmpy0wfnr01faxslup24iof3e	cmph1e9730021dxqtmx1s3wnq	cmpy0w9lu001gxslupddk8lkc	TOUS	2026-06-03 12:08:51.783	2026-06-03 12:08:51.783
cmpy0wfo101fcxsluekpwj02s	cmph1e9730021dxqtmx1s3wnq	cmpy0w9m0001hxslu8qmz20ff	TOUS	2026-06-03 12:08:51.793	2026-06-03 12:08:51.793
cmpy0wfo701fexsluq44fszc9	cmph1e9730021dxqtmx1s3wnq	cmpy0w9m7001ixsluuzoeih31	TOUS	2026-06-03 12:08:51.799	2026-06-03 12:08:51.799
cmpy0wfob01fgxsluezuwmyuj	cmph1e9730021dxqtmx1s3wnq	cmpy0w9mr001jxslurh31rbcc	TOUS	2026-06-03 12:08:51.803	2026-06-03 12:08:51.803
cmpy0wfoe01fixslunu8twfgp	cmph1e9730021dxqtmx1s3wnq	cmpy0w9n5001kxsluxge1ggzv	TOUS	2026-06-03 12:08:51.807	2026-06-03 12:08:51.807
cmpy0wfok01fkxslut57tj9ya	cmph1e9730021dxqtmx1s3wnq	cmpy0w9nb001lxslukwj1ym04	TOUS	2026-06-03 12:08:51.812	2026-06-03 12:08:51.812
cmpy0wfoq01fmxslux6mqfyif	cmph1e9730021dxqtmx1s3wnq	cmpy0w9nj001mxslu4i6t7e6h	TOUS	2026-06-03 12:08:51.819	2026-06-03 12:08:51.819
cmpy0wfoy01foxsluloiym5dk	cmph1e9730021dxqtmx1s3wnq	cmpy0w9nq001nxslu7ntdepr4	TOUS	2026-06-03 12:08:51.826	2026-06-03 12:08:51.826
cmpy0wfpa01fqxslunzyaojsi	cmph1e9730021dxqtmx1s3wnq	cmpy0w9ny001oxsluy7y1cdfp	TOUS	2026-06-03 12:08:51.839	2026-06-03 12:08:51.839
cmpy0wfpf01fsxsluzm1pzx90	cmph1e9730021dxqtmx1s3wnq	cmpy0w9o6001pxslu3k082m7c	TOUS	2026-06-03 12:08:51.843	2026-06-03 12:08:51.843
cmpy0wfpw01fuxslum2mpguvy	cmph1e99f002adxqtvh7rgbxv	cmpy0w99n0002xslupmelcajf	TOUS	2026-06-03 12:08:51.86	2026-06-03 12:08:51.86
cmpy0wfq601fwxsluxr360h67	cmph1e99f002adxqtvh7rgbxv	cmpy0w99w0003xsluoyd1kgfo	TOUS	2026-06-03 12:08:51.871	2026-06-03 12:08:51.871
cmpy0wfqd01fyxsluaplyxshs	cmph1e99f002adxqtvh7rgbxv	cmpy0w9a20004xsluaejg3vsn	TOUS	2026-06-03 12:08:51.877	2026-06-03 12:08:51.877
cmpy0wfqj01g0xslun6pamepe	cmph1e99f002adxqtvh7rgbxv	cmpy0w9a90005xslug1pf2oxb	TOUS	2026-06-03 12:08:51.883	2026-06-03 12:08:51.883
cmpy0wfqo01g2xslubnjn0fqc	cmph1e99f002adxqtvh7rgbxv	cmpy0w9ak0006xsluwokhuak0	TOUS	2026-06-03 12:08:51.889	2026-06-03 12:08:51.889
cmpy0wfqt01g4xsluhfz93150	cmph1e99f002adxqtvh7rgbxv	cmpy0w9at0007xslu5xv4ow0o	TOUS	2026-06-03 12:08:51.894	2026-06-03 12:08:51.894
cmpy0wfqz01g6xslu2m9za698	cmph1e99f002adxqtvh7rgbxv	cmpy0w9ay0008xsluv3m502fd	TOUS	2026-06-03 12:08:51.899	2026-06-03 12:08:51.899
cmpy0wfr501g8xslun2orxohq	cmph1e99f002adxqtvh7rgbxv	cmpy0w9cl0009xslua7amxxwn	TOUS	2026-06-03 12:08:51.906	2026-06-03 12:08:51.906
cmpy0wfrd01gaxsluufqtunwe	cmph1e99f002adxqtvh7rgbxv	cmpy0w9cu000axsluk5c0v237	TOUS	2026-06-03 12:08:51.913	2026-06-03 12:08:51.913
cmpy0wfrk01gcxslucaub67cf	cmph1e99f002adxqtvh7rgbxv	cmpy0w9dc000bxsluycw8yl5s	TOUS	2026-06-03 12:08:51.92	2026-06-03 12:08:51.92
cmpy0wfrr01gexslufekhb249	cmph1e99f002adxqtvh7rgbxv	cmpy0w9dj000cxsluzph3nkz6	TOUS	2026-06-03 12:08:51.927	2026-06-03 12:08:51.927
cmpy0wfry01ggxsluxszxyn7m	cmph1e99f002adxqtvh7rgbxv	cmpy0w9dn000dxslunlq0u46r	TOUS	2026-06-03 12:08:51.934	2026-06-03 12:08:51.934
cmpy0wfs301gixsluhubfk3na	cmph1e99f002adxqtvh7rgbxv	cmpy0w9ds000exslucpw8fql3	TOUS	2026-06-03 12:08:51.939	2026-06-03 12:08:51.939
cmpy0wfs901gkxsluoh6zsdp2	cmph1e99f002adxqtvh7rgbxv	cmpy0w9dx000fxsluvn7gmlzr	TOUS	2026-06-03 12:08:51.946	2026-06-03 12:08:51.946
cmpy0wfsh01gmxslujofgewbo	cmph1e99f002adxqtvh7rgbxv	cmpy0w9e9000gxslust4jrf38	TOUS	2026-06-03 12:08:51.953	2026-06-03 12:08:51.953
cmpy0wfsp01goxsluueaw84i7	cmph1e99f002adxqtvh7rgbxv	cmpy0w9el000hxsluo12avlw6	TOUS	2026-06-03 12:08:51.961	2026-06-03 12:08:51.961
cmpy0wfst01gqxslu9ehamjvb	cmph1e99f002adxqtvh7rgbxv	cmpy0w9eq000ixslugwzmlcbd	TOUS	2026-06-03 12:08:51.965	2026-06-03 12:08:51.965
cmpy0wfsx01gsxsludfchxonr	cmph1e99f002adxqtvh7rgbxv	cmpy0w9ev000jxsluipqmdj1j	TOUS	2026-06-03 12:08:51.969	2026-06-03 12:08:51.969
cmpy0wfte01guxslupv56quhz	cmph1e99f002adxqtvh7rgbxv	cmpy0w9f0000kxslup24xi1tw	TOUS	2026-06-03 12:08:51.986	2026-06-03 12:08:51.986
cmpy0wftl01gwxslugj0ne2oi	cmph1e99f002adxqtvh7rgbxv	cmpy0w9f8000lxslutq5e2dzi	TOUS	2026-06-03 12:08:51.993	2026-06-03 12:08:51.993
cmpy0wfto01gyxslu28mbu033	cmph1e99f002adxqtvh7rgbxv	cmpy0w9fe000mxslu9ryxhepx	TOUS	2026-06-03 12:08:51.997	2026-06-03 12:08:51.997
cmpy0wfts01h0xsluj1vjwq0r	cmph1e99f002adxqtvh7rgbxv	cmpy0w9fn000nxsluhsgamgad	TOUS	2026-06-03 12:08:52.001	2026-06-03 12:08:52.001
cmpy0wfu001h2xsluq2strseo	cmph1e99f002adxqtvh7rgbxv	cmpy0w9fw000oxslu1089s6mq	TOUS	2026-06-03 12:08:52.008	2026-06-03 12:08:52.008
cmpy0wfu901h4xslummy4l5mi	cmph1e99f002adxqtvh7rgbxv	cmpy0w9g5000pxsluudo8fmb0	TOUS	2026-06-03 12:08:52.018	2026-06-03 12:08:52.018
cmpy0wfuh01h6xsluamwz5nn7	cmph1e99f002adxqtvh7rgbxv	cmpy0w9gd000qxsluujsoynlw	TOUS	2026-06-03 12:08:52.026	2026-06-03 12:08:52.026
cmpy0wfur01h8xsluakkd3n88	cmph1e99f002adxqtvh7rgbxv	cmpy0w9gj000rxslux8c25h4g	TOUS	2026-06-03 12:08:52.035	2026-06-03 12:08:52.035
cmpy0wfuy01haxslu03rinu2a	cmph1e99f002adxqtvh7rgbxv	cmpy0w9gn000sxsluncommzp5	TOUS	2026-06-03 12:08:52.042	2026-06-03 12:08:52.042
cmpy0wfv301hcxslu4221hhz1	cmph1e99f002adxqtvh7rgbxv	cmpy0w9gw000txslu8ud5lt6v	TOUS	2026-06-03 12:08:52.047	2026-06-03 12:08:52.047
cmpy0wfv701hexsluaz19l8fr	cmph1e99f002adxqtvh7rgbxv	cmpy0w9h6000uxsluj4nfsp30	TOUS	2026-06-03 12:08:52.052	2026-06-03 12:08:52.052
cmpy0wfvd01hgxslusjr90497	cmph1e99f002adxqtvh7rgbxv	cmpy0w9hd000vxslulgrey7d6	TOUS	2026-06-03 12:08:52.057	2026-06-03 12:08:52.057
cmpy0wfvl01hixsluwkzadjej	cmph1e99f002adxqtvh7rgbxv	cmpy0w9hk000wxsluk03834tp	TOUS	2026-06-03 12:08:52.065	2026-06-03 12:08:52.065
cmpy0wfvp01hkxslurj93ahyx	cmph1e99f002adxqtvh7rgbxv	cmpy0w9jz0019xsluivf0qqk2	TOUS	2026-06-03 12:08:52.069	2026-06-03 12:08:52.069
cmpy0wfvt01hmxsluuxbvm9af	cmph1e99f002adxqtvh7rgbxv	cmpy0w9ke001axslu3wh6gw5s	TOUS	2026-06-03 12:08:52.073	2026-06-03 12:08:52.073
cmpy0wfvw01hoxslu7m1hvjvj	cmph1e99f002adxqtvh7rgbxv	cmpy0w9kq001bxsluqbi0s113	TOUS	2026-06-03 12:08:52.077	2026-06-03 12:08:52.077
cmpy0wfw201hqxslupe25cdox	cmph1e99f002adxqtvh7rgbxv	cmpy0w9ky001cxsluroone6lj	TOUS	2026-06-03 12:08:52.082	2026-06-03 12:08:52.082
cmpy0wfwa01hsxsluky4kpkrb	cmph1e99f002adxqtvh7rgbxv	cmpy0w9l5001dxslu0jpruskv	TOUS	2026-06-03 12:08:52.09	2026-06-03 12:08:52.09
cmpy0wfwj01huxsluhn8end4k	cmph1e99f002adxqtvh7rgbxv	cmpy0w9li001exslulluylelv	TOUS	2026-06-03 12:08:52.099	2026-06-03 12:08:52.099
cmpy0wfwt01hwxsluhqu6c1fh	cmph1e99f002adxqtvh7rgbxv	cmpy0w9lo001fxslu3y4wt5oe	TOUS	2026-06-03 12:08:52.11	2026-06-03 12:08:52.11
cmpy0wfwz01hyxslu86dyr98v	cmph1e99f002adxqtvh7rgbxv	cmpy0w9hq000xxslua7c8egn7	TOUS	2026-06-03 12:08:52.115	2026-06-03 12:08:52.115
cmpy0wfx501i0xslum5xd5a00	cmph1e99f002adxqtvh7rgbxv	cmpy0w9hw000yxslu2we7l749	TOUS	2026-06-03 12:08:52.121	2026-06-03 12:08:52.121
cmpy0wfx901i2xsluqbu2ijpq	cmph1e99f002adxqtvh7rgbxv	cmpy0w9hz000zxsluqmancxqb	TOUS	2026-06-03 12:08:52.125	2026-06-03 12:08:52.125
cmpy0wfxc01i4xsluhmvrcg9x	cmph1e99f002adxqtvh7rgbxv	cmpy0w9if0010xsluzw43ozf3	TOUS	2026-06-03 12:08:52.129	2026-06-03 12:08:52.129
cmpy0wfxk01i6xsluyk5t8ua1	cmph1e99f002adxqtvh7rgbxv	cmpy0w9im0011xslui9fcgqcc	TOUS	2026-06-03 12:08:52.136	2026-06-03 12:08:52.136
cmpy0wg3p01jwxsluvmqaxaj3	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9dx000fxsluvn7gmlzr	TOUS	2026-06-03 12:08:52.357	2026-06-03 12:08:52.357
cmpy0wg3t01jyxslud43olzgx	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9e9000gxslust4jrf38	TOUS	2026-06-03 12:08:52.361	2026-06-03 12:08:52.361
cmpy0wg4401k0xslupyal5gg7	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9el000hxsluo12avlw6	TOUS	2026-06-03 12:08:52.372	2026-06-03 12:08:52.372
cmpy0wg4a01k2xslu5kr1fq1z	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9eq000ixslugwzmlcbd	TOUS	2026-06-03 12:08:52.378	2026-06-03 12:08:52.378
cmpy0wg4m01k4xslu1xhjpsc1	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9ev000jxsluipqmdj1j	TOUS	2026-06-03 12:08:52.39	2026-06-03 12:08:52.39
cmpy0wg4x01k6xslu1nd3p53z	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9f0000kxslup24xi1tw	TOUS	2026-06-03 12:08:52.402	2026-06-03 12:08:52.402
cmpy0wg5301k8xsluok8rudf3	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9f8000lxslutq5e2dzi	TOUS	2026-06-03 12:08:52.407	2026-06-03 12:08:52.407
cmpy0wg5601kaxslu5w6pxp9y	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9fe000mxslu9ryxhepx	TOUS	2026-06-03 12:08:52.411	2026-06-03 12:08:52.411
cmpy0wg5b01kcxslu2h9q1pjm	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9fn000nxsluhsgamgad	TOUS	2026-06-03 12:08:52.415	2026-06-03 12:08:52.415
cmpy0wg5h01kexslu7qe990jl	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9fw000oxslu1089s6mq	TOUS	2026-06-03 12:08:52.421	2026-06-03 12:08:52.421
cmpy0wg5o01kgxsluwwa650z7	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9g5000pxsluudo8fmb0	TOUS	2026-06-03 12:08:52.428	2026-06-03 12:08:52.428
cmpy0wg5x01kixslujef4hdqg	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9gd000qxsluujsoynlw	TOUS	2026-06-03 12:08:52.437	2026-06-03 12:08:52.437
cmpy0wg6101kkxslusrzah01m	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9gj000rxslux8c25h4g	TOUS	2026-06-03 12:08:52.441	2026-06-03 12:08:52.441
cmpy0wg6401kmxslucutp6iyg	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9gn000sxsluncommzp5	TOUS	2026-06-03 12:08:52.445	2026-06-03 12:08:52.445
cmpy0wfyv01ioxsluvrmontk1	cmph1e99f002adxqtvh7rgbxv	cmpy0w9m0001hxslu8qmz20ff	TOUS	2026-06-03 12:08:52.183	2026-06-03 12:08:52.183
cmpy0wfz301iqxslul3es2qum	cmph1e99f002adxqtvh7rgbxv	cmpy0w9m7001ixsluuzoeih31	TOUS	2026-06-03 12:08:52.192	2026-06-03 12:08:52.192
cmpy0wfzd01isxslupf686x6m	cmph1e99f002adxqtvh7rgbxv	cmpy0w9mr001jxslurh31rbcc	TOUS	2026-06-03 12:08:52.201	2026-06-03 12:08:52.201
cmpy0wfzl01iuxslut56xketk	cmph1e99f002adxqtvh7rgbxv	cmpy0w9n5001kxsluxge1ggzv	TOUS	2026-06-03 12:08:52.209	2026-06-03 12:08:52.209
cmpy0wfzq01iwxslu9c6iml1y	cmph1e99f002adxqtvh7rgbxv	cmpy0w9nb001lxslukwj1ym04	TOUS	2026-06-03 12:08:52.214	2026-06-03 12:08:52.214
cmpy0wfzu01iyxslu54pzikp2	cmph1e99f002adxqtvh7rgbxv	cmpy0w9nj001mxslu4i6t7e6h	TOUS	2026-06-03 12:08:52.219	2026-06-03 12:08:52.219
cmpy0wg0001j0xsluc79g8mhy	cmph1e99f002adxqtvh7rgbxv	cmpy0w9nq001nxslu7ntdepr4	TOUS	2026-06-03 12:08:52.224	2026-06-03 12:08:52.224
cmpy0wg0701j2xslu5vw8w5dx	cmph1e99f002adxqtvh7rgbxv	cmpy0w9ny001oxsluy7y1cdfp	TOUS	2026-06-03 12:08:52.232	2026-06-03 12:08:52.232
cmpy0wg0f01j4xslutz3m8j18	cmph1e99f002adxqtvh7rgbxv	cmpy0w9o6001pxslu3k082m7c	TOUS	2026-06-03 12:08:52.24	2026-06-03 12:08:52.24
cmpy0wg0s01j6xsluzedodqm9	cmph1e9an002sdxqt5kc5xeyy	cmpy0w99n0002xslupmelcajf	TOUS	2026-06-03 12:08:52.253	2026-06-03 12:08:52.253
cmpy0wg0y01j8xslu2qy5j80k	cmph1e9an002sdxqt5kc5xeyy	cmpy0w99w0003xsluoyd1kgfo	TOUS	2026-06-03 12:08:52.259	2026-06-03 12:08:52.259
cmpy0wg1601jaxslu3deomhvj	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9a20004xsluaejg3vsn	TOUS	2026-06-03 12:08:52.266	2026-06-03 12:08:52.266
cmpy0wg1d01jcxsludm62zy2i	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9a90005xslug1pf2oxb	TOUS	2026-06-03 12:08:52.274	2026-06-03 12:08:52.274
cmpy0wg1j01jexsluqsby227w	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9ak0006xsluwokhuak0	TOUS	2026-06-03 12:08:52.28	2026-06-03 12:08:52.28
cmpy0wg1s01jgxslu2v78atgr	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9at0007xslu5xv4ow0o	TOUS	2026-06-03 12:08:52.288	2026-06-03 12:08:52.288
cmpy0wg2001jixsluk8k76bdv	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9ay0008xsluv3m502fd	TOUS	2026-06-03 12:08:52.296	2026-06-03 12:08:52.296
cmpy0wg2d01jkxsluv9jra9hz	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9cl0009xslua7amxxwn	TOUS	2026-06-03 12:08:52.309	2026-06-03 12:08:52.309
cmpy0wg2p01jmxsluhiarn39i	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9cu000axsluk5c0v237	TOUS	2026-06-03 12:08:52.322	2026-06-03 12:08:52.322
cmpy0wg2u01joxsluiclynk85	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9dc000bxsluycw8yl5s	TOUS	2026-06-03 12:08:52.327	2026-06-03 12:08:52.327
cmpy0wg2z01jqxsluhjhest6j	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9dj000cxsluzph3nkz6	TOUS	2026-06-03 12:08:52.332	2026-06-03 12:08:52.332
cmpy0wg3a01jsxslu7udlwpye	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9dn000dxslunlq0u46r	TOUS	2026-06-03 12:08:52.342	2026-06-03 12:08:52.342
cmpy0wg3k01juxsluhh4adl8y	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9ds000exslucpw8fql3	TOUS	2026-06-03 12:08:52.352	2026-06-03 12:08:52.352
cmpy0wg9m01loxslunq9q1yhe	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9j30014xslud4zaynnv	TOUS	2026-06-03 12:08:52.57	2026-06-03 12:08:52.57
cmpy0wg9r01lqxsluwbs7azr0	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9j80015xslu78yxtixm	TOUS	2026-06-03 12:08:52.575	2026-06-03 12:08:52.575
cmpy0wg9x01lsxsluan7l1h34	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9jj0016xsluz2chw1st	TOUS	2026-06-03 12:08:52.581	2026-06-03 12:08:52.581
cmpy0wga501luxsluh4phchg4	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9jp0017xslur7qcqyxv	TOUS	2026-06-03 12:08:52.589	2026-06-03 12:08:52.589
cmpy0wgae01lwxslunebri4om	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9ju0018xslu0bq2l65n	TOUS	2026-06-03 12:08:52.598	2026-06-03 12:08:52.598
cmpy0wgam01lyxsluv57xgiu1	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9lu001gxslupddk8lkc	TOUS	2026-06-03 12:08:52.607	2026-06-03 12:08:52.607
cmpy0wgau01m0xslunhbgi6v2	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9m0001hxslu8qmz20ff	TOUS	2026-06-03 12:08:52.614	2026-06-03 12:08:52.614
cmpy0wgaz01m2xslueecfb1xf	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9m7001ixsluuzoeih31	TOUS	2026-06-03 12:08:52.619	2026-06-03 12:08:52.619
cmpy0wgb401m4xslud6kls2yj	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9mr001jxslurh31rbcc	TOUS	2026-06-03 12:08:52.624	2026-06-03 12:08:52.624
cmpy0wgba01m6xslukteawtma	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9n5001kxsluxge1ggzv	TOUS	2026-06-03 12:08:52.63	2026-06-03 12:08:52.63
cmpy0wgbh01m8xslu6nvpmpb7	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9nb001lxslukwj1ym04	TOUS	2026-06-03 12:08:52.637	2026-06-03 12:08:52.637
cmpy0wgbn01maxslu0fpgkure	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9nj001mxslu4i6t7e6h	TOUS	2026-06-03 12:08:52.643	2026-06-03 12:08:52.643
cmpy0wgbs01mcxslu6ht90jls	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9nq001nxslu7ntdepr4	TOUS	2026-06-03 12:08:52.649	2026-06-03 12:08:52.649
cmpy0wgc501mexslussalqf60	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9ny001oxsluy7y1cdfp	TOUS	2026-06-03 12:08:52.661	2026-06-03 12:08:52.661
cmpy0wgcd01mgxsluhshi7g2b	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9o6001pxslu3k082m7c	TOUS	2026-06-03 12:08:52.669	2026-06-03 12:08:52.669
cmpy0wgcp01mixslumdzlva9w	cmph1e9a1002kdxqtcwjp60px	cmpy0w99n0002xslupmelcajf	TOUS	2026-06-03 12:08:52.681	2026-06-03 12:08:52.681
cmpy0wgcw01mkxslun987pdh9	cmph1e9a1002kdxqtcwjp60px	cmpy0w99w0003xsluoyd1kgfo	TOUS	2026-06-03 12:08:52.688	2026-06-03 12:08:52.688
cmpy0wgd301mmxsluy5kgiojl	cmph1e9a1002kdxqtcwjp60px	cmpy0w9a20004xsluaejg3vsn	TOUS	2026-06-03 12:08:52.695	2026-06-03 12:08:52.695
cmpy0wgdb01moxslu2gvljgf5	cmph1e9a1002kdxqtcwjp60px	cmpy0w9a90005xslug1pf2oxb	TOUS	2026-06-03 12:08:52.703	2026-06-03 12:08:52.703
cmpy0wgdf01mqxsluf8j186do	cmph1e9a1002kdxqtcwjp60px	cmpy0w9ak0006xsluwokhuak0	TOUS	2026-06-03 12:08:52.707	2026-06-03 12:08:52.707
cmpy0wgdq01msxslu4wptkbmj	cmph1e9a1002kdxqtcwjp60px	cmpy0w9at0007xslu5xv4ow0o	TOUS	2026-06-03 12:08:52.718	2026-06-03 12:08:52.718
cmpy0wgdy01muxsluynos60ad	cmph1e9a1002kdxqtcwjp60px	cmpy0w9ay0008xsluv3m502fd	TOUS	2026-06-03 12:08:52.726	2026-06-03 12:08:52.726
cmpy0wge301mwxsluhko1v205	cmph1e9a1002kdxqtcwjp60px	cmpy0w9cl0009xslua7amxxwn	TOUS	2026-06-03 12:08:52.731	2026-06-03 12:08:52.731
cmpy0wgea01myxslu7oig3czt	cmph1e9a1002kdxqtcwjp60px	cmpy0w9cu000axsluk5c0v237	TOUS	2026-06-03 12:08:52.738	2026-06-03 12:08:52.738
cmpy0wgee01n0xsluruicizmm	cmph1e9a1002kdxqtcwjp60px	cmpy0w9dc000bxsluycw8yl5s	TOUS	2026-06-03 12:08:52.743	2026-06-03 12:08:52.743
cmpy0wgei01n2xsluy4ux1b82	cmph1e9a1002kdxqtcwjp60px	cmpy0w9dj000cxsluzph3nkz6	TOUS	2026-06-03 12:08:52.747	2026-06-03 12:08:52.747
cmpy0wgeq01n4xslu8753dn54	cmph1e9a1002kdxqtcwjp60px	cmpy0w9dn000dxslunlq0u46r	TOUS	2026-06-03 12:08:52.754	2026-06-03 12:08:52.754
cmpy0wgew01n6xslur4awd245	cmph1e9a1002kdxqtcwjp60px	cmpy0w9ds000exslucpw8fql3	TOUS	2026-06-03 12:08:52.76	2026-06-03 12:08:52.76
cmpy0wgf201n8xsluiy3jezl8	cmph1e9a1002kdxqtcwjp60px	cmpy0w9dx000fxsluvn7gmlzr	TOUS	2026-06-03 12:08:52.766	2026-06-03 12:08:52.766
cmpy0wgf801naxsludbboov5x	cmph1e9a1002kdxqtcwjp60px	cmpy0w9e9000gxslust4jrf38	TOUS	2026-06-03 12:08:52.773	2026-06-03 12:08:52.773
cmpy0wgfe01ncxsluo64cmepj	cmph1e9a1002kdxqtcwjp60px	cmpy0w9el000hxsluo12avlw6	TOUS	2026-06-03 12:08:52.778	2026-06-03 12:08:52.778
cmpy0wgfk01nexslur9oz3qww	cmph1e9a1002kdxqtcwjp60px	cmpy0w9eq000ixslugwzmlcbd	TOUS	2026-06-03 12:08:52.784	2026-06-03 12:08:52.784
cmpy0wgfx01ngxsluxipg8fbc	cmph1e9a1002kdxqtcwjp60px	cmpy0w9ev000jxsluipqmdj1j	TOUS	2026-06-03 12:08:52.797	2026-06-03 12:08:52.797
cmpy0wgg601nixsludxecue0y	cmph1e9a1002kdxqtcwjp60px	cmpy0w9f0000kxslup24xi1tw	TOUS	2026-06-03 12:08:52.806	2026-06-03 12:08:52.806
cmpy0wggb01nkxslux35xn2ol	cmph1e9a1002kdxqtcwjp60px	cmpy0w9f8000lxslutq5e2dzi	TOUS	2026-06-03 12:08:52.811	2026-06-03 12:08:52.811
cmpy0wggf01nmxsluad7xx2ad	cmph1e9a1002kdxqtcwjp60px	cmpy0w9fe000mxslu9ryxhepx	TOUS	2026-06-03 12:08:52.815	2026-06-03 12:08:52.815
cmpy0wggl01noxsluujxpirq5	cmph1e9a1002kdxqtcwjp60px	cmpy0w9fn000nxsluhsgamgad	TOUS	2026-06-03 12:08:52.821	2026-06-03 12:08:52.821
cmpy0wggv01nqxslue0xwvtqr	cmph1e9a1002kdxqtcwjp60px	cmpy0w9fw000oxslu1089s6mq	TOUS	2026-06-03 12:08:52.832	2026-06-03 12:08:52.832
cmpy0wgh401nsxsluz8ia6ns7	cmph1e9a1002kdxqtcwjp60px	cmpy0w9g5000pxsluudo8fmb0	TOUS	2026-06-03 12:08:52.84	2026-06-03 12:08:52.84
cmpy0wg6801koxsluni5x21yl	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9gw000txslu8ud5lt6v	TOUS	2026-06-03 12:08:52.449	2026-06-03 12:08:52.449
cmpy0wg6h01kqxslul5hhpveb	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9h6000uxsluj4nfsp30	TOUS	2026-06-03 12:08:52.457	2026-06-03 12:08:52.457
cmpy0wg6q01ksxslu5r8cmp3t	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9hd000vxslulgrey7d6	TOUS	2026-06-03 12:08:52.466	2026-06-03 12:08:52.466
cmpy0wg6v01kuxsluom4jizxw	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9hk000wxsluk03834tp	TOUS	2026-06-03 12:08:52.471	2026-06-03 12:08:52.471
cmpy0wg6z01kwxslu5fchshz2	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9jz0019xsluivf0qqk2	TOUS	2026-06-03 12:08:52.475	2026-06-03 12:08:52.475
cmpy0wg7301kyxslu21s6wh6i	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9ke001axslu3wh6gw5s	TOUS	2026-06-03 12:08:52.48	2026-06-03 12:08:52.48
cmpy0wg7d01l0xsluihgymbah	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9kq001bxsluqbi0s113	TOUS	2026-06-03 12:08:52.489	2026-06-03 12:08:52.489
cmpy0wg7i01l2xsluzy1mtsvq	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9ky001cxsluroone6lj	TOUS	2026-06-03 12:08:52.495	2026-06-03 12:08:52.495
cmpy0wg7n01l4xslup68sas1a	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9l5001dxslu0jpruskv	TOUS	2026-06-03 12:08:52.499	2026-06-03 12:08:52.499
cmpy0wg7q01l6xslud7go44my	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9li001exslulluylelv	TOUS	2026-06-03 12:08:52.503	2026-06-03 12:08:52.503
cmpy0wg7x01l8xslu64uhsr2r	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9lo001fxslu3y4wt5oe	TOUS	2026-06-03 12:08:52.51	2026-06-03 12:08:52.51
cmpy0wg8701laxslubbaagv7i	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9hq000xxslua7c8egn7	TOUS	2026-06-03 12:08:52.519	2026-06-03 12:08:52.519
cmpy0wg8b01lcxslueankilbr	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9hw000yxslu2we7l749	TOUS	2026-06-03 12:08:52.523	2026-06-03 12:08:52.523
cmpy0wg8p01lexslucrqt8tzp	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9hz000zxsluqmancxqb	TOUS	2026-06-03 12:08:52.536	2026-06-03 12:08:52.536
cmpy0wg8t01lgxslurhvv9i0v	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9if0010xsluzw43ozf3	TOUS	2026-06-03 12:08:52.542	2026-06-03 12:08:52.542
cmpy0wg8z01lixsluow4muqef	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9im0011xslui9fcgqcc	TOUS	2026-06-03 12:08:52.547	2026-06-03 12:08:52.547
cmpy0wg9401lkxslu7qj3yjzh	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9is0012xslugg62a0uh	TOUS	2026-06-03 12:08:52.552	2026-06-03 12:08:52.552
cmpy0wg9d01lmxsluxjn0nyba	cmph1e9an002sdxqt5kc5xeyy	cmpy0w9ix0013xsluza8mo7ro	TOUS	2026-06-03 12:08:52.561	2026-06-03 12:08:52.561
cmpy0wgi301o2xsluyl24cpw7	cmph1e9a1002kdxqtcwjp60px	cmpy0w9h6000uxsluj4nfsp30	TOUS	2026-06-03 12:08:52.875	2026-06-03 12:08:52.875
cmpy0wgi701o4xsluygwy2b3b	cmph1e9a1002kdxqtcwjp60px	cmpy0w9hd000vxslulgrey7d6	TOUS	2026-06-03 12:08:52.879	2026-06-03 12:08:52.879
cmpy0wgih01o6xslurbnsuxy4	cmph1e9a1002kdxqtcwjp60px	cmpy0w9hk000wxsluk03834tp	TOUS	2026-06-03 12:08:52.889	2026-06-03 12:08:52.889
cmpy0wgiq01o8xslur91ol50o	cmph1e9a1002kdxqtcwjp60px	cmpy0w9jz0019xsluivf0qqk2	TOUS	2026-06-03 12:08:52.898	2026-06-03 12:08:52.898
cmpy0wgix01oaxslu3oymtrvr	cmph1e9a1002kdxqtcwjp60px	cmpy0w9ke001axslu3wh6gw5s	TOUS	2026-06-03 12:08:52.905	2026-06-03 12:08:52.905
cmpy0wgj301ocxsluwgiih6ls	cmph1e9a1002kdxqtcwjp60px	cmpy0w9kq001bxsluqbi0s113	TOUS	2026-06-03 12:08:52.911	2026-06-03 12:08:52.911
cmpy0wgj801oexsluiuuuo2aq	cmph1e9a1002kdxqtcwjp60px	cmpy0w9ky001cxsluroone6lj	TOUS	2026-06-03 12:08:52.917	2026-06-03 12:08:52.917
cmpy0wgjh01ogxsluuy5yru3m	cmph1e9a1002kdxqtcwjp60px	cmpy0w9l5001dxslu0jpruskv	TOUS	2026-06-03 12:08:52.926	2026-06-03 12:08:52.926
cmpy0wgln01p2xsluft3cu19b	cmph1e9a1002kdxqtcwjp60px	cmpy0w9j80015xslu78yxtixm	TOUS	2026-06-03 12:08:53.003	2026-06-03 12:08:53.003
cmpy0wglu01p4xsluyixxs91y	cmph1e9a1002kdxqtcwjp60px	cmpy0w9jj0016xsluz2chw1st	TOUS	2026-06-03 12:08:53.011	2026-06-03 12:08:53.011
cmpy0wgmg01p6xsluy6oo54ci	cmph1e9a1002kdxqtcwjp60px	cmpy0w9jp0017xslur7qcqyxv	TOUS	2026-06-03 12:08:53.032	2026-06-03 12:08:53.032
cmpy0wgmn01p8xslux7w56old	cmph1e9a1002kdxqtcwjp60px	cmpy0w9ju0018xslu0bq2l65n	TOUS	2026-06-03 12:08:53.04	2026-06-03 12:08:53.04
cmpy0wgmx01paxslu8uajdzd9	cmph1e9a1002kdxqtcwjp60px	cmpy0w9lu001gxslupddk8lkc	TOUS	2026-06-03 12:08:53.049	2026-06-03 12:08:53.049
cmpy0wgn701pcxslu69yhty4r	cmph1e9a1002kdxqtcwjp60px	cmpy0w9m0001hxslu8qmz20ff	TOUS	2026-06-03 12:08:53.059	2026-06-03 12:08:53.059
cmpy0wgni01pexsluhqor15ht	cmph1e9a1002kdxqtcwjp60px	cmpy0w9m7001ixsluuzoeih31	TOUS	2026-06-03 12:08:53.071	2026-06-03 12:08:53.071
cmpy0wgnn01pgxslu7rdnsbon	cmph1e9a1002kdxqtcwjp60px	cmpy0w9mr001jxslurh31rbcc	TOUS	2026-06-03 12:08:53.075	2026-06-03 12:08:53.075
cmpy0wgnu01pixslu36993vf9	cmph1e9a1002kdxqtcwjp60px	cmpy0w9n5001kxsluxge1ggzv	TOUS	2026-06-03 12:08:53.082	2026-06-03 12:08:53.082
cmpy0wgo001pkxsluryc5gjti	cmph1e9a1002kdxqtcwjp60px	cmpy0w9nb001lxslukwj1ym04	TOUS	2026-06-03 12:08:53.088	2026-06-03 12:08:53.088
cmpy0wgo601pmxslu6jlvl78g	cmph1e9a1002kdxqtcwjp60px	cmpy0w9nj001mxslu4i6t7e6h	TOUS	2026-06-03 12:08:53.094	2026-06-03 12:08:53.094
cmpy0wgoe01poxslue6j9ga7r	cmph1e9a1002kdxqtcwjp60px	cmpy0w9nq001nxslu7ntdepr4	TOUS	2026-06-03 12:08:53.102	2026-06-03 12:08:53.102
cmpy0wgoj01pqxslu3nysocwc	cmph1e9a1002kdxqtcwjp60px	cmpy0w9ny001oxsluy7y1cdfp	TOUS	2026-06-03 12:08:53.107	2026-06-03 12:08:53.107
cmpy0wgon01psxslu9p3ixqu2	cmph1e9a1002kdxqtcwjp60px	cmpy0w9o6001pxslu3k082m7c	TOUS	2026-06-03 12:08:53.111	2026-06-03 12:08:53.111
cmpy0wgp101puxslufn8l1k6h	cmph1e99s002gdxqt2oyy2dz4	cmpy0w99n0002xslupmelcajf	TOUS	2026-06-03 12:08:53.125	2026-06-03 12:08:53.125
cmpy0wgpd01pwxsluc48vy77d	cmph1e99s002gdxqt2oyy2dz4	cmpy0w99w0003xsluoyd1kgfo	TOUS	2026-06-03 12:08:53.137	2026-06-03 12:08:53.137
cmpy0wgpk01pyxslu8y4yf2d6	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9a20004xsluaejg3vsn	TOUS	2026-06-03 12:08:53.145	2026-06-03 12:08:53.145
cmpy0wgpp01q0xslug802bqsj	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9a90005xslug1pf2oxb	TOUS	2026-06-03 12:08:53.15	2026-06-03 12:08:53.15
cmpy0wgpw01q2xsluld9jsahe	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9ak0006xsluwokhuak0	TOUS	2026-06-03 12:08:53.157	2026-06-03 12:08:53.157
cmpy0wgq101q4xsluhscmrh7m	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9at0007xslu5xv4ow0o	TOUS	2026-06-03 12:08:53.161	2026-06-03 12:08:53.161
cmpy0wgq601q6xsluhyzn3rf5	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9ay0008xsluv3m502fd	TOUS	2026-06-03 12:08:53.166	2026-06-03 12:08:53.166
cmpy0wgqg01q8xslu8s7mcyqi	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9cl0009xslua7amxxwn	TOUS	2026-06-03 12:08:53.176	2026-06-03 12:08:53.176
cmpy0wgqp01qaxslumhmfwvwk	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9cu000axsluk5c0v237	TOUS	2026-06-03 12:08:53.186	2026-06-03 12:08:53.186
cmpy0wgqv01qcxslufn4qgmf4	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9dc000bxsluycw8yl5s	TOUS	2026-06-03 12:08:53.192	2026-06-03 12:08:53.192
cmpy0wgr201qexslusrwfc417	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9dj000cxsluzph3nkz6	TOUS	2026-06-03 12:08:53.198	2026-06-03 12:08:53.198
cmpy0wgr701qgxslufuu5ly82	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9dn000dxslunlq0u46r	TOUS	2026-06-03 12:08:53.204	2026-06-03 12:08:53.204
cmpy0wgrk01qixslu91s5i70s	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9ds000exslucpw8fql3	TOUS	2026-06-03 12:08:53.216	2026-06-03 12:08:53.216
cmpy0wgrr01qkxsluh8qyc9ux	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9dx000fxsluvn7gmlzr	TOUS	2026-06-03 12:08:53.223	2026-06-03 12:08:53.223
cmpy0wgrw01qmxsluf1ek26pq	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9e9000gxslust4jrf38	TOUS	2026-06-03 12:08:53.229	2026-06-03 12:08:53.229
cmpy0wgs201qoxslu8edyg42q	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9el000hxsluo12avlw6	TOUS	2026-06-03 12:08:53.234	2026-06-03 12:08:53.234
cmpy0wgs901qqxsluhrvqumzp	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9eq000ixslugwzmlcbd	TOUS	2026-06-03 12:08:53.241	2026-06-03 12:08:53.241
cmpy0wgsd01qsxslukjzy0jdt	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9ev000jxsluipqmdj1j	TOUS	2026-06-03 12:08:53.245	2026-06-03 12:08:53.245
cmpy0wgsj01quxsluuvi6jb02	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9f0000kxslup24xi1tw	TOUS	2026-06-03 12:08:53.252	2026-06-03 12:08:53.252
cmpy0wgsv01qwxsluy32yad7p	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9f8000lxslutq5e2dzi	TOUS	2026-06-03 12:08:53.263	2026-06-03 12:08:53.263
cmpy0wgsy01qyxsluewya3yqz	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9fe000mxslu9ryxhepx	TOUS	2026-06-03 12:08:53.267	2026-06-03 12:08:53.267
cmpy0wgh901nuxsluyp7ll8rv	cmph1e9a1002kdxqtcwjp60px	cmpy0w9gd000qxsluujsoynlw	TOUS	2026-06-03 12:08:52.845	2026-06-03 12:08:52.845
cmpy0wghf01nwxslu9ihail5g	cmph1e9a1002kdxqtcwjp60px	cmpy0w9gj000rxslux8c25h4g	TOUS	2026-06-03 12:08:52.851	2026-06-03 12:08:52.851
cmpy0wghn01nyxslu8rxkac1e	cmph1e9a1002kdxqtcwjp60px	cmpy0w9gn000sxsluncommzp5	TOUS	2026-06-03 12:08:52.859	2026-06-03 12:08:52.859
cmpy0wght01o0xslutg7u2dc3	cmph1e9a1002kdxqtcwjp60px	cmpy0w9gw000txslu8ud5lt6v	TOUS	2026-06-03 12:08:52.865	2026-06-03 12:08:52.865
cmpy0wgjn01oixsluiswo06l4	cmph1e9a1002kdxqtcwjp60px	cmpy0w9li001exslulluylelv	TOUS	2026-06-03 12:08:52.931	2026-06-03 12:08:52.931
cmpy0wgjr01okxslupb6f4777	cmph1e9a1002kdxqtcwjp60px	cmpy0w9lo001fxslu3y4wt5oe	TOUS	2026-06-03 12:08:52.935	2026-06-03 12:08:52.935
cmpy0wgjv01omxsluh99626yh	cmph1e9a1002kdxqtcwjp60px	cmpy0w9hq000xxslua7c8egn7	TOUS	2026-06-03 12:08:52.94	2026-06-03 12:08:52.94
cmpy0wgk401ooxsluj7rigo2o	cmph1e9a1002kdxqtcwjp60px	cmpy0w9hw000yxslu2we7l749	TOUS	2026-06-03 12:08:52.948	2026-06-03 12:08:52.948
cmpy0wgke01oqxslue0a8mnz4	cmph1e9a1002kdxqtcwjp60px	cmpy0w9hz000zxsluqmancxqb	TOUS	2026-06-03 12:08:52.959	2026-06-03 12:08:52.959
cmpy0wgkr01osxsluym6amaei	cmph1e9a1002kdxqtcwjp60px	cmpy0w9if0010xsluzw43ozf3	TOUS	2026-06-03 12:08:52.971	2026-06-03 12:08:52.971
cmpy0wgkx01ouxslul7zst646	cmph1e9a1002kdxqtcwjp60px	cmpy0w9im0011xslui9fcgqcc	TOUS	2026-06-03 12:08:52.977	2026-06-03 12:08:52.977
cmpy0wgl101owxsluuoar76ug	cmph1e9a1002kdxqtcwjp60px	cmpy0w9is0012xslugg62a0uh	TOUS	2026-06-03 12:08:52.981	2026-06-03 12:08:52.981
cmpy0wgl801oyxsluwrv0llvv	cmph1e9a1002kdxqtcwjp60px	cmpy0w9ix0013xsluza8mo7ro	TOUS	2026-06-03 12:08:52.989	2026-06-03 12:08:52.989
cmpy0wglh01p0xsluji82jzhv	cmph1e9a1002kdxqtcwjp60px	cmpy0w9j30014xslud4zaynnv	TOUS	2026-06-03 12:08:52.997	2026-06-03 12:08:52.997
cmpy0wgvy01rqxslutpnu1dqe	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9ky001cxsluroone6lj	TOUS	2026-06-03 12:08:53.373	2026-06-03 12:08:53.373
cmpy0wgw401rsxslu910mh9rj	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9l5001dxslu0jpruskv	TOUS	2026-06-03 12:08:53.38	2026-06-03 12:08:53.38
cmpy0wgz601sqxslu8go2ymbg	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9m7001ixsluuzoeih31	TOUS	2026-06-03 12:08:53.49	2026-06-03 12:08:53.49
cmpy0wgzi01ssxslulzfe7g32	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9mr001jxslurh31rbcc	TOUS	2026-06-03 12:08:53.503	2026-06-03 12:08:53.503
cmpy0wgzo01suxslukf9b7dni	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9n5001kxsluxge1ggzv	TOUS	2026-06-03 12:08:53.507	2026-06-03 12:08:53.507
cmpy0wh1n01texslus07vuc95	cmph1e94i001ydxqt154vl2rm	cmpy0w9ak0006xsluwokhuak0	TOUS	2026-06-03 12:08:53.579	2026-06-03 12:08:53.579
cmpy0wh1r01tgxslusup7ef83	cmph1e94i001ydxqt154vl2rm	cmpy0w9at0007xslu5xv4ow0o	TOUS	2026-06-03 12:08:53.584	2026-06-03 12:08:53.584
cmpy0wh1x01tixslupyak5qrm	cmph1e94i001ydxqt154vl2rm	cmpy0w9ay0008xsluv3m502fd	TOUS	2026-06-03 12:08:53.589	2026-06-03 12:08:53.589
cmpy0wh2001tkxsluuvq93s9m	cmph1e94i001ydxqt154vl2rm	cmpy0w9cl0009xslua7amxxwn	TOUS	2026-06-03 12:08:53.593	2026-06-03 12:08:53.593
cmpy0wh2801tmxslukhmpsbt2	cmph1e94i001ydxqt154vl2rm	cmpy0w9cu000axsluk5c0v237	TOUS	2026-06-03 12:08:53.6	2026-06-03 12:08:53.6
cmpy0wh2i01toxslujrdi64o5	cmph1e94i001ydxqt154vl2rm	cmpy0w9dc000bxsluycw8yl5s	TOUS	2026-06-03 12:08:53.61	2026-06-03 12:08:53.61
cmpy0wh2p01tqxslu61m5scml	cmph1e94i001ydxqt154vl2rm	cmpy0w9dj000cxsluzph3nkz6	TOUS	2026-06-03 12:08:53.618	2026-06-03 12:08:53.618
cmpy0wh3001tsxslut5atoxpb	cmph1e94i001ydxqt154vl2rm	cmpy0w9dn000dxslunlq0u46r	TOUS	2026-06-03 12:08:53.628	2026-06-03 12:08:53.628
cmpy0wh3501tuxslulh1abf2s	cmph1e94i001ydxqt154vl2rm	cmpy0w9ds000exslucpw8fql3	TOUS	2026-06-03 12:08:53.633	2026-06-03 12:08:53.633
cmpy0wh3901twxslu2ndtu3oz	cmph1e94i001ydxqt154vl2rm	cmpy0w9dx000fxsluvn7gmlzr	TOUS	2026-06-03 12:08:53.637	2026-06-03 12:08:53.637
cmpy0wh3c01tyxslumy2cvz7g	cmph1e94i001ydxqt154vl2rm	cmpy0w9e9000gxslust4jrf38	TOUS	2026-06-03 12:08:53.641	2026-06-03 12:08:53.641
cmpy0wh3k01u0xslult2qokrd	cmph1e94i001ydxqt154vl2rm	cmpy0w9el000hxsluo12avlw6	TOUS	2026-06-03 12:08:53.649	2026-06-03 12:08:53.649
cmpy0wh3r01u2xslum8000ati	cmph1e94i001ydxqt154vl2rm	cmpy0w9eq000ixslugwzmlcbd	TOUS	2026-06-03 12:08:53.655	2026-06-03 12:08:53.655
cmpy0wh3y01u4xsluqlw73y3o	cmph1e94i001ydxqt154vl2rm	cmpy0w9ev000jxsluipqmdj1j	TOUS	2026-06-03 12:08:53.662	2026-06-03 12:08:53.662
cmpy0wh4601u6xslu4ss5n3ss	cmph1e94i001ydxqt154vl2rm	cmpy0w9f0000kxslup24xi1tw	TOUS	2026-06-03 12:08:53.67	2026-06-03 12:08:53.67
cmpy0wh4c01u8xslumke5bjsq	cmph1e94i001ydxqt154vl2rm	cmpy0w9f8000lxslutq5e2dzi	TOUS	2026-06-03 12:08:53.676	2026-06-03 12:08:53.676
cmpy0wh4h01uaxslupdneqyuf	cmph1e94i001ydxqt154vl2rm	cmpy0w9fe000mxslu9ryxhepx	TOUS	2026-06-03 12:08:53.681	2026-06-03 12:08:53.681
cmpy0wh4l01ucxslujwsgttpp	cmph1e94i001ydxqt154vl2rm	cmpy0w9fn000nxsluhsgamgad	TOUS	2026-06-03 12:08:53.685	2026-06-03 12:08:53.685
cmpy0wh4r01uexslue945vhd7	cmph1e94i001ydxqt154vl2rm	cmpy0w9fw000oxslu1089s6mq	TOUS	2026-06-03 12:08:53.692	2026-06-03 12:08:53.692
cmpy0wh4y01ugxslu4j57wp6i	cmph1e94i001ydxqt154vl2rm	cmpy0w9g5000pxsluudo8fmb0	TOUS	2026-06-03 12:08:53.698	2026-06-03 12:08:53.698
cmpy0wh5c01ukxslu37uknmu3	cmph1e94i001ydxqt154vl2rm	cmpy0w9gj000rxslux8c25h4g	TOUS	2026-06-03 12:08:53.712	2026-06-03 12:08:53.712
cmpy0wh5i01umxslu1c32p2el	cmph1e94i001ydxqt154vl2rm	cmpy0w9gn000sxsluncommzp5	TOUS	2026-06-03 12:08:53.718	2026-06-03 12:08:53.718
cmpy0wh5s01uoxsluv5vnp9hw	cmph1e94i001ydxqt154vl2rm	cmpy0w9gw000txslu8ud5lt6v	TOUS	2026-06-03 12:08:53.729	2026-06-03 12:08:53.729
cmpy0wh5y01uqxslu8iczekxk	cmph1e94i001ydxqt154vl2rm	cmpy0w9h6000uxsluj4nfsp30	TOUS	2026-06-03 12:08:53.734	2026-06-03 12:08:53.734
cmpy0wh6701usxsluula5cmmy	cmph1e94i001ydxqt154vl2rm	cmpy0w9hd000vxslulgrey7d6	TOUS	2026-06-03 12:08:53.743	2026-06-03 12:08:53.743
cmpy0wh6a01uuxslurvjjf3sb	cmph1e94i001ydxqt154vl2rm	cmpy0w9hk000wxsluk03834tp	TOUS	2026-06-03 12:08:53.747	2026-06-03 12:08:53.747
cmpy0wh6j01uwxslutq236ru8	cmph1e94i001ydxqt154vl2rm	cmpy0w9jz0019xsluivf0qqk2	TOUS	2026-06-03 12:08:53.755	2026-06-03 12:08:53.755
cmpy0wh6t01uyxslu2pw6vc3c	cmph1e94i001ydxqt154vl2rm	cmpy0w9ke001axslu3wh6gw5s	TOUS	2026-06-03 12:08:53.765	2026-06-03 12:08:53.765
cmpy0wh7001v0xslule224e0r	cmph1e94i001ydxqt154vl2rm	cmpy0w9kq001bxsluqbi0s113	TOUS	2026-06-03 12:08:53.772	2026-06-03 12:08:53.772
cmpy0wh7501v2xslu1pbf7u01	cmph1e94i001ydxqt154vl2rm	cmpy0w9ky001cxsluroone6lj	TOUS	2026-06-03 12:08:53.777	2026-06-03 12:08:53.777
cmpy0wh7901v4xslu4j91x0df	cmph1e94i001ydxqt154vl2rm	cmpy0w9l5001dxslu0jpruskv	TOUS	2026-06-03 12:08:53.781	2026-06-03 12:08:53.781
cmpy0wh7i01v6xslu8gcge8qu	cmph1e94i001ydxqt154vl2rm	cmpy0w9li001exslulluylelv	TOUS	2026-06-03 12:08:53.791	2026-06-03 12:08:53.791
cmpy0wh7o01v8xslu1bz19mad	cmph1e94i001ydxqt154vl2rm	cmpy0w9lo001fxslu3y4wt5oe	TOUS	2026-06-03 12:08:53.797	2026-06-03 12:08:53.797
cmpy0wh7w01vaxsluriqingwz	cmph1e94i001ydxqt154vl2rm	cmpy0w9hq000xxslua7c8egn7	TOUS	2026-06-03 12:08:53.805	2026-06-03 12:08:53.805
cmpy0wh8101vcxslum9ivaz5f	cmph1e94i001ydxqt154vl2rm	cmpy0w9hw000yxslu2we7l749	TOUS	2026-06-03 12:08:53.81	2026-06-03 12:08:53.81
cmpy0wh8a01vexslukszp232s	cmph1e94i001ydxqt154vl2rm	cmpy0w9hz000zxsluqmancxqb	TOUS	2026-06-03 12:08:53.818	2026-06-03 12:08:53.818
cmpy0wh8j01vgxslujao3m5fk	cmph1e94i001ydxqt154vl2rm	cmpy0w9if0010xsluzw43ozf3	TOUS	2026-06-03 12:08:53.827	2026-06-03 12:08:53.827
cmpy0wh8n01vixslu16otd1sz	cmph1e94i001ydxqt154vl2rm	cmpy0w9im0011xslui9fcgqcc	TOUS	2026-06-03 12:08:53.831	2026-06-03 12:08:53.831
cmpy0wh8u01vkxslul938pnd6	cmph1e94i001ydxqt154vl2rm	cmpy0w9is0012xslugg62a0uh	TOUS	2026-06-03 12:08:53.838	2026-06-03 12:08:53.838
cmpy0wh8z01vmxslulev793dk	cmph1e94i001ydxqt154vl2rm	cmpy0w9ix0013xsluza8mo7ro	TOUS	2026-06-03 12:08:53.843	2026-06-03 12:08:53.843
cmpy0wh9501voxsluy2w3ky5e	cmph1e94i001ydxqt154vl2rm	cmpy0w9j30014xslud4zaynnv	TOUS	2026-06-03 12:08:53.85	2026-06-03 12:08:53.85
cmpy0whem01xcxsluduck695n	cmph1e93d001kdxqt93zk81a8	cmpy0w9el000hxsluo12avlw6	TOUS	2026-06-03 12:08:54.046	2026-06-03 12:08:54.046
cmpy0wgt401r0xsluqb9n0z9v	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9fn000nxsluhsgamgad	TOUS	2026-06-03 12:08:53.273	2026-06-03 12:08:53.273
cmpy0wgtb01r2xslu86kcohhw	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9fw000oxslu1089s6mq	TOUS	2026-06-03 12:08:53.279	2026-06-03 12:08:53.279
cmpy0wgtf01r4xslurkqlkgfc	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9g5000pxsluudo8fmb0	TOUS	2026-06-03 12:08:53.284	2026-06-03 12:08:53.284
cmpy0wgtn01r6xslucix383t2	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9gd000qxsluujsoynlw	TOUS	2026-06-03 12:08:53.291	2026-06-03 12:08:53.291
cmpy0wgty01r8xsluhs2z3lvx	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9gj000rxslux8c25h4g	TOUS	2026-06-03 12:08:53.302	2026-06-03 12:08:53.302
cmpy0wgu901raxsluhem0a8x5	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9gn000sxsluncommzp5	TOUS	2026-06-03 12:08:53.313	2026-06-03 12:08:53.313
cmpy0wguf01rcxslu8b6osyi3	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9gw000txslu8ud5lt6v	TOUS	2026-06-03 12:08:53.319	2026-06-03 12:08:53.319
cmpy0wguj01rexslunyk3bu4y	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9h6000uxsluj4nfsp30	TOUS	2026-06-03 12:08:53.324	2026-06-03 12:08:53.324
cmpy0wgux01rgxsluei6ccoj0	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9hd000vxslulgrey7d6	TOUS	2026-06-03 12:08:53.335	2026-06-03 12:08:53.335
cmpy0wgv301rixslu3jpb3430	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9hk000wxsluk03834tp	TOUS	2026-06-03 12:08:53.344	2026-06-03 12:08:53.344
cmpy0wgv901rkxsluheyx57l2	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9jz0019xsluivf0qqk2	TOUS	2026-06-03 12:08:53.349	2026-06-03 12:08:53.349
cmpy0wgve01rmxsluejqnksdo	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9ke001axslu3wh6gw5s	TOUS	2026-06-03 12:08:53.354	2026-06-03 12:08:53.354
cmpy0wgvo01roxslup4vc9j8b	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9kq001bxsluqbi0s113	TOUS	2026-06-03 12:08:53.364	2026-06-03 12:08:53.364
cmpy0wgwd01ruxslu4pj68iyc	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9li001exslulluylelv	TOUS	2026-06-03 12:08:53.389	2026-06-03 12:08:53.389
cmpy0wgwn01rwxslu3r3y98x1	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9lo001fxslu3y4wt5oe	TOUS	2026-06-03 12:08:53.399	2026-06-03 12:08:53.399
cmpy0wgwr01ryxslu0z4zx4g8	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9hq000xxslua7c8egn7	TOUS	2026-06-03 12:08:53.403	2026-06-03 12:08:53.403
cmpy0wgwy01s0xslui0ram8sx	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9hw000yxslu2we7l749	TOUS	2026-06-03 12:08:53.41	2026-06-03 12:08:53.41
cmpy0wgx301s2xsluyckgv0jn	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9hz000zxsluqmancxqb	TOUS	2026-06-03 12:08:53.415	2026-06-03 12:08:53.415
cmpy0wgxc01s4xsluzfaqdwu4	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9if0010xsluzw43ozf3	TOUS	2026-06-03 12:08:53.424	2026-06-03 12:08:53.424
cmpy0wgxk01s6xslu7e3nv6un	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9im0011xslui9fcgqcc	TOUS	2026-06-03 12:08:53.432	2026-06-03 12:08:53.432
cmpy0wgxp01s8xslu9009alil	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9is0012xslugg62a0uh	TOUS	2026-06-03 12:08:53.438	2026-06-03 12:08:53.438
cmpy0wgxw01saxsluwgq6k61q	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9ix0013xsluza8mo7ro	TOUS	2026-06-03 12:08:53.444	2026-06-03 12:08:53.444
cmpy0wgy101scxslurvam6qij	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9j30014xslud4zaynnv	TOUS	2026-06-03 12:08:53.449	2026-06-03 12:08:53.449
cmpy0wgy501sexslubcm2yac3	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9j80015xslu78yxtixm	TOUS	2026-06-03 12:08:53.453	2026-06-03 12:08:53.453
cmpy0wgyc01sgxsluyfc9ayd8	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9jj0016xsluz2chw1st	TOUS	2026-06-03 12:08:53.46	2026-06-03 12:08:53.46
cmpy0wgyj01sixsluzdcxonf5	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9jp0017xslur7qcqyxv	TOUS	2026-06-03 12:08:53.467	2026-06-03 12:08:53.467
cmpy0wgyq01skxsluql0wfkhy	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9ju0018xslu0bq2l65n	TOUS	2026-06-03 12:08:53.474	2026-06-03 12:08:53.474
cmpy0wgyv01smxslumm5gn47d	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9lu001gxslupddk8lkc	TOUS	2026-06-03 12:08:53.479	2026-06-03 12:08:53.479
cmpy0wgyz01soxslubaax6r4l	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9m0001hxslu8qmz20ff	TOUS	2026-06-03 12:08:53.483	2026-06-03 12:08:53.483
cmpy0wgzt01swxsluj1iu1bjl	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9nb001lxslukwj1ym04	TOUS	2026-06-03 12:08:53.513	2026-06-03 12:08:53.513
cmpy0wgzz01syxsluzy0ry0u7	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9nj001mxslu4i6t7e6h	TOUS	2026-06-03 12:08:53.519	2026-06-03 12:08:53.519
cmpy0wh0401t0xslu8h40fhzg	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9nq001nxslu7ntdepr4	TOUS	2026-06-03 12:08:53.524	2026-06-03 12:08:53.524
cmpy0wh0b01t2xslujaveedua	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9ny001oxsluy7y1cdfp	TOUS	2026-06-03 12:08:53.531	2026-06-03 12:08:53.531
cmpy0wh0i01t4xsluijljq38u	cmph1e99s002gdxqt2oyy2dz4	cmpy0w9o6001pxslu3k082m7c	TOUS	2026-06-03 12:08:53.538	2026-06-03 12:08:53.538
cmpy0wh0u01t6xslusn5o8m4h	cmph1e94i001ydxqt154vl2rm	cmpy0w99n0002xslupmelcajf	TOUS	2026-06-03 12:08:53.55	2026-06-03 12:08:53.55
cmpy0wh1201t8xslurovca64l	cmph1e94i001ydxqt154vl2rm	cmpy0w99w0003xsluoyd1kgfo	TOUS	2026-06-03 12:08:53.558	2026-06-03 12:08:53.558
cmpy0wh1901taxsluhvfx71kh	cmph1e94i001ydxqt154vl2rm	cmpy0w9a20004xsluaejg3vsn	TOUS	2026-06-03 12:08:53.566	2026-06-03 12:08:53.566
cmpy0wh1g01tcxsluz6nooja9	cmph1e94i001ydxqt154vl2rm	cmpy0w9a90005xslug1pf2oxb	TOUS	2026-06-03 12:08:53.572	2026-06-03 12:08:53.572
cmpy0wh5601uixslu5ashpllr	cmph1e94i001ydxqt154vl2rm	cmpy0w9gd000qxsluujsoynlw	TOUS	2026-06-03 12:08:53.706	2026-06-03 12:08:53.706
cmpy0wh9d01vqxsluk3gupfsn	cmph1e94i001ydxqt154vl2rm	cmpy0w9j80015xslu78yxtixm	TOUS	2026-06-03 12:08:53.858	2026-06-03 12:08:53.858
cmpy0wh9j01vsxsluos4yjqmr	cmph1e94i001ydxqt154vl2rm	cmpy0w9jj0016xsluz2chw1st	TOUS	2026-06-03 12:08:53.863	2026-06-03 12:08:53.863
cmpy0wh9o01vuxslup3kjtuj6	cmph1e94i001ydxqt154vl2rm	cmpy0w9jp0017xslur7qcqyxv	TOUS	2026-06-03 12:08:53.868	2026-06-03 12:08:53.868
cmpy0wh9u01vwxsluxvfmb4yv	cmph1e94i001ydxqt154vl2rm	cmpy0w9ju0018xslu0bq2l65n	TOUS	2026-06-03 12:08:53.874	2026-06-03 12:08:53.874
cmpy0wha101vyxslu7hmtgs81	cmph1e94i001ydxqt154vl2rm	cmpy0w9lu001gxslupddk8lkc	TOUS	2026-06-03 12:08:53.882	2026-06-03 12:08:53.882
cmpy0whac01w0xsluownadm90	cmph1e94i001ydxqt154vl2rm	cmpy0w9m0001hxslu8qmz20ff	TOUS	2026-06-03 12:08:53.892	2026-06-03 12:08:53.892
cmpy0whag01w2xslu26n4hmni	cmph1e94i001ydxqt154vl2rm	cmpy0w9m7001ixsluuzoeih31	TOUS	2026-06-03 12:08:53.897	2026-06-03 12:08:53.897
cmpy0whao01w4xsluu816uwoj	cmph1e94i001ydxqt154vl2rm	cmpy0w9mr001jxslurh31rbcc	TOUS	2026-06-03 12:08:53.904	2026-06-03 12:08:53.904
cmpy0whas01w6xslu7w8cn6j8	cmph1e94i001ydxqt154vl2rm	cmpy0w9n5001kxsluxge1ggzv	TOUS	2026-06-03 12:08:53.909	2026-06-03 12:08:53.909
cmpy0whay01w8xsluz02j7lnv	cmph1e94i001ydxqt154vl2rm	cmpy0w9nb001lxslukwj1ym04	TOUS	2026-06-03 12:08:53.914	2026-06-03 12:08:53.914
cmpy0whb501waxsluoubs303a	cmph1e94i001ydxqt154vl2rm	cmpy0w9nj001mxslu4i6t7e6h	TOUS	2026-06-03 12:08:53.921	2026-06-03 12:08:53.921
cmpy0whbb01wcxslu9ir8ifyk	cmph1e94i001ydxqt154vl2rm	cmpy0w9nq001nxslu7ntdepr4	TOUS	2026-06-03 12:08:53.927	2026-06-03 12:08:53.927
cmpy0whbh01wexsluoetdqiiy	cmph1e94i001ydxqt154vl2rm	cmpy0w9ny001oxsluy7y1cdfp	TOUS	2026-06-03 12:08:53.933	2026-06-03 12:08:53.933
cmpy0whbl01wgxslumos8hubl	cmph1e94i001ydxqt154vl2rm	cmpy0w9o6001pxslu3k082m7c	TOUS	2026-06-03 12:08:53.937	2026-06-03 12:08:53.937
cmpy0whc801wixslue966w9m8	cmph1e93d001kdxqt93zk81a8	cmpy0w99n0002xslupmelcajf	TOUS	2026-06-03 12:08:53.961	2026-06-03 12:08:53.961
cmpy0whcd01wkxsluxicr8a1g	cmph1e93d001kdxqt93zk81a8	cmpy0w99w0003xsluoyd1kgfo	TOUS	2026-06-03 12:08:53.965	2026-06-03 12:08:53.965
cmpy0whch01wmxsluqlm2lsom	cmph1e93d001kdxqt93zk81a8	cmpy0w9a20004xsluaejg3vsn	TOUS	2026-06-03 12:08:53.97	2026-06-03 12:08:53.97
cmpy0whcn01woxsluen83abhg	cmph1e93d001kdxqt93zk81a8	cmpy0w9a90005xslug1pf2oxb	TOUS	2026-06-03 12:08:53.975	2026-06-03 12:08:53.975
cmpy0whcs01wqxsluxyf9voag	cmph1e93d001kdxqt93zk81a8	cmpy0w9ak0006xsluwokhuak0	TOUS	2026-06-03 12:08:53.98	2026-06-03 12:08:53.98
cmpy0whd001wsxsluc3k0wh81	cmph1e93d001kdxqt93zk81a8	cmpy0w9at0007xslu5xv4ow0o	TOUS	2026-06-03 12:08:53.988	2026-06-03 12:08:53.988
cmpy0whd801wuxsluih4e6gbs	cmph1e93d001kdxqt93zk81a8	cmpy0w9ay0008xsluv3m502fd	TOUS	2026-06-03 12:08:53.997	2026-06-03 12:08:53.997
cmpy0whdc01wwxsluggkvmlrb	cmph1e93d001kdxqt93zk81a8	cmpy0w9cl0009xslua7amxxwn	TOUS	2026-06-03 12:08:54.001	2026-06-03 12:08:54.001
cmpy0whdg01wyxslunp1dcr5x	cmph1e93d001kdxqt93zk81a8	cmpy0w9cu000axsluk5c0v237	TOUS	2026-06-03 12:08:54.005	2026-06-03 12:08:54.005
cmpy0whdm01x0xslus1zjg07u	cmph1e93d001kdxqt93zk81a8	cmpy0w9dc000bxsluycw8yl5s	TOUS	2026-06-03 12:08:54.01	2026-06-03 12:08:54.01
cmpy0whdr01x2xslux9nod1wj	cmph1e93d001kdxqt93zk81a8	cmpy0w9dj000cxsluzph3nkz6	TOUS	2026-06-03 12:08:54.015	2026-06-03 12:08:54.015
cmpy0whdu01x4xslua2yoaicx	cmph1e93d001kdxqt93zk81a8	cmpy0w9dn000dxslunlq0u46r	TOUS	2026-06-03 12:08:54.019	2026-06-03 12:08:54.019
cmpy0whe001x6xslulhmlc3p3	cmph1e93d001kdxqt93zk81a8	cmpy0w9ds000exslucpw8fql3	TOUS	2026-06-03 12:08:54.025	2026-06-03 12:08:54.025
cmpy0whe801x8xslun834shzo	cmph1e93d001kdxqt93zk81a8	cmpy0w9dx000fxsluvn7gmlzr	TOUS	2026-06-03 12:08:54.033	2026-06-03 12:08:54.033
cmpy0whed01xaxsluxi9nttoa	cmph1e93d001kdxqt93zk81a8	cmpy0w9e9000gxslust4jrf38	TOUS	2026-06-03 12:08:54.037	2026-06-03 12:08:54.037
cmpy0whms01zuxsluhhuovkvf	cmph1e941001sdxqtl32ttnxl	cmpy0w99n0002xslupmelcajf	TOUS	2026-06-03 12:08:54.34	2026-06-03 12:08:54.34
cmpy0whn601zwxslu8s7e5tyx	cmph1e941001sdxqtl32ttnxl	cmpy0w99w0003xsluoyd1kgfo	TOUS	2026-06-03 12:08:54.355	2026-06-03 12:08:54.355
cmpy0whnd01zyxslui60urmue	cmph1e941001sdxqtl32ttnxl	cmpy0w9a20004xsluaejg3vsn	TOUS	2026-06-03 12:08:54.361	2026-06-03 12:08:54.361
cmpy0wi4c0254xsludf09hu0s	cmph1e939001idxqtod653edd	cmpy0w9l5001dxslu0jpruskv	TOUS	2026-06-03 12:08:54.973	2026-06-03 12:08:54.973
cmpy0wi4j0256xsluxbpu630a	cmph1e939001idxqtod653edd	cmpy0w9li001exslulluylelv	TOUS	2026-06-03 12:08:54.979	2026-06-03 12:08:54.979
cmpy0wi4q0258xsluq7utx2ta	cmph1e939001idxqtod653edd	cmpy0w9lo001fxslu3y4wt5oe	TOUS	2026-06-03 12:08:54.987	2026-06-03 12:08:54.987
cmpy0wi4x025axsluv3cv7919	cmph1e939001idxqtod653edd	cmpy0w9hq000xxslua7c8egn7	TOUS	2026-06-03 12:08:54.994	2026-06-03 12:08:54.994
cmpy0wi54025cxslum2bhlqgp	cmph1e939001idxqtod653edd	cmpy0w9hw000yxslu2we7l749	TOUS	2026-06-03 12:08:55	2026-06-03 12:08:55
cmpy0wi59025exsluywrdctcn	cmph1e939001idxqtod653edd	cmpy0w9hz000zxsluqmancxqb	TOUS	2026-06-03 12:08:55.005	2026-06-03 12:08:55.005
cmpy0wi5n025ixsludjf2cyu4	cmph1e939001idxqtod653edd	cmpy0w9im0011xslui9fcgqcc	TOUS	2026-06-03 12:08:55.019	2026-06-03 12:08:55.019
cmpy0wi5w025kxslu42l82zlm	cmph1e939001idxqtod653edd	cmpy0w9is0012xslugg62a0uh	TOUS	2026-06-03 12:08:55.028	2026-06-03 12:08:55.028
cmpy0wi62025mxsluoop1u4hy	cmph1e939001idxqtod653edd	cmpy0w9ix0013xsluza8mo7ro	TOUS	2026-06-03 12:08:55.034	2026-06-03 12:08:55.034
cmpy0wi6c025oxsluz5jwj1c2	cmph1e939001idxqtod653edd	cmpy0w9j30014xslud4zaynnv	TOUS	2026-06-03 12:08:55.044	2026-06-03 12:08:55.044
cmpy0wi6h025qxslu0bdxjoqz	cmph1e939001idxqtod653edd	cmpy0w9j80015xslu78yxtixm	TOUS	2026-06-03 12:08:55.049	2026-06-03 12:08:55.049
cmpy0wi6m025sxslutmvatqp4	cmph1e939001idxqtod653edd	cmpy0w9jj0016xsluz2chw1st	TOUS	2026-06-03 12:08:55.055	2026-06-03 12:08:55.055
cmpy0wi6v025uxsluiqlf5qtf	cmph1e939001idxqtod653edd	cmpy0w9jp0017xslur7qcqyxv	TOUS	2026-06-03 12:08:55.063	2026-06-03 12:08:55.063
cmpy0wi75025wxslur7oju0kz	cmph1e939001idxqtod653edd	cmpy0w9ju0018xslu0bq2l65n	TOUS	2026-06-03 12:08:55.073	2026-06-03 12:08:55.073
cmpy0wi7b025yxsluatw8hcgh	cmph1e939001idxqtod653edd	cmpy0w9lu001gxslupddk8lkc	TOUS	2026-06-03 12:08:55.079	2026-06-03 12:08:55.079
cmpy0wi7m0260xsluioa8nnus	cmph1e939001idxqtod653edd	cmpy0w9m0001hxslu8qmz20ff	TOUS	2026-06-03 12:08:55.09	2026-06-03 12:08:55.09
cmpy0wi7t0262xslu7amnvcik	cmph1e939001idxqtod653edd	cmpy0w9m7001ixsluuzoeih31	TOUS	2026-06-03 12:08:55.097	2026-06-03 12:08:55.097
cmpy0wi800264xsluv6k0rsq9	cmph1e939001idxqtod653edd	cmpy0w9mr001jxslurh31rbcc	TOUS	2026-06-03 12:08:55.105	2026-06-03 12:08:55.105
cmpy0wi860266xsluwh8d2i4k	cmph1e939001idxqtod653edd	cmpy0w9n5001kxsluxge1ggzv	TOUS	2026-06-03 12:08:55.11	2026-06-03 12:08:55.11
cmpy0wi8d0268xsluwedraa3n	cmph1e939001idxqtod653edd	cmpy0w9nb001lxslukwj1ym04	TOUS	2026-06-03 12:08:55.118	2026-06-03 12:08:55.118
cmpy0wi8n026axsluuyvtu7c9	cmph1e939001idxqtod653edd	cmpy0w9nj001mxslu4i6t7e6h	TOUS	2026-06-03 12:08:55.127	2026-06-03 12:08:55.127
cmpy0wi8u026cxslu0x9aijvc	cmph1e939001idxqtod653edd	cmpy0w9nq001nxslu7ntdepr4	TOUS	2026-06-03 12:08:55.134	2026-06-03 12:08:55.134
cmpy0wib8026yxsluo33lm0jp	cmph1e93p001odxqtay7jxswd	cmpy0w9cu000axsluk5c0v237	TOUS	2026-06-03 12:08:55.22	2026-06-03 12:08:55.22
cmpy0wibe0270xslugxit0xos	cmph1e93p001odxqtay7jxswd	cmpy0w9dc000bxsluycw8yl5s	TOUS	2026-06-03 12:08:55.227	2026-06-03 12:08:55.227
cmpy0wibl0272xsluuwse64f1	cmph1e93p001odxqtay7jxswd	cmpy0w9dj000cxsluzph3nkz6	TOUS	2026-06-03 12:08:55.233	2026-06-03 12:08:55.233
cmpy0wibq0274xslu4azuhjpt	cmph1e93p001odxqtay7jxswd	cmpy0w9dn000dxslunlq0u46r	TOUS	2026-06-03 12:08:55.239	2026-06-03 12:08:55.239
cmpy0wiby0276xslu0k1s1xy5	cmph1e93p001odxqtay7jxswd	cmpy0w9ds000exslucpw8fql3	TOUS	2026-06-03 12:08:55.246	2026-06-03 12:08:55.246
cmpy0wic20278xsludk9qdrxw	cmph1e93p001odxqtay7jxswd	cmpy0w9dx000fxsluvn7gmlzr	TOUS	2026-06-03 12:08:55.251	2026-06-03 12:08:55.251
cmpy0wic6027axsluvsi7b1x3	cmph1e93p001odxqtay7jxswd	cmpy0w9e9000gxslust4jrf38	TOUS	2026-06-03 12:08:55.255	2026-06-03 12:08:55.255
cmpy0wicc027cxsluc3vg9l3t	cmph1e93p001odxqtay7jxswd	cmpy0w9el000hxsluo12avlw6	TOUS	2026-06-03 12:08:55.261	2026-06-03 12:08:55.261
cmpy0wick027exsluv8yy961x	cmph1e93p001odxqtay7jxswd	cmpy0w9eq000ixslugwzmlcbd	TOUS	2026-06-03 12:08:55.269	2026-06-03 12:08:55.269
cmpy0wicr027gxslubkc1c4sn	cmph1e93p001odxqtay7jxswd	cmpy0w9ev000jxsluipqmdj1j	TOUS	2026-06-03 12:08:55.275	2026-06-03 12:08:55.275
cmpy0wicu027ixsluygz6d9ge	cmph1e93p001odxqtay7jxswd	cmpy0w9f0000kxslup24xi1tw	TOUS	2026-06-03 12:08:55.279	2026-06-03 12:08:55.279
cmpy0wid0027kxslu6hga8rwl	cmph1e93p001odxqtay7jxswd	cmpy0w9f8000lxslutq5e2dzi	TOUS	2026-06-03 12:08:55.285	2026-06-03 12:08:55.285
cmpy0wid6027mxslub0zcijj5	cmph1e93p001odxqtay7jxswd	cmpy0w9fe000mxslu9ryxhepx	TOUS	2026-06-03 12:08:55.29	2026-06-03 12:08:55.29
cmpy0widd027oxsluttsbh4w2	cmph1e93p001odxqtay7jxswd	cmpy0w9fn000nxsluhsgamgad	TOUS	2026-06-03 12:08:55.297	2026-06-03 12:08:55.297
cmpy0widg027qxslulvypa8zh	cmph1e93p001odxqtay7jxswd	cmpy0w9fw000oxslu1089s6mq	TOUS	2026-06-03 12:08:55.301	2026-06-03 12:08:55.301
cmpy0widk027sxslun9dzrdnb	cmph1e93p001odxqtay7jxswd	cmpy0w9g5000pxsluudo8fmb0	TOUS	2026-06-03 12:08:55.305	2026-06-03 12:08:55.305
cmpy0widp027uxsluq502jyax	cmph1e93p001odxqtay7jxswd	cmpy0w9gd000qxsluujsoynlw	TOUS	2026-06-03 12:08:55.309	2026-06-03 12:08:55.309
cmpy0widw027wxsluzp2jdoot	cmph1e93p001odxqtay7jxswd	cmpy0w9gj000rxslux8c25h4g	TOUS	2026-06-03 12:08:55.316	2026-06-03 12:08:55.316
cmpy0wie3027yxslu6zyjgxq7	cmph1e93p001odxqtay7jxswd	cmpy0w9gn000sxsluncommzp5	TOUS	2026-06-03 12:08:55.323	2026-06-03 12:08:55.323
cmpy0wieb0280xslusu5jqud4	cmph1e93p001odxqtay7jxswd	cmpy0w9gw000txslu8ud5lt6v	TOUS	2026-06-03 12:08:55.331	2026-06-03 12:08:55.331
cmpy0wieg0282xsludlmz8xh5	cmph1e93p001odxqtay7jxswd	cmpy0w9h6000uxsluj4nfsp30	TOUS	2026-06-03 12:08:55.336	2026-06-03 12:08:55.336
cmpy0wiel0284xsluqp11wwdn	cmph1e93p001odxqtay7jxswd	cmpy0w9hd000vxslulgrey7d6	TOUS	2026-06-03 12:08:55.341	2026-06-03 12:08:55.341
cmpy0wies0286xslu5zuvzm9g	cmph1e93p001odxqtay7jxswd	cmpy0w9hk000wxsluk03834tp	TOUS	2026-06-03 12:08:55.347	2026-06-03 12:08:55.347
cmpy0wif20288xslujwjmh6w4	cmph1e93p001odxqtay7jxswd	cmpy0w9jz0019xsluivf0qqk2	TOUS	2026-06-03 12:08:55.359	2026-06-03 12:08:55.359
cmpy0wif7028axslunz2xe8lt	cmph1e93p001odxqtay7jxswd	cmpy0w9ke001axslu3wh6gw5s	TOUS	2026-06-03 12:08:55.363	2026-06-03 12:08:55.363
cmpy0wifd028cxslulsbtz3ow	cmph1e93p001odxqtay7jxswd	cmpy0w9kq001bxsluqbi0s113	TOUS	2026-06-03 12:08:55.369	2026-06-03 12:08:55.369
cmpy0wifj028exsluenn579ez	cmph1e93p001odxqtay7jxswd	cmpy0w9ky001cxsluroone6lj	TOUS	2026-06-03 12:08:55.376	2026-06-03 12:08:55.376
cmpy0wifq028gxslugfg7w40a	cmph1e93p001odxqtay7jxswd	cmpy0w9l5001dxslu0jpruskv	TOUS	2026-06-03 12:08:55.382	2026-06-03 12:08:55.382
cmpy0wifv028ixsluf1qlem7h	cmph1e93p001odxqtay7jxswd	cmpy0w9li001exslulluylelv	TOUS	2026-06-03 12:08:55.387	2026-06-03 12:08:55.387
cmpy0wher01xexsluvrz1yodw	cmph1e93d001kdxqt93zk81a8	cmpy0w9eq000ixslugwzmlcbd	TOUS	2026-06-03 12:08:54.051	2026-06-03 12:08:54.051
cmpy0whex01xgxslu1ak1p5xa	cmph1e93d001kdxqt93zk81a8	cmpy0w9ev000jxsluipqmdj1j	TOUS	2026-06-03 12:08:54.057	2026-06-03 12:08:54.057
cmpy0whf101xixslu8arbcr6b	cmph1e93d001kdxqt93zk81a8	cmpy0w9f0000kxslup24xi1tw	TOUS	2026-06-03 12:08:54.061	2026-06-03 12:08:54.061
cmpy0whfc01xkxslu6vwgyg3y	cmph1e93d001kdxqt93zk81a8	cmpy0w9f8000lxslutq5e2dzi	TOUS	2026-06-03 12:08:54.072	2026-06-03 12:08:54.072
cmpy0whfj01xmxslu3nra68up	cmph1e93d001kdxqt93zk81a8	cmpy0w9fe000mxslu9ryxhepx	TOUS	2026-06-03 12:08:54.079	2026-06-03 12:08:54.079
cmpy0whfs01xoxslu4rfuso51	cmph1e93d001kdxqt93zk81a8	cmpy0w9fn000nxsluhsgamgad	TOUS	2026-06-03 12:08:54.088	2026-06-03 12:08:54.088
cmpy0whfx01xqxsluemkx2nri	cmph1e93d001kdxqt93zk81a8	cmpy0w9fw000oxslu1089s6mq	TOUS	2026-06-03 12:08:54.093	2026-06-03 12:08:54.093
cmpy0whg001xsxslus31p4rrr	cmph1e93d001kdxqt93zk81a8	cmpy0w9g5000pxsluudo8fmb0	TOUS	2026-06-03 12:08:54.097	2026-06-03 12:08:54.097
cmpy0whg401xuxsludbcjiyef	cmph1e93d001kdxqt93zk81a8	cmpy0w9gd000qxsluujsoynlw	TOUS	2026-06-03 12:08:54.101	2026-06-03 12:08:54.101
cmpy0whga01xwxslusbs6haex	cmph1e93d001kdxqt93zk81a8	cmpy0w9gj000rxslux8c25h4g	TOUS	2026-06-03 12:08:54.106	2026-06-03 12:08:54.106
cmpy0whgj01xyxslulfm7kk09	cmph1e93d001kdxqt93zk81a8	cmpy0w9gn000sxsluncommzp5	TOUS	2026-06-03 12:08:54.115	2026-06-03 12:08:54.115
cmpy0whgp01y0xsluuy9abjs7	cmph1e93d001kdxqt93zk81a8	cmpy0w9gw000txslu8ud5lt6v	TOUS	2026-06-03 12:08:54.122	2026-06-03 12:08:54.122
cmpy0whgv01y2xsluaxjxj9xe	cmph1e93d001kdxqt93zk81a8	cmpy0w9h6000uxsluj4nfsp30	TOUS	2026-06-03 12:08:54.127	2026-06-03 12:08:54.127
cmpy0whgz01y4xslu236xtctr	cmph1e93d001kdxqt93zk81a8	cmpy0w9hd000vxslulgrey7d6	TOUS	2026-06-03 12:08:54.131	2026-06-03 12:08:54.131
cmpy0whh301y6xslu9uu5t801	cmph1e93d001kdxqt93zk81a8	cmpy0w9hk000wxsluk03834tp	TOUS	2026-06-03 12:08:54.135	2026-06-03 12:08:54.135
cmpy0whh601y8xslu062x3ist	cmph1e93d001kdxqt93zk81a8	cmpy0w9jz0019xsluivf0qqk2	TOUS	2026-06-03 12:08:54.139	2026-06-03 12:08:54.139
cmpy0whhc01yaxslutiv8uw2l	cmph1e93d001kdxqt93zk81a8	cmpy0w9ke001axslu3wh6gw5s	TOUS	2026-06-03 12:08:54.144	2026-06-03 12:08:54.144
cmpy0whhj01ycxslu3nue7brh	cmph1e93d001kdxqt93zk81a8	cmpy0w9kq001bxsluqbi0s113	TOUS	2026-06-03 12:08:54.152	2026-06-03 12:08:54.152
cmpy0whhp01yexsluly0vh67b	cmph1e93d001kdxqt93zk81a8	cmpy0w9ky001cxsluroone6lj	TOUS	2026-06-03 12:08:54.157	2026-06-03 12:08:54.157
cmpy0whht01ygxslui0hlxktu	cmph1e93d001kdxqt93zk81a8	cmpy0w9l5001dxslu0jpruskv	TOUS	2026-06-03 12:08:54.161	2026-06-03 12:08:54.161
cmpy0whhx01yixslu8ht45682	cmph1e93d001kdxqt93zk81a8	cmpy0w9li001exslulluylelv	TOUS	2026-06-03 12:08:54.166	2026-06-03 12:08:54.166
cmpy0whi501ykxslubpfc2ptl	cmph1e93d001kdxqt93zk81a8	cmpy0w9lo001fxslu3y4wt5oe	TOUS	2026-06-03 12:08:54.173	2026-06-03 12:08:54.173
cmpy0whic01ymxslujrkhabqw	cmph1e93d001kdxqt93zk81a8	cmpy0w9hq000xxslua7c8egn7	TOUS	2026-06-03 12:08:54.18	2026-06-03 12:08:54.18
cmpy0whim01yoxsluv8s4rqwj	cmph1e93d001kdxqt93zk81a8	cmpy0w9hw000yxslu2we7l749	TOUS	2026-06-03 12:08:54.19	2026-06-03 12:08:54.19
cmpy0whis01yqxslusxg1n4wh	cmph1e93d001kdxqt93zk81a8	cmpy0w9hz000zxsluqmancxqb	TOUS	2026-06-03 12:08:54.196	2026-06-03 12:08:54.196
cmpy0whix01ysxslu7lxxhflj	cmph1e93d001kdxqt93zk81a8	cmpy0w9if0010xsluzw43ozf3	TOUS	2026-06-03 12:08:54.201	2026-06-03 12:08:54.201
cmpy0whj001yuxslud7wavsex	cmph1e93d001kdxqt93zk81a8	cmpy0w9im0011xslui9fcgqcc	TOUS	2026-06-03 12:08:54.205	2026-06-03 12:08:54.205
cmpy0whj601ywxslujx0gdbju	cmph1e93d001kdxqt93zk81a8	cmpy0w9is0012xslugg62a0uh	TOUS	2026-06-03 12:08:54.211	2026-06-03 12:08:54.211
cmpy0whjb01yyxslu5gh5bqm5	cmph1e93d001kdxqt93zk81a8	cmpy0w9ix0013xsluza8mo7ro	TOUS	2026-06-03 12:08:54.216	2026-06-03 12:08:54.216
cmpy0whjj01z0xslunhpvuhf4	cmph1e93d001kdxqt93zk81a8	cmpy0w9j30014xslud4zaynnv	TOUS	2026-06-03 12:08:54.223	2026-06-03 12:08:54.223
cmpy0whjt01z2xsluz7pzkqh2	cmph1e93d001kdxqt93zk81a8	cmpy0w9j80015xslu78yxtixm	TOUS	2026-06-03 12:08:54.233	2026-06-03 12:08:54.233
cmpy0whjz01z4xslum4csdtm4	cmph1e93d001kdxqt93zk81a8	cmpy0w9jj0016xsluz2chw1st	TOUS	2026-06-03 12:08:54.239	2026-06-03 12:08:54.239
cmpy0whk301z6xslu1w5f2m3z	cmph1e93d001kdxqt93zk81a8	cmpy0w9jp0017xslur7qcqyxv	TOUS	2026-06-03 12:08:54.243	2026-06-03 12:08:54.243
cmpy0whk701z8xslu39wjrkpi	cmph1e93d001kdxqt93zk81a8	cmpy0w9ju0018xslu0bq2l65n	TOUS	2026-06-03 12:08:54.247	2026-06-03 12:08:54.247
cmpy0whkb01zaxslu7cu3kugr	cmph1e93d001kdxqt93zk81a8	cmpy0w9lu001gxslupddk8lkc	TOUS	2026-06-03 12:08:54.251	2026-06-03 12:08:54.251
cmpy0whko01zcxslu0obdgy5s	cmph1e93d001kdxqt93zk81a8	cmpy0w9m0001hxslu8qmz20ff	TOUS	2026-06-03 12:08:54.264	2026-06-03 12:08:54.264
cmpy0whkx01zexslue10sb9w3	cmph1e93d001kdxqt93zk81a8	cmpy0w9m7001ixsluuzoeih31	TOUS	2026-06-03 12:08:54.273	2026-06-03 12:08:54.273
cmpy0whl101zgxslukyvzw6h9	cmph1e93d001kdxqt93zk81a8	cmpy0w9mr001jxslurh31rbcc	TOUS	2026-06-03 12:08:54.277	2026-06-03 12:08:54.277
cmpy0whl901zixslub458i7e7	cmph1e93d001kdxqt93zk81a8	cmpy0w9n5001kxsluxge1ggzv	TOUS	2026-06-03 12:08:54.285	2026-06-03 12:08:54.285
cmpy0whli01zkxslu4nql1cse	cmph1e93d001kdxqt93zk81a8	cmpy0w9nb001lxslukwj1ym04	TOUS	2026-06-03 12:08:54.294	2026-06-03 12:08:54.294
cmpy0whlq01zmxslu8v36opdl	cmph1e93d001kdxqt93zk81a8	cmpy0w9nj001mxslu4i6t7e6h	TOUS	2026-06-03 12:08:54.303	2026-06-03 12:08:54.303
cmpy0whlv01zoxslusv6ninfu	cmph1e93d001kdxqt93zk81a8	cmpy0w9nq001nxslu7ntdepr4	TOUS	2026-06-03 12:08:54.307	2026-06-03 12:08:54.307
cmpy0whm001zqxsluw10jg0ia	cmph1e93d001kdxqt93zk81a8	cmpy0w9ny001oxsluy7y1cdfp	TOUS	2026-06-03 12:08:54.312	2026-06-03 12:08:54.312
cmpy0whm701zsxslu93g6capk	cmph1e93d001kdxqt93zk81a8	cmpy0w9o6001pxslu3k082m7c	TOUS	2026-06-03 12:08:54.319	2026-06-03 12:08:54.319
cmpy0whnh0200xslucotxmeqc	cmph1e941001sdxqtl32ttnxl	cmpy0w9a90005xslug1pf2oxb	TOUS	2026-06-03 12:08:54.365	2026-06-03 12:08:54.365
cmpy0whnp0202xsluaz3kbleo	cmph1e941001sdxqtl32ttnxl	cmpy0w9ak0006xsluwokhuak0	TOUS	2026-06-03 12:08:54.374	2026-06-03 12:08:54.374
cmpy0who20204xslu8icb17az	cmph1e941001sdxqtl32ttnxl	cmpy0w9at0007xslu5xv4ow0o	TOUS	2026-06-03 12:08:54.386	2026-06-03 12:08:54.386
cmpy0who70206xslu9k5wpwf2	cmph1e941001sdxqtl32ttnxl	cmpy0w9ay0008xsluv3m502fd	TOUS	2026-06-03 12:08:54.391	2026-06-03 12:08:54.391
cmpy0whob0208xslu06biqxwi	cmph1e941001sdxqtl32ttnxl	cmpy0w9cl0009xslua7amxxwn	TOUS	2026-06-03 12:08:54.395	2026-06-03 12:08:54.395
cmpy0whoe020axslugxpvcksn	cmph1e941001sdxqtl32ttnxl	cmpy0w9cu000axsluk5c0v237	TOUS	2026-06-03 12:08:54.399	2026-06-03 12:08:54.399
cmpy0whom020cxslufmwi6m78	cmph1e941001sdxqtl32ttnxl	cmpy0w9dc000bxsluycw8yl5s	TOUS	2026-06-03 12:08:54.406	2026-06-03 12:08:54.406
cmpy0whoz020exsluljquh331	cmph1e941001sdxqtl32ttnxl	cmpy0w9dj000cxsluzph3nkz6	TOUS	2026-06-03 12:08:54.419	2026-06-03 12:08:54.419
cmpy0whp3020gxslukgroceu9	cmph1e941001sdxqtl32ttnxl	cmpy0w9dn000dxslunlq0u46r	TOUS	2026-06-03 12:08:54.423	2026-06-03 12:08:54.423
cmpy0whp9020ixsluvx744rq0	cmph1e941001sdxqtl32ttnxl	cmpy0w9ds000exslucpw8fql3	TOUS	2026-06-03 12:08:54.429	2026-06-03 12:08:54.429
cmpy0whpe020kxsluna05zgv8	cmph1e941001sdxqtl32ttnxl	cmpy0w9dx000fxsluvn7gmlzr	TOUS	2026-06-03 12:08:54.434	2026-06-03 12:08:54.434
cmpy0whpj020mxslu9gxue7l3	cmph1e941001sdxqtl32ttnxl	cmpy0w9e9000gxslust4jrf38	TOUS	2026-06-03 12:08:54.44	2026-06-03 12:08:54.44
cmpy0whpt020oxslubdgd2aev	cmph1e941001sdxqtl32ttnxl	cmpy0w9el000hxsluo12avlw6	TOUS	2026-06-03 12:08:54.449	2026-06-03 12:08:54.449
cmpy0whpz020qxslumqb7utk0	cmph1e941001sdxqtl32ttnxl	cmpy0w9eq000ixslugwzmlcbd	TOUS	2026-06-03 12:08:54.455	2026-06-03 12:08:54.455
cmpy0whq3020sxslulo9ibt1i	cmph1e941001sdxqtl32ttnxl	cmpy0w9ev000jxsluipqmdj1j	TOUS	2026-06-03 12:08:54.459	2026-06-03 12:08:54.459
cmpy0whq7020uxslulj37y28k	cmph1e941001sdxqtl32ttnxl	cmpy0w9f0000kxslup24xi1tw	TOUS	2026-06-03 12:08:54.463	2026-06-03 12:08:54.463
cmpy0whqa020wxsluu3y4pnjg	cmph1e941001sdxqtl32ttnxl	cmpy0w9f8000lxslutq5e2dzi	TOUS	2026-06-03 12:08:54.467	2026-06-03 12:08:54.467
cmpy0whqo020yxslujemcvqiv	cmph1e941001sdxqtl32ttnxl	cmpy0w9fe000mxslu9ryxhepx	TOUS	2026-06-03 12:08:54.48	2026-06-03 12:08:54.48
cmpy0whqv0210xsluwqyl6r4z	cmph1e941001sdxqtl32ttnxl	cmpy0w9fn000nxsluhsgamgad	TOUS	2026-06-03 12:08:54.487	2026-06-03 12:08:54.487
cmpy0whr10212xsluyb951gjs	cmph1e941001sdxqtl32ttnxl	cmpy0w9fw000oxslu1089s6mq	TOUS	2026-06-03 12:08:54.493	2026-06-03 12:08:54.493
cmpy0whr50214xslu54zqbcpj	cmph1e941001sdxqtl32ttnxl	cmpy0w9g5000pxsluudo8fmb0	TOUS	2026-06-03 12:08:54.497	2026-06-03 12:08:54.497
cmpy0whre0216xslu4fjy51hq	cmph1e941001sdxqtl32ttnxl	cmpy0w9gd000qxsluujsoynlw	TOUS	2026-06-03 12:08:54.507	2026-06-03 12:08:54.507
cmpy0whrn0218xslus9vbidmu	cmph1e941001sdxqtl32ttnxl	cmpy0w9gj000rxslux8c25h4g	TOUS	2026-06-03 12:08:54.514	2026-06-03 12:08:54.514
cmpy0whru021axsluc17tzr6b	cmph1e941001sdxqtl32ttnxl	cmpy0w9gn000sxsluncommzp5	TOUS	2026-06-03 12:08:54.522	2026-06-03 12:08:54.522
cmpy0whs0021cxslu6wugau78	cmph1e941001sdxqtl32ttnxl	cmpy0w9gw000txslu8ud5lt6v	TOUS	2026-06-03 12:08:54.528	2026-06-03 12:08:54.528
cmpy0whs9021exslu9mlb05pe	cmph1e941001sdxqtl32ttnxl	cmpy0w9h6000uxsluj4nfsp30	TOUS	2026-06-03 12:08:54.537	2026-06-03 12:08:54.537
cmpy0whsd021gxsluqfuxzphf	cmph1e941001sdxqtl32ttnxl	cmpy0w9hd000vxslulgrey7d6	TOUS	2026-06-03 12:08:54.542	2026-06-03 12:08:54.542
cmpy0whsj021ixslu50ubxtsj	cmph1e941001sdxqtl32ttnxl	cmpy0w9hk000wxsluk03834tp	TOUS	2026-06-03 12:08:54.548	2026-06-03 12:08:54.548
cmpy0whsp021kxslue872qsat	cmph1e941001sdxqtl32ttnxl	cmpy0w9jz0019xsluivf0qqk2	TOUS	2026-06-03 12:08:54.553	2026-06-03 12:08:54.553
cmpy0wht1021mxslussskti3p	cmph1e941001sdxqtl32ttnxl	cmpy0w9ke001axslu3wh6gw5s	TOUS	2026-06-03 12:08:54.565	2026-06-03 12:08:54.565
cmpy0wht7021oxslunztkaz5y	cmph1e941001sdxqtl32ttnxl	cmpy0w9kq001bxsluqbi0s113	TOUS	2026-06-03 12:08:54.571	2026-06-03 12:08:54.571
cmpy0whta021qxslu8m7py39j	cmph1e941001sdxqtl32ttnxl	cmpy0w9ky001cxsluroone6lj	TOUS	2026-06-03 12:08:54.575	2026-06-03 12:08:54.575
cmpy0whth021sxsluzez3v004	cmph1e941001sdxqtl32ttnxl	cmpy0w9l5001dxslu0jpruskv	TOUS	2026-06-03 12:08:54.582	2026-06-03 12:08:54.582
cmpy0whtu021uxslu9854dph5	cmph1e941001sdxqtl32ttnxl	cmpy0w9li001exslulluylelv	TOUS	2026-06-03 12:08:54.594	2026-06-03 12:08:54.594
cmpy0whu0021wxslu6xukh30z	cmph1e941001sdxqtl32ttnxl	cmpy0w9lo001fxslu3y4wt5oe	TOUS	2026-06-03 12:08:54.6	2026-06-03 12:08:54.6
cmpy0whu6021yxslu6xcgi2tt	cmph1e941001sdxqtl32ttnxl	cmpy0w9hq000xxslua7c8egn7	TOUS	2026-06-03 12:08:54.606	2026-06-03 12:08:54.606
cmpy0whue0220xsluiokbp12i	cmph1e941001sdxqtl32ttnxl	cmpy0w9hw000yxslu2we7l749	TOUS	2026-06-03 12:08:54.615	2026-06-03 12:08:54.615
cmpy0whun0222xslu488q6kgo	cmph1e941001sdxqtl32ttnxl	cmpy0w9hz000zxsluqmancxqb	TOUS	2026-06-03 12:08:54.624	2026-06-03 12:08:54.624
cmpy0whuu0224xslundlef92j	cmph1e941001sdxqtl32ttnxl	cmpy0w9if0010xsluzw43ozf3	TOUS	2026-06-03 12:08:54.63	2026-06-03 12:08:54.63
cmpy0whv10226xslubfa64n6d	cmph1e941001sdxqtl32ttnxl	cmpy0w9im0011xslui9fcgqcc	TOUS	2026-06-03 12:08:54.637	2026-06-03 12:08:54.637
cmpy0whv60228xslujjfvqogb	cmph1e941001sdxqtl32ttnxl	cmpy0w9is0012xslugg62a0uh	TOUS	2026-06-03 12:08:54.643	2026-06-03 12:08:54.643
cmpy0whvg022axslut1em8ykc	cmph1e941001sdxqtl32ttnxl	cmpy0w9ix0013xsluza8mo7ro	TOUS	2026-06-03 12:08:54.652	2026-06-03 12:08:54.652
cmpy0whvl022cxslue482f5nq	cmph1e941001sdxqtl32ttnxl	cmpy0w9j30014xslud4zaynnv	TOUS	2026-06-03 12:08:54.657	2026-06-03 12:08:54.657
cmpy0whvo022exsluawvd6g8u	cmph1e941001sdxqtl32ttnxl	cmpy0w9j80015xslu78yxtixm	TOUS	2026-06-03 12:08:54.661	2026-06-03 12:08:54.661
cmpy0whvs022gxsluq1f0a3wy	cmph1e941001sdxqtl32ttnxl	cmpy0w9jj0016xsluz2chw1st	TOUS	2026-06-03 12:08:54.665	2026-06-03 12:08:54.665
cmpy0whvz022ixsluty052e0j	cmph1e941001sdxqtl32ttnxl	cmpy0w9jp0017xslur7qcqyxv	TOUS	2026-06-03 12:08:54.671	2026-06-03 12:08:54.671
cmpy0whw7022kxsluqpgctk6f	cmph1e941001sdxqtl32ttnxl	cmpy0w9ju0018xslu0bq2l65n	TOUS	2026-06-03 12:08:54.679	2026-06-03 12:08:54.679
cmpy0whwg022mxsluy8oc2ffq	cmph1e941001sdxqtl32ttnxl	cmpy0w9lu001gxslupddk8lkc	TOUS	2026-06-03 12:08:54.688	2026-06-03 12:08:54.688
cmpy0whwk022oxslulnwt0hjt	cmph1e941001sdxqtl32ttnxl	cmpy0w9m0001hxslu8qmz20ff	TOUS	2026-06-03 12:08:54.693	2026-06-03 12:08:54.693
cmpy0whwo022qxslufwbde1ug	cmph1e941001sdxqtl32ttnxl	cmpy0w9m7001ixsluuzoeih31	TOUS	2026-06-03 12:08:54.697	2026-06-03 12:08:54.697
cmpy0whws022sxslu1uxfytqh	cmph1e941001sdxqtl32ttnxl	cmpy0w9mr001jxslurh31rbcc	TOUS	2026-06-03 12:08:54.701	2026-06-03 12:08:54.701
cmpy0whx1022uxsluw8wx96mz	cmph1e941001sdxqtl32ttnxl	cmpy0w9n5001kxsluxge1ggzv	TOUS	2026-06-03 12:08:54.71	2026-06-03 12:08:54.71
cmpy0whxb022wxslu4j91cnos	cmph1e941001sdxqtl32ttnxl	cmpy0w9nb001lxslukwj1ym04	TOUS	2026-06-03 12:08:54.719	2026-06-03 12:08:54.719
cmpy0whxk022yxsluyxxjibh9	cmph1e941001sdxqtl32ttnxl	cmpy0w9nj001mxslu4i6t7e6h	TOUS	2026-06-03 12:08:54.728	2026-06-03 12:08:54.728
cmpy0whxp0230xsluyxxjy1ow	cmph1e941001sdxqtl32ttnxl	cmpy0w9nq001nxslu7ntdepr4	TOUS	2026-06-03 12:08:54.734	2026-06-03 12:08:54.734
cmpy0whxv0232xsluwb6emo39	cmph1e941001sdxqtl32ttnxl	cmpy0w9ny001oxsluy7y1cdfp	TOUS	2026-06-03 12:08:54.739	2026-06-03 12:08:54.739
cmpy0why00234xslustp03wul	cmph1e941001sdxqtl32ttnxl	cmpy0w9o6001pxslu3k082m7c	TOUS	2026-06-03 12:08:54.744	2026-06-03 12:08:54.744
cmpy0whyh0236xslunpb3ck5e	cmph1e939001idxqtod653edd	cmpy0w99n0002xslupmelcajf	TOUS	2026-06-03 12:08:54.761	2026-06-03 12:08:54.761
cmpy0whyo0238xslu5haxegph	cmph1e939001idxqtod653edd	cmpy0w99w0003xsluoyd1kgfo	TOUS	2026-06-03 12:08:54.768	2026-06-03 12:08:54.768
cmpy0whz2023axslu3jujyax0	cmph1e939001idxqtod653edd	cmpy0w9a20004xsluaejg3vsn	TOUS	2026-06-03 12:08:54.782	2026-06-03 12:08:54.782
cmpy0whz7023cxslu2cvvcau4	cmph1e939001idxqtod653edd	cmpy0w9a90005xslug1pf2oxb	TOUS	2026-06-03 12:08:54.787	2026-06-03 12:08:54.787
cmpy0whzf023exslurz5zdchd	cmph1e939001idxqtod653edd	cmpy0w9ak0006xsluwokhuak0	TOUS	2026-06-03 12:08:54.795	2026-06-03 12:08:54.795
cmpy0whzk023gxslujg533dss	cmph1e939001idxqtod653edd	cmpy0w9at0007xslu5xv4ow0o	TOUS	2026-06-03 12:08:54.801	2026-06-03 12:08:54.801
cmpy0whzp023ixsluy7rsb07f	cmph1e939001idxqtod653edd	cmpy0w9ay0008xsluv3m502fd	TOUS	2026-06-03 12:08:54.805	2026-06-03 12:08:54.805
cmpy0whzs023kxsluz3ao99xa	cmph1e939001idxqtod653edd	cmpy0w9cl0009xslua7amxxwn	TOUS	2026-06-03 12:08:54.809	2026-06-03 12:08:54.809
cmpy0whzx023mxslumtbl2i5h	cmph1e939001idxqtod653edd	cmpy0w9cu000axsluk5c0v237	TOUS	2026-06-03 12:08:54.814	2026-06-03 12:08:54.814
cmpy0wi04023oxslup9nf2xsb	cmph1e939001idxqtod653edd	cmpy0w9dc000bxsluycw8yl5s	TOUS	2026-06-03 12:08:54.82	2026-06-03 12:08:54.82
cmpy0wi0b023qxslu3lwnvbk9	cmph1e939001idxqtod653edd	cmpy0w9dj000cxsluzph3nkz6	TOUS	2026-06-03 12:08:54.827	2026-06-03 12:08:54.827
cmpy0wi0f023sxsluzh5481om	cmph1e939001idxqtod653edd	cmpy0w9dn000dxslunlq0u46r	TOUS	2026-06-03 12:08:54.831	2026-06-03 12:08:54.831
cmpy0wi0j023uxslugmyk630x	cmph1e939001idxqtod653edd	cmpy0w9ds000exslucpw8fql3	TOUS	2026-06-03 12:08:54.835	2026-06-03 12:08:54.835
cmpy0wi0m023wxsluhof4ymgw	cmph1e939001idxqtod653edd	cmpy0w9dx000fxsluvn7gmlzr	TOUS	2026-06-03 12:08:54.839	2026-06-03 12:08:54.839
cmpy0wi0q023yxslupw75tbrv	cmph1e939001idxqtod653edd	cmpy0w9e9000gxslust4jrf38	TOUS	2026-06-03 12:08:54.843	2026-06-03 12:08:54.843
cmpy0wi0x0240xslun5c2empn	cmph1e939001idxqtod653edd	cmpy0w9el000hxsluo12avlw6	TOUS	2026-06-03 12:08:54.849	2026-06-03 12:08:54.849
cmpy0wi140242xslu3jcwtb98	cmph1e939001idxqtod653edd	cmpy0w9eq000ixslugwzmlcbd	TOUS	2026-06-03 12:08:54.856	2026-06-03 12:08:54.856
cmpy0wi190244xslumqlj02tq	cmph1e939001idxqtod653edd	cmpy0w9ev000jxsluipqmdj1j	TOUS	2026-06-03 12:08:54.861	2026-06-03 12:08:54.861
cmpy0wi1d0246xslupz25yt69	cmph1e939001idxqtod653edd	cmpy0w9f0000kxslup24xi1tw	TOUS	2026-06-03 12:08:54.865	2026-06-03 12:08:54.865
cmpy0wi1i0248xsluua5rxv9v	cmph1e939001idxqtod653edd	cmpy0w9f8000lxslutq5e2dzi	TOUS	2026-06-03 12:08:54.871	2026-06-03 12:08:54.871
cmpy0wi1t024axsluwhaaewn2	cmph1e939001idxqtod653edd	cmpy0w9fe000mxslu9ryxhepx	TOUS	2026-06-03 12:08:54.882	2026-06-03 12:08:54.882
cmpy0wi21024cxslu6kwpcbtp	cmph1e939001idxqtod653edd	cmpy0w9fn000nxsluhsgamgad	TOUS	2026-06-03 12:08:54.89	2026-06-03 12:08:54.89
cmpy0wi27024exsluu0f6dyf9	cmph1e939001idxqtod653edd	cmpy0w9fw000oxslu1089s6mq	TOUS	2026-06-03 12:08:54.896	2026-06-03 12:08:54.896
cmpy0wi2d024gxslupjfu1p6h	cmph1e939001idxqtod653edd	cmpy0w9g5000pxsluudo8fmb0	TOUS	2026-06-03 12:08:54.901	2026-06-03 12:08:54.901
cmpy0wi2l024ixslunfpq1akh	cmph1e939001idxqtod653edd	cmpy0w9gd000qxsluujsoynlw	TOUS	2026-06-03 12:08:54.91	2026-06-03 12:08:54.91
cmpy0wi2p024kxslum2kj3ol0	cmph1e939001idxqtod653edd	cmpy0w9gj000rxslux8c25h4g	TOUS	2026-06-03 12:08:54.913	2026-06-03 12:08:54.913
cmpy0wi2s024mxslubv1s4e2e	cmph1e939001idxqtod653edd	cmpy0w9gn000sxsluncommzp5	TOUS	2026-06-03 12:08:54.917	2026-06-03 12:08:54.917
cmpy0wi32024oxsluko4ee027	cmph1e939001idxqtod653edd	cmpy0w9gw000txslu8ud5lt6v	TOUS	2026-06-03 12:08:54.926	2026-06-03 12:08:54.926
cmpy0wi3b024qxslu2oat9625	cmph1e939001idxqtod653edd	cmpy0w9h6000uxsluj4nfsp30	TOUS	2026-06-03 12:08:54.936	2026-06-03 12:08:54.936
cmpy0wi3h024sxslujgszblrf	cmph1e939001idxqtod653edd	cmpy0w9hd000vxslulgrey7d6	TOUS	2026-06-03 12:08:54.941	2026-06-03 12:08:54.941
cmpy0wi3l024uxslu04xr3u53	cmph1e939001idxqtod653edd	cmpy0w9hk000wxsluk03834tp	TOUS	2026-06-03 12:08:54.945	2026-06-03 12:08:54.945
cmpy0wi3o024wxslucbqfh223	cmph1e939001idxqtod653edd	cmpy0w9jz0019xsluivf0qqk2	TOUS	2026-06-03 12:08:54.949	2026-06-03 12:08:54.949
cmpy0wi3v024yxslups6dhnjg	cmph1e939001idxqtod653edd	cmpy0w9ke001axslu3wh6gw5s	TOUS	2026-06-03 12:08:54.955	2026-06-03 12:08:54.955
cmpy0wi430250xslu1dnmqlzl	cmph1e939001idxqtod653edd	cmpy0w9kq001bxsluqbi0s113	TOUS	2026-06-03 12:08:54.964	2026-06-03 12:08:54.964
cmpy0wi480252xslugb9jsoj5	cmph1e939001idxqtod653edd	cmpy0w9ky001cxsluroone6lj	TOUS	2026-06-03 12:08:54.969	2026-06-03 12:08:54.969
cmpy0wi5f025gxslu3qtxulcu	cmph1e939001idxqtod653edd	cmpy0w9if0010xsluzw43ozf3	TOUS	2026-06-03 12:08:55.011	2026-06-03 12:08:55.011
cmpy0wi90026exslutg6x1f8y	cmph1e939001idxqtod653edd	cmpy0w9ny001oxsluy7y1cdfp	TOUS	2026-06-03 12:08:55.14	2026-06-03 12:08:55.14
cmpy0wi97026gxslu50cwleb7	cmph1e939001idxqtod653edd	cmpy0w9o6001pxslu3k082m7c	TOUS	2026-06-03 12:08:55.147	2026-06-03 12:08:55.147
cmpy0wi9w026ixslujhm9xry7	cmph1e93p001odxqtay7jxswd	cmpy0w99n0002xslupmelcajf	TOUS	2026-06-03 12:08:55.172	2026-06-03 12:08:55.172
cmpy0wia2026kxslubdrud7k5	cmph1e93p001odxqtay7jxswd	cmpy0w99w0003xsluoyd1kgfo	TOUS	2026-06-03 12:08:55.178	2026-06-03 12:08:55.178
cmpy0wia7026mxslu1h3dr8n4	cmph1e93p001odxqtay7jxswd	cmpy0w9a20004xsluaejg3vsn	TOUS	2026-06-03 12:08:55.183	2026-06-03 12:08:55.183
cmpy0wiad026oxslu0g80zj9s	cmph1e93p001odxqtay7jxswd	cmpy0w9a90005xslug1pf2oxb	TOUS	2026-06-03 12:08:55.189	2026-06-03 12:08:55.189
cmpy0wiak026qxslu8xevw36k	cmph1e93p001odxqtay7jxswd	cmpy0w9ak0006xsluwokhuak0	TOUS	2026-06-03 12:08:55.196	2026-06-03 12:08:55.196
cmpy0wiap026sxslufo5fxbf4	cmph1e93p001odxqtay7jxswd	cmpy0w9at0007xslu5xv4ow0o	TOUS	2026-06-03 12:08:55.201	2026-06-03 12:08:55.201
cmpy0wiat026uxsluc0metuzp	cmph1e93p001odxqtay7jxswd	cmpy0w9ay0008xsluv3m502fd	TOUS	2026-06-03 12:08:55.205	2026-06-03 12:08:55.205
cmpy0wib0026wxslu1ldk5vi7	cmph1e93p001odxqtay7jxswd	cmpy0w9cl0009xslua7amxxwn	TOUS	2026-06-03 12:08:55.212	2026-06-03 12:08:55.212
cmpy0wio602b0xslul8m3dvj2	cmph1e99v002idxqtixs5epw7	cmpy0w9fn000nxsluhsgamgad	TOUS	2026-06-03 12:08:55.686	2026-06-03 12:08:55.686
cmpy0wiob02b2xsluggym7n4f	cmph1e99v002idxqtixs5epw7	cmpy0w9fw000oxslu1089s6mq	TOUS	2026-06-03 12:08:55.691	2026-06-03 12:08:55.691
cmpy0wioe02b4xslututb2ks0	cmph1e99v002idxqtixs5epw7	cmpy0w9g5000pxsluudo8fmb0	TOUS	2026-06-03 12:08:55.695	2026-06-03 12:08:55.695
cmpy0wiom02b6xsluz1pwwlj8	cmph1e99v002idxqtixs5epw7	cmpy0w9gd000qxsluujsoynlw	TOUS	2026-06-03 12:08:55.703	2026-06-03 12:08:55.703
cmpy0wioq02b8xsluvyfwtfv1	cmph1e99v002idxqtixs5epw7	cmpy0w9gj000rxslux8c25h4g	TOUS	2026-06-03 12:08:55.707	2026-06-03 12:08:55.707
cmpy0wiox02baxslurl3zgd9h	cmph1e99v002idxqtixs5epw7	cmpy0w9gn000sxsluncommzp5	TOUS	2026-06-03 12:08:55.713	2026-06-03 12:08:55.713
cmpy0wip702bcxslu3wbbo4zm	cmph1e99v002idxqtixs5epw7	cmpy0w9gw000txslu8ud5lt6v	TOUS	2026-06-03 12:08:55.723	2026-06-03 12:08:55.723
cmpy0wipd02bexsluse6e13jp	cmph1e99v002idxqtixs5epw7	cmpy0w9h6000uxsluj4nfsp30	TOUS	2026-06-03 12:08:55.729	2026-06-03 12:08:55.729
cmpy0wipg02bgxsluk1ka40xq	cmph1e99v002idxqtixs5epw7	cmpy0w9hd000vxslulgrey7d6	TOUS	2026-06-03 12:08:55.733	2026-06-03 12:08:55.733
cmpy0wipl02bixslu225x16od	cmph1e99v002idxqtixs5epw7	cmpy0w9hk000wxsluk03834tp	TOUS	2026-06-03 12:08:55.737	2026-06-03 12:08:55.737
cmpy0wipt02bkxslun0zyfgj6	cmph1e99v002idxqtixs5epw7	cmpy0w9jz0019xsluivf0qqk2	TOUS	2026-06-03 12:08:55.746	2026-06-03 12:08:55.746
cmpy0wiq002bmxsluu46dyi1f	cmph1e99v002idxqtixs5epw7	cmpy0w9ke001axslu3wh6gw5s	TOUS	2026-06-03 12:08:55.752	2026-06-03 12:08:55.752
cmpy0wiq502boxslukoot1wrv	cmph1e99v002idxqtixs5epw7	cmpy0w9kq001bxsluqbi0s113	TOUS	2026-06-03 12:08:55.758	2026-06-03 12:08:55.758
cmpy0wiqi02bqxslujop8vpzs	cmph1e99v002idxqtixs5epw7	cmpy0w9ky001cxsluroone6lj	TOUS	2026-06-03 12:08:55.77	2026-06-03 12:08:55.77
cmpy0wiqq02bsxslukdnx3rcf	cmph1e99v002idxqtixs5epw7	cmpy0w9l5001dxslu0jpruskv	TOUS	2026-06-03 12:08:55.778	2026-06-03 12:08:55.778
cmpy0wiqv02buxslu4a394t18	cmph1e99v002idxqtixs5epw7	cmpy0w9li001exslulluylelv	TOUS	2026-06-03 12:08:55.783	2026-06-03 12:08:55.783
cmpy0wiqz02bwxslulzttnlw7	cmph1e99v002idxqtixs5epw7	cmpy0w9lo001fxslu3y4wt5oe	TOUS	2026-06-03 12:08:55.787	2026-06-03 12:08:55.787
cmpy0wir802byxslu9l3aqae5	cmph1e99v002idxqtixs5epw7	cmpy0w9hq000xxslua7c8egn7	TOUS	2026-06-03 12:08:55.796	2026-06-03 12:08:55.796
cmpy0wirf02c0xslup3zuu8ww	cmph1e99v002idxqtixs5epw7	cmpy0w9hw000yxslu2we7l749	TOUS	2026-06-03 12:08:55.803	2026-06-03 12:08:55.803
cmpy0wirj02c2xsluc4u4yhtk	cmph1e99v002idxqtixs5epw7	cmpy0w9hz000zxsluqmancxqb	TOUS	2026-06-03 12:08:55.807	2026-06-03 12:08:55.807
cmpy0wiro02c4xsluz7dzwtnk	cmph1e99v002idxqtixs5epw7	cmpy0w9if0010xsluzw43ozf3	TOUS	2026-06-03 12:08:55.812	2026-06-03 12:08:55.812
cmpy0wis502c6xsluwqu9q3qp	cmph1e99v002idxqtixs5epw7	cmpy0w9im0011xslui9fcgqcc	TOUS	2026-06-03 12:08:55.83	2026-06-03 12:08:55.83
cmpy0wisb02c8xsluwm513ini	cmph1e99v002idxqtixs5epw7	cmpy0w9is0012xslugg62a0uh	TOUS	2026-06-03 12:08:55.835	2026-06-03 12:08:55.835
cmpy0wisi02caxslu9mqg4xi1	cmph1e99v002idxqtixs5epw7	cmpy0w9ix0013xsluza8mo7ro	TOUS	2026-06-03 12:08:55.843	2026-06-03 12:08:55.843
cmpy0wiss02ccxsluvsjdti1z	cmph1e99v002idxqtixs5epw7	cmpy0w9j30014xslud4zaynnv	TOUS	2026-06-03 12:08:55.852	2026-06-03 12:08:55.852
cmpy0wit102cexslu51pi9522	cmph1e99v002idxqtixs5epw7	cmpy0w9j80015xslu78yxtixm	TOUS	2026-06-03 12:08:55.862	2026-06-03 12:08:55.862
cmpy0wit702cgxslu2j75x3yh	cmph1e99v002idxqtixs5epw7	cmpy0w9jj0016xsluz2chw1st	TOUS	2026-06-03 12:08:55.867	2026-06-03 12:08:55.867
cmpy0witb02cixslubwxynzqv	cmph1e99v002idxqtixs5epw7	cmpy0w9jp0017xslur7qcqyxv	TOUS	2026-06-03 12:08:55.872	2026-06-03 12:08:55.872
cmpy0witi02ckxslu07ywflco	cmph1e99v002idxqtixs5epw7	cmpy0w9ju0018xslu0bq2l65n	TOUS	2026-06-03 12:08:55.878	2026-06-03 12:08:55.878
cmpy0witm02cmxslu6nhpbbmg	cmph1e99v002idxqtixs5epw7	cmpy0w9lu001gxslupddk8lkc	TOUS	2026-06-03 12:08:55.883	2026-06-03 12:08:55.883
cmpy0witq02coxsluu2pugctp	cmph1e99v002idxqtixs5epw7	cmpy0w9m0001hxslu8qmz20ff	TOUS	2026-06-03 12:08:55.887	2026-06-03 12:08:55.887
cmpy0witw02cqxslumj1kxcqg	cmph1e99v002idxqtixs5epw7	cmpy0w9m7001ixsluuzoeih31	TOUS	2026-06-03 12:08:55.892	2026-06-03 12:08:55.892
cmpy0wiu602csxslu1iaypf3v	cmph1e99v002idxqtixs5epw7	cmpy0w9mr001jxslurh31rbcc	TOUS	2026-06-03 12:08:55.902	2026-06-03 12:08:55.902
cmpy0wiuc02cuxslug4hg81kj	cmph1e99v002idxqtixs5epw7	cmpy0w9n5001kxsluxge1ggzv	TOUS	2026-06-03 12:08:55.908	2026-06-03 12:08:55.908
cmpy0wiuq02cwxsluuotffq0y	cmph1e99v002idxqtixs5epw7	cmpy0w9nb001lxslukwj1ym04	TOUS	2026-06-03 12:08:55.922	2026-06-03 12:08:55.922
cmpy0wiuv02cyxslu949nnpbb	cmph1e99v002idxqtixs5epw7	cmpy0w9nj001mxslu4i6t7e6h	TOUS	2026-06-03 12:08:55.928	2026-06-03 12:08:55.928
cmpy0wifz028kxslu2zen4y1a	cmph1e93p001odxqtay7jxswd	cmpy0w9lo001fxslu3y4wt5oe	TOUS	2026-06-03 12:08:55.392	2026-06-03 12:08:55.392
cmpy0wig5028mxsluzws44wzn	cmph1e93p001odxqtay7jxswd	cmpy0w9hq000xxslua7c8egn7	TOUS	2026-06-03 12:08:55.397	2026-06-03 12:08:55.397
cmpy0wig9028oxsluinwaqnlb	cmph1e93p001odxqtay7jxswd	cmpy0w9hw000yxslu2we7l749	TOUS	2026-06-03 12:08:55.401	2026-06-03 12:08:55.401
cmpy0wigh028qxsluhnq4bce2	cmph1e93p001odxqtay7jxswd	cmpy0w9hz000zxsluqmancxqb	TOUS	2026-06-03 12:08:55.41	2026-06-03 12:08:55.41
cmpy0wigr028sxslu9stpbrre	cmph1e93p001odxqtay7jxswd	cmpy0w9if0010xsluzw43ozf3	TOUS	2026-06-03 12:08:55.42	2026-06-03 12:08:55.42
cmpy0wih2028uxslusi57htxd	cmph1e93p001odxqtay7jxswd	cmpy0w9im0011xslui9fcgqcc	TOUS	2026-06-03 12:08:55.43	2026-06-03 12:08:55.43
cmpy0wih7028wxsludxcdrl93	cmph1e93p001odxqtay7jxswd	cmpy0w9is0012xslugg62a0uh	TOUS	2026-06-03 12:08:55.436	2026-06-03 12:08:55.436
cmpy0wihc028yxsluit6hfpfl	cmph1e93p001odxqtay7jxswd	cmpy0w9ix0013xsluza8mo7ro	TOUS	2026-06-03 12:08:55.441	2026-06-03 12:08:55.441
cmpy0wihm0290xslubc2rxfkr	cmph1e93p001odxqtay7jxswd	cmpy0w9j30014xslud4zaynnv	TOUS	2026-06-03 12:08:55.45	2026-06-03 12:08:55.45
cmpy0wihv0292xslum555998t	cmph1e93p001odxqtay7jxswd	cmpy0w9j80015xslu78yxtixm	TOUS	2026-06-03 12:08:55.459	2026-06-03 12:08:55.459
cmpy0wii10294xslun4f3bw9q	cmph1e93p001odxqtay7jxswd	cmpy0w9jj0016xsluz2chw1st	TOUS	2026-06-03 12:08:55.465	2026-06-03 12:08:55.465
cmpy0wii80296xslufe124c2f	cmph1e93p001odxqtay7jxswd	cmpy0w9jp0017xslur7qcqyxv	TOUS	2026-06-03 12:08:55.472	2026-06-03 12:08:55.472
cmpy0wiii0298xsluo2kjyy9c	cmph1e93p001odxqtay7jxswd	cmpy0w9ju0018xslu0bq2l65n	TOUS	2026-06-03 12:08:55.482	2026-06-03 12:08:55.482
cmpy0wiiq029axslu56ymru1h	cmph1e93p001odxqtay7jxswd	cmpy0w9lu001gxslupddk8lkc	TOUS	2026-06-03 12:08:55.49	2026-06-03 12:08:55.49
cmpy0wiiw029cxslu085l0guw	cmph1e93p001odxqtay7jxswd	cmpy0w9m0001hxslu8qmz20ff	TOUS	2026-06-03 12:08:55.496	2026-06-03 12:08:55.496
cmpy0wij1029exslucud21ei1	cmph1e93p001odxqtay7jxswd	cmpy0w9m7001ixsluuzoeih31	TOUS	2026-06-03 12:08:55.501	2026-06-03 12:08:55.501
cmpy0wij5029gxsluuu5j3tfg	cmph1e93p001odxqtay7jxswd	cmpy0w9mr001jxslurh31rbcc	TOUS	2026-06-03 12:08:55.505	2026-06-03 12:08:55.505
cmpy0wij9029ixslusgdc7hpf	cmph1e93p001odxqtay7jxswd	cmpy0w9n5001kxsluxge1ggzv	TOUS	2026-06-03 12:08:55.509	2026-06-03 12:08:55.509
cmpy0wijg029kxslusjtwuhly	cmph1e93p001odxqtay7jxswd	cmpy0w9nb001lxslukwj1ym04	TOUS	2026-06-03 12:08:55.516	2026-06-03 12:08:55.516
cmpy0wijl029mxslulhhpsubs	cmph1e93p001odxqtay7jxswd	cmpy0w9nj001mxslu4i6t7e6h	TOUS	2026-06-03 12:08:55.522	2026-06-03 12:08:55.522
cmpy0wijr029oxslutcbe55oq	cmph1e93p001odxqtay7jxswd	cmpy0w9nq001nxslu7ntdepr4	TOUS	2026-06-03 12:08:55.527	2026-06-03 12:08:55.527
cmpy0wijv029qxslu7aiv3qmc	cmph1e93p001odxqtay7jxswd	cmpy0w9ny001oxsluy7y1cdfp	TOUS	2026-06-03 12:08:55.531	2026-06-03 12:08:55.531
cmpy0wijz029sxslujb56bqnv	cmph1e93p001odxqtay7jxswd	cmpy0w9o6001pxslu3k082m7c	TOUS	2026-06-03 12:08:55.535	2026-06-03 12:08:55.535
cmpy0wika029uxsludvhzraj1	cmph1e99v002idxqtixs5epw7	cmpy0w99n0002xslupmelcajf	TOUS	2026-06-03 12:08:55.546	2026-06-03 12:08:55.546
cmpy0wikj029wxslusyk09ark	cmph1e99v002idxqtixs5epw7	cmpy0w99w0003xsluoyd1kgfo	TOUS	2026-06-03 12:08:55.555	2026-06-03 12:08:55.555
cmpy0wikr029yxslu5pcx8a0b	cmph1e99v002idxqtixs5epw7	cmpy0w9a20004xsluaejg3vsn	TOUS	2026-06-03 12:08:55.563	2026-06-03 12:08:55.563
cmpy0wikx02a0xsluqiy5wty3	cmph1e99v002idxqtixs5epw7	cmpy0w9a90005xslug1pf2oxb	TOUS	2026-06-03 12:08:55.568	2026-06-03 12:08:55.568
cmpy0wil902a2xslufs2ewbo7	cmph1e99v002idxqtixs5epw7	cmpy0w9ak0006xsluwokhuak0	TOUS	2026-06-03 12:08:55.581	2026-06-03 12:08:55.581
cmpy0wilc02a4xsluvtd1glrh	cmph1e99v002idxqtixs5epw7	cmpy0w9at0007xslu5xv4ow0o	TOUS	2026-06-03 12:08:55.585	2026-06-03 12:08:55.585
cmpy0wili02a6xslu2vn684i5	cmph1e99v002idxqtixs5epw7	cmpy0w9ay0008xsluv3m502fd	TOUS	2026-06-03 12:08:55.59	2026-06-03 12:08:55.59
cmpy0wilo02a8xslu0highhjp	cmph1e99v002idxqtixs5epw7	cmpy0w9cl0009xslua7amxxwn	TOUS	2026-06-03 12:08:55.597	2026-06-03 12:08:55.597
cmpy0wilx02aaxslu6pqf2lf4	cmph1e99v002idxqtixs5epw7	cmpy0w9cu000axsluk5c0v237	TOUS	2026-06-03 12:08:55.605	2026-06-03 12:08:55.605
cmpy0wim302acxslus2q6xxng	cmph1e99v002idxqtixs5epw7	cmpy0w9dc000bxsluycw8yl5s	TOUS	2026-06-03 12:08:55.611	2026-06-03 12:08:55.611
cmpy0wim702aexslun04qqcgc	cmph1e99v002idxqtixs5epw7	cmpy0w9dj000cxsluzph3nkz6	TOUS	2026-06-03 12:08:55.615	2026-06-03 12:08:55.615
cmpy0wima02agxslu6as5g88s	cmph1e99v002idxqtixs5epw7	cmpy0w9dn000dxslunlq0u46r	TOUS	2026-06-03 12:08:55.619	2026-06-03 12:08:55.619
cmpy0wimf02aixslu6uygjqjm	cmph1e99v002idxqtixs5epw7	cmpy0w9ds000exslucpw8fql3	TOUS	2026-06-03 12:08:55.623	2026-06-03 12:08:55.623
cmpy0wimk02akxslueeru8066	cmph1e99v002idxqtixs5epw7	cmpy0w9dx000fxsluvn7gmlzr	TOUS	2026-06-03 12:08:55.628	2026-06-03 12:08:55.628
cmpy0wimt02amxsluu7mxb0bu	cmph1e99v002idxqtixs5epw7	cmpy0w9e9000gxslust4jrf38	TOUS	2026-06-03 12:08:55.637	2026-06-03 12:08:55.637
cmpy0win002aoxslu6c6z791s	cmph1e99v002idxqtixs5epw7	cmpy0w9el000hxsluo12avlw6	TOUS	2026-06-03 12:08:55.644	2026-06-03 12:08:55.644
cmpy0win802aqxslu8a13ych9	cmph1e99v002idxqtixs5epw7	cmpy0w9eq000ixslugwzmlcbd	TOUS	2026-06-03 12:08:55.653	2026-06-03 12:08:55.653
cmpy0wind02asxslu6wnwe445	cmph1e99v002idxqtixs5epw7	cmpy0w9ev000jxsluipqmdj1j	TOUS	2026-06-03 12:08:55.658	2026-06-03 12:08:55.658
cmpy0winj02auxsluxqjbmj6w	cmph1e99v002idxqtixs5epw7	cmpy0w9f0000kxslup24xi1tw	TOUS	2026-06-03 12:08:55.663	2026-06-03 12:08:55.663
cmpy0winn02awxsluwn678yby	cmph1e99v002idxqtixs5epw7	cmpy0w9f8000lxslutq5e2dzi	TOUS	2026-06-03 12:08:55.667	2026-06-03 12:08:55.667
cmpy0winy02ayxsluwpnyp061	cmph1e99v002idxqtixs5epw7	cmpy0w9fe000mxslu9ryxhepx	TOUS	2026-06-03 12:08:55.678	2026-06-03 12:08:55.678
cmpy0wixz02dqxslumsglqvkl	cmph1e9a8002mdxqtxw5pka85	cmpy0w9dj000cxsluzph3nkz6	TOUS	2026-06-03 12:08:56.039	2026-06-03 12:08:56.039
cmpy0wiy402dsxsludta7xv2k	cmph1e9a8002mdxqtxw5pka85	cmpy0w9dn000dxslunlq0u46r	TOUS	2026-06-03 12:08:56.045	2026-06-03 12:08:56.045
cmpy0wiy802duxslu2ksmf6u4	cmph1e9a8002mdxqtxw5pka85	cmpy0w9ds000exslucpw8fql3	TOUS	2026-06-03 12:08:56.049	2026-06-03 12:08:56.049
cmpy0wiyf02dwxslu0pw8gt9h	cmph1e9a8002mdxqtxw5pka85	cmpy0w9dx000fxsluvn7gmlzr	TOUS	2026-06-03 12:08:56.055	2026-06-03 12:08:56.055
cmpy0wiym02dyxsluagw8t2yh	cmph1e9a8002mdxqtxw5pka85	cmpy0w9e9000gxslust4jrf38	TOUS	2026-06-03 12:08:56.063	2026-06-03 12:08:56.063
cmpy0wiyt02e0xsludlsaga2t	cmph1e9a8002mdxqtxw5pka85	cmpy0w9el000hxsluo12avlw6	TOUS	2026-06-03 12:08:56.069	2026-06-03 12:08:56.069
cmpy0wiyy02e2xslu8ngt6ub1	cmph1e9a8002mdxqtxw5pka85	cmpy0w9eq000ixslugwzmlcbd	TOUS	2026-06-03 12:08:56.075	2026-06-03 12:08:56.075
cmpy0wiz302e4xsluwqw8i3mg	cmph1e9a8002mdxqtxw5pka85	cmpy0w9ev000jxsluipqmdj1j	TOUS	2026-06-03 12:08:56.079	2026-06-03 12:08:56.079
cmpy0wizb02e6xslu2cwiwzcf	cmph1e9a8002mdxqtxw5pka85	cmpy0w9f0000kxslup24xi1tw	TOUS	2026-06-03 12:08:56.087	2026-06-03 12:08:56.087
cmpy0wizf02e8xsluy1c3aoeu	cmph1e9a8002mdxqtxw5pka85	cmpy0w9f8000lxslutq5e2dzi	TOUS	2026-06-03 12:08:56.092	2026-06-03 12:08:56.092
cmpy0wizr02eaxsluzla7tcla	cmph1e9a8002mdxqtxw5pka85	cmpy0w9fe000mxslu9ryxhepx	TOUS	2026-06-03 12:08:56.103	2026-06-03 12:08:56.103
cmpy0wizx02ecxsluzv8x8kc2	cmph1e9a8002mdxqtxw5pka85	cmpy0w9fn000nxsluhsgamgad	TOUS	2026-06-03 12:08:56.109	2026-06-03 12:08:56.109
cmpy0wj0002eexslu4dv9acei	cmph1e9a8002mdxqtxw5pka85	cmpy0w9fw000oxslu1089s6mq	TOUS	2026-06-03 12:08:56.113	2026-06-03 12:08:56.113
cmpy0wj0502egxslun4rotnfi	cmph1e9a8002mdxqtxw5pka85	cmpy0w9g5000pxsluudo8fmb0	TOUS	2026-06-03 12:08:56.117	2026-06-03 12:08:56.117
cmpy0wj0a02eixslui18tixkx	cmph1e9a8002mdxqtxw5pka85	cmpy0w9gd000qxsluujsoynlw	TOUS	2026-06-03 12:08:56.123	2026-06-03 12:08:56.123
cmpy0wj0o02ekxslula3bzkyx	cmph1e9a8002mdxqtxw5pka85	cmpy0w9gj000rxslux8c25h4g	TOUS	2026-06-03 12:08:56.136	2026-06-03 12:08:56.136
cmpy0wj0v02emxsluvx8annes	cmph1e9a8002mdxqtxw5pka85	cmpy0w9gn000sxsluncommzp5	TOUS	2026-06-03 12:08:56.144	2026-06-03 12:08:56.144
cmpy0wiv102d0xslu93ixo1rx	cmph1e99v002idxqtixs5epw7	cmpy0w9nq001nxslu7ntdepr4	TOUS	2026-06-03 12:08:55.934	2026-06-03 12:08:55.934
cmpy0wivd02d2xslujz7uxj7q	cmph1e99v002idxqtixs5epw7	cmpy0w9ny001oxsluy7y1cdfp	TOUS	2026-06-03 12:08:55.945	2026-06-03 12:08:55.945
cmpy0wivk02d4xslukg6t6nnm	cmph1e99v002idxqtixs5epw7	cmpy0w9o6001pxslu3k082m7c	TOUS	2026-06-03 12:08:55.952	2026-06-03 12:08:55.952
cmpy0wiw302d6xslu5ckuuyl0	cmph1e9a8002mdxqtxw5pka85	cmpy0w99n0002xslupmelcajf	TOUS	2026-06-03 12:08:55.971	2026-06-03 12:08:55.971
cmpy0wiwa02d8xslubahwk3h6	cmph1e9a8002mdxqtxw5pka85	cmpy0w99w0003xsluoyd1kgfo	TOUS	2026-06-03 12:08:55.978	2026-06-03 12:08:55.978
cmpy0wiwe02daxslu11asyi9k	cmph1e9a8002mdxqtxw5pka85	cmpy0w9a20004xsluaejg3vsn	TOUS	2026-06-03 12:08:55.983	2026-06-03 12:08:55.983
cmpy0wiwj02dcxsluydmfavt0	cmph1e9a8002mdxqtxw5pka85	cmpy0w9a90005xslug1pf2oxb	TOUS	2026-06-03 12:08:55.988	2026-06-03 12:08:55.988
cmpy0wiwt02dexslufbtrss44	cmph1e9a8002mdxqtxw5pka85	cmpy0w9ak0006xsluwokhuak0	TOUS	2026-06-03 12:08:55.997	2026-06-03 12:08:55.997
cmpy0wix002dgxslum5pg4272	cmph1e9a8002mdxqtxw5pka85	cmpy0w9at0007xslu5xv4ow0o	TOUS	2026-06-03 12:08:56.004	2026-06-03 12:08:56.004
cmpy0wix602dixslu3ng8ksic	cmph1e9a8002mdxqtxw5pka85	cmpy0w9ay0008xsluv3m502fd	TOUS	2026-06-03 12:08:56.01	2026-06-03 12:08:56.01
cmpy0wixd02dkxslu4ehjjbod	cmph1e9a8002mdxqtxw5pka85	cmpy0w9cl0009xslua7amxxwn	TOUS	2026-06-03 12:08:56.017	2026-06-03 12:08:56.017
cmpy0wixo02dmxsluvultgdna	cmph1e9a8002mdxqtxw5pka85	cmpy0w9cu000axsluk5c0v237	TOUS	2026-06-03 12:08:56.028	2026-06-03 12:08:56.028
cmpy0wixu02doxslu49xyaxx5	cmph1e9a8002mdxqtxw5pka85	cmpy0w9dc000bxsluycw8yl5s	TOUS	2026-06-03 12:08:56.035	2026-06-03 12:08:56.035
cmpy0wj4g02fqxsluoa2a3ie9	cmph1e9a8002mdxqtxw5pka85	cmpy0w9j80015xslu78yxtixm	TOUS	2026-06-03 12:08:56.272	2026-06-03 12:08:56.272
cmpy0wj4m02fsxsluqzdbd4a3	cmph1e9a8002mdxqtxw5pka85	cmpy0w9jj0016xsluz2chw1st	TOUS	2026-06-03 12:08:56.278	2026-06-03 12:08:56.278
cmpy0wj4w02fuxsluqx7oy97k	cmph1e9a8002mdxqtxw5pka85	cmpy0w9jp0017xslur7qcqyxv	TOUS	2026-06-03 12:08:56.288	2026-06-03 12:08:56.288
cmpy0wj5202fwxslu0sb7y7q6	cmph1e9a8002mdxqtxw5pka85	cmpy0w9ju0018xslu0bq2l65n	TOUS	2026-06-03 12:08:56.295	2026-06-03 12:08:56.295
cmpy0wj5a02fyxslusycnpapk	cmph1e9a8002mdxqtxw5pka85	cmpy0w9lu001gxslupddk8lkc	TOUS	2026-06-03 12:08:56.302	2026-06-03 12:08:56.302
cmpy0wj5g02g0xslugguic7cm	cmph1e9a8002mdxqtxw5pka85	cmpy0w9m0001hxslu8qmz20ff	TOUS	2026-06-03 12:08:56.308	2026-06-03 12:08:56.308
cmpy0wj5l02g2xslu2o73ty17	cmph1e9a8002mdxqtxw5pka85	cmpy0w9m7001ixsluuzoeih31	TOUS	2026-06-03 12:08:56.313	2026-06-03 12:08:56.313
cmpy0wj7z02goxsluldk0qchr	cmph1e92u001edxqt2iz7a8eu	cmpy0w9a90005xslug1pf2oxb	TOUS	2026-06-03 12:08:56.399	2026-06-03 12:08:56.399
cmpy0wj8302gqxslux6d6ftr2	cmph1e92u001edxqt2iz7a8eu	cmpy0w9ak0006xsluwokhuak0	TOUS	2026-06-03 12:08:56.403	2026-06-03 12:08:56.403
cmpy0wj8702gsxsluvm3wxm4j	cmph1e92u001edxqt2iz7a8eu	cmpy0w9at0007xslu5xv4ow0o	TOUS	2026-06-03 12:08:56.407	2026-06-03 12:08:56.407
cmpy0wj8f02guxslu3xw3s36u	cmph1e92u001edxqt2iz7a8eu	cmpy0w9ay0008xsluv3m502fd	TOUS	2026-06-03 12:08:56.415	2026-06-03 12:08:56.415
cmpy0wj8l02gwxslukd2dq59d	cmph1e92u001edxqt2iz7a8eu	cmpy0w9cl0009xslua7amxxwn	TOUS	2026-06-03 12:08:56.422	2026-06-03 12:08:56.422
cmpy0wj8r02gyxsluc8m96z8i	cmph1e92u001edxqt2iz7a8eu	cmpy0w9cu000axsluk5c0v237	TOUS	2026-06-03 12:08:56.427	2026-06-03 12:08:56.427
cmpy0wj8z02h2xsluyv5f4uw9	cmph1e92u001edxqt2iz7a8eu	cmpy0w9dj000cxsluzph3nkz6	TOUS	2026-06-03 12:08:56.435	2026-06-03 12:08:56.435
cmpy0wj9902h4xsluxdzmuuib	cmph1e92u001edxqt2iz7a8eu	cmpy0w9dn000dxslunlq0u46r	TOUS	2026-06-03 12:08:56.446	2026-06-03 12:08:56.446
cmpy0wj9h02h6xsluoncqx539	cmph1e92u001edxqt2iz7a8eu	cmpy0w9ds000exslucpw8fql3	TOUS	2026-06-03 12:08:56.454	2026-06-03 12:08:56.454
cmpy0wj9n02h8xslu4if8hcxo	cmph1e92u001edxqt2iz7a8eu	cmpy0w9dx000fxsluvn7gmlzr	TOUS	2026-06-03 12:08:56.459	2026-06-03 12:08:56.459
cmpy0wj9q02haxslu0ahi9t4d	cmph1e92u001edxqt2iz7a8eu	cmpy0w9e9000gxslust4jrf38	TOUS	2026-06-03 12:08:56.463	2026-06-03 12:08:56.463
cmpy0wj9x02hcxslu2psmtvrk	cmph1e92u001edxqt2iz7a8eu	cmpy0w9el000hxsluo12avlw6	TOUS	2026-06-03 12:08:56.469	2026-06-03 12:08:56.469
cmpy0wja402hexslusq3f2ohj	cmph1e92u001edxqt2iz7a8eu	cmpy0w9eq000ixslugwzmlcbd	TOUS	2026-06-03 12:08:56.477	2026-06-03 12:08:56.477
cmpy0wjac02hgxsluamaa13sk	cmph1e92u001edxqt2iz7a8eu	cmpy0w9ev000jxsluipqmdj1j	TOUS	2026-06-03 12:08:56.484	2026-06-03 12:08:56.484
cmpy0wjam02hixslu8pzgtgnw	cmph1e92u001edxqt2iz7a8eu	cmpy0w9f0000kxslup24xi1tw	TOUS	2026-06-03 12:08:56.494	2026-06-03 12:08:56.494
cmpy0wjat02hkxslu1icj3lk0	cmph1e92u001edxqt2iz7a8eu	cmpy0w9f8000lxslutq5e2dzi	TOUS	2026-06-03 12:08:56.501	2026-06-03 12:08:56.501
cmpy0wjaz02hmxslu6hwg3k6q	cmph1e92u001edxqt2iz7a8eu	cmpy0w9fe000mxslu9ryxhepx	TOUS	2026-06-03 12:08:56.507	2026-06-03 12:08:56.507
cmpy0wjb402hoxslu17gf1cuy	cmph1e92u001edxqt2iz7a8eu	cmpy0w9fn000nxsluhsgamgad	TOUS	2026-06-03 12:08:56.512	2026-06-03 12:08:56.512
cmpy0wjbc02hqxslueg1zwj73	cmph1e92u001edxqt2iz7a8eu	cmpy0w9fw000oxslu1089s6mq	TOUS	2026-06-03 12:08:56.52	2026-06-03 12:08:56.52
cmpy0wjbk02hsxsluu6ykg1xk	cmph1e92u001edxqt2iz7a8eu	cmpy0w9g5000pxsluudo8fmb0	TOUS	2026-06-03 12:08:56.528	2026-06-03 12:08:56.528
cmpy0wjbr02huxslucgs0jqq3	cmph1e92u001edxqt2iz7a8eu	cmpy0w9gd000qxsluujsoynlw	TOUS	2026-06-03 12:08:56.535	2026-06-03 12:08:56.535
cmpy0wjbv02hwxslusrnj5vqc	cmph1e92u001edxqt2iz7a8eu	cmpy0w9gj000rxslux8c25h4g	TOUS	2026-06-03 12:08:56.539	2026-06-03 12:08:56.539
cmpy0wjc002hyxslur67pzp6b	cmph1e92u001edxqt2iz7a8eu	cmpy0w9gn000sxsluncommzp5	TOUS	2026-06-03 12:08:56.544	2026-06-03 12:08:56.544
cmpy0wje702imxsluxhi2wn31	cmph1e92u001edxqt2iz7a8eu	cmpy0w9hq000xxslua7c8egn7	TOUS	2026-06-03 12:08:56.623	2026-06-03 12:08:56.623
cmpy0wjed02ioxsludnztqjyc	cmph1e92u001edxqt2iz7a8eu	cmpy0w9hw000yxslu2we7l749	TOUS	2026-06-03 12:08:56.629	2026-06-03 12:08:56.629
cmpy0wjek02iqxsluvlrqe2j4	cmph1e92u001edxqt2iz7a8eu	cmpy0w9hz000zxsluqmancxqb	TOUS	2026-06-03 12:08:56.636	2026-06-03 12:08:56.636
cmpy0wjep02isxslu7ucv7paa	cmph1e92u001edxqt2iz7a8eu	cmpy0w9if0010xsluzw43ozf3	TOUS	2026-06-03 12:08:56.641	2026-06-03 12:08:56.641
cmpy0wjet02iuxslugh8xxnjl	cmph1e92u001edxqt2iz7a8eu	cmpy0w9im0011xslui9fcgqcc	TOUS	2026-06-03 12:08:56.646	2026-06-03 12:08:56.646
cmpy0wjf002iwxslucw11wj2z	cmph1e92u001edxqt2iz7a8eu	cmpy0w9is0012xslugg62a0uh	TOUS	2026-06-03 12:08:56.653	2026-06-03 12:08:56.653
cmpy0wjf702iyxsluihbsmc0x	cmph1e92u001edxqt2iz7a8eu	cmpy0w9ix0013xsluza8mo7ro	TOUS	2026-06-03 12:08:56.659	2026-06-03 12:08:56.659
cmpy0wjfh02j0xslu8sgk76qx	cmph1e92u001edxqt2iz7a8eu	cmpy0w9j30014xslud4zaynnv	TOUS	2026-06-03 12:08:56.669	2026-06-03 12:08:56.669
cmpy0wjfl02j2xslunfhcrhyq	cmph1e92u001edxqt2iz7a8eu	cmpy0w9j80015xslu78yxtixm	TOUS	2026-06-03 12:08:56.674	2026-06-03 12:08:56.674
cmpy0wjfr02j4xsluaqbtrgmk	cmph1e92u001edxqt2iz7a8eu	cmpy0w9jj0016xsluz2chw1st	TOUS	2026-06-03 12:08:56.679	2026-06-03 12:08:56.679
cmpy0wjfx02j6xsluopxrdnp7	cmph1e92u001edxqt2iz7a8eu	cmpy0w9jp0017xslur7qcqyxv	TOUS	2026-06-03 12:08:56.685	2026-06-03 12:08:56.685
cmpy0wjg502j8xslu8ux3kv0i	cmph1e92u001edxqt2iz7a8eu	cmpy0w9ju0018xslu0bq2l65n	TOUS	2026-06-03 12:08:56.693	2026-06-03 12:08:56.693
cmpy0wjg902jaxsluh5qzck1c	cmph1e92u001edxqt2iz7a8eu	cmpy0w9lu001gxslupddk8lkc	TOUS	2026-06-03 12:08:56.698	2026-06-03 12:08:56.698
cmpy0wjgg02jcxslujsb268ro	cmph1e92u001edxqt2iz7a8eu	cmpy0w9m0001hxslu8qmz20ff	TOUS	2026-06-03 12:08:56.705	2026-06-03 12:08:56.705
cmpy0wjgl02jexsluln4czd63	cmph1e92u001edxqt2iz7a8eu	cmpy0w9m7001ixsluuzoeih31	TOUS	2026-06-03 12:08:56.709	2026-06-03 12:08:56.709
cmpy0wjgr02jgxsluo9extc6p	cmph1e92u001edxqt2iz7a8eu	cmpy0w9mr001jxslurh31rbcc	TOUS	2026-06-03 12:08:56.716	2026-06-03 12:08:56.716
cmpy0wjgx02jixslurnuupkkd	cmph1e92u001edxqt2iz7a8eu	cmpy0w9n5001kxsluxge1ggzv	TOUS	2026-06-03 12:08:56.722	2026-06-03 12:08:56.722
cmpy0wjh102jkxsluibzbzyzq	cmph1e92u001edxqt2iz7a8eu	cmpy0w9nb001lxslukwj1ym04	TOUS	2026-06-03 12:08:56.725	2026-06-03 12:08:56.725
cmpy0wj1202eoxslumakbnr69	cmph1e9a8002mdxqtxw5pka85	cmpy0w9gw000txslu8ud5lt6v	TOUS	2026-06-03 12:08:56.15	2026-06-03 12:08:56.15
cmpy0wj1802eqxsluppycm1at	cmph1e9a8002mdxqtxw5pka85	cmpy0w9h6000uxsluj4nfsp30	TOUS	2026-06-03 12:08:56.156	2026-06-03 12:08:56.156
cmpy0wj1h02esxsluxgfaf81q	cmph1e9a8002mdxqtxw5pka85	cmpy0w9hd000vxslulgrey7d6	TOUS	2026-06-03 12:08:56.165	2026-06-03 12:08:56.165
cmpy0wj1r02euxslufa13n0f6	cmph1e9a8002mdxqtxw5pka85	cmpy0w9hk000wxsluk03834tp	TOUS	2026-06-03 12:08:56.176	2026-06-03 12:08:56.176
cmpy0wj1x02ewxsluxuyazx8i	cmph1e9a8002mdxqtxw5pka85	cmpy0w9jz0019xsluivf0qqk2	TOUS	2026-06-03 12:08:56.181	2026-06-03 12:08:56.181
cmpy0wj2102eyxsluquzwobjc	cmph1e9a8002mdxqtxw5pka85	cmpy0w9ke001axslu3wh6gw5s	TOUS	2026-06-03 12:08:56.185	2026-06-03 12:08:56.185
cmpy0wj2602f0xsluv12dmfxe	cmph1e9a8002mdxqtxw5pka85	cmpy0w9kq001bxsluqbi0s113	TOUS	2026-06-03 12:08:56.19	2026-06-03 12:08:56.19
cmpy0wj2b02f2xslue6ei38pj	cmph1e9a8002mdxqtxw5pka85	cmpy0w9ky001cxsluroone6lj	TOUS	2026-06-03 12:08:56.196	2026-06-03 12:08:56.196
cmpy0wj2l02f4xslusfj8yn6x	cmph1e9a8002mdxqtxw5pka85	cmpy0w9l5001dxslu0jpruskv	TOUS	2026-06-03 12:08:56.205	2026-06-03 12:08:56.205
cmpy0wj2p02f6xsluibubw5hr	cmph1e9a8002mdxqtxw5pka85	cmpy0w9li001exslulluylelv	TOUS	2026-06-03 12:08:56.209	2026-06-03 12:08:56.209
cmpy0wj2v02f8xslu5mxuj45w	cmph1e9a8002mdxqtxw5pka85	cmpy0w9lo001fxslu3y4wt5oe	TOUS	2026-06-03 12:08:56.215	2026-06-03 12:08:56.215
cmpy0wj3002faxslu4smmqu4h	cmph1e9a8002mdxqtxw5pka85	cmpy0w9hq000xxslua7c8egn7	TOUS	2026-06-03 12:08:56.22	2026-06-03 12:08:56.22
cmpy0wj3902fcxsluk2w2c0wu	cmph1e9a8002mdxqtxw5pka85	cmpy0w9hw000yxslu2we7l749	TOUS	2026-06-03 12:08:56.229	2026-06-03 12:08:56.229
cmpy0wj3i02fexslus6djbja4	cmph1e9a8002mdxqtxw5pka85	cmpy0w9hz000zxsluqmancxqb	TOUS	2026-06-03 12:08:56.238	2026-06-03 12:08:56.238
cmpy0wj3q02fgxslu0003aiuq	cmph1e9a8002mdxqtxw5pka85	cmpy0w9if0010xsluzw43ozf3	TOUS	2026-06-03 12:08:56.246	2026-06-03 12:08:56.246
cmpy0wj3v02fixsluo9aamy6c	cmph1e9a8002mdxqtxw5pka85	cmpy0w9im0011xslui9fcgqcc	TOUS	2026-06-03 12:08:56.251	2026-06-03 12:08:56.251
cmpy0wj3y02fkxsluma10zvnj	cmph1e9a8002mdxqtxw5pka85	cmpy0w9is0012xslugg62a0uh	TOUS	2026-06-03 12:08:56.255	2026-06-03 12:08:56.255
cmpy0wj4302fmxslu6f3bpq60	cmph1e9a8002mdxqtxw5pka85	cmpy0w9ix0013xsluza8mo7ro	TOUS	2026-06-03 12:08:56.259	2026-06-03 12:08:56.259
cmpy0wj4902foxsluw43njq5x	cmph1e9a8002mdxqtxw5pka85	cmpy0w9j30014xslud4zaynnv	TOUS	2026-06-03 12:08:56.265	2026-06-03 12:08:56.265
cmpy0wj5r02g4xslu4zkvy6tu	cmph1e9a8002mdxqtxw5pka85	cmpy0w9mr001jxslurh31rbcc	TOUS	2026-06-03 12:08:56.319	2026-06-03 12:08:56.319
cmpy0wj5v02g6xsluvz1i3t4b	cmph1e9a8002mdxqtxw5pka85	cmpy0w9n5001kxsluxge1ggzv	TOUS	2026-06-03 12:08:56.323	2026-06-03 12:08:56.323
cmpy0wj6202g8xslukzojsifd	cmph1e9a8002mdxqtxw5pka85	cmpy0w9nb001lxslukwj1ym04	TOUS	2026-06-03 12:08:56.331	2026-06-03 12:08:56.331
cmpy0wj6802gaxsluy3wyqruj	cmph1e9a8002mdxqtxw5pka85	cmpy0w9nj001mxslu4i6t7e6h	TOUS	2026-06-03 12:08:56.337	2026-06-03 12:08:56.337
cmpy0wj6g02gcxslubguoviqk	cmph1e9a8002mdxqtxw5pka85	cmpy0w9nq001nxslu7ntdepr4	TOUS	2026-06-03 12:08:56.344	2026-06-03 12:08:56.344
cmpy0wj6s02gexslud3er4n3b	cmph1e9a8002mdxqtxw5pka85	cmpy0w9ny001oxsluy7y1cdfp	TOUS	2026-06-03 12:08:56.356	2026-06-03 12:08:56.356
cmpy0wj6x02ggxslue97rxaz5	cmph1e9a8002mdxqtxw5pka85	cmpy0w9o6001pxslu3k082m7c	TOUS	2026-06-03 12:08:56.361	2026-06-03 12:08:56.361
cmpy0wj7d02gixslu26d2ejiu	cmph1e92u001edxqt2iz7a8eu	cmpy0w99n0002xslupmelcajf	TOUS	2026-06-03 12:08:56.377	2026-06-03 12:08:56.377
cmpy0wj7m02gkxslu2qj9aqoi	cmph1e92u001edxqt2iz7a8eu	cmpy0w99w0003xsluoyd1kgfo	TOUS	2026-06-03 12:08:56.387	2026-06-03 12:08:56.387
cmpy0wj7v02gmxslum614j8vb	cmph1e92u001edxqt2iz7a8eu	cmpy0w9a20004xsluaejg3vsn	TOUS	2026-06-03 12:08:56.395	2026-06-03 12:08:56.395
cmpy0wj8v02h0xslum2xjw574	cmph1e92u001edxqt2iz7a8eu	cmpy0w9dc000bxsluycw8yl5s	TOUS	2026-06-03 12:08:56.431	2026-06-03 12:08:56.431
cmpy0wjc602i0xsluwqzdyqhm	cmph1e92u001edxqt2iz7a8eu	cmpy0w9gw000txslu8ud5lt6v	TOUS	2026-06-03 12:08:56.551	2026-06-03 12:08:56.551
cmpy0wjcc02i2xslu0irdqvvw	cmph1e92u001edxqt2iz7a8eu	cmpy0w9h6000uxsluj4nfsp30	TOUS	2026-06-03 12:08:56.557	2026-06-03 12:08:56.557
cmpy0wjch02i4xslu7nveyz8t	cmph1e92u001edxqt2iz7a8eu	cmpy0w9hd000vxslulgrey7d6	TOUS	2026-06-03 12:08:56.562	2026-06-03 12:08:56.562
cmpy0wjco02i6xsluycfdrl89	cmph1e92u001edxqt2iz7a8eu	cmpy0w9hk000wxsluk03834tp	TOUS	2026-06-03 12:08:56.569	2026-06-03 12:08:56.569
cmpy0wjct02i8xsluvjtynqah	cmph1e92u001edxqt2iz7a8eu	cmpy0w9jz0019xsluivf0qqk2	TOUS	2026-06-03 12:08:56.573	2026-06-03 12:08:56.573
cmpy0wjd202iaxslu1kywlkoq	cmph1e92u001edxqt2iz7a8eu	cmpy0w9ke001axslu3wh6gw5s	TOUS	2026-06-03 12:08:56.583	2026-06-03 12:08:56.583
cmpy0wjd802icxsluykgpa9kf	cmph1e92u001edxqt2iz7a8eu	cmpy0w9kq001bxsluqbi0s113	TOUS	2026-06-03 12:08:56.589	2026-06-03 12:08:56.589
cmpy0wjde02iexslu9ct1jx3v	cmph1e92u001edxqt2iz7a8eu	cmpy0w9ky001cxsluroone6lj	TOUS	2026-06-03 12:08:56.594	2026-06-03 12:08:56.594
cmpy0wjdm02igxslugoz0fbpj	cmph1e92u001edxqt2iz7a8eu	cmpy0w9l5001dxslu0jpruskv	TOUS	2026-06-03 12:08:56.602	2026-06-03 12:08:56.602
cmpy0wjdr02iixsluxlb69qqa	cmph1e92u001edxqt2iz7a8eu	cmpy0w9li001exslulluylelv	TOUS	2026-06-03 12:08:56.607	2026-06-03 12:08:56.607
cmpy0wjdu02ikxsluuu070ng4	cmph1e92u001edxqt2iz7a8eu	cmpy0w9lo001fxslu3y4wt5oe	TOUS	2026-06-03 12:08:56.611	2026-06-03 12:08:56.611
cmpy0wjh802jmxslu1jizophv	cmph1e92u001edxqt2iz7a8eu	cmpy0w9nj001mxslu4i6t7e6h	TOUS	2026-06-03 12:08:56.732	2026-06-03 12:08:56.732
cmpy0wjhg02joxsluhddruez7	cmph1e92u001edxqt2iz7a8eu	cmpy0w9nq001nxslu7ntdepr4	TOUS	2026-06-03 12:08:56.741	2026-06-03 12:08:56.741
cmpy0wjhr02jqxsluu6m0we9y	cmph1e92u001edxqt2iz7a8eu	cmpy0w9ny001oxsluy7y1cdfp	TOUS	2026-06-03 12:08:56.751	2026-06-03 12:08:56.751
cmpy0wjhy02jsxslu2moqnsgs	cmph1e92u001edxqt2iz7a8eu	cmpy0w9o6001pxslu3k082m7c	TOUS	2026-06-03 12:08:56.758	2026-06-03 12:08:56.758
\.


--
-- Data for Name: GalerieBanner; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."GalerieBanner" (id, titre, description, actif, ordre, "dateEvenement", lieu, auteur, "createdAt", "updatedAt") FROM stdin;
cmph1eafy00fgdxqtpiizu3y3	Ateliers cuisine Miam Diet	Nos ateliers hebdomadaires de cuisine saine à base de produits locaux du Burkina Faso.	t	0	\N	Ouagadougou, Secteur 15	Équipe Miam Diet	2026-05-22 14:50:39.839	2026-05-22 14:50:39.839
cmph1eagj00fndxqt04hqb9is	Résultats clients — Transformations	Les incroyables transformations de nos clients après leurs programmes Miam Diet.	t	1	\N	Burkina Faso	Équipe Miam Diet	2026-05-22 14:50:39.86	2026-05-22 14:50:39.86
cmph1eagv00fsdxqtv9t1rzfk	Événement Nutrition & Santé 2025	Conférence et exposition sur la nutrition africaine moderne. Plus de 200 participants.	t	2	2026-04-22 14:50:38.975	Salle des conférences de Ouaga 2000	Dr. Mariam Ouédraogo	2026-05-22 14:50:39.871	2026-05-22 14:50:39.871
\.


--
-- Data for Name: GalerieMedia; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."GalerieMedia" (id, type, url, thumbnail, titre, description, tags, ordre, "createdAt", "bannerId") FROM stdin;
cmph1eag400fidxqtlf95y1mv	IMAGE	https://images.unsplash.com/photo-1556909114-f6e7ad7d3136?auto=format&fit=crop&w=1200&q=80	\N	Atelier fonio	\N	{ATELIER_CUISINE}	0	2026-05-22 14:50:39.844	cmph1eafy00fgdxqtpiizu3y3
cmph1eagb00fkdxqtsc7upgpg	IMAGE	https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&fit=crop&w=1200&q=80	\N	Préparation sauce légumes	\N	{ATELIER_CUISINE,PREPARATION}	1	2026-05-22 14:50:39.851	cmph1eafy00fgdxqtpiizu3y3
cmph1eagg00fmdxqtw6ahacfx	IMAGE	https://images.unsplash.com/photo-1607631568010-a87245c0daf8?auto=format&fit=crop&w=1200&q=80	\N	Cours de cuisine collectif	\N	{ATELIER_CUISINE,EQUIPE}	2	2026-05-22 14:50:39.856	cmph1eafy00fgdxqtpiizu3y3
cmph1eago00fpdxqthg4hs6za	IMAGE	https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?auto=format&fit=crop&w=1200&q=80	\N	Résultat après 21j	\N	{CLIENT}	0	2026-05-22 14:50:39.864	cmph1eagj00fndxqt04hqb9is
cmph1eags00frdxqt3113hngy	IMAGE	https://images.unsplash.com/photo-1545205597-3d9d02c29597?auto=format&fit=crop&w=1200&q=80	\N	Témoignage client satisfait	\N	{CLIENT}	1	2026-05-22 14:50:39.868	cmph1eagj00fndxqt04hqb9is
cmph1eah000fudxqtnrn4uwe1	IMAGE	https://images.unsplash.com/photo-1540575467063-178a50c2df87?auto=format&fit=crop&w=1200&q=80	\N	Ouverture de l'événement	\N	{EVENEMENT}	0	2026-05-22 14:50:39.876	cmph1eagv00fsdxqtv9t1rzfk
cmph1eah300fwdxqtqr0h6wth	IMAGE	https://images.unsplash.com/photo-1587825140708-dfaf72ae4b04?auto=format&fit=crop&w=1200&q=80	\N	Stand Miam Diet	\N	{EVENEMENT,EQUIPE}	1	2026-05-22 14:50:39.88	cmph1eagv00fsdxqtv9t1rzfk
cmph1eah800fydxqtj0552b4e	IMAGE	https://images.unsplash.com/photo-1475721027785-f74eccf877e2?auto=format&fit=crop&w=1200&q=80	\N	Conférence nutrition	\N	{EVENEMENT,PRESSE}	2	2026-05-22 14:50:39.884	cmph1eagv00fsdxqtv9t1rzfk
cmph1eahb00g0dxqt2g5zj73j	IMAGE	https://images.unsplash.com/photo-1578496780896-7259674a9f6c?auto=format&fit=crop&w=1200&q=80	\N	Prise de photo groupe	\N	{EVENEMENT,EQUIPE}	3	2026-05-22 14:50:39.888	cmph1eagv00fsdxqtv9t1rzfk
\.


--
-- Data for Name: Ingredient; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."Ingredient" (id, slug, nom, categorie, "uniteParDefaut", kcal_100g, proteines_100g, glucides_100g, lipides_100g, fibres_100g, "isLocal") FROM stdin;
\.


--
-- Data for Name: Lead; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."Lead" (id, profil, objectif, pathologie, contact, "createdAt", "updatedAt") FROM stdin;
cmph1eadp00evdxqt129nec86	MINCEUR	Perdre 10 kg en 3 mois	\N	+22679001122	2026-05-22 14:50:39.758	2026-05-22 14:50:39.758
cmph1eadp00ewdxqtm14nqamy	SANTE	Mieux gérer mon hypertension	Hypertension artérielle	fatoumata.b@gmail.com	2026-05-22 14:50:39.758	2026-05-22 14:50:39.758
cmph1eadq00exdxqtto67erdi	RE_EQUILIBRAGE	Retrouver de l'énergie au quotidien	\N	+22670334455	2026-05-22 14:50:39.758	2026-05-22 14:50:39.758
cmph1eadq00eydxqtqv954kph	PRATICITE	Des repas sains et rapides à préparer	\N	david.k@yahoo.fr	2026-05-22 14:50:39.758	2026-05-22 14:50:39.758
cmph1eadq00ezdxqt70lztumz	MOTIVATION	Tenir sur la durée avec du soutien	\N	+22676556677	2026-05-22 14:50:39.758	2026-05-22 14:50:39.758
cmph1eadq00f0dxqtu3srdsig	APPRENTISSAGE	Apprendre les bases de la nutrition africaine	\N	salimata.d@outlook.com	2026-05-22 14:50:39.758	2026-05-22 14:50:39.758
cmph1eadq00f1dxqtgma8slrv	MINCEUR	Retrouver ma silhouette d'avant	\N	+22671778899	2026-05-22 14:50:39.758	2026-05-22 14:50:39.758
\.


--
-- Data for Name: Menu; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."Menu" (id, nom, description, categorie, prix, image, disponible, "isSpecial", contenu, "createdAt", "updatedAt") FROM stdin;
cmph1e8re0007dxqtr6n83rfv	Bouillie de fonio au lait	Bouillie traditionnelle de fonio préparée au lait frais, légèrement sucrée.	PETIT_DEJEUNER	1500	https://images.unsplash.com/photo-1579954115560-575971439903?auto=format&fit=crop&q=80&w=800	t	f	{"lipides": 7, "calories": 320, "glucides": 52, "proteines": 8, "allergenes": ["lait"], "ingredients": ["fonio", "lait entier", "sucre de canne", "vanille"], "temps_preparation": "20 min"}	2026-05-22 14:50:37.658	2026-05-22 14:50:37.658
cmph1e8rn0008dxqtusboptr5	Œufs brouillés aux épices du Sahel	Œufs brouillés moelleux assaisonnés de cumin et coriandre.	PETIT_DEJEUNER	1800	https://images.unsplash.com/photo-1525351484163-7529414344d8?auto=format&fit=crop&q=80&w=800	t	f	{"lipides": 18, "calories": 380, "glucides": 28, "proteines": 20, "allergenes": ["œufs", "gluten"], "ingredients": ["œufs", "cumin", "coriandre", "piment doux", "oignon", "pain de mil"], "temps_preparation": "15 min"}	2026-05-22 14:50:37.667	2026-05-22 14:50:37.667
cmph1e8ru0009dxqtuxbuory3	Yaourt au miel et fruits tropicaux	Yaourt artisanal nappé de miel naturel du Burkina, mangue et papaye.	PETIT_DEJEUNER	1200	https://images.unsplash.com/photo-1488477181946-6428a0291777?auto=format&fit=crop&q=80&w=800	t	f	{"lipides": 5, "calories": 290, "glucides": 45, "proteines": 10, "allergenes": ["lait"], "ingredients": ["yaourt nature", "miel du Burkina", "mangue", "papaye", "banane"], "temps_preparation": "5 min"}	2026-05-22 14:50:37.674	2026-05-22 14:50:37.674
cmph1e8s0000adxqtdglpo03h	Riz au gras et légumes	Riz cuit dans un bouillon de viande parfumé aux épices locales.	DEJEUNER	2500	https://images.unsplash.com/photo-1603133872878-684f208fb84b?auto=format&fit=crop&q=80&w=800	t	f	{"lipides": 15, "calories": 650, "glucides": 78, "proteines": 32, "allergenes": [], "ingredients": ["riz", "viande de bœuf", "carottes", "haricots verts", "tomates", "oignon", "ail", "épices"], "temps_preparation": "45 min"}	2026-05-22 14:50:37.681	2026-05-22 14:50:37.681
cmph1e8s5000bdxqt6lnetp0a	Poisson braisé aux herbes	Poisson entier braisé, mariné aux herbes fraîches : persil, coriandre.	DINER	3000	https://images.unsplash.com/photo-1519708227418-c8fd9a32b7a2?auto=format&fit=crop&q=80&w=800	t	f	{"lipides": 16, "calories": 380, "glucides": 8, "proteines": 42, "allergenes": ["poisson"], "ingredients": ["poisson capitaine", "persil", "coriandre", "gingembre", "ail", "citron"], "temps_preparation": "35 min"}	2026-05-22 14:50:37.685	2026-05-22 14:50:37.685
cmpy0w99n0002xslupmelcajf	Petit Mil 0,5L	Bouillie de petit mil allégée en sucre. Servie avec ou sans graines de Chia ou Lin.	PETIT_DEJEUNER	500	https://images.unsplash.com/photo-1579954115560-575971439903?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.499	2026-06-03 12:08:43.499
cmpy0w99w0003xsluoyd1kgfo	Petit Mil 1L	Bouillie de petit mil allégée en sucre (1L). Servie avec ou sans graines de Chia ou Lin.	PETIT_DEJEUNER	1000	https://images.unsplash.com/photo-1579954115560-575971439903?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.508	2026-06-03 12:08:43.508
cmpy0w9a20004xsluaejg3vsn	Concassée de Petit Mil 0,5L	Bouillie de concassée de petit mil allégée en sucre. Servie avec ou sans graines de Chia ou Lin.	PETIT_DEJEUNER	500	https://images.unsplash.com/photo-1563805042-7684c019e1cb?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.514	2026-06-03 12:08:43.514
cmpy0w9a90005xslug1pf2oxb	Concassée de Petit Mil 1L	Bouillie de concassée de petit mil allégée en sucre (1L). Servie avec ou sans graines de Chia ou Lin.	PETIT_DEJEUNER	1000	https://images.unsplash.com/photo-1563805042-7684c019e1cb?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.521	2026-06-03 12:08:43.521
cmpy0w9ak0006xsluwokhuak0	Sorgho Rouge 0,5L	Bouillie de sorgho rouge allégée en sucre. Servie avec ou sans graines de Chia ou Lin.	PETIT_DEJEUNER	500	https://images.unsplash.com/photo-1550583724-b2692b85b150?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.529	2026-06-03 12:08:43.529
cmpy0w9at0007xslu5xv4ow0o	Sorgho Rouge 1L	Bouillie de sorgho rouge allégée en sucre (1L). Servie avec ou sans graines de Chia ou Lin.	PETIT_DEJEUNER	1000	https://images.unsplash.com/photo-1550583724-b2692b85b150?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.541	2026-06-03 12:08:43.541
cmpy0w9ay0008xsluv3m502fd	Fonio 0,5L	Bouillie de fonio allégée en sucre. Servie avec ou sans graines de Chia ou Lin.	PETIT_DEJEUNER	500	https://images.unsplash.com/photo-1574484284002-952d92456975?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.547	2026-06-03 12:08:43.547
cmpy0w9cl0009xslua7amxxwn	Fonio 1L	Bouillie de fonio allégée en sucre (1L). Servie avec ou sans graines de Chia ou Lin.	PETIT_DEJEUNER	1000	https://images.unsplash.com/photo-1574484284002-952d92456975?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.554	2026-06-03 12:08:43.554
cmpy0w9cu000axsluk5c0v237	Flocons d'Avoine 0,5L	Flocons d'avoine au lait sans lactose. Allégé en sucre. Servi avec ou sans graines de Chia ou Lin.	PETIT_DEJEUNER	2000	https://images.unsplash.com/photo-1517673400267-0251440c45dc?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.615	2026-06-03 12:08:43.615
cmpy0w9dc000bxsluycw8yl5s	Flocons d'Avoine 1L	Flocons d'avoine au lait sans lactose (1L). Allégé en sucre. Servi avec ou sans graines de Chia ou Lin.	PETIT_DEJEUNER	4000	https://images.unsplash.com/photo-1517673400267-0251440c45dc?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.632	2026-06-03 12:08:43.632
cmpy0w9dj000cxsluzph3nkz6	Flocons d'Avoine au Cacao 0,5L	Flocons d'avoine au cacao et lait sans lactose. Allégé en sucre. Servi avec ou sans graines de Chia ou Lin.	PETIT_DEJEUNER	2000	https://images.unsplash.com/photo-1542990253-0d0f5be5f0ed?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.639	2026-06-03 12:08:43.639
cmpy0w9dn000dxslunlq0u46r	Flocons d'Avoine au Cacao 1L	Flocons d'avoine au cacao et lait sans lactose (1L). Allégé en sucre. Servi avec ou sans graines de Chia ou Lin.	PETIT_DEJEUNER	4000	https://images.unsplash.com/photo-1542990253-0d0f5be5f0ed?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.643	2026-06-03 12:08:43.643
cmpy0w9ds000exslucpw8fql3	Omelette aux Légumes	Omelette aux oignons, tomates et poivrons. Servie avec ¼ de pain complet ou pain complet aux céréales.	PETIT_DEJEUNER	2500	https://images.unsplash.com/photo-1525351484163-7529414344d8?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.648	2026-06-03 12:08:43.648
cmpy0w9dx000fxsluvn7gmlzr	Omelette aux Légumes + Légumes Supplémentaires	Omelette aux légumes + épinards, poireaux, brocoli ou chou-fleur. Servie avec ¼ de pain complet.	PETIT_DEJEUNER	2700	https://images.unsplash.com/photo-1525351484163-7529414344d8?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.654	2026-06-03 12:08:43.654
cmpy0w9e9000gxslust4jrf38	Omelette aux Légumes + Pain Complet ¼	Omelette aux légumes + ¼ de pain complet supplémentaire.	PETIT_DEJEUNER	2750	https://images.unsplash.com/photo-1525351484163-7529414344d8?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.665	2026-06-03 12:08:43.665
cmpy0w9el000hxsluo12avlw6	Omelette aux Légumes + Œuf Supplémentaire	Omelette aux légumes + un œuf supplémentaire.	PETIT_DEJEUNER	3000	https://images.unsplash.com/photo-1525351484163-7529414344d8?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.677	2026-06-03 12:08:43.677
cmpy0w9eq000ixslugwzmlcbd	Omelette aux Légumes & Avocat	Omelette aux oignons, tomates, poivrons et avocat. Servie avec ¼ de pain complet.	PETIT_DEJEUNER	3000	https://images.unsplash.com/photo-1525351484163-7529414344d8?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.683	2026-06-03 12:08:43.683
cmpy0w9ev000jxsluipqmdj1j	Omelette aux Légumes & Avocat + Légumes Supplémentaires	Omelette aux légumes & avocat + épinards, poireaux, brocoli ou chou-fleur.	PETIT_DEJEUNER	3200	https://images.unsplash.com/photo-1525351484163-7529414344d8?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.688	2026-06-03 12:08:43.688
cmpy0w9f0000kxslup24xi1tw	Omelette aux Légumes & Avocat + Pain Complet ¼	Omelette aux légumes & avocat + ¼ de pain complet supplémentaire.	PETIT_DEJEUNER	3250	https://images.unsplash.com/photo-1525351484163-7529414344d8?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.692	2026-06-03 12:08:43.692
cmpy0w9f8000lxslutq5e2dzi	Salade Végétarienne	Salade verte, tomate, carotte, betterave, avocat, concombre, pomme de terre. Vinaigrette moutarde ou italienne. Servie avec ¼ de pain complet.	DEJEUNER	3000	https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.701	2026-06-03 12:08:43.701
cmpy0w9fe000mxslu9ryxhepx	Salade Vegan	Salade 100% végétale : salade, tomate, carotte, betterave, avocat, concombre. Vinaigrette moutarde ou italienne. Servie avec ¼ de pain complet.	DEJEUNER	3500	https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.706	2026-06-03 12:08:43.706
cmpy0w9fn000nxsluhsgamgad	Salade aux Œufs	Salade verte, tomate, carotte, betterave, avocat, concombre + œufs. Vinaigrette moutarde ou italienne. Servie avec ¼ de pain complet.	DEJEUNER	3500	https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.715	2026-06-03 12:08:43.715
cmpy0w9fw000oxslu1089s6mq	Salade au Tofu / Soja	Salade verte, tomate, carotte, betterave, avocat, concombre + tofu/soja. Vinaigrette moutarde ou italienne. Servie avec ¼ de pain complet.	DEJEUNER	3500	https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.724	2026-06-03 12:08:43.724
cmpy0w9g5000pxsluudo8fmb0	Salade aux 2 Haricots	Salade verte, tomate, carotte, betterave, avocat, concombre + 2 haricots. Vinaigrette moutarde ou italienne. Servie avec ¼ de pain complet.	DEJEUNER	3500	https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.733	2026-06-03 12:08:43.733
cmpy0w9gd000qxsluujsoynlw	Salade au Thon / Poulet / Filet	Salade verte + thon, poulet ou filet de bœuf. Vinaigrette moutarde ou italienne. Servie avec ¼ de pain complet.	DEJEUNER	4000	https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.741	2026-06-03 12:08:43.741
cmpy0w9gj000rxslux8c25h4g	Salade au Saucisse de Poulet	Salade verte + saucisse de poulet. Vinaigrette moutarde ou italienne. Servie avec ¼ de pain complet.	DEJEUNER	4000	https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.748	2026-06-03 12:08:43.748
cmpy0w9gn000sxsluncommzp5	Salade au Poulet	Salade verte + poulet. Vinaigrette moutarde ou italienne. Servie avec ¼ de pain complet.	DEJEUNER	4000	https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.751	2026-06-03 12:08:43.751
cmpy0w9gw000txslu8ud5lt6v	Salade au Filet de Bœuf	Salade verte + filet de bœuf. Vinaigrette moutarde ou italienne. Servie avec ¼ de pain complet.	DEJEUNER	4000	https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.76	2026-06-03 12:08:43.76
cmpy0w9h6000uxsluj4nfsp30	Salade aux Crevettes	Salade verte + crevettes. Vinaigrette moutarde ou italienne. Servie avec ¼ de pain complet.	DEJEUNER	4500	https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.77	2026-06-03 12:08:43.77
cmpy0w9hd000vxslulgrey7d6	Macédoine au choix	Macédoine de légumes au choix. Vinaigrette moutarde ou italienne. Servie avec ¼ de pain complet.	DEJEUNER	3500	https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.778	2026-06-03 12:08:43.778
cmpy0w9hk000wxsluk03834tp	Salade de Quinoa Simple	Salade de quinoa aux légumes frais. Vinaigrette moutarde ou italienne. Servie avec ¼ de pain complet.	DEJEUNER	4500	https://images.unsplash.com/photo-1505576399279-565b52d4ac71?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.785	2026-06-03 12:08:43.785
cmpy0w9jz0019xsluivf0qqk2	Soupe Carpe ou Poulet + légumes + ¼ pain complet 1L	Soupe carpe ou poulet + légumes + pomme de terre + ¼ pain complet. Allégée en sel et huile végétale.	DINER	3000	https://images.unsplash.com/photo-1547592166-23ac45744acd?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.872	2026-06-03 12:08:43.872
cmpy0w9ke001axslu3wh6gw5s	Soupe Pintade 1L	Soupe pintade + légumes + pomme de terre + ¼ pain complet. Allégée en sel et huile végétale.	DINER	3500	https://images.unsplash.com/photo-1547592166-23ac45744acd?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.886	2026-06-03 12:08:43.886
cmpy0w9kq001bxsluqbi0s113	Sandwich Thon / Œufs + Crudités ¼	Sandwich thon ou œufs + crudités (tomate, carotte, concombre) + sauce moutarde. ¼ miche.	DEJEUNER	2000	https://images.unsplash.com/photo-1528735602780-2552fd46c7af?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.898	2026-06-03 12:08:43.898
cmpy0w9ky001cxsluroone6lj	Sandwich Thon / Œufs + Crudités ½	Sandwich thon ou œufs + crudités (tomate, carotte, concombre) + sauce moutarde. ½ miche.	DEJEUNER	3000	https://images.unsplash.com/photo-1528735602780-2552fd46c7af?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.906	2026-06-03 12:08:43.906
cmpy0w9l5001dxslu0jpruskv	Sandwich Thon / Œufs Sans Salade ¼	Sandwich thon ou œufs sans salade. ¼ miche.	DEJEUNER	1000	https://images.unsplash.com/photo-1528735602780-2552fd46c7af?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.913	2026-06-03 12:08:43.913
cmpy0w9li001exslulluylelv	Sandwich Thon / Œufs Sans Salade ½	Sandwich thon ou œufs sans salade. ½ miche.	DEJEUNER	2000	https://images.unsplash.com/photo-1528735602780-2552fd46c7af?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.927	2026-06-03 12:08:43.927
cmpy0w9lo001fxslu3y4wt5oe	Sandwich Poulet / Filet + Crudités ¼	Sandwich poulet ou filet de bœuf + crudités (tomate, carotte, concombre) + sauce moutarde. ¼ miche.	DEJEUNER	2500	https://images.unsplash.com/photo-1528735602780-2552fd46c7af?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.932	2026-06-03 12:08:43.932
cmpy0w9hq000xxslua7c8egn7	Salade de Quinoa au Poulet / Filet	Salade de quinoa + poulet ou filet de bœuf. Vinaigrette moutarde ou italienne. Servie avec ¼ de pain complet.	DEJEUNER	5500	https://images.unsplash.com/photo-1505576399279-565b52d4ac71?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.79	2026-06-03 12:08:43.79
cmpy0w9hw000yxslu2we7l749	Mix Grill + Salade Mix	1 brochette poulet + 1 brochette filet de bœuf + salade mix. Vinaigrette moutarde ou italienne.	DEJEUNER	4500	https://images.unsplash.com/photo-1555939594-58d7cb561ad1?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.796	2026-06-03 12:08:43.796
cmpy0w9hz000zxsluqmancxqb	Tabouleh de Fonio au Poulet local	Taboulé de fonio au poulet local. Vinaigrette moutarde ou italienne. Servi avec ¼ de pain complet.	DEJEUNER	3500	https://images.unsplash.com/photo-1514320291840-2e0a9bf2a9ae?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.799	2026-06-03 12:08:43.799
cmpy0w9if0010xsluzw43ozf3	Tabouleh de Fonio au Blanc de Poulet	Taboulé de fonio au blanc de poulet. Vinaigrette moutarde ou italienne. Servi avec ¼ de pain complet.	DEJEUNER	4000	https://images.unsplash.com/photo-1514320291840-2e0a9bf2a9ae?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.815	2026-06-03 12:08:43.815
cmpy0w9im0011xslui9fcgqcc	Tabouleh de Fonio au Filet de Bœuf	Taboulé de fonio au filet de bœuf. Vinaigrette moutarde ou italienne. Servi avec ¼ de pain complet.	DEJEUNER	4500	https://images.unsplash.com/photo-1514320291840-2e0a9bf2a9ae?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.822	2026-06-03 12:08:43.822
cmpy0w9is0012xslugg62a0uh	Babenda 1L	Plat traditionnel allégé en sel et huile végétale. Peut être servi sans sel/huile/sauce oignon.	DEJEUNER	1000	https://images.unsplash.com/photo-1585032226651-759b368d7246?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.828	2026-06-03 12:08:43.828
cmpy0w9ix0013xsluza8mo7ro	Zamnin 1L	Plat traditionnel allégé en sel et huile végétale. Peut être servi sans sel/huile/sauce oignon.	DEJEUNER	1500	https://images.unsplash.com/photo-1585032226651-759b368d7246?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.834	2026-06-03 12:08:43.834
cmpy0w9j30014xslud4zaynnv	Gonré 1L	Plat traditionnel allégé en sel et huile végétale. Peut être servi sans sel/huile/sauce oignon.	DEJEUNER	1500	https://images.unsplash.com/photo-1585032226651-759b368d7246?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.839	2026-06-03 12:08:43.839
cmpy0w9j80015xslu78yxtixm	Boule de Tôt de maïs complet	Boule de tôt de maïs complet. Accompagnement pour plats locaux.	DEJEUNER	300	https://images.unsplash.com/photo-1585032226651-759b368d7246?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.845	2026-06-03 12:08:43.845
cmpy0w9jj0016xsluz2chw1st	Riz ou Tôt Local + Poulet / Carpe / Shinshar	Riz ou tôt local + poulet, carpe ou shinshar. Sauce au choix : légumes, courgettes, aubergines, goyo, épinards, yassa, oseille, gombo, boulvanka, kinnebdo, feuilles de moringa.	DEJEUNER	3000	https://images.unsplash.com/photo-1603133872878-684f208fb84b?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.855	2026-06-03 12:08:43.855
cmpy0w9jp0017xslur7qcqyxv	Riz Basmati + Poulet / Carpe / Shinshar	Riz basmati + poulet, carpe ou shinshar. Sauce au choix : légumes, courgettes, aubergines, goyo, épinards, yassa, oseille, gombo, boulvanka, kinnebdo, feuilles de moringa.	DEJEUNER	3500	https://images.unsplash.com/photo-1603133872878-684f208fb84b?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.862	2026-06-03 12:08:43.862
cmpy0w9ju0018xslu0bq2l65n	Riz / Couscous / Spaghetti Complet + Poulet / Carpe / Shinshar	Riz complet, couscous complet ou spaghetti complet + poulet, carpe ou shinshar. Sauce au choix.	DEJEUNER	4000	https://images.unsplash.com/photo-1603133872878-684f208fb84b?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.866	2026-06-03 12:08:43.866
cmpy0w9lu001gxslupddk8lkc	Sandwich Poulet / Filet + Crudités ½	Sandwich poulet ou filet de bœuf + crudités (tomate, carotte, concombre) + sauce moutarde. ½ miche.	DEJEUNER	3500	https://images.unsplash.com/photo-1528735602780-2552fd46c7af?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.938	2026-06-03 12:08:43.938
cmpy0w9m0001hxslu8qmz20ff	Sandwich Poulet / Filet Sans Salade ¼	Sandwich poulet ou filet de bœuf sans salade. ¼ miche.	DEJEUNER	1500	https://images.unsplash.com/photo-1528735602780-2552fd46c7af?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.944	2026-06-03 12:08:43.944
cmpy0w9m7001ixsluuzoeih31	Sandwich Poulet / Filet Sans Salade ½	Sandwich poulet ou filet de bœuf sans salade. ½ miche.	DEJEUNER	2500	https://images.unsplash.com/photo-1528735602780-2552fd46c7af?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.951	2026-06-03 12:08:43.951
cmpy0w9mr001jxslurh31rbcc	Shawarma Poulet / Filet sans Salade Mix	Shawarma poulet ou filet de bœuf sans salade mix.	DEJEUNER	2500	https://images.unsplash.com/photo-1555939594-58d7cb561ad1?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.971	2026-06-03 12:08:43.971
cmpy0w9n5001kxsluxge1ggzv	Shawarma Poulet / Filet avec Salade Mix	Shawarma poulet ou filet de bœuf avec salade mix (salade, tomate, carotte, concombre, avocat ou olives).	DEJEUNER	4500	https://images.unsplash.com/photo-1555939594-58d7cb561ad1?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.985	2026-06-03 12:08:43.985
cmpy0w9nb001lxslukwj1ym04	Jus de Fruits Nature 0,5L	Jus de fruits nature sans sucre ajouté ni additif chimique. Saveur au choix : tangelo, pamplemousse, tangor, orange, mix fruits.	COLLATION	1000	https://images.unsplash.com/photo-1610970881699-44a5587cabec?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.992	2026-06-03 12:08:43.992
cmpy0w9nj001mxslu4i6t7e6h	Jus de Fruits Nature 1L	Jus de fruits nature sans sucre ajouté ni additif chimique (1L). Saveur au choix : tangelo, pamplemousse, tangor, orange, mix fruits.	COLLATION	2000	https://images.unsplash.com/photo-1610970881699-44a5587cabec?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:43.999	2026-06-03 12:08:43.999
cmpy0w9nq001nxslu7ntdepr4	Yaourt Simple ou au Coco Râpée 350g	Yaourt maigre allégé en sucre. Nature ou à la noix de coco râpée. Servi avec ou sans graines de Chia ou Lin.	COLLATION	1500	https://images.unsplash.com/photo-1488477181946-6428a0291777?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:44.006	2026-06-03 12:08:44.006
cmpy0w9ny001oxsluy7y1cdfp	Yaourt aux Fruits ou Fruits & Coco Râpée 500g	Yaourt maigre aux fruits ou fruits & noix de coco râpée. Allégé en sucre. Servi avec ou sans graines de Chia ou Lin.	COLLATION	2500	https://images.unsplash.com/photo-1488477181946-6428a0291777?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:44.014	2026-06-03 12:08:44.014
cmpy0w9o6001pxslu3k082m7c	Yaourt aux Fruits & Granola 560g	Yaourt maigre aux fruits & granola. Allégé en sucre. Servi avec ou sans graines de Chia ou Lin.	COLLATION	3500	https://images.unsplash.com/photo-1488477181946-6428a0291777?auto=format&fit=crop&q=80&w=800	t	f	{}	2026-06-03 12:08:44.022	2026-06-03 12:08:44.022
\.


--
-- Data for Name: MenuDuJourAdmin; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."MenuDuJourAdmin" (id, date, categorie, "menuId", "createdAt", "updatedAt") FROM stdin;
cmpl419yr0000l2u0asp7m5va	2026-05-25	DEJEUNER	cmph1e8s0000adxqtdglpo03h	2026-05-25 11:15:36.243	2026-05-25 11:15:36.243
cmpl41z7m0001l2u0adyjas4y	2026-05-25	DINER	cmph1e8s5000bdxqt6lnetp0a	2026-05-25 11:16:08.959	2026-05-25 11:16:08.959
cmpl424t10002l2u0vjju8xto	2026-05-25	PETIT_DEJEUNER	cmph1e8re0007dxqtr6n83rfv	2026-05-25 11:16:16.212	2026-05-25 11:16:16.212
cmpl424t20003l2u08h5e5qld	2026-05-25	PETIT_DEJEUNER	cmph1e8rn0008dxqtusboptr5	2026-05-25 11:16:16.212	2026-05-25 11:16:16.212
cmpl424t20004l2u0gnu2jgqb	2026-05-25	PETIT_DEJEUNER	cmph1e8ru0009dxqtuxbuory3	2026-05-25 11:16:16.212	2026-05-25 11:16:16.212
\.


--
-- Data for Name: NewsletterSubscriber; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."NewsletterSubscriber" (id, email, nom, token, actif, source, "userId", "desabonneLe", "createdAt", "updatedAt") FROM stdin;
cmph1eae300f3dxqtfarf7kj5	aminata.ouedraogo@gmail.com	Aminata Ouédraogo	token-aminata-nl	t	INSCRIPTION	cmph1e9ou0036dxqt2y574co4	\N	2026-05-22 14:50:39.772	2026-05-22 14:50:39.772
cmph1eaeb00f5dxqttmeao22i	moussa.konate@yahoo.fr	Moussa Konaté	token-moussa-nl	t	INSCRIPTION	cmph1e9pf0039dxqtnrgge4q6	\N	2026-05-22 14:50:39.779	2026-05-22 14:50:39.779
cmph1eaeg00f7dxqtltsfplls	kofi.ouattara@gmail.com	Kofi Ouattara	token-kofi-nl	t	COMMANDE	cmph1e9qd003idxqtjm4wiv6t	\N	2026-05-22 14:50:39.785	2026-05-22 14:50:39.785
cmph1eaep00f9dxqtdclbjbvz	marie.compaore@gmail.com	Marie Compaoré	token-marie-nl	t	INSCRIPTION	cmph1e9qo003ldxqtv144jd8w	\N	2026-05-22 14:50:39.793	2026-05-22 14:50:39.793
cmph1eaew00fadxqtf8i4meb0	prospere.zongo@gmail.com	Prospère Zongo	token-prospere-nl	t	ADMIN	\N	\N	2026-05-22 14:50:39.8	2026-05-22 14:50:39.8
cmph1eaf200fbdxqtnxv2kc5x	alice.nana@gmail.com	Alice Nana	token-alice-nl	t	ADMIN	\N	\N	2026-05-22 14:50:39.806	2026-05-22 14:50:39.806
cmph1eafa00fcdxqt2bl5mvu0	jules.ouedraogo@gmail.com	Jules Ouédraogo	token-jules-nl	f	COMMANDE	\N	2026-05-15 14:50:38.975	2026-05-22 14:50:39.814	2026-05-22 14:50:39.814
cmph1eafg00fddxqto9o9vf7i	bintou.some@outlook.com	Bintou Somé	token-bintou-nl	t	ADMIN	\N	\N	2026-05-22 14:50:39.82	2026-05-22 14:50:39.82
cmph1eafm00fedxqtdnt4pg14	herve.dao@gmail.com	Hervé Dao	token-herve-nl	t	INSCRIPTION	\N	\N	2026-05-22 14:50:39.826	2026-05-22 14:50:39.826
cmph1eafr00ffdxqty47v0yxs	sandrine.yaro@gmail.com	Sandrine Yaro	token-sandrine-nl	t	COMMANDE	\N	\N	2026-05-22 14:50:39.831	2026-05-22 14:50:39.831
\.


--
-- Data for Name: Notification; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."Notification" (id, "userId", "destGuest", type, categorie, titre, message, lu, "createdAt") FROM stdin;
cmph1eabp00eedxqtef8izb1a	\N	\N	IN_APP	stock	Stock faible	Le fonio bio (500g) est presque épuisé. Stock actuel : 3 unités.	t	2026-05-22 14:50:39.686
cmph1eac100egdxqtef1gxnxi	\N	\N	IN_APP	utilisateur	Nouveau client inscrit	Aïssata Diallo vient de créer un compte et a complété son diagnostic.	t	2026-05-22 14:50:39.697
cmph1eaca00eidxqtlm750j5f	\N	\N	IN_APP	paiement	Paiement confirmé	Paiement Orange Money confirmé pour la commande de Kofi Ouattara — 6 000 FCFA.	t	2026-05-22 14:50:39.707
cmph1eaco00emdxqtdaa61r7q	cmph1e9pf0039dxqtnrgge4q6	\N	IN_APP	rappel	Rappel repas du soir	N'oubliez pas votre dîner de ce soir : soupe de légumes détox.	t	2026-05-22 14:50:39.721
cmph1ead100eqdxqtuqv0ubyr	cmph1e9q3003fdxqt0ji8nvta	\N	IN_APP	commande	Commande livrée	Votre commande de tô sauce gombo a été livrée. Bon appétit !	t	2026-05-22 14:50:39.734
cmph1eab600e8dxqtg6ooljfh	\N	\N	IN_APP	commande	Nouvelle commande reçue	Aminata Ouédraogo vient de passer une commande de 3 500 FCFA.	t	2026-05-22 14:50:39.666
cmph1eabd00eadxqtqsvi9oc1	\N	\N	IN_APP	commande	Commande urgente	Une commande de client invité est en attente depuis plus de 2h.	t	2026-05-22 14:50:39.673
cmph1eabk00ecdxqt1mfotskf	\N	\N	IN_APP	abonnement	Nouvel abonnement	Marie Compaoré vient de souscrire au Challenge Détox — Livraison PD+DJ.	t	2026-05-22 14:50:39.681
cmph1eaci00ekdxqtyktxxxji	cmph1e9ou0036dxqt2y574co4	\N	IN_APP	abonnement	Votre programme démarre aujourd'hui	Bienvenue dans le Challenge Détox ! Votre premier repas vous sera livré à 12h.	t	2026-05-22 14:50:39.714
cmph1eacw00eodxqth1k11lsu	cmph1e9pp003cdxqt9q5zsw1g	\N	IN_APP	abonnement	Plus que 5 jours !	Votre Pack Maintien expire dans 5 jours. Souhaitez-vous le renouveler ?	t	2026-05-22 14:50:39.728
cmph1ead800esdxqtjm4446rp	cmph1e9qd003idxqtjm4wiv6t	\N	IN_APP	offre	Offre spéciale	−10% sur le fonio bio ce week-end avec le code FONIO10.	t	2026-05-22 14:50:39.74
cmph1eade00eudxqtk7pqks59	cmph1e9rb003rdxqt8icopbhq	\N	IN_APP	abonnement	Programme en cours	Jour 3 de votre Challenge Détox. Continuez, vous êtes sur la bonne voie !	t	2026-05-22 14:50:39.746
cmpmf8xdp000cl2u024llahqy	cmph1e9ou0036dxqt2y574co4	\N	IN_APP	\N	Rappel repas	🍽️ N'oublie pas de valider ton repas aujourd'hui, Aminata Ouédraogo !	t	2026-05-26 09:17:15.133
cmpmf8xer000el2u08wymdje2	cmph1e9pp003cdxqt9q5zsw1g	\N	IN_APP	\N	Rappel repas	🍽️ N'oublie pas de valider ton repas aujourd'hui, Fatima Traoré !	t	2026-05-26 09:17:15.138
cmpmf8xer000gl2u02d1bcdg2	cmph1e9r2003odxqtbvx277nb	\N	IN_APP	\N	Rappel repas	🍽️ N'oublie pas de valider ton repas aujourd'hui, Seydou Bah !	t	2026-05-26 09:17:15.136
cmpmf8xf5000il2u0bnp7ip8q	cmph1e9qo003ldxqtv144jd8w	\N	IN_APP	\N	Rappel repas	🍽️ N'oublie pas de valider ton repas aujourd'hui, Marie Compaoré !	t	2026-05-26 09:17:15.141
cmpmf8xf8000kl2u0mokwr3a1	cmph1e9q3003fdxqt0ji8nvta	\N	IN_APP	\N	Rappel repas	🍽️ N'oublie pas de valider ton repas aujourd'hui, Ibrahim Sawadogo !	t	2026-05-26 09:17:15.135
cmpmf8xfb000ml2u05zh2em3p	cmph1e9rp003udxqtobyjv46r	\N	IN_APP	\N	Rappel repas	🍽️ N'oublie pas de valider ton repas aujourd'hui, Christian Tapsoba !	t	2026-05-26 09:17:15.141
cmpmf8xfc000ol2u0c332k0tn	cmph1e9rb003rdxqt8icopbhq	\N	IN_APP	\N	Rappel repas	🍽️ N'oublie pas de valider ton repas aujourd'hui, Aïssata Diallo !	t	2026-05-26 09:17:15.141
cmpmf8xfc000ql2u0wgc650qz	cmph1e9pf0039dxqtnrgge4q6	\N	IN_APP	\N	Rappel repas	🍽️ N'oublie pas de valider ton repas aujourd'hui, Moussa Konaté !	t	2026-05-26 09:17:15.135
cmpmf8xfh000sl2u06ckfqgbc	cmph1e9qd003idxqtjm4wiv6t	\N	IN_APP	\N	Rappel repas	🍽️ N'oublie pas de valider ton repas aujourd'hui, Kofi Ouattara !	t	2026-05-26 09:17:15.135
cmpucekdm00093cki54ta6snw	cmph1e9pp003cdxqt9q5zsw1g	\N	IN_APP	\N	Rappel repas	🍽️ N'oublie pas de valider ton repas aujourd'hui, Fatima Traoré !	f	2026-05-31 22:19:48.778
cmpuceke2000b3ckic02r3lwp	cmph1e9qo003ldxqtv144jd8w	\N	IN_APP	\N	Rappel repas	🍽️ N'oublie pas de valider ton repas aujourd'hui, Marie Compaoré !	f	2026-05-31 22:19:48.779
cmpuceke9000d3ckijpgrgdgz	cmph1e9qd003idxqtjm4wiv6t	\N	IN_APP	\N	Rappel repas	🍽️ N'oublie pas de valider ton repas aujourd'hui, Kofi Ouattara !	f	2026-05-31 22:19:48.779
cmpucekef000f3ckidhfjen5f	cmph1e9rp003udxqtobyjv46r	\N	IN_APP	\N	Rappel repas	🍽️ N'oublie pas de valider ton repas aujourd'hui, Christian Tapsoba !	f	2026-05-31 22:19:48.78
cmpucekf7000j3cki5lpvdq01	cmph1e9rb003rdxqt8icopbhq	\N	IN_APP	\N	Rappel repas	🍽️ N'oublie pas de valider ton repas aujourd'hui, Aïssata Diallo !	f	2026-05-31 22:19:48.78
cmpucekf4000h3ckibqihs3i6	cmph1e9pf0039dxqtnrgge4q6	\N	IN_APP	\N	Rappel repas	🍽️ N'oublie pas de valider ton repas aujourd'hui, Moussa Konaté !	f	2026-05-31 22:19:48.778
cmpucekfi000l3cki9bk9t250	cmph1e9ou0036dxqt2y574co4	\N	IN_APP	\N	Rappel repas	🍽️ N'oublie pas de valider ton repas aujourd'hui, Aminata Ouédraogo !	f	2026-05-31 22:19:48.778
cmpucekfi000n3cki3j6nsw2c	cmph1e9q3003fdxqt0ji8nvta	\N	IN_APP	\N	Rappel repas	🍽️ N'oublie pas de valider ton repas aujourd'hui, Ibrahim Sawadogo !	f	2026-05-31 22:19:48.778
cmpucekfn000p3ckienjenxtw	cmph1e9r2003odxqtbvx277nb	\N	IN_APP	\N	Rappel repas	🍽️ N'oublie pas de valider ton repas aujourd'hui, Seydou Bah !	f	2026-05-31 22:19:48.779
cmpwpr08t000v24sqn3o7vncb	cmph1e8qb0006dxqtpzx1sefm	\N	IN_APP	\N	Diagnostic terminé	Profil : MAINTIEN — Pack recommandé : MAINTIEN.	f	2026-06-02 14:08:56.573
cmpws4ao3000pcb911eekfm3a	cmph1e8qb0006dxqtpzx1sefm	\N	IN_APP	\N	Diagnostic terminé	Profil : MINCEUR — Pack recommandé : DETOX_MINCEUR.	f	2026-06-02 15:15:15.844
cmpzbycsn0002stepnx9ph7fn	cmph1e9pp003cdxqt9q5zsw1g	\N	IN_APP	\N	Rappel repas	🍽️ N'oublie pas de valider ton repas aujourd'hui, Fatima Traoré !	f	2026-06-04 10:06:03.335
cmpzbyct10004step9iuzdvmu	cmph1e9rb003rdxqt8icopbhq	\N	IN_APP	\N	Rappel repas	🍽️ N'oublie pas de valider ton repas aujourd'hui, Aïssata Diallo !	f	2026-06-04 10:06:03.341
cmpzbyct60006stepyk711f4n	cmph1e9r2003odxqtbvx277nb	\N	IN_APP	\N	Rappel repas	🍽️ N'oublie pas de valider ton repas aujourd'hui, Seydou Bah !	f	2026-06-04 10:06:03.342
cmpzbyct90008step6nfe0cb2	cmph1e9rp003udxqtobyjv46r	\N	IN_APP	\N	Rappel repas	🍽️ N'oublie pas de valider ton repas aujourd'hui, Christian Tapsoba !	f	2026-06-04 10:06:03.342
cmpzbycte000astep088vtuw1	cmph1e9qd003idxqtjm4wiv6t	\N	IN_APP	\N	Rappel repas	🍽️ N'oublie pas de valider ton repas aujourd'hui, Kofi Ouattara !	f	2026-06-04 10:06:03.342
cmpzbycu9000cstepgzzuo2am	cmph1e9pf0039dxqtnrgge4q6	\N	IN_APP	\N	Rappel repas	🍽️ N'oublie pas de valider ton repas aujourd'hui, Moussa Konaté !	f	2026-06-04 10:06:03.337
cmpzbycut000estep8bubh7l0	cmph1e9q3003fdxqt0ji8nvta	\N	IN_APP	\N	Rappel repas	🍽️ N'oublie pas de valider ton repas aujourd'hui, Ibrahim Sawadogo !	f	2026-06-04 10:06:03.34
cmpzbycuv000gstep5szslx4b	cmph1e9ou0036dxqt2y574co4	\N	IN_APP	\N	Rappel repas	🍽️ N'oublie pas de valider ton repas aujourd'hui, Aminata Ouédraogo !	f	2026-06-04 10:06:03.335
cmpzbycv4000istepgqhoqcwx	cmph1e9qo003ldxqtv144jd8w	\N	IN_APP	\N	Rappel repas	🍽️ N'oublie pas de valider ton repas aujourd'hui, Marie Compaoré !	f	2026-06-04 10:06:03.337
cmpzo1xmo000pih6l552ihrca	cmph1e8qb0006dxqtpzx1sefm	\N	IN_APP	\N	Diagnostic terminé	Profil : MAINTIEN — Pack recommandé : MAINTIEN.	f	2026-06-04 15:44:45.697
cmpzoa70a001fih6l0d1rifsw	cmph1e8qb0006dxqtpzx1sefm	\N	IN_APP	\N	Diagnostic terminé	Profil : MAINTIEN — Pack recommandé : MAINTIEN.	f	2026-06-04 15:51:11.099
cmpzovbrr0025ih6lkt76h2b2	cmph1e8qb0006dxqtpzx1sefm	\N	IN_APP	\N	Diagnostic terminé	Profil : MINCEUR — Pack recommandé : DETOX_MINCEUR.	f	2026-06-04 16:07:37.047
cmpzp5nct002vih6l5z93wk6s	cmph1e8qb0006dxqtpzx1sefm	\N	IN_APP	\N	Diagnostic terminé	Profil : MINCEUR — Pack recommandé : DETOX_MINCEUR.	f	2026-06-04 16:15:38.622
\.


--
-- Data for Name: Pack; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."Pack" (id, slug, nom, tagline, description, icon, couleur, "couleurFond", badge, avantages, "menuSample", ideal, "consultationRequise", actif, "createdAt", "updatedAt", options, "packType", "programmeId") FROM stdin;
cmph1ea2v00brdxqtkxf6hg93	minceur-detox	Minceur / Detox	Perte de poids & détox	Perte de poids, détox, discipline alimentaire. Idéal pour perdre du poids et installer de bonnes habitudes.	🌿	#1f3817	#f0f7ed	Le + populaire	{"Plan alimentaire adapté","3 consultations","Journal photo + rappels","50 recettes personnalisées","Suivi WhatsApp quotidien"}	{"Bouillie de petit mil + yaourt aux raisins","Babenda + tô complet","Poulet grillé + taboulé de fonio","Salade protéinée + soupe légumes"}	Pour perdre du poids durablement et installer une discipline alimentaire saine.	f	t	2026-05-22 14:50:39.367	2026-06-03 12:09:24.057	[{"sub": "Plans + recettes", "prix": 40000, "label": "Cuisiner moi-même"}, {"sub": "2 repas/jour livré", "prix": 110000, "label": "Petit-déjeuner + déjeuner"}, {"sub": "2 repas/jour livré", "prix": 110000, "label": "Déjeuner + dîner"}, {"sub": "3 repas/jour livré", "prix": 155000, "label": "Journée complète"}]	DETOX_MINCEUR	cmph1e96x001zdxqtd1n1n2o7
cmph1ea3g00btdxqtxhhkj93e	sante	Santé	Diabète, hypertension, cholestérol	Pour les personnes avec des problèmes de santé. Consultation initiale obligatoire avec notre nutritionniste.	🏥	#1a1d1a	#f5f5f0	Médicalisé	{"Consultation initiale obligatoire","Suivi médicalisé","Plan alimentaire adapté","Consultations illimitées","Groupe WhatsApp privé"}	{"Bouillie de patate douce + infusions","Tô complet + sauce feuilles","1/4 poulet grillé + taboulé fonio","Jus sans sucre + vinaigre d'ail"}	Pour personnes diabétiques, hypertendues ou avec cholestérol. Accompagnement spécialisé.	t	t	2026-05-22 14:50:39.386	2026-06-03 12:09:24.068	\N	SANTE	cmph1e9990028dxqta6zz0dyo
cmph1ea3q00bvdxqtoaqeojo9	maintien	Maintien	Stabiliser & continuer	Pour stabiliser votre poids et maintenir une bonne alimentation. Idéal après un programme detox.	⚖️	#437032	#f0f7ed	Équilibre	{"Plan alimentaire équilibré","1 consultation par semaine","Journal simple","Rappels hebdo","Accès boutique prioritaire"}	{"Yaourt aux fruits + infusions bio","Fonio + épices + vinaigrettes","Salade de fruits frais","Jus naturels & miel"}	Pour stabiliser votre poids et continuer une bonne alimentation sur le long terme.	f	t	2026-05-22 14:50:39.398	2026-06-03 12:09:24.075	\N	MAINTIEN	cmph1e9220018dxqtp0l09nvm
\.


--
-- Data for Name: PasswordResetToken; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."PasswordResetToken" (id, "userId", token, "expiresAt", used, "createdAt") FROM stdin;
\.


--
-- Data for Name: PlanRepas; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."PlanRepas" (id, "abonnementId", jour, "menuId", categorie, valide, "createdAt", "menuOriginalId", "regleAppliqueeId") FROM stdin;
cmpjh74b30000if1c8n1rqo8e	cmph1e9st003xdxqt3y0h8je1	1	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-24 07:48:31.503	\N	\N
cmpjh74b50001if1c1qpbtahv	cmph1e9st003xdxqt3y0h8je1	1	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-24 07:48:31.503	\N	\N
cmpjh74b50002if1cicm1o3v2	cmph1e9st003xdxqt3y0h8je1	2	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-24 07:48:31.503	\N	\N
cmpjh74b50003if1cvo1k4zdq	cmph1e9st003xdxqt3y0h8je1	2	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-24 07:48:31.503	\N	\N
cmpjh74b50004if1cuxyex67y	cmph1e9st003xdxqt3y0h8je1	3	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-24 07:48:31.503	\N	\N
cmpjh74b50005if1cm8n788gh	cmph1e9st003xdxqt3y0h8je1	3	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-24 07:48:31.503	\N	\N
cmpjh74b50006if1cmnxm2g8i	cmph1e9st003xdxqt3y0h8je1	4	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-24 07:48:31.503	\N	\N
cmpjh74b50007if1c04jeans2	cmph1e9st003xdxqt3y0h8je1	4	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-24 07:48:31.503	\N	\N
cmpjh74b50008if1czfgvjdjq	cmph1e9st003xdxqt3y0h8je1	5	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-24 07:48:31.503	\N	\N
cmpjh74b50009if1criz201wa	cmph1e9st003xdxqt3y0h8je1	5	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-24 07:48:31.503	\N	\N
cmpjh74b5000aif1cdm5ukx9k	cmph1e9st003xdxqt3y0h8je1	6	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-24 07:48:31.503	\N	\N
cmpjh74b5000bif1c6exft18k	cmph1e9st003xdxqt3y0h8je1	6	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-24 07:48:31.503	\N	\N
cmpjh74b5000cif1cenacx85c	cmph1e9st003xdxqt3y0h8je1	7	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-24 07:48:31.503	\N	\N
cmpjh74b5000dif1c8jztewad	cmph1e9st003xdxqt3y0h8je1	7	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-24 07:48:31.503	\N	\N
cmpjh74b5000eif1cjyrewqiy	cmph1e9st003xdxqt3y0h8je1	8	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-24 07:48:31.503	\N	\N
cmpjh74b5000fif1cimzgii9o	cmph1e9st003xdxqt3y0h8je1	8	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-24 07:48:31.503	\N	\N
cmpjh74b5000gif1crn6zr4gs	cmph1e9st003xdxqt3y0h8je1	9	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-24 07:48:31.503	\N	\N
cmpjh74b5000hif1cfpjkecv4	cmph1e9st003xdxqt3y0h8je1	9	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-24 07:48:31.503	\N	\N
cmpjh74b5000iif1cukpyem7h	cmph1e9st003xdxqt3y0h8je1	10	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-24 07:48:31.503	\N	\N
cmpjh74b5000jif1clrw42vlg	cmph1e9st003xdxqt3y0h8je1	10	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-24 07:48:31.503	\N	\N
cmpjh74b5000kif1cxsokqbl4	cmph1e9st003xdxqt3y0h8je1	11	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-24 07:48:31.503	\N	\N
cmpjh74b5000lif1ceu49p2yr	cmph1e9st003xdxqt3y0h8je1	11	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-24 07:48:31.503	\N	\N
cmpjh74b5000mif1cq18oq0qp	cmph1e9st003xdxqt3y0h8je1	12	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-24 07:48:31.503	\N	\N
cmpjh74b5000nif1cl1niye6r	cmph1e9st003xdxqt3y0h8je1	12	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-24 07:48:31.503	\N	\N
cmpjh74b5000oif1cqgqiz4y3	cmph1e9st003xdxqt3y0h8je1	13	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-24 07:48:31.503	\N	\N
cmpjh74b5000pif1c0rwfwbeh	cmph1e9st003xdxqt3y0h8je1	13	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-24 07:48:31.503	\N	\N
cmpjh74b5000qif1coq7e0ma4	cmph1e9st003xdxqt3y0h8je1	14	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-24 07:48:31.503	\N	\N
cmpjh74b5000rif1c6s0x3qs0	cmph1e9st003xdxqt3y0h8je1	14	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-24 07:48:31.503	\N	\N
cmpjh74b5000sif1cdx1yylyj	cmph1e9st003xdxqt3y0h8je1	15	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-24 07:48:31.503	\N	\N
cmpjh74b5000tif1cxaclqcvk	cmph1e9st003xdxqt3y0h8je1	15	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-24 07:48:31.503	\N	\N
cmpjh74b5000uif1c64k0bsoj	cmph1e9st003xdxqt3y0h8je1	16	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-24 07:48:31.503	\N	\N
cmpjh74b5000vif1cpj90zfjx	cmph1e9st003xdxqt3y0h8je1	16	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-24 07:48:31.503	\N	\N
cmpjh74b5000wif1cywyc54vz	cmph1e9st003xdxqt3y0h8je1	17	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-24 07:48:31.503	\N	\N
cmpjh74b5000xif1cobu745s3	cmph1e9st003xdxqt3y0h8je1	17	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-24 07:48:31.503	\N	\N
cmpjh74b5000yif1c2p3hvteu	cmph1e9st003xdxqt3y0h8je1	18	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-24 07:48:31.503	\N	\N
cmpjh74b5000zif1cp07ei4yn	cmph1e9st003xdxqt3y0h8je1	18	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-24 07:48:31.503	\N	\N
cmpjh74b50010if1c39jhoew6	cmph1e9st003xdxqt3y0h8je1	19	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-24 07:48:31.503	\N	\N
cmpjh74b50011if1c1vfsk29y	cmph1e9st003xdxqt3y0h8je1	19	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-24 07:48:31.503	\N	\N
cmpjh74b50012if1c68mqbjk5	cmph1e9st003xdxqt3y0h8je1	20	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-24 07:48:31.503	\N	\N
cmpjh74b50013if1c200ue6uw	cmph1e9st003xdxqt3y0h8je1	20	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-24 07:48:31.503	\N	\N
cmpjh74b50014if1c9zb69mid	cmph1e9st003xdxqt3y0h8je1	21	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-24 07:48:31.503	\N	\N
cmpjh74b50015if1czz8rj1pg	cmph1e9st003xdxqt3y0h8je1	21	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-24 07:48:31.503	\N	\N
cmpibaall001xmsjehtguf36p	cmph1e9wq008ydxqt1tzgmw5u	3	cmph1e8rn0008dxqtusboptr5	PETIT_DEJEUNER	f	2026-05-23 12:15:15.752	cmph1e8re0007dxqtr6n83rfv	\N
cmpl5mx9m0008l2u0c3m1aqoq	cmph1e9tt005sdxqt4upoof5l	3	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-25 12:00:25.834	\N	\N
cmph1e9tz005tdxqt12nldfhv	cmph1e9tt005sdxqt4upoof5l	1	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.047	\N	\N
cmph1e9tz005udxqtb394wu47	cmph1e9tt005sdxqt4upoof5l	2	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.047	\N	\N
cmph1e9tz005vdxqtl5e21yym	cmph1e9tt005sdxqt4upoof5l	3	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.047	\N	\N
cmph1e9tz005wdxqtinppi08t	cmph1e9tt005sdxqt4upoof5l	4	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.047	\N	\N
cmph1e9tz005xdxqt8qhzuwiz	cmph1e9tt005sdxqt4upoof5l	5	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.047	\N	\N
cmph1e9tz005ydxqtow6jtnpt	cmph1e9tt005sdxqt4upoof5l	6	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.047	\N	\N
cmph1e9tz005zdxqt1eh6cmt0	cmph1e9tt005sdxqt4upoof5l	7	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.047	\N	\N
cmph1e9tz0060dxqtd9q7fhpq	cmph1e9tt005sdxqt4upoof5l	8	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.047	\N	\N
cmph1e9tz0061dxqtyhmjjmgc	cmph1e9tt005sdxqt4upoof5l	9	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.047	\N	\N
cmph1e9tz0062dxqtwphei06i	cmph1e9tt005sdxqt4upoof5l	10	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.047	\N	\N
cmph1e9tz0063dxqtygq51ri9	cmph1e9tt005sdxqt4upoof5l	11	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.047	\N	\N
cmph1e9tz0064dxqtbivlgdt7	cmph1e9tt005sdxqt4upoof5l	12	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.047	\N	\N
cmph1e9tz0065dxqtkj0mggwo	cmph1e9tt005sdxqt4upoof5l	13	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.047	\N	\N
cmph1e9tz0066dxqtglkev98r	cmph1e9tt005sdxqt4upoof5l	14	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.047	\N	\N
cmph1e9tz0067dxqt9qu2go1k	cmph1e9tt005sdxqt4upoof5l	15	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.047	\N	\N
cmph1e9tz0068dxqtjim0mxlt	cmph1e9tt005sdxqt4upoof5l	16	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.047	\N	\N
cmph1e9tz0069dxqt43yhnvlw	cmph1e9tt005sdxqt4upoof5l	17	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.047	\N	\N
cmph1e9tz006adxqt3iso0j96	cmph1e9tt005sdxqt4upoof5l	18	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.047	\N	\N
cmph1e9tz006bdxqtm0sl43oz	cmph1e9tt005sdxqt4upoof5l	19	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.047	\N	\N
cmph1e9tz006cdxqtmavmmnhr	cmph1e9tt005sdxqt4upoof5l	20	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.047	\N	\N
cmph1e9tz006ddxqt1nqug36j	cmph1e9tt005sdxqt4upoof5l	21	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.047	\N	\N
cmph1e9tz006edxqtrikg204t	cmph1e9tt005sdxqt4upoof5l	22	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.047	\N	\N
cmph1e9tz006fdxqtupdh4jph	cmph1e9tt005sdxqt4upoof5l	23	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.047	\N	\N
cmph1e9tz006gdxqtm2siv23e	cmph1e9tt005sdxqt4upoof5l	24	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.047	\N	\N
cmph1e9tz006hdxqtfi2b40bh	cmph1e9tt005sdxqt4upoof5l	25	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.047	\N	\N
cmph1e9tz006idxqtenlvzng2	cmph1e9tt005sdxqt4upoof5l	26	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.047	\N	\N
cmph1e9tz006jdxqtktqtlomf	cmph1e9tt005sdxqt4upoof5l	27	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.047	\N	\N
cmph1e9tz006kdxqt1k5q45xm	cmph1e9tt005sdxqt4upoof5l	28	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.047	\N	\N
cmph1e9tz006ldxqt5qp5vir0	cmph1e9tt005sdxqt4upoof5l	29	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.047	\N	\N
cmph1e9tz006mdxqtz3ryn2ca	cmph1e9tt005sdxqt4upoof5l	30	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.047	\N	\N
cmph1e9ui006pdxqtz9ofol8y	cmph1e9ud006odxqttzpg6iah	1	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.066	\N	\N
cmph1e9ui006qdxqtnv5zhhig	cmph1e9ud006odxqttzpg6iah	2	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.066	\N	\N
cmph1e9ui006rdxqto7c4wtri	cmph1e9ud006odxqttzpg6iah	3	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.066	\N	\N
cmph1e9ui006sdxqt0p7calhk	cmph1e9ud006odxqttzpg6iah	4	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.066	\N	\N
cmph1e9ui006tdxqtjz7v3g6l	cmph1e9ud006odxqttzpg6iah	5	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.066	\N	\N
cmph1e9ui006udxqtr3a8dx8v	cmph1e9ud006odxqttzpg6iah	6	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.066	\N	\N
cmph1e9ui006vdxqtiwha6jbq	cmph1e9ud006odxqttzpg6iah	7	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.066	\N	\N
cmph1e9ui006wdxqtz43eqs4v	cmph1e9ud006odxqttzpg6iah	8	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.066	\N	\N
cmph1e9ui006xdxqtphtxzax1	cmph1e9ud006odxqttzpg6iah	9	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.066	\N	\N
cmph1e9ui006ydxqt8xl4n8aj	cmph1e9ud006odxqttzpg6iah	10	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.066	\N	\N
cmph1e9ui006zdxqt5o1ewnyz	cmph1e9ud006odxqttzpg6iah	11	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.066	\N	\N
cmph1e9ui0070dxqtolohiywf	cmph1e9ud006odxqttzpg6iah	12	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.066	\N	\N
cmph1e9ui0071dxqt0o8i4vnb	cmph1e9ud006odxqttzpg6iah	13	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.066	\N	\N
cmph1e9ui0072dxqtb7f4bfar	cmph1e9ud006odxqttzpg6iah	14	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.066	\N	\N
cmph1e9ui0073dxqtspok53dd	cmph1e9ud006odxqttzpg6iah	15	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.066	\N	\N
cmph1e9ui0074dxqt6cid4tvm	cmph1e9ud006odxqttzpg6iah	16	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.066	\N	\N
cmph1e9ui0075dxqt5bqgv30r	cmph1e9ud006odxqttzpg6iah	17	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.066	\N	\N
cmph1e9ui0076dxqttlwnby25	cmph1e9ud006odxqttzpg6iah	18	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.066	\N	\N
cmph1e9ui0077dxqtibokevo5	cmph1e9ud006odxqttzpg6iah	19	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.066	\N	\N
cmph1e9ui0078dxqtzjbwiq39	cmph1e9ud006odxqttzpg6iah	20	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.066	\N	\N
cmph1e9ui0079dxqt7dvyqe5g	cmph1e9ud006odxqttzpg6iah	21	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.066	\N	\N
cmph1e9uz007cdxqt499b8uew	cmph1e9ut007bdxqt6ndvnj8a	1	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.083	\N	\N
cmph1e9uz007ddxqttxuqv7fy	cmph1e9ut007bdxqt6ndvnj8a	2	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.083	\N	\N
cmph1e9uz007edxqt2u6iuxpg	cmph1e9ut007bdxqt6ndvnj8a	3	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.083	\N	\N
cmph1e9uz007fdxqt1k0lc6d6	cmph1e9ut007bdxqt6ndvnj8a	4	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.083	\N	\N
cmph1e9uz007gdxqtny5s1h61	cmph1e9ut007bdxqt6ndvnj8a	5	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.083	\N	\N
cmph1e9uz007hdxqtllm9cott	cmph1e9ut007bdxqt6ndvnj8a	6	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.083	\N	\N
cmph1e9uz007idxqtspr44gl4	cmph1e9ut007bdxqt6ndvnj8a	7	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.083	\N	\N
cmph1e9uz007jdxqtapu9b5xg	cmph1e9ut007bdxqt6ndvnj8a	8	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.083	\N	\N
cmph1e9uz007kdxqttq6193dg	cmph1e9ut007bdxqt6ndvnj8a	9	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.083	\N	\N
cmph1e9uz007ldxqtuhh9z4w4	cmph1e9ut007bdxqt6ndvnj8a	10	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.083	\N	\N
cmph1e9uz007mdxqtmrck0vzl	cmph1e9ut007bdxqt6ndvnj8a	11	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.083	\N	\N
cmph1e9uz007ndxqt7q16i4jf	cmph1e9ut007bdxqt6ndvnj8a	12	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.083	\N	\N
cmph1e9uz007odxqtjttxpr2s	cmph1e9ut007bdxqt6ndvnj8a	13	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.083	\N	\N
cmph1e9uz007pdxqtirlj65qb	cmph1e9ut007bdxqt6ndvnj8a	14	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.083	\N	\N
cmph1e9uz007qdxqtxz5vk3t2	cmph1e9ut007bdxqt6ndvnj8a	15	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.083	\N	\N
cmph1e9uz007rdxqttiwb10ct	cmph1e9ut007bdxqt6ndvnj8a	16	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.083	\N	\N
cmph1e9uz007sdxqt339flflm	cmph1e9ut007bdxqt6ndvnj8a	17	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.083	\N	\N
cmph1e9uz007tdxqtbiiwk0ia	cmph1e9ut007bdxqt6ndvnj8a	18	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.083	\N	\N
cmph1e9uz007udxqttikdl4mq	cmph1e9ut007bdxqt6ndvnj8a	19	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.083	\N	\N
cmph1e9uz007vdxqtg8n9hkx8	cmph1e9ut007bdxqt6ndvnj8a	20	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.083	\N	\N
cmph1e9uz007wdxqtgsgbag9b	cmph1e9ut007bdxqt6ndvnj8a	21	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.083	\N	\N
cmph1e9vw0081dxqtppvix3dh	cmph1e9vq0080dxqt5u0xwxsf	1	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.117	\N	\N
cmph1e9vw0082dxqt4kgs4ysf	cmph1e9vq0080dxqt5u0xwxsf	2	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.117	\N	\N
cmph1e9vw0083dxqtcm1uezq8	cmph1e9vq0080dxqt5u0xwxsf	3	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.117	\N	\N
cmph1e9vw0084dxqtuh69wp1v	cmph1e9vq0080dxqt5u0xwxsf	4	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.117	\N	\N
cmph1e9vw0085dxqtjxy9ffv5	cmph1e9vq0080dxqt5u0xwxsf	5	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.117	\N	\N
cmph1e9vw0086dxqt08xrc2hr	cmph1e9vq0080dxqt5u0xwxsf	6	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.117	\N	\N
cmph1e9vw0087dxqtc2l810wr	cmph1e9vq0080dxqt5u0xwxsf	7	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.117	\N	\N
cmph1e9vw0088dxqttrpvdbxb	cmph1e9vq0080dxqt5u0xwxsf	8	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.117	\N	\N
cmph1e9vw0089dxqto987k6we	cmph1e9vq0080dxqt5u0xwxsf	9	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.117	\N	\N
cmph1e9vw008adxqttuprcvf1	cmph1e9vq0080dxqt5u0xwxsf	10	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.117	\N	\N
cmph1e9vw008bdxqtjrq05btg	cmph1e9vq0080dxqt5u0xwxsf	11	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.117	\N	\N
cmph1e9vw008cdxqtz78eyk6z	cmph1e9vq0080dxqt5u0xwxsf	12	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.117	\N	\N
cmph1e9vw008ddxqtm2xybfex	cmph1e9vq0080dxqt5u0xwxsf	13	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.117	\N	\N
cmph1e9vw008edxqtu3y3abx3	cmph1e9vq0080dxqt5u0xwxsf	14	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.117	\N	\N
cmph1e9vx008fdxqtlkwkvw9f	cmph1e9vq0080dxqt5u0xwxsf	15	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.117	\N	\N
cmph1e9vx008gdxqtd3v5lkos	cmph1e9vq0080dxqt5u0xwxsf	16	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.117	\N	\N
cmph1e9vx008hdxqtcydj56u3	cmph1e9vq0080dxqt5u0xwxsf	17	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.117	\N	\N
cmph1e9vx008idxqthnmgfuhq	cmph1e9vq0080dxqt5u0xwxsf	18	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.117	\N	\N
cmph1e9vx008jdxqt9az6444n	cmph1e9vq0080dxqt5u0xwxsf	19	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.117	\N	\N
cmph1e9vx008kdxqtp1h5vve1	cmph1e9vq0080dxqt5u0xwxsf	20	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.117	\N	\N
cmph1e9vx008ldxqtjudmmrq3	cmph1e9vq0080dxqt5u0xwxsf	21	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.117	\N	\N
cmph1e9vx008mdxqto1zm96g2	cmph1e9vq0080dxqt5u0xwxsf	22	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.117	\N	\N
cmph1e9vx008ndxqto3xi8kxi	cmph1e9vq0080dxqt5u0xwxsf	23	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.117	\N	\N
cmph1e9vx008odxqtewadnmfg	cmph1e9vq0080dxqt5u0xwxsf	24	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.117	\N	\N
cmph1e9vx008pdxqtcwua5wht	cmph1e9vq0080dxqt5u0xwxsf	25	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.117	\N	\N
cmph1e9vx008qdxqtilh13wzs	cmph1e9vq0080dxqt5u0xwxsf	26	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.117	\N	\N
cmph1e9vx008rdxqt4ooa90yz	cmph1e9vq0080dxqt5u0xwxsf	27	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.117	\N	\N
cmph1e9vx008sdxqtegng0ah3	cmph1e9vq0080dxqt5u0xwxsf	28	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.117	\N	\N
cmph1e9vx008tdxqt7u0nu2xl	cmph1e9vq0080dxqt5u0xwxsf	29	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.117	\N	\N
cmph1e9vx008udxqtoiy9qsgb	cmph1e9vq0080dxqt5u0xwxsf	30	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-22 14:50:39.117	\N	\N
cmpl5n7zb000al2u0b4iseg00	cmph1e9ud006odxqttzpg6iah	3	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-25 12:00:39.719	\N	\N
cmpibaajq0000msjecy27imrr	cmph1e9t5003zdxqt49hiirq8	1	cmph1e8rn0008dxqtusboptr5	PETIT_DEJEUNER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajq0001msjet953rsk3	cmph1e9t5003zdxqt49hiirq8	1	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajq0002msje2jdx83yf	cmph1e9t5003zdxqt49hiirq8	1	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajq0003msje812er1x4	cmph1e9t5003zdxqt49hiirq8	2	cmph1e8rn0008dxqtusboptr5	PETIT_DEJEUNER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajq0004msjem36xivva	cmph1e9t5003zdxqt49hiirq8	2	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajq0005msjerfvqwa62	cmph1e9t5003zdxqt49hiirq8	2	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajq0006msjeric5cony	cmph1e9t5003zdxqt49hiirq8	3	cmph1e8rn0008dxqtusboptr5	PETIT_DEJEUNER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr0007msjefcqp4ije	cmph1e9t5003zdxqt49hiirq8	3	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr0008msjef2058wvs	cmph1e9t5003zdxqt49hiirq8	3	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr0009msjenptutj8d	cmph1e9t5003zdxqt49hiirq8	4	cmph1e8rn0008dxqtusboptr5	PETIT_DEJEUNER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr000amsje4ec4fva0	cmph1e9t5003zdxqt49hiirq8	4	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr000bmsjeo2vq8rcv	cmph1e9t5003zdxqt49hiirq8	4	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr000cmsjem0fkvey3	cmph1e9t5003zdxqt49hiirq8	5	cmph1e8rn0008dxqtusboptr5	PETIT_DEJEUNER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr000dmsjeo5854rc3	cmph1e9t5003zdxqt49hiirq8	5	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr000emsjeo7618hza	cmph1e9t5003zdxqt49hiirq8	5	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr000fmsjef5wezudv	cmph1e9t5003zdxqt49hiirq8	6	cmph1e8rn0008dxqtusboptr5	PETIT_DEJEUNER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr000gmsje38nost18	cmph1e9t5003zdxqt49hiirq8	6	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr000hmsjeqft584wm	cmph1e9t5003zdxqt49hiirq8	6	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr000imsjexb63xth7	cmph1e9t5003zdxqt49hiirq8	7	cmph1e8rn0008dxqtusboptr5	PETIT_DEJEUNER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr000jmsje4zgmdmyc	cmph1e9t5003zdxqt49hiirq8	7	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr000kmsje2m59qd6d	cmph1e9t5003zdxqt49hiirq8	7	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr000lmsje41mv4sis	cmph1e9t5003zdxqt49hiirq8	8	cmph1e8rn0008dxqtusboptr5	PETIT_DEJEUNER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr000mmsjep6hdacih	cmph1e9t5003zdxqt49hiirq8	8	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr000nmsjenvuy39ja	cmph1e9t5003zdxqt49hiirq8	8	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr000omsje5ig9iq2c	cmph1e9t5003zdxqt49hiirq8	9	cmph1e8rn0008dxqtusboptr5	PETIT_DEJEUNER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr000pmsjezgt91vye	cmph1e9t5003zdxqt49hiirq8	9	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr000qmsjehqsydsyb	cmph1e9t5003zdxqt49hiirq8	9	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr000rmsjek527up9m	cmph1e9t5003zdxqt49hiirq8	10	cmph1e8rn0008dxqtusboptr5	PETIT_DEJEUNER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr000smsjenu0s4qiy	cmph1e9t5003zdxqt49hiirq8	10	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr000tmsjeby6gkhkp	cmph1e9t5003zdxqt49hiirq8	10	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr000umsje2lksob89	cmph1e9t5003zdxqt49hiirq8	11	cmph1e8rn0008dxqtusboptr5	PETIT_DEJEUNER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr000vmsje3nsd5sdd	cmph1e9t5003zdxqt49hiirq8	11	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr000wmsje3zykq0ak	cmph1e9t5003zdxqt49hiirq8	11	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr000xmsjekvkiwkaj	cmph1e9t5003zdxqt49hiirq8	12	cmph1e8rn0008dxqtusboptr5	PETIT_DEJEUNER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr000ymsjeqavgh3cs	cmph1e9t5003zdxqt49hiirq8	12	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr000zmsje43w1qcp0	cmph1e9t5003zdxqt49hiirq8	12	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr0010msjeduwso00r	cmph1e9t5003zdxqt49hiirq8	13	cmph1e8rn0008dxqtusboptr5	PETIT_DEJEUNER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr0011msjecwrmp7t2	cmph1e9t5003zdxqt49hiirq8	13	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr0012msjek2m6bx7p	cmph1e9t5003zdxqt49hiirq8	13	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr0013msjecnc5t26r	cmph1e9t5003zdxqt49hiirq8	14	cmph1e8rn0008dxqtusboptr5	PETIT_DEJEUNER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr0014msjezn27cnox	cmph1e9t5003zdxqt49hiirq8	14	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr0015msjeh525q291	cmph1e9t5003zdxqt49hiirq8	14	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr0016msjeqtxmgo9k	cmph1e9t5003zdxqt49hiirq8	15	cmph1e8rn0008dxqtusboptr5	PETIT_DEJEUNER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr0017msjex506rr6w	cmph1e9t5003zdxqt49hiirq8	15	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr0018msjeev77q0v9	cmph1e9t5003zdxqt49hiirq8	15	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr0019msjevr05r9bu	cmph1e9t5003zdxqt49hiirq8	16	cmph1e8rn0008dxqtusboptr5	PETIT_DEJEUNER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr001amsjeh73xyoe3	cmph1e9t5003zdxqt49hiirq8	16	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr001bmsje5ffu7wv0	cmph1e9t5003zdxqt49hiirq8	16	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr001cmsjefrtiib4c	cmph1e9t5003zdxqt49hiirq8	17	cmph1e8rn0008dxqtusboptr5	PETIT_DEJEUNER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr001dmsjeajit6n91	cmph1e9t5003zdxqt49hiirq8	17	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr001emsje8ammf05t	cmph1e9t5003zdxqt49hiirq8	17	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr001fmsjejzla69w7	cmph1e9t5003zdxqt49hiirq8	18	cmph1e8rn0008dxqtusboptr5	PETIT_DEJEUNER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr001gmsje8kkhbs3i	cmph1e9t5003zdxqt49hiirq8	18	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr001hmsjevfhmw6g5	cmph1e9t5003zdxqt49hiirq8	18	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr001imsjeqmfq1x72	cmph1e9t5003zdxqt49hiirq8	19	cmph1e8rn0008dxqtusboptr5	PETIT_DEJEUNER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr001jmsjekiojmsgj	cmph1e9t5003zdxqt49hiirq8	19	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr001kmsjexzuydxx7	cmph1e9t5003zdxqt49hiirq8	19	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr001lmsjelg47xlyf	cmph1e9t5003zdxqt49hiirq8	20	cmph1e8rn0008dxqtusboptr5	PETIT_DEJEUNER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr001mmsjejjat6chr	cmph1e9t5003zdxqt49hiirq8	20	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr001nmsjewj10hs0b	cmph1e9t5003zdxqt49hiirq8	20	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr001omsjeo3kc0tkq	cmph1e9t5003zdxqt49hiirq8	21	cmph1e8rn0008dxqtusboptr5	PETIT_DEJEUNER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr001pmsjehahc8tow	cmph1e9t5003zdxqt49hiirq8	21	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaajr001qmsjeebf10p7c	cmph1e9t5003zdxqt49hiirq8	21	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-23 12:15:15.686	\N	\N
cmpibaall001rmsjez600xbdr	cmph1e9wq008ydxqt1tzgmw5u	1	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaall001smsje881v9y3p	cmph1e9wq008ydxqt1tzgmw5u	1	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaall001tmsje2aneu2hz	cmph1e9wq008ydxqt1tzgmw5u	1	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaall001umsjewowy668j	cmph1e9wq008ydxqt1tzgmw5u	2	cmph1e8ru0009dxqtuxbuory3	PETIT_DEJEUNER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaall001vmsjeof9laukk	cmph1e9wq008ydxqt1tzgmw5u	2	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaall001wmsjefe4kp6u0	cmph1e9wq008ydxqt1tzgmw5u	2	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaall001ymsje664zqibo	cmph1e9wq008ydxqt1tzgmw5u	3	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaall001zmsjetuqgcay5	cmph1e9wq008ydxqt1tzgmw5u	3	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaall0020msje8bqf2gay	cmph1e9wq008ydxqt1tzgmw5u	4	cmph1e8ru0009dxqtuxbuory3	PETIT_DEJEUNER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaall0021msjeen29jtkp	cmph1e9wq008ydxqt1tzgmw5u	4	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaall0022msje9wm392zm	cmph1e9wq008ydxqt1tzgmw5u	4	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaall0023msjedfjdkgqz	cmph1e9wq008ydxqt1tzgmw5u	5	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaall0024msje48pew2p9	cmph1e9wq008ydxqt1tzgmw5u	5	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaall0025msjew437i86n	cmph1e9wq008ydxqt1tzgmw5u	5	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaall0026msje8agws1oz	cmph1e9wq008ydxqt1tzgmw5u	6	cmph1e8ru0009dxqtuxbuory3	PETIT_DEJEUNER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaall0027msje3x23n0jr	cmph1e9wq008ydxqt1tzgmw5u	6	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaall0028msjeh5h33lu8	cmph1e9wq008ydxqt1tzgmw5u	6	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaall0029msjenqxp1zst	cmph1e9wq008ydxqt1tzgmw5u	7	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaall002amsjez238q3xe	cmph1e9wq008ydxqt1tzgmw5u	7	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaall002bmsjeke1wklzj	cmph1e9wq008ydxqt1tzgmw5u	7	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaall002cmsjeep22pdbh	cmph1e9wq008ydxqt1tzgmw5u	8	cmph1e8ru0009dxqtuxbuory3	PETIT_DEJEUNER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaall002dmsjetjoxhzdg	cmph1e9wq008ydxqt1tzgmw5u	8	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaall002emsjev4uxhyk2	cmph1e9wq008ydxqt1tzgmw5u	8	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaall002fmsje3q1aeeqy	cmph1e9wq008ydxqt1tzgmw5u	9	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaall002gmsje0bmywi4m	cmph1e9wq008ydxqt1tzgmw5u	9	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaall002hmsjegbmtziph	cmph1e9wq008ydxqt1tzgmw5u	9	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaall002imsje519k99hw	cmph1e9wq008ydxqt1tzgmw5u	10	cmph1e8ru0009dxqtuxbuory3	PETIT_DEJEUNER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaall002jmsje9ckngb5y	cmph1e9wq008ydxqt1tzgmw5u	10	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaall002kmsjem89vo7tz	cmph1e9wq008ydxqt1tzgmw5u	10	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaall002lmsjewfs2hfg1	cmph1e9wq008ydxqt1tzgmw5u	11	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaall002mmsjea7bikfos	cmph1e9wq008ydxqt1tzgmw5u	11	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaall002nmsje5p8j4x2k	cmph1e9wq008ydxqt1tzgmw5u	11	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaall002omsjedgi13r52	cmph1e9wq008ydxqt1tzgmw5u	12	cmph1e8ru0009dxqtuxbuory3	PETIT_DEJEUNER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaalm002pmsje2t6u16f8	cmph1e9wq008ydxqt1tzgmw5u	12	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaalm002qmsje5st9gkgr	cmph1e9wq008ydxqt1tzgmw5u	12	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaalm002rmsje5nn6bel4	cmph1e9wq008ydxqt1tzgmw5u	13	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaalm002smsjezmzl7j0b	cmph1e9wq008ydxqt1tzgmw5u	13	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaalm002tmsjekw7lc0pu	cmph1e9wq008ydxqt1tzgmw5u	13	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaalm002umsjers0umw6n	cmph1e9wq008ydxqt1tzgmw5u	14	cmph1e8ru0009dxqtuxbuory3	PETIT_DEJEUNER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaalm002vmsjeytz9xyjd	cmph1e9wq008ydxqt1tzgmw5u	14	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaalm002wmsjepcm5quca	cmph1e9wq008ydxqt1tzgmw5u	14	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaalm002xmsjebevlsimv	cmph1e9wq008ydxqt1tzgmw5u	15	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaalm002ymsje97fmc7wd	cmph1e9wq008ydxqt1tzgmw5u	15	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaalm002zmsjevbkjs9h7	cmph1e9wq008ydxqt1tzgmw5u	15	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaalm0030msjewuqsj5vz	cmph1e9wq008ydxqt1tzgmw5u	16	cmph1e8ru0009dxqtuxbuory3	PETIT_DEJEUNER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaalm0031msjekrhjixxz	cmph1e9wq008ydxqt1tzgmw5u	16	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaalm0032msje8yfgsa0u	cmph1e9wq008ydxqt1tzgmw5u	16	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaalm0033msjen8rx6jh8	cmph1e9wq008ydxqt1tzgmw5u	17	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaalm0034msjebs04zkt2	cmph1e9wq008ydxqt1tzgmw5u	17	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaalm0035msjeq06l0uyl	cmph1e9wq008ydxqt1tzgmw5u	17	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaalm0036msje39o79lp8	cmph1e9wq008ydxqt1tzgmw5u	18	cmph1e8ru0009dxqtuxbuory3	PETIT_DEJEUNER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaalm0037msjefrj9jouq	cmph1e9wq008ydxqt1tzgmw5u	18	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaalm0038msje3ejv50cg	cmph1e9wq008ydxqt1tzgmw5u	18	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaalm0039msje2h6ifqst	cmph1e9wq008ydxqt1tzgmw5u	19	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaalm003amsjenga1f2hq	cmph1e9wq008ydxqt1tzgmw5u	19	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaalm003bmsjeua7y5y6b	cmph1e9wq008ydxqt1tzgmw5u	19	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaalm003cmsje8w6ha4v4	cmph1e9wq008ydxqt1tzgmw5u	20	cmph1e8ru0009dxqtuxbuory3	PETIT_DEJEUNER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaalm003dmsjenoxv9xsc	cmph1e9wq008ydxqt1tzgmw5u	20	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaalm003emsjemhg1c5ht	cmph1e9wq008ydxqt1tzgmw5u	20	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaalm003fmsje2a3xm1i5	cmph1e9wq008ydxqt1tzgmw5u	21	cmph1e8re0007dxqtr6n83rfv	PETIT_DEJEUNER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaalm003gmsjekljodmf3	cmph1e9wq008ydxqt1tzgmw5u	21	cmph1e8s0000adxqtdglpo03h	DEJEUNER	f	2026-05-23 12:15:15.752	\N	\N
cmpibaalm003hmsje6souftt4	cmph1e9wq008ydxqt1tzgmw5u	21	cmph1e8s5000bdxqt6lnetp0a	DINER	f	2026-05-23 12:15:15.752	\N	\N
\.


--
-- Data for Name: Poids; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."Poids" (id, "userId", valeur, date, "createdAt") FROM stdin;
cmph1e9y000ardxqtdbknjh6l	cmph1e9ou0036dxqt2y574co4	75.2	2026-04-25 14:50:38.975	2026-05-22 14:50:39.193
cmph1e9y500atdxqttmmvna6t	cmph1e9ou0036dxqt2y574co4	74.8	2026-04-28 14:50:38.975	2026-05-22 14:50:39.197
cmph1e9y900avdxqt5dp87otg	cmph1e9ou0036dxqt2y574co4	74.5	2026-05-01 14:50:38.975	2026-05-22 14:50:39.201
cmph1e9yd00axdxqtg7wod0pw	cmph1e9ou0036dxqt2y574co4	74.1	2026-05-04 14:50:38.975	2026-05-22 14:50:39.206
cmph1e9yi00azdxqtv3c9g8zy	cmph1e9ou0036dxqt2y574co4	73.6	2026-05-07 14:50:38.975	2026-05-22 14:50:39.21
cmph1e9ym00b1dxqtqo6ix9dn	cmph1e9ou0036dxqt2y574co4	73.2	2026-05-10 14:50:38.975	2026-05-22 14:50:39.215
cmph1e9yu00b3dxqt91sgyuun	cmph1e9ou0036dxqt2y574co4	72.9	2026-05-13 14:50:38.975	2026-05-22 14:50:39.222
cmph1e9yx00b5dxqtx1kzhht0	cmph1e9ou0036dxqt2y574co4	72.4	2026-05-16 14:50:38.975	2026-05-22 14:50:39.226
cmph1e9z600b7dxqtklz9wl7i	cmph1e9ou0036dxqt2y574co4	72	2026-05-19 14:50:38.975	2026-05-22 14:50:39.234
cmph1e9z900b9dxqti2tbh2hl	cmph1e9ou0036dxqt2y574co4	71.8	2026-05-22 14:50:38.975	2026-05-22 14:50:39.237
cmph1ea4a00c0dxqtdaoi79qz	cmph1e9pf0039dxqtnrgge4q6	92	2026-05-04 14:50:38.975	2026-05-22 14:50:39.418
cmph1ea4d00c2dxqt0un8tnpf	cmph1e9pf0039dxqtnrgge4q6	91.5	2026-05-06 14:50:38.975	2026-05-22 14:50:39.422
cmph1ea4j00c4dxqtkyaul69k	cmph1e9pf0039dxqtnrgge4q6	91	2026-05-08 14:50:38.975	2026-05-22 14:50:39.427
cmph1ea4n00c6dxqtw31srjgf	cmph1e9pf0039dxqtnrgge4q6	90.3	2026-05-10 14:50:38.975	2026-05-22 14:50:39.432
cmph1ea4r00c8dxqtqd46m94l	cmph1e9pf0039dxqtnrgge4q6	89.8	2026-05-12 14:50:38.975	2026-05-22 14:50:39.435
cmph1ea4x00cadxqte0c6xnk1	cmph1e9pf0039dxqtnrgge4q6	89.2	2026-05-14 14:50:38.975	2026-05-22 14:50:39.442
cmph1ea5100ccdxqtbtdfwp2v	cmph1e9pf0039dxqtnrgge4q6	88.7	2026-05-16 14:50:38.975	2026-05-22 14:50:39.446
cmph1ea5500cedxqtydhd9kny	cmph1e9pf0039dxqtnrgge4q6	88.1	2026-05-18 14:50:38.975	2026-05-22 14:50:39.449
cmph1ea5a00cgdxqtzj4q0wrn	cmph1e9pf0039dxqtnrgge4q6	87.6	2026-05-20 14:50:38.975	2026-05-22 14:50:39.454
cmph1ea5e00cidxqt2gnn136z	cmph1e9pf0039dxqtnrgge4q6	87	2026-05-22 14:50:38.975	2026-05-22 14:50:39.458
cmph1ea5j00ckdxqtwvvluvgu	cmph1e9pp003cdxqt9q5zsw1g	64	2026-04-25 14:50:38.975	2026-05-22 14:50:39.463
cmph1ea5n00cmdxqt7q32d6kg	cmph1e9pp003cdxqt9q5zsw1g	63.8	2026-04-28 14:50:38.975	2026-05-22 14:50:39.467
cmph1ea5s00codxqtf4s0eekw	cmph1e9pp003cdxqt9q5zsw1g	63.5	2026-05-01 14:50:38.975	2026-05-22 14:50:39.473
cmph1ea5z00cqdxqt4ahz9yrp	cmph1e9pp003cdxqt9q5zsw1g	63.2	2026-05-04 14:50:38.975	2026-05-22 14:50:39.48
cmph1ea6300csdxqtz35rn9w3	cmph1e9pp003cdxqt9q5zsw1g	62.9	2026-05-07 14:50:38.975	2026-05-22 14:50:39.483
cmph1ea6700cudxqtejigqvqh	cmph1e9pp003cdxqt9q5zsw1g	62.7	2026-05-10 14:50:38.975	2026-05-22 14:50:39.487
cmph1ea6b00cwdxqtsm4bf2f6	cmph1e9pp003cdxqt9q5zsw1g	62.5	2026-05-13 14:50:38.975	2026-05-22 14:50:39.491
cmph1ea6f00cydxqtpvxzwzto	cmph1e9pp003cdxqt9q5zsw1g	62.3	2026-05-16 14:50:38.975	2026-05-22 14:50:39.495
cmph1ea6l00d0dxqtcgw24jwc	cmph1e9pp003cdxqt9q5zsw1g	62	2026-05-19 14:50:38.975	2026-05-22 14:50:39.501
cmph1ea6q00d2dxqtn3n7yeao	cmph1e9pp003cdxqt9q5zsw1g	61.8	2026-05-22 14:50:38.975	2026-05-22 14:50:39.507
cmph1ea7600d4dxqt55jt5exg	cmph1e9q3003fdxqt0ji8nvta	78.5	2026-05-04 14:50:38.975	2026-05-22 14:50:39.518
cmph1ea7c00d6dxqt12w98klv	cmph1e9q3003fdxqt0ji8nvta	78.2	2026-05-06 14:50:38.975	2026-05-22 14:50:39.528
cmph1ea7g00d8dxqt1nucnnio	cmph1e9q3003fdxqt0ji8nvta	77.9	2026-05-08 14:50:38.975	2026-05-22 14:50:39.533
cmph1ea7l00dadxqtzoi43bua	cmph1e9q3003fdxqt0ji8nvta	77.6	2026-05-10 14:50:38.975	2026-05-22 14:50:39.537
cmph1ea7p00dcdxqtgff6qhko	cmph1e9q3003fdxqt0ji8nvta	77.4	2026-05-12 14:50:38.975	2026-05-22 14:50:39.541
cmph1ea7t00dedxqtqh90t40z	cmph1e9q3003fdxqt0ji8nvta	77.1	2026-05-14 14:50:38.975	2026-05-22 14:50:39.545
cmph1ea7z00dgdxqtr6wetrjc	cmph1e9q3003fdxqt0ji8nvta	76.8	2026-05-16 14:50:38.975	2026-05-22 14:50:39.552
cmph1ea8400didxqtfiige85v	cmph1e9q3003fdxqt0ji8nvta	76.5	2026-05-18 14:50:38.975	2026-05-22 14:50:39.556
cmph1ea8800dkdxqtpkpseygp	cmph1e9q3003fdxqt0ji8nvta	76.2	2026-05-20 14:50:38.975	2026-05-22 14:50:39.561
cmph1ea8b00dmdxqt96xqbkj0	cmph1e9q3003fdxqt0ji8nvta	75.9	2026-05-22 14:50:38.975	2026-05-22 14:50:39.563
cmpwpr08b000t24sqxwmhav9o	cmph1e8qb0006dxqtpzx1sefm	70	2026-06-02 14:08:56.555	2026-06-02 14:08:56.555
\.


--
-- Data for Name: Produit; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."Produit" (id, nom, description, categorie, tags, prix, "prixPromo", image, images, disponible, stock, "valeurNutritionnelle", composition, "createdAt", "updatedAt") FROM stdin;
cmph1e8xg000ldxqts492k90l	Miel naturel du Burkina 500g	Miel de brousse artisanal sans pesticides, non chauffé. Riche en enzymes et flavonoïdes.	SANTE	{naturels-immunite}	5000	\N	\N	{}	f	50	{"sel": "0 g", "fibres": "0 g", "sucres": "12.2 g", "energie": "47 kcal", "lipides": "0 g", "satures": "0 g", "glucides": "12.5 g", "portionG": 15, "proteines": "0 g"}	[{"quantite": "100%", "ingredient": "Miel de brousse pur"}]	2026-05-22 14:50:37.876	2026-06-03 12:09:18.657
cmph1e8y6000ndxqtoevmomja	Beurre de karité alimentaire 200g	Karité brut de première pression, usage alimentaire. Acides gras insaturés, excellent pour cuisson et salades.	SANTE	{naturels-immunite,culinaires}	3500	\N	\N	\N	t	65	{"sel": "0 g", "fibres": "0 g", "sucres": "0 g", "energie": "90 kcal", "lipides": "10 g", "satures": "4.5 g", "glucides": "0 g", "portionG": 10, "proteines": "0 g"}	[{"quantite": "100%", "ingredient": "Beurre de karité vierge"}]	2026-05-22 14:50:37.902	2026-06-03 12:09:18.678
cmph1e8sj000ddxqtmwofe17r	Farine de patate douce orange	Farine naturelle à index glycémique bas, riche en bêta-carotène et vitamine A. Alternative saine à la farine blanche.	CEREALES	{cerealiers,minceur-equilibre}	2800	\N	\N	\N	t	80	{"sel": "0.02 g", "fibres": "2.5 g", "sucres": "4 g", "energie": "105 kcal", "lipides": "0.2 g", "satures": "0.05 g", "glucides": "24 g", "portionG": 30, "proteines": "1.5 g"}	[{"quantite": "100%", "ingredient": "Patate douce orange séchée"}]	2026-05-22 14:50:37.699	2026-06-03 12:09:18.58
cmph1e8vd000hdxqtwzll7rxd	Infusion bio détox — 20 sachets	Mélange moringa, citronnelle, gingembre, menthe. Favorise la digestion, certifié bio.	BOISSONS	{minceur-equilibre,naturels-immunite}	2500	\N	\N	\N	t	120	{"sel": "0 g", "fibres": "0.3 g", "sucres": "0 g", "energie": "3 kcal", "lipides": "0 g", "satures": "0 g", "glucides": "0.5 g", "portionG": 2, "proteines": "0.2 g"}	[{"quantite": "40%", "ingredient": "Feuilles de moringa"}, {"quantite": "25%", "ingredient": "Citronnelle"}, {"quantite": "20%", "ingredient": "Gingembre"}, {"quantite": "15%", "ingredient": "Menthe"}]	2026-05-22 14:50:37.802	2026-06-03 12:09:18.614
cmph1e8w2000jdxqtgd6rdpdu	Jus de tamarin concentré	Concentré 100% naturel, reminéralisant et digestif. Diluer dans l'eau ou en cuisine.	BOISSONS	{frais,naturels-immunite}	2000	\N	\N	\N	t	85	{"sel": "0.02 g", "fibres": "1.5 g", "sucres": "10 g", "energie": "72 kcal", "lipides": "0.2 g", "satures": "0 g", "glucides": "18 g", "portionG": 30, "proteines": "0.8 g"}	[{"quantite": "100%", "ingredient": "Pulpe de tamarin"}]	2026-05-22 14:50:37.827	2026-06-03 12:09:18.642
cmph1e8xx000mdxqtj6u3uofe	Vinaigre d'ail fermenté	Vinaigre de canne infusé à l'ail noir fermenté. Antibactérien naturel, régule le cholestérol.	SANTE	{minceur-equilibre,culinaires}	3000	\N	\N	\N	t	75	{"sel": "0.01 g", "fibres": "0 g", "sucres": "0.2 g", "energie": "4 kcal", "lipides": "0 g", "satures": "0 g", "glucides": "0.5 g", "portionG": 15, "proteines": "0.1 g"}	[{"quantite": "80%", "ingredient": "Vinaigre de canne"}, {"quantite": "20%", "ingredient": "Ail noir fermenté"}]	2026-05-22 14:50:37.893	2026-06-03 12:09:18.663
cmph1e8uc000fdxqt1x2oh11d	Couscous de mil artisanal	Couscous traditionnel fait à la main à base de mil local. Pré-cuit et séché. Prêt en 5 minutes.	CEREALES	{cerealiers}	3000	\N	\N	\N	t	90	{"sel": "0 g", "fibres": "4 g", "sucres": "1.5 g", "energie": "290 kcal", "lipides": "3.5 g", "satures": "0.6 g", "glucides": "58 g", "portionG": 80, "proteines": "9 g"}	[{"quantite": "95%", "ingredient": "Mil local"}, {"quantite": "5%", "ingredient": "Farine de mil"}]	2026-05-22 14:50:37.765	2026-06-03 12:09:18.598
cmph1e8sp000edxqt8kabuqur	Sorgho décortiqué bio	Grain sans gluten, riche en antioxydants, fibres et protéines végétales. En bouillie, couscous ou farine.	CEREALES	{cerealiers}	2200	\N	\N	\N	t	150	{"sel": "0 g", "fibres": "3.2 g", "sucres": "1 g", "energie": "172 kcal", "lipides": "1.8 g", "satures": "0.3 g", "glucides": "36 g", "portionG": 50, "proteines": "5.5 g"}	[{"quantite": "100%", "ingredient": "Sorgho blanc décortiqué"}]	2026-05-22 14:50:37.705	2026-06-03 12:09:18.593
cmph1e8ux000gdxqtkjwqj34s	Café baobab bio torréfié	Poudre de baobab torréfié. Vitamine C 6× supérieure à l'orange. Sans caféine, goût acidulé et fruité.	BOISSONS	{naturels-immunite}	4500	\N	\N	\N	t	60	{"sel": "0.01 g", "fibres": "2.8 g", "sucres": "3.5 g", "energie": "22 kcal", "lipides": "0.1 g", "satures": "0 g", "glucides": "5 g", "portionG": 10, "proteines": "0.5 g"}	[{"quantite": "100%", "ingredient": "Pulpe de baobab séchée"}]	2026-05-22 14:50:37.785	2026-06-03 12:09:18.607
cmph1e8vs000idxqtx0gnddvs	Jus de bissap naturel 50cl	Jus d'hibiscus sans sucre ajouté, pressé à froid. Réduit cholestérol et tension artérielle.	BOISSONS	{frais,minceur-equilibre,naturels-immunite}	1500	\N	\N	\N	t	200	{"sel": "0.01 g", "fibres": "0.1 g", "sucres": "4 g", "energie": "18 kcal", "lipides": "0 g", "satures": "0 g", "glucides": "4.5 g", "portionG": 100, "proteines": "0 g"}	[{"quantite": "100%", "ingredient": "Fleurs d'hibiscus"}]	2026-05-22 14:50:37.817	2026-06-03 12:09:18.631
cmph1e8x4000kdxqtsi0kogqk	Eau de coco naturelle 33cl	Eau de coco pure, riche en électrolytes naturels. Isotonique naturelle après le sport.	BOISSONS	{frais,naturels-immunite}	1200	\N	\N	\N	t	300	{"sel": "0.1 g", "fibres": "1.1 g", "sucres": "2.6 g", "energie": "19 kcal", "lipides": "0.2 g", "satures": "0.2 g", "glucides": "3.7 g", "portionG": 100, "proteines": "0.2 g"}	[{"quantite": "100%", "ingredient": "Eau de coco fraîche"}]	2026-05-22 14:50:37.865	2026-06-03 12:09:18.65
cmph1e8yg000odxqtfewv645c	Poudre de moringa bio 100g	"Arbre miracle" : 9× plus de protéines que le yaourt, 25× plus de fer que les épinards. À ajouter aux smoothies.	SANTE	{minceur-equilibre,naturels-immunite}	4000	\N	\N	\N	t	90	{"sel": "0.03 g", "fibres": "1 g", "sucres": "0.5 g", "energie": "18 kcal", "lipides": "0.4 g", "satures": "0 g", "glucides": "1.5 g", "portionG": 5, "proteines": "2 g", "aminoAcides": [{"nom": "Isoleucine", "pct": 88, "valeur": "0.3 g"}, {"nom": "Leucine", "pct": 75, "valeur": "0.5 g"}, {"nom": "Lysine", "pct": 65, "valeur": "0.3 g"}, {"nom": "Méthionine", "pct": 40, "valeur": "0.1 g"}, {"nom": "Thréonine", "pct": 55, "valeur": "0.2 g"}, {"nom": "Valine", "pct": 70, "valeur": "0.4 g"}]}	[{"quantite": "100%", "ingredient": "Feuilles de moringa séchées"}]	2026-05-22 14:50:37.912	2026-06-03 12:09:18.684
cmph1e8ym000pdxqt02hv78e2	Vinaigrette légère citron-gingembre	Vinaigrette artisanale faible en calories : citron, gingembre, moutarde, vinaigre de cidre. Flacon 250ml.	SANTE	{minceur-equilibre,culinaires}	2500	\N	\N	\N	t	55	{"sel": "0.2 g", "fibres": "0 g", "sucres": "0.8 g", "energie": "22 kcal", "lipides": "2 g", "satures": "0.3 g", "glucides": "1 g", "portionG": 15, "proteines": "0.1 g"}	[{"quantite": "35%", "ingredient": "Jus de citron"}, {"quantite": "30%", "ingredient": "Vinaigre de cidre"}, {"quantite": "15%", "ingredient": "Gingembre frais"}, {"quantite": "15%", "ingredient": "Huile d'olive"}, {"quantite": "5%", "ingredient": "Moutarde"}]	2026-05-22 14:50:37.918	2026-06-03 12:09:18.69
cmph1e8yx000qdxqtbys2e04x	Yaourt nature artisanal 500g	Yaourt fermenté artisanalement au lait local. Probiotiques vivants, sans conservateurs.	FRAIS	{frais}	1500	\N	\N	\N	t	60	{"sel": "0.15 g", "fibres": "0 g", "sucres": "7 g", "energie": "75 kcal", "lipides": "2.5 g", "satures": "1.5 g", "glucides": "8 g", "portionG": 125, "proteines": "5 g"}	[{"quantite": "98%", "ingredient": "Lait entier local"}, {"quantite": "2%", "ingredient": "Ferments lactiques"}]	2026-05-22 14:50:37.929	2026-06-03 12:09:18.701
cmph1e8z5000rdxqtyks8cg8s	Salade de fruits tropicaux de saison	Fruits tropicaux découpés frais : mangue, papaye, ananas, banane. Préparé le matin, livré le jour même.	FRAIS	{frais,minceur-equilibre}	1200	\N	\N	\N	t	40	{"sel": "0 g", "fibres": "2.5 g", "sucres": "18 g", "energie": "85 kcal", "lipides": "0.3 g", "satures": "0 g", "glucides": "20 g", "portionG": 150, "proteines": "1 g"}	[{"quantite": "30%", "ingredient": "Mangue"}, {"quantite": "25%", "ingredient": "Papaye"}, {"quantite": "25%", "ingredient": "Ananas"}, {"quantite": "20%", "ingredient": "Banane"}]	2026-05-22 14:50:37.937	2026-06-03 12:09:18.713
cmph1e8zm000tdxqt6sgk759l	Épices du Sahel — mélange signature	Mélange exclusif de 7 épices : cumin, coriandre, gingembre, poivre, cardamome, piment, fenugrec. Pot 80g.	EPICES	{culinaires}	2000	\N	\N	\N	t	200	{"sel": "0.01 g", "fibres": "0.5 g", "sucres": "0.1 g", "energie": "8 kcal", "lipides": "0.3 g", "satures": "0 g", "glucides": "1.3 g", "portionG": 3, "proteines": "0.3 g"}	[{"quantite": "20%", "ingredient": "Cumin"}, {"quantite": "20%", "ingredient": "Coriandre"}, {"quantite": "15%", "ingredient": "Gingembre"}, {"quantite": "15%", "ingredient": "Poivre noir"}, {"quantite": "10%", "ingredient": "Cardamome"}, {"quantite": "10%", "ingredient": "Piment"}, {"quantite": "10%", "ingredient": "Fenugrec"}]	2026-05-22 14:50:37.955	2026-06-03 12:09:18.728
cmph1e8zt000udxqt3dz0lmhr	Piment de Kayès séché 50g	Piment local à saveur fruitée et chaleur douce-intense. Séché au soleil, broyé grossièrement.	EPICES	{culinaires}	1200	\N	\N	\N	t	180	{"sel": "0 g", "fibres": "0.4 g", "sucres": "0.5 g", "energie": "6 kcal", "lipides": "0.1 g", "satures": "0 g", "glucides": "1 g", "portionG": 2, "proteines": "0.2 g"}	[{"quantite": "100%", "ingredient": "Piment de Kayès séché"}]	2026-05-22 14:50:37.962	2026-06-03 12:09:18.734
cmph1e902000vdxqt67ujrwoj	Curcuma frais râpé 100g	Racines de curcuma fraîches cultivées au Burkina, conditionnées râpées. Anti-inflammatoire naturel.	EPICES	{culinaires,naturels-immunite}	1800	\N	\N	\N	f	70	{"sel": "0 g", "fibres": "0.5 g", "sucres": "0.3 g", "energie": "16 kcal", "lipides": "0.2 g", "satures": "0 g", "glucides": "3 g", "portionG": 5, "proteines": "0.4 g"}	[{"quantite": "100%", "ingredient": "Racine de curcuma fraîche"}]	2026-05-22 14:50:37.97	2026-06-03 12:13:26.658
cmph1e8zd000sdxqthjuov7p0	Fromage de vache local 200g	Fromage frais artisanal de Banfora. Fabrication traditionnelle. Riche en protéines et calcium.	FRAIS	{frais}	2200	\N	\N	\N	t	25	{"sel": "0.3 g", "fibres": "0 g", "sucres": "0.3 g", "energie": "72 kcal", "lipides": "5.5 g", "satures": "3.5 g", "glucides": "0.3 g", "portionG": 30, "proteines": "5 g"}	[{"quantite": "98%", "ingredient": "Lait de vache local"}, {"quantite": "2%", "ingredient": "Présure naturelle"}]	2026-05-22 14:50:37.946	2026-06-03 12:09:18.719
cmph1e8sd000cdxqthlo3sb73	Fonio bio du Burkina	Céréale ancestrale sans gluten, riche en fer, zinc et acides aminés essentiels. Idéal régime minceur et diabétiques.	CEREALES	{cerealiers,minceur-equilibre}	3500	\N	\N	\N	t	100	{"sel": "0 g", "fibres": "1.2 g", "sucres": "0.5 g", "energie": "118 kcal", "lipides": "0.5 g", "satures": "0.1 g", "glucides": "24 g", "portionG": 30, "proteines": "4 g", "aminoAcides": [{"nom": "Méthionine", "pct": 72, "valeur": "1.8 g"}, {"nom": "Cystéine", "pct": 56, "valeur": "1.4 g"}, {"nom": "Leucine", "pct": 36, "valeur": "0.9 g"}, {"nom": "Lysine", "pct": 28, "valeur": "0.7 g"}, {"nom": "Valine", "pct": 24, "valeur": "0.6 g"}]}	[{"quantite": "100%", "ingredient": "Fonio décortiqué"}]	2026-05-22 14:50:37.694	2026-06-03 12:09:18.557
\.


--
-- Data for Name: ProfilNutritionnel; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."ProfilNutritionnel" (id, "userId", profil, objectif, pathologie, "tempsCuisine", taille, "createdAt", "updatedAt", "pathologiesCibles") FROM stdin;
cmph1e9ou0037dxqty9qzw8t8	cmph1e9ou0036dxqt2y574co4	MINCEUR	Perdre 8 kg après accouchement	\N	moins de 30 min	162	2026-05-22 14:50:38.862	2026-05-23 10:14:58.051	{TOUS}
cmph1e9pf003adxqtao3y36vk	cmph1e9pf0039dxqtnrgge4q6	SANTE	Contrôler mon diabète de type 2	Diabète type 2, hypertension légère	plus d'1h	178	2026-05-22 14:50:38.883	2026-05-23 10:14:58.055	{DIABETE,HYPERTENSION}
cmph1e9pp003ddxqtls4v4d33	cmph1e9pp003cdxqt9q5zsw1g	RE_EQUILIBRAGE	Manger sainement et reprendre de l'énergie	\N	30 à 60 min	168	2026-05-22 14:50:38.893	2026-05-23 10:14:58.068	{TOUS}
cmph1e9q3003gdxqte91wl0gm	cmph1e9q3003fdxqt0ji8nvta	PRATICITE	Gagner du temps sur les repas	\N	moins de 15 min	182	2026-05-22 14:50:38.907	2026-05-23 10:14:58.071	{TOUS}
cmph1e9qd003jdxqtbhqumu08	cmph1e9qd003idxqtjm4wiv6t	MOTIVATION	Rester discipliné et tenir sur la durée	\N	30 à 60 min	175	2026-05-22 14:50:38.917	2026-05-23 10:14:58.074	{TOUS}
cmph1e9qo003mdxqtx93g027n	cmph1e9qo003ldxqtv144jd8w	APPRENTISSAGE	Apprendre à cuisiner équilibré	\N	plus d'1h	165	2026-05-22 14:50:38.928	2026-05-23 10:14:58.08	{TOUS}
cmph1e9r2003pdxqtd3mh44li	cmph1e9r2003odxqtbvx277nb	MAINTIEN	Stabiliser mon poids après détox	\N	30 à 60 min	180	2026-05-22 14:50:38.943	2026-05-23 10:14:58.087	{TOUS}
cmph1e9rb003sdxqtr94e2q99	cmph1e9rb003rdxqt8icopbhq	MINCEUR	Perdre 5 kg avant mon mariage	\N	moins de 30 min	160	2026-05-22 14:50:38.951	2026-05-23 10:14:58.09	{TOUS}
cmph1e9rr003vdxqto67stkco	cmph1e9rp003udxqtobyjv46r	RE_EQUILIBRAGE	Rééquilibrer mon alimentation après excès	Cholestérol élevé	30 à 60 min	173	2026-05-22 14:50:38.965	2026-05-23 10:14:58.094	{CHOLESTEROL}
cmpwpr07t000424sqev3g3tnc	cmph1e8qb0006dxqtpzx1sefm	MINCEUR	["Maintenir mon poids"]	\N	presque pas	180	2026-06-02 14:08:56.537	2026-06-04 16:15:38.586	{TOUS}
\.


--
-- Data for Name: Programme; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."Programme" (id, slug, nom, tagline, description, icon, couleur, "couleurFond", badge, "consultationRequise", actif, "createdAt", "updatedAt") FROM stdin;
cmph1e9220018dxqtp0l09nvm	maintien	Pack Maintien	Stabilisez vos acquis	Pour celles et ceux qui ont atteint leur objectif et veulent conserver leurs résultats tout en mangeant équilibré.	🎯	#1f3817	#f0f7ed	\N	f	t	2026-05-22 14:50:38.042	2026-06-03 12:09:18.779
cmph1e96x001zdxqtd1n1n2o7	detox	Challenge Détox	Purifiez votre corps	Un challenge pour éliminer les toxines, réduire les inflammations et retrouver de l'énergie avec des recettes simples à base de produits locaux.	🌿	#ff6b4a	#fff5f0	\N	t	t	2026-05-22 14:50:38.217	2026-06-03 12:09:18.95
cmph1e9990028dxqta6zz0dyo	sante	Pack Santé	Équilibre & vitalité	Un programme supervisé pour les personnes avec des pathologies spécifiques (diabète, hypertension). Consultation nutritionnelle obligatoire avant souscription.	❤️	#437032	#eef6ea	Consultation requise	t	t	2026-05-22 14:50:38.302	2026-06-03 12:09:19.048
\.


--
-- Data for Name: ProgrammeFormule; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."ProgrammeFormule" (id, "programmeId", nom, description, duree, prix, "repasInclus", "categoriesRepas", "typeLivraison", "lienWhatsapp", ordre, actif, "createdAt", "updatedAt", "pathologiesActives", "pathologiesCibles") FROM stdin;
cmph1e92r001cdxqtdwah1pb4	cmph1e9220018dxqtp0l09nvm	Petit Déjeuner	\N	7	28000	\N	{PETIT_DEJEUNER}	\N	\N	5	t	2026-05-22 14:50:38.067	2026-06-03 12:09:18.831	f	{}
cmph1e94d001wdxqtyf8v5jh6	cmph1e9220018dxqtp0l09nvm	Déjeuner	\N	7	31500	\N	{DEJEUNER}	\N	\N	6	t	2026-05-22 14:50:38.125	2026-06-03 12:09:18.842	f	{}
cmph1e99k002cdxqtzi89sr0d	cmph1e9990028dxqta6zz0dyo	Déjeuner + Dîner	\N	21	160000	42	{DEJEUNER,DINER}	\N	\N	1	t	2026-05-22 14:50:38.312	2026-06-03 12:09:19.068	f	{}
cmph1e99v002idxqtixs5epw7	cmph1e9990028dxqta6zz0dyo	Déjeuner	\N	30	142000	60	{DEJEUNER}	\N	\N	8	t	2026-05-22 14:50:38.323	2026-06-03 12:09:19.108	f	{}
cmph1e9a8002mdxqtxw5pka85	cmph1e9990028dxqta6zz0dyo	Dîner	\N	30	120000	90	{DINER}	\N	\N	9	t	2026-05-22 14:50:38.335	2026-06-03 12:09:19.112	f	{}
cmph1e949001udxqt8kbqtda0	cmph1e9220018dxqtp0l09nvm	Petit Déjeuner	\N	21	80000	\N	{PETIT_DEJEUNER}	\N	\N	0	t	2026-05-22 14:50:38.122	2026-06-03 12:09:18.793	f	{}
cmph1e94i001ydxqt154vl2rm	cmph1e9220018dxqtp0l09nvm	Dîner	\N	7	28000	42	{DINER}	\N	\N	7	t	2026-05-22 14:50:38.131	2026-06-03 12:09:18.848	f	{}
cmph1e93d001kdxqt93zk81a8	cmph1e9220018dxqtp0l09nvm	Salade Complète	\N	7	31500	42	{DEJEUNER}	\N	\N	8	t	2026-05-22 14:50:38.09	2026-06-03 12:09:18.852	f	{}
cmph1e941001sdxqtl32ttnxl	cmph1e9220018dxqtp0l09nvm	Petit Déjeuner	\N	5	20000	63	{PETIT_DEJEUNER}	\N	\N	9	t	2026-05-22 14:50:38.114	2026-06-03 12:09:18.856	f	{}
cmph1e92u001edxqt2iz7a8eu	cmph1e9220018dxqtp0l09nvm	Salade Complète	\N	5	22500	\N	{DEJEUNER}	\N	\N	12	t	2026-05-22 14:50:38.07	2026-06-03 12:09:18.878	f	{}
cmph1e92z001gdxqtjoak9kyq	cmph1e9220018dxqtp0l09nvm	Déjeuner	\N	21	90000	42	{DEJEUNER}	\N	\N	1	t	2026-05-22 14:50:38.075	2026-06-03 12:09:18.802	f	{}
cmph1e9770023dxqtnsuhv8ln	cmph1e96x001zdxqtd1n1n2o7	Cuisiner soi-même	Cuisiner sainement avec des recettes faciles à reproduire.	21	40000	63	{}	AUTONOME	\N	0	t	2026-05-22 14:50:38.227	2026-06-03 12:09:18.957	f	{}
cmph1e9ag002odxqtr7luvx6k	cmph1e9990028dxqta6zz0dyo	Petit Déjeuner	\N	21	84000	63	{PETIT_DEJEUNER}	\N	\N	2	t	2026-05-22 14:50:38.344	2026-06-03 12:09:19.074	f	{}
cmph1e9aj002qdxqt1ekr6mw8	cmph1e9990028dxqta6zz0dyo	Déjeuner	\N	21	95000	42	{DEJEUNER}	\N	\N	3	t	2026-05-22 14:50:38.347	2026-06-03 12:09:19.078	f	{}
cmph1e99f002adxqtvh7rgbxv	cmph1e9990028dxqta6zz0dyo	Dîner	\N	21	84000	90	{DINER}	\N	\N	4	t	2026-05-22 14:50:38.307	2026-06-03 12:09:19.082	f	{}
cmph1e9an002sdxqt5kc5xeyy	cmph1e9990028dxqta6zz0dyo	Petit Déjeuner + Déjeuner + Dîner	\N	30	330000	90	{PETIT_DEJEUNER,DEJEUNER,DINER}	\N	\N	5	t	2026-05-22 14:50:38.351	2026-06-03 12:09:19.086	f	{}
cmph1e93t001qdxqty5xup0fk	cmph1e9220018dxqtp0l09nvm	Dîner	\N	21	80000	63	{DINER}	\N	\N	2	t	2026-05-22 14:50:38.106	2026-06-03 12:09:18.807	f	{}
cmph1e93j001mdxqt9610fl6t	cmph1e9220018dxqtp0l09nvm	Déjeuner + Dîner	\N	21	170000	42	{DEJEUNER,DINER}	\N	\N	3	t	2026-05-22 14:50:38.095	2026-06-03 12:09:18.81	f	{}
cmph1e92h001adxqtq98dt80o	cmph1e9220018dxqtp0l09nvm	Petit Déjeuner + Déjeuner + Dîner	\N	21	250000	63	{PETIT_DEJEUNER,DEJEUNER,DINER}	\N	\N	4	t	2026-05-22 14:50:38.058	2026-06-03 12:09:18.822	f	{}
cmph1e939001idxqtod653edd	cmph1e9220018dxqtp0l09nvm	Déjeuner	\N	5	22500	63	{DEJEUNER}	\N	\N	10	t	2026-05-22 14:50:38.085	2026-06-03 12:09:18.861	f	{}
cmph1e93p001odxqtay7jxswd	cmph1e9220018dxqtp0l09nvm	Dîner	\N	5	20000	42	{DINER}	\N	\N	11	t	2026-05-22 14:50:38.101	2026-06-03 12:09:18.871	f	{}
cmph1e97b0025dxqtsgq2uwvn	cmph1e96x001zdxqtd1n1n2o7	Livraison Petit Déjeuner + Déjeuner	Cuisiner sainement avec des recettes faciles à reproduire.	21	110000	63	{PETIT_DEJEUNER,DEJEUNER}	LIVRAISON	\N	1	t	2026-05-22 14:50:38.231	2026-06-03 12:09:18.967	f	{}
cmph1e97k0027dxqtoatbqnxi	cmph1e96x001zdxqtd1n1n2o7	Livraison Déjeuner + Dîner	Cuisiner sainement avec des recettes faciles à reproduire.	21	110000	63	{DEJEUNER,DINER}	LIVRAISON	\N	2	t	2026-05-22 14:50:38.24	2026-06-03 12:09:18.979	t	{DIABETE,HYPERTENSION}
cmph1e9730021dxqtmx1s3wnq	cmph1e96x001zdxqtd1n1n2o7	Livraison Petit Déjeuner + Déjeuner + Dîner	Cuisiner sainement avec des recettes faciles à reproduire.	21	155000	63	{PETIT_DEJEUNER,DEJEUNER,DINER}	LIVRAISON	\N	3	t	2026-05-22 14:50:38.223	2026-06-03 12:09:18.985	f	{}
cmph1e99n002edxqtqdhjvaxt	cmph1e9990028dxqta6zz0dyo	Petit Déjeuner + Déjeuner + Dîner	\N	21	230000	63	{PETIT_DEJEUNER,DEJEUNER,DINER}	\N	\N	0	t	2026-05-22 14:50:38.315	2026-06-03 12:09:19.061	f	{}
cmph1e9a1002kdxqtcwjp60px	cmph1e9990028dxqta6zz0dyo	Déjeuner + Dîner	\N	30	230000	60	{DEJEUNER,DINER}	\N	\N	6	t	2026-05-22 14:50:38.329	2026-06-03 12:09:19.096	f	{}
cmph1e99s002gdxqt2oyy2dz4	cmph1e9990028dxqta6zz0dyo	Petit Déjeuner	\N	30	120000	63	{PETIT_DEJEUNER}	\N	\N	7	t	2026-05-22 14:50:38.32	2026-06-03 12:09:19.104	f	{}
\.


--
-- Data for Name: ProgrammeImage; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."ProgrammeImage" (id, "programmeId", url, leg, ordre, "createdAt") FROM stdin;
img-maintien-hero	cmph1e9220018dxqtp0l09nvm	https://images.unsplash.com/photo-1498837167922-d075dd25d352?auto=format&fit=crop&w=1200&q=80	hero	0	2026-05-22 14:50:38.205
img-maintien-card	cmph1e9220018dxqtp0l09nvm	https://images.unsplash.com/photo-1490645935967-10de6ba17061?auto=format&fit=crop&w=600&q=80	card	1	2026-05-22 14:50:38.213
img-detox-hero	cmph1e96x001zdxqtd1n1n2o7	https://images.unsplash.com/photo-1498837167922-d075dd25d352?auto=format&fit=crop&w=1200&q=80	hero	0	2026-05-22 14:50:38.294
img-detox-card	cmph1e96x001zdxqtd1n1n2o7	https://images.unsplash.com/photo-1490645935967-10de6ba17061?auto=format&fit=crop&w=600&q=80	card	1	2026-05-22 14:50:38.298
img-sante-hero	cmph1e9990028dxqta6zz0dyo	https://images.unsplash.com/photo-1498837167922-d075dd25d352?auto=format&fit=crop&w=1200&q=80	hero	0	2026-05-22 14:50:38.405
img-sante-card	cmph1e9990028dxqta6zz0dyo	https://images.unsplash.com/photo-1490645935967-10de6ba17061?auto=format&fit=crop&w=600&q=80	card	1	2026-05-22 14:50:38.412
\.


--
-- Data for Name: ProgrammeMessage; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."ProgrammeMessage" (id, "programmeId", declencheur, canal, sujet, corps, "createdAt") FROM stdin;
msg-maintien-SOUSCRIPTION-EMAIL	cmph1e9220018dxqtp0l09nvm	SOUSCRIPTION	EMAIL	Confirmation — Pack Maintien	Bonjour,\n\nVotre souscription au Pack Maintien a bien été prise en compte.\n\nÉquipe Miam Diet	2026-05-22 14:50:38.137
msg-maintien-SOUSCRIPTION-WHATSAPP	cmph1e9220018dxqtp0l09nvm	SOUSCRIPTION	WHATSAPP	\N	✅ Souscription confirmée au Pack Maintien Miam Diet ! Vous recevrez bientôt vos premiers repas.	2026-05-22 14:50:38.146
msg-maintien-EXPIRATION-EMAIL	cmph1e9220018dxqtp0l09nvm	EXPIRATION	EMAIL	Votre Pack Maintien arrive à expiration	Bonjour,\n\nVotre programme arrive bientôt à terme. Renouvelez dès maintenant pour continuer vos progrès.\n\nÉquipe Miam Diet	2026-05-22 14:50:38.152
msg-maintien-EXPIRATION-WHATSAPP	cmph1e9220018dxqtp0l09nvm	EXPIRATION	WHATSAPP	\N	⏳ Votre Pack Maintien se termine bientôt. Souhaitez-vous le renouveler ?	2026-05-22 14:50:38.158
msg-maintien-RENOUVELLEMENT-EMAIL	cmph1e9220018dxqtp0l09nvm	RENOUVELLEMENT	EMAIL	Renouvellement — Pack Maintien	Bonjour,\n\nVotre abonnement au Pack Maintien a été renouvelé avec succès.\n\nÉquipe Miam Diet	2026-05-22 14:50:38.163
msg-maintien-RENOUVELLEMENT-WHATSAPP	cmph1e9220018dxqtp0l09nvm	RENOUVELLEMENT	WHATSAPP	\N	🔄 Bonne nouvelle ! Votre Pack Maintien a été renouvelé automatiquement.	2026-05-22 14:50:38.166
msg-detox-RENOUVELLEMENT-EMAIL	cmph1e96x001zdxqtd1n1n2o7	RENOUVELLEMENT	EMAIL	Renouvellement — Challenge Détox	Bonjour,\n\nVotre abonnement au Challenge Détox a été renouvelé avec succès.\n\nÉquipe Miam Diet	2026-05-22 14:50:38.265
msg-detox-RENOUVELLEMENT-WHATSAPP	cmph1e96x001zdxqtd1n1n2o7	RENOUVELLEMENT	WHATSAPP	\N	🔄 Bonne nouvelle ! Votre Challenge Détox a été renouvelé automatiquement.	2026-05-22 14:50:38.271
msg-sante-SOUSCRIPTION-EMAIL	cmph1e9990028dxqta6zz0dyo	SOUSCRIPTION	EMAIL	Confirmation — Pack Santé	Bonjour,\n\nVotre souscription au Pack Santé a bien été prise en compte.\n\nÉquipe Miam Diet	2026-05-22 14:50:38.356
msg-sante-SOUSCRIPTION-WHATSAPP	cmph1e9990028dxqta6zz0dyo	SOUSCRIPTION	WHATSAPP	\N	✅ Souscription confirmée au Pack Santé Miam Diet ! Vous recevrez bientôt vos premiers repas.	2026-05-22 14:50:38.363
msg-sante-EXPIRATION-EMAIL	cmph1e9990028dxqta6zz0dyo	EXPIRATION	EMAIL	Votre Pack Santé arrive à expiration	Bonjour,\n\nVotre programme arrive bientôt à terme. Renouvelez dès maintenant pour continuer vos progrès.\n\nÉquipe Miam Diet	2026-05-22 14:50:38.367
msg-sante-EXPIRATION-WHATSAPP	cmph1e9990028dxqta6zz0dyo	EXPIRATION	WHATSAPP	\N	⏳ Votre Pack Santé se termine bientôt. Souhaitez-vous le renouveler ?	2026-05-22 14:50:38.372
msg-sante-RENOUVELLEMENT-EMAIL	cmph1e9990028dxqta6zz0dyo	RENOUVELLEMENT	EMAIL	Renouvellement — Pack Santé	Bonjour,\n\nVotre abonnement au Pack Santé a été renouvelé avec succès.\n\nÉquipe Miam Diet	2026-05-22 14:50:38.377
msg-sante-RENOUVELLEMENT-WHATSAPP	cmph1e9990028dxqta6zz0dyo	RENOUVELLEMENT	WHATSAPP	\N	🔄 Bonne nouvelle ! Votre Pack Santé a été renouvelé automatiquement.	2026-05-22 14:50:38.383
msg-detox-SOUSCRIPTION-EMAIL	cmph1e96x001zdxqtd1n1n2o7	SOUSCRIPTION	EMAIL	Confirmation — Challenge Détox	Bonjour,\n\nVotre souscription au Challenge Détox a bien été prise en compte.\n\nÉquipe Miam Diet	2026-05-22 14:50:38.245
msg-detox-SOUSCRIPTION-WHATSAPP	cmph1e96x001zdxqtd1n1n2o7	SOUSCRIPTION	WHATSAPP	\N	✅ Souscription confirmée au Challenge Détox Miam Diet ! Vous recevrez bientôt vos premiers repas.	2026-05-22 14:50:38.25
msg-detox-EXPIRATION-EMAIL	cmph1e96x001zdxqtd1n1n2o7	EXPIRATION	EMAIL	Votre Challenge Détox arrive à expiration	Bonjour,\n\nVotre programme arrive bientôt à terme. Renouvelez dès maintenant pour continuer vos progrès.\n\nÉquipe Miam Diet	2026-05-22 14:50:38.256
msg-detox-EXPIRATION-WHATSAPP	cmph1e96x001zdxqtd1n1n2o7	EXPIRATION	WHATSAPP	\N	⏳ Votre Challenge Détox se termine bientôt. Souhaitez-vous le renouveler ?	2026-05-22 14:50:38.261
\.


--
-- Data for Name: ProgrammeRappel; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."ProgrammeRappel" (id, "programmeId", declencheur, canal, "messageId", "createdAt") FROM stdin;
rappel-maintien-J-7-WHATSAPP	cmph1e9220018dxqtp0l09nvm	J-7	WHATSAPP	\N	2026-05-22 14:50:38.17
rappel-maintien-J-7-EMAIL	cmph1e9220018dxqtp0l09nvm	J-7	EMAIL	\N	2026-05-22 14:50:38.178
rappel-maintien-J-3-WHATSAPP	cmph1e9220018dxqtp0l09nvm	J-3	WHATSAPP	\N	2026-05-22 14:50:38.184
rappel-maintien-J-1-WHATSAPP	cmph1e9220018dxqtp0l09nvm	J-1	WHATSAPP	\N	2026-05-22 14:50:38.197
rappel-detox-J-7-WHATSAPP	cmph1e96x001zdxqtd1n1n2o7	J-7	WHATSAPP	\N	2026-05-22 14:50:38.277
rappel-detox-J-7-EMAIL	cmph1e96x001zdxqtd1n1n2o7	J-7	EMAIL	\N	2026-05-22 14:50:38.282
rappel-detox-J-3-WHATSAPP	cmph1e96x001zdxqtd1n1n2o7	J-3	WHATSAPP	\N	2026-05-22 14:50:38.286
rappel-detox-J-1-WHATSAPP	cmph1e96x001zdxqtd1n1n2o7	J-1	WHATSAPP	\N	2026-05-22 14:50:38.289
rappel-sante-J-7-WHATSAPP	cmph1e9990028dxqta6zz0dyo	J-7	WHATSAPP	\N	2026-05-22 14:50:38.387
rappel-sante-J-7-EMAIL	cmph1e9990028dxqta6zz0dyo	J-7	EMAIL	\N	2026-05-22 14:50:38.391
rappel-sante-J-3-WHATSAPP	cmph1e9990028dxqta6zz0dyo	J-3	WHATSAPP	\N	2026-05-22 14:50:38.395
rappel-sante-J-1-WHATSAPP	cmph1e9990028dxqta6zz0dyo	J-1	WHATSAPP	\N	2026-05-22 14:50:38.402
\.


--
-- Data for Name: PushSubscription; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."PushSubscription" (id, "userId", endpoint, p256dh, auth, "userAgent", "createdAt", "updatedAt") FROM stdin;
\.


--
-- Data for Name: Recette; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."Recette" (id, slug, titre, "sousTitre", intro, image, emoji, "couleurFond", "typeRepas", cuisine, portions, "tempsPrepa", "tempsCuisson", "totalTemps", difficulte, "coutEstime", "miamScore", etapes, "astuceChef", "auteurId", "valideParId", statut, "publieLe", "isFeatured", vues, tags, "createdAt", "updatedAt") FROM stdin;
cmph1e9co002tdxqt5kl41qn7	bouillie-fonio-lait	Bouillie de fonio au lait	Petit-déjeuner énergétique	Une bouillie onctueuse au fonio, parfaite pour bien démarrer la journée.	https://images.unsplash.com/photo-1579954115560-575971439903?auto=format&fit=crop&q=80&w=800	🥣	#fff0c9	PETIT_DEJ	Burkinabè	2	10	15	\N	1	\N	A	[{"n": 1, "title": "Rincer le fonio", "description": "Rincer abondamment à l'eau froide dans une passoire fine."}, {"n": 2, "title": "Cuire le fonio", "description": "Verser le fonio dans 2x son volume d'eau bouillante. Cuire 10 min à feu doux."}, {"n": 3, "title": "Ajouter le lait", "description": "Incorporer le lait chaud, remuer jusqu'à consistance crémeuse."}, {"n": 4, "title": "Servir", "description": "Verser dans des bols, ajouter une cuillère de miel."}]	Ajoutez une pincée de cannelle pour plus de saveur.	\N	\N	PUBLISHED	\N	t	0	{cerealiers,minceur-equilibre}	2026-05-22 14:50:38.425	2026-05-22 14:50:38.425
cmph1e9cx002udxqtvg72daxd	salade-fonio-legumes	Salade de fonio aux légumes verts	Déjeuner léger & équilibré	Une salade complète et rafraîchissante, riche en fibres et en protéines.	https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&q=80&w=800	🥗	#e8f5e9	DEJEUNER	Burkinabè	2	15	10	\N	2	\N	A	[{"n": 1, "title": "Cuire le fonio", "description": "Cuire le fonio dans de l'eau salée 8 min. Égoutter et laisser refroidir."}, {"n": 2, "title": "Préparer les légumes", "description": "Couper concombre, tomates cerise, oignon rouge en petits dés."}, {"n": 3, "title": "Assaisonner", "description": "Mélanger jus de citron, huile d'olive, sel, poivre."}, {"n": 4, "title": "Assembler", "description": "Mélanger le fonio refroidi avec les légumes et la vinaigrette."}]	Ajoutez des dés de mangue verte pour une touche sucrée-acidulée.	\N	\N	PUBLISHED	\N	t	0	{cerealiers,minceur-equilibre,frais}	2026-05-22 14:50:38.433	2026-05-22 14:50:38.433
cmph1e9d7002vdxqt3wajfph2	soupe-moringa	Soupe de moringa et légumes	Dîner détox & vitaminé	Une soupe légère et nutritive riche en fer et en vitamines.	https://images.unsplash.com/photo-1547592166-23ac45744acd?auto=format&fit=crop&q=80&w=800	🍜	#e0f2f1	DINER	Burkinabè	4	10	25	\N	1	\N	A	[{"n": 1, "title": "Faire revenir les oignons", "description": "Faire revenir l'oignon émincé dans un peu d'huile."}, {"n": 2, "title": "Ajouter les légumes", "description": "Ajouter carottes, courgettes et pommes de terre coupées en dés."}, {"n": 3, "title": "Cuire le bouillon", "description": "Couvrir d'eau, ajouter le bouillon cube, cuire 20 min."}, {"n": 4, "title": "Ajouter le moringa", "description": "Hors du feu, ajouter la poudre de moringa et mélanger."}]	Ajoutez la poudre de moringa en fin de cuisson pour préserver ses nutriments.	\N	\N	PUBLISHED	\N	t	0	{naturels-immunite,minceur-equilibre}	2026-05-22 14:50:38.443	2026-05-22 14:50:38.443
cmph1e9dj002wdxqt5z4sx6sr	poisson-braise-herbes	Poisson braisé aux herbes du Sahel	Dîner protéiné & savoureux	Un poisson entier mariné aux herbes fraîches, grillé à la perfection.	https://images.unsplash.com/photo-1519708227418-c8fd9a32b7a2?auto=format&fit=crop&q=80&w=800	🐟	#fff3e0	DINER	Burkinabè	2	20	30	\N	3	\N	A	[{"n": 1, "title": "Préparer la marinade", "description": "Mixer persil, coriandre, ail, gingembre, jus de citron."}, {"n": 2, "title": "Mariner le poisson", "description": "Badigeonner le poisson de marinade, laisser reposer."}, {"n": 3, "title": "Griller", "description": "Griller le poisson au four ou au barbecue 15 min de chaque côté."}, {"n": 4, "title": "Servir", "description": "Accompagner de riz ou de légumes vapeur."}]	Marinez au moins 2h pour que les saveurs pénètrent bien la chair.	\N	\N	PUBLISHED	\N	f	0	{frais,culinaires}	2026-05-22 14:50:38.455	2026-05-22 14:50:38.455
cmph1e9dq002xdxqtjsjnl4j9	jus-bissap-gingembre	Jus de bissap au gingembre	Boisson rafraîchissante	Le bissap, riche en antioxydants, relevé d'une touche de gingembre frais.	https://images.unsplash.com/photo-1544145945-f90425340c7e?auto=format&fit=crop&q=80&w=800	🍹	#fce4ec	BOISSON	Burkinabè	6	10	20	\N	1	\N	A	[{"n": 1, "title": "Infuser le bissap", "description": "Faire bouillir les fleurs de bissap dans 1L d'eau 15 min."}, {"n": 2, "title": "Ajouter le gingembre", "description": "Râper le gingembre, l'ajouter à l'infusion chaude."}, {"n": 3, "title": "Sucrer et filtrer", "description": "Ajouter le sucre de canne, filtrer. Laisser refroidir."}, {"n": 4, "title": "Servir frais", "description": "Verser sur des glaçons, décorer de menthe."}]	Filtrez à travers un linge fin pour un jus bien clair.	\N	\N	PUBLISHED	\N	f	0	{naturels-immunite,minceur-equilibre,frais}	2026-05-22 14:50:38.463	2026-05-22 14:50:38.463
cmph1e9dy002ydxqth37hmypd	omelette-epices	Omelette aux épices du Sahel	Petit-déjeuner rapide & protéiné	Une omelette moelleuse aux épices locales, prête en 10 minutes.	https://images.unsplash.com/photo-1525351484163-7529414344d8?auto=format&fit=crop&q=80&w=800	🍳	#fff8e1	PETIT_DEJ	Burkinabè	1	5	8	\N	1	\N	A	[{"n": 1, "title": "Battre les œufs", "description": "Battre 3 œufs avec sel, poivre, cumin et coriandre."}, {"n": 2, "title": "Cuire l'omelette", "description": "Verser dans une poêle chaude huilée. Cuire 3-4 min de chaque côté."}, {"n": 3, "title": "Servir", "description": "Accompagner de pain de mil ou de fonio."}]	N'oubliez pas le piment en poudre pour une touche locale.	\N	\N	PUBLISHED	\N	f	0	{culinaires,frais}	2026-05-22 14:50:38.471	2026-05-22 14:50:38.471
cmph1e9e7002zdxqtqvq059e5	yaourt-miel-fruits	Yaourt au miel et fruits tropicaux	Petit-déjeuner gourmand & sain	Un yaourt artisanal nappé de miel du Burkina et de fruits frais.	https://images.unsplash.com/photo-1488477181946-6428a0291777?auto=format&fit=crop&q=80&w=800	🥛	#e8f5e9	PETIT_DEJ	Burkinabè	1	5	0	\N	1	\N	A	[{"n": 1, "title": "Préparer les fruits", "description": "Couper la mangue, la papaye et la banane en dés."}, {"n": 2, "title": "Monter le yaourt", "description": "Verser le yaourt dans un bol."}, {"n": 3, "title": "Ajouter les toppings", "description": "Disposer les fruits, arroser de miel."}]	Utilisez du miel naturel de wèrè pour un goût authentique.	\N	\N	PUBLISHED	\N	f	0	{frais,naturels-immunite}	2026-05-22 14:50:38.48	2026-05-22 14:50:38.48
cmph1e9ef0030dxqt2mjusis6	riz-gras-legumes	Riz au gras et légumes	Déjeuner complet & traditionnel	Un riz parfumé cuit dans un bouillon de viande aux épices et légumes de saison.	https://images.unsplash.com/photo-1603133872878-684f208fb84b?auto=format&fit=crop&q=80&w=800	🍚	#fff8e1	DEJEUNER	Burkinabè	4	15	35	\N	2	\N	A	[{"n": 1, "title": "Préparer le bouillon", "description": "Faire revenir la viande avec oignon, ail et épices."}, {"n": 2, "title": "Ajouter l'eau", "description": "Couvrir d'eau, ajouter les légumes coupés. Cuire 20 min."}, {"n": 3, "title": "Cuire le riz", "description": "Ajouter le riz, couvrir et cuire 15 min à feu doux."}, {"n": 4, "title": "Servir", "description": "Dresser dans un plat, décorer de persil frais."}]	Faites griller le riz à sec avant d'ajouter le bouillon pour plus de saveur.	\N	\N	PUBLISHED	\N	f	0	{cerealiers,culinaires}	2026-05-22 14:50:38.487	2026-05-22 14:50:38.487
cmph1e9eo0031dxqtz1yc97qt	jus-detox-concombre-menthe	Jus détox concombre-menthe	Boisson drainante	Un jus vert rafraîchissant pour purifier l'organisme naturellement.	https://images.unsplash.com/photo-1544145945-f90425340c7e?auto=format&fit=crop&q=80&w=800	🥒	#e0f2f1	BOISSON	Burkinabè	2	10	0	\N	1	\N	A	[{"n": 1, "title": "Mixer", "description": "Mixer concombre, menthe fraîche, jus de citron et gingembre."}, {"n": 2, "title": "Ajouter de l'eau", "description": "Ajouter un verre d'eau, bien mélanger."}, {"n": 3, "title": "Servir", "description": "Verser sur des glaçons. Boire immédiatement."}]	Ajoutez un peu de gingembre pour un effet brûle-graisses.	\N	\N	PUBLISHED	\N	f	0	{minceur-equilibre,naturels-immunite}	2026-05-22 14:50:38.497	2026-05-22 14:50:38.497
cmph1e9ev0032dxqtchfj8bdw	beignets-patate-douce	Beignets de patate douce au four	Snack sain & croustillant	Des beignets cuits au four, sans friture, pour un plaisir léger.	https://images.unsplash.com/photo-1558961363-fa8fdf82db35?auto=format&fit=crop&q=80&w=800	🍠	#f3e5f5	SNACK	Burkinabè	4	15	25	\N	2	\N	A	[{"n": 1, "title": "Préparer la purée", "description": "Cuire les patates douces à l'eau, réduire en purée."}, {"n": 2, "title": "Assaisonner", "description": "Mélanger la purée avec œuf, farine, épices."}, {"n": 3, "title": "Former les beignets", "description": "Façonner des petites galettes."}, {"n": 4, "title": "Cuire au four", "description": "Enfourner à 180°C 20 min jusqu'à doré."}]	Ajoutez une pincée de muscade pour parfumer la pâte.	\N	\N	PUBLISHED	\N	f	0	{frais,minceur-equilibre}	2026-05-22 14:50:38.503	2026-05-22 14:50:38.503
cmph1e9f40033dxqtoinuhe48	infusion-moringa-citronnelle	Infusion moringa-citronnelle	Boisson bien-être du soir	Une tisane apaisante pour renforcer l'immunité et bien digérer.	https://images.unsplash.com/photo-1556679343-c7306c1976bc?auto=format&fit=crop&q=80&w=800	🍵	#e8f5e9	BOISSON	Burkinabè	2	5	7	\N	1	\N	A	[{"n": 1, "title": "Faire bouillir l'eau", "description": "Porter 500ml d'eau à ébullition."}, {"n": 2, "title": "Ajouter les plantes", "description": "Ajouter la poudre de moringa et la citronnelle fraîche."}, {"n": 3, "title": "Infuser", "description": "Laisser infuser 7 min. Filtrer."}, {"n": 4, "title": "Déguster", "description": "Boire chaud, éventuellement sucré au miel."}]	Laissez infuser 7 min pour libérer tous les principes actifs.	\N	\N	PUBLISHED	\N	f	0	{naturels-immunite}	2026-05-22 14:50:38.512	2026-05-22 14:50:38.512
cmph1e9fa0034dxqtfk2s7iae	epinards-ail-vinaigrette	Épinards à l'ail et vinaigrette maison	Accompagnement léger	Des épinards sautés à l'ail, relevés d'une vinaigrette maison.	https://images.unsplash.com/photo-1576045057995-568f588f82fb?auto=format&fit=crop&q=80&w=800	🥬	#e8f5e9	DINER	Burkinabè	2	5	8	\N	1	\N	A	[{"n": 1, "title": "Préparer la vinaigrette", "description": "Mélanger vinaigre, huile d'olive, moutarde, sel et poivre."}, {"n": 2, "title": "Cuire les épinards", "description": "Faire revenir l'ail dans l'huile. Ajouter les épinards 3 min."}, {"n": 3, "title": "Servir", "description": "Arroser de vinaigrette avant de servir."}]	Ne cuisez pas trop les épinards pour garder leurs vitamines.	\N	\N	PUBLISHED	\N	f	0	{minceur-equilibre,culinaires}	2026-05-22 14:50:38.518	2026-05-22 14:50:38.518
\.


--
-- Data for Name: RecetteIngredient; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."RecetteIngredient" (id, "recetteId", "ingredientId", quantite, unite, note, "isOptionnel", groupe) FROM stdin;
\.


--
-- Data for Name: RecetteNutrition; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."RecetteNutrition" ("recetteId", kcal_portion, proteines, glucides, lipides, fibres) FROM stdin;
\.


--
-- Data for Name: RegleSubstitutionPathologie; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."RegleSubstitutionPathologie" (id, "pathologieCible", "menuExcluId", "menuSubstitueId", "formuleId", description, actif, "createdAt", "updatedAt", version) FROM stdin;
cmpiaz1qe0006ze9vk8e0bi3d	DIABETE	cmph1e8re0007dxqtr6n83rfv	\N	\N	Éviter les sucres rapides (lait sucré)	t	2026-05-23 12:06:31.047	2026-05-23 12:06:31.047	1
cmpiaz1qo0008ze9vqce3js2r	DIABETE	cmph1e8ru0009dxqtuxbuory3	\N	\N	Éviter le miel (sucre rapide)	t	2026-05-23 12:06:31.056	2026-05-23 12:06:31.056	1
cmpiaz1qv000aze9vwrd2iibg	HYPERTENSION	cmph1e8s5000bdxqt6lnetp0a	\N	\N	Limiter le sel (marinade)	t	2026-05-23 12:06:31.063	2026-05-23 12:06:31.063	1
cmpiaz1r2000cze9vtttb5e57	CHOLESTEROL	cmph1e8rn0008dxqtusboptr5	\N	\N	Limiter le cholestérol alimentaire	t	2026-05-23 12:06:31.07	2026-05-23 12:06:31.07	1
cmpiaz1rc000eze9v7c0tckno	SURPOIDS	cmph1e8s0000adxqtdglpo03h	\N	\N	Plat calorique à limiter	t	2026-05-23 12:06:31.08	2026-05-23 12:06:31.08	1
cmpiaz1ri000gze9vk6aagzl6	SURPOIDS	cmph1e8ru0009dxqtuxbuory3	\N	\N	Limiter les sucres ajoutés	t	2026-05-23 12:06:31.086	2026-05-23 12:06:31.086	1
cmpy0wjrj02kexslugj5gv7yk	DIABETE	cmpy0w9ay0008xsluv3m502fd	\N	\N	Éviter les glucides à index glycémique élevé (bouillie de céréale)	t	2026-06-03 12:08:57.103	2026-06-03 12:08:57.103	1
cmpy0wjs102kgxslu30pe3j8x	DIABETE	cmpy0w9ny001oxsluy7y1cdfp	\N	\N	Éviter les sucres naturels des fruits	t	2026-06-03 12:08:57.122	2026-06-03 12:08:57.122	1
cmpy0wjsd02kixsluij888usu	HYPERTENSION	cmpy0w9jz0019xsluivf0qqk2	\N	\N	Limiter l'apport en sodium (bouillon)	t	2026-06-03 12:08:57.133	2026-06-03 12:08:57.133	1
cmpy0wjsk02kkxslurdf893t6	CHOLESTEROL	cmpy0w9ds000exslucpw8fql3	\N	\N	Limiter le cholestérol alimentaire (œufs)	t	2026-06-03 12:08:57.141	2026-06-03 12:08:57.141	1
cmpy0wjsx02kmxslun5z9cumz	SURPOIDS	cmpy0w9jp0017xslur7qcqyxv	\N	\N	Plat calorique à limiter (riz + protéine)	t	2026-06-03 12:08:57.153	2026-06-03 12:08:57.153	1
cmpy0wjtb02koxslucs8lh34d	SURPOIDS	cmpy0w9o6001pxslu3k082m7c	\N	\N	Limiter les calories (granola)	t	2026-06-03 12:08:57.168	2026-06-03 12:08:57.168	1
\.


--
-- Data for Name: ReponseQuestion; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."ReponseQuestion" (id, "profilId", "questionKey", reponse, "createdAt") FROM stdin;
cmpzp5ncb0028ih6l6aat7rui	cmpwpr07t000424sqev3g3tnc	sexe	Homme	2026-06-04 16:15:38.604
cmpzp5ncb0029ih6lvrav7gpf	cmpwpr07t000424sqev3g3tnc	age	23	2026-06-04 16:15:38.604
cmpzp5ncb002aih6lkaqpbtny	cmpwpr07t000424sqev3g3tnc	taille	180	2026-06-04 16:15:38.604
cmpzp5ncb002bih6lbg6496sm	cmpwpr07t000424sqev3g3tnc	poids	88	2026-06-04 16:15:38.604
cmpzp5ncb002cih6lmpovsouf	cmpwpr07t000424sqev3g3tnc	objectif	["Maintenir mon poids"]	2026-06-04 16:15:38.604
cmpzp5ncb002dih6lynnuozkt	cmpwpr07t000424sqev3g3tnc	dejaProgramme	non	2026-06-04 16:15:38.604
cmpzp5ncb002eih6lbnmabt7c	cmpwpr07t000424sqev3g3tnc	pathologie	aucun	2026-06-04 16:15:38.604
cmpzp5ncb002fih6l2ekiyiwi	cmpwpr07t000424sqev3g3tnc	nbRepas	3	2026-06-04 16:15:38.604
cmpzp5ncb002gih6l5w03xrf0	cmpwpr07t000424sqev3g3tnc	petitDej	parfois	2026-06-04 16:15:38.604
cmpzp5ncb002hih6lhcy5z9ri	cmpwpr07t000424sqev3g3tnc	fruits	tous les jours	2026-06-04 16:15:38.604
cmpzp5ncb002iih6lkrxoti12	cmpwpr07t000424sqev3g3tnc	legumes	tous les jours	2026-06-04 16:15:38.604
cmpzp5ncb002jih6lvsuaahbn	cmpwpr07t000424sqev3g3tnc	boissonsSucrees	parfois	2026-06-04 16:15:38.604
cmpzp5ncb002kih6lvqmtfdc0	cmpwpr07t000424sqev3g3tnc	tempsCuisine	presque pas	2026-06-04 16:15:38.604
cmpzp5ncb002lih6lufh3x9ti	cmpwpr07t000424sqev3g3tnc	prefCuisine	recevoir des repas livrés	2026-06-04 16:15:38.604
cmpzp5ncc002mih6l2udzlmb6	cmpwpr07t000424sqev3g3tnc	travail	au bureau	2026-06-04 16:15:38.604
cmpzp5ncc002nih6l9x1cyyf6	cmpwpr07t000424sqev3g3tnc	motivation	très motivé	2026-06-04 16:15:38.604
cmpzp5ncc002oih6lz812ei6e	cmpwpr07t000424sqev3g3tnc	accompagnement	oui	2026-06-04 16:15:38.604
cmpzp5ncc002pih6l06k5x1ja	cmpwpr07t000424sqev3g3tnc	platsLocaux	oui	2026-06-04 16:15:38.604
cmpzp5ncc002qih6lnfy1ffb5	cmpwpr07t000424sqev3g3tnc	aimeFruits	oui	2026-06-04 16:15:38.604
cmpzp5ncc002rih6lduav9rkg	cmpwpr07t000424sqev3g3tnc	portion	équilibré	2026-06-04 16:15:38.604
cmpzp5ncc002sih6loxf3wqlf	cmpwpr07t000424sqev3g3tnc	recommandations	des repas livrés	2026-06-04 16:15:38.604
cmpzp5ncc002tih6li8fdfso0	cmpwpr07t000424sqev3g3tnc	produitsMiam	oui	2026-06-04 16:15:38.604
\.


--
-- Data for Name: Role; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."Role" (id, nom, description, permissions, "isSystem", couleur, "createdAt", "updatedAt") FROM stdin;
cmph1e8es0000dxqty8nl5hzw	ADMIN	Accès complet à toutes les fonctionnalités	{*}	t	#1f3817	2026-05-22 14:50:37.205	2026-06-03 12:09:17.95
cmph1e8fq0002dxqtz0lyibnf	CAISSIER	Consulte les commandes et gère les paiements	{dashboard:view,stats:view,orders:list,orders:view,orders:edit,orders:export,orders:preparation,products:list}	t	#e8a838	2026-05-22 14:50:37.238	2026-06-03 12:09:17.971
cmph1e8g00003dxqtv97i8idc	SUPPORT	Gère les utilisateurs, les avis et le support	{dashboard:view,stats:view,users:list,users:view,users:edit,users:block,orders:list,orders:view,reviews:list,reviews:delete,subscriptions:list,subscriptions:create,subscriptions:edit,notifications:send,newsletter:list,leads:list,leads:contact,articles:list,products:list,menus:list,galerie:list}	t	#4a90d9	2026-05-22 14:50:37.248	2026-06-03 12:09:17.976
cmph1e8g80004dxqtuu5yspqj	UTILISATEUR	Rôle par défaut des utilisateurs inscrits	{}	t	#6b7280	2026-05-22 14:50:37.257	2026-06-03 12:09:17.984
cmph1e8fb0001dxqt46gzopl8	GESTIONNAIRE	Gère le catalogue, les commandes, les contenus et la galerie	{dashboard:view,stats:view,users:list,users:view,users:create,users:edit,users:block,users:delete,orders:list,orders:view,orders:edit,orders:export,orders:preparation,menus:list,menus:create,menus:edit,menus:delete,recipes:list,recipes:create,recipes:edit,recipes:delete,recipes:feature,products:list,products:create,products:edit,products:delete,products:stock,articles:list,articles:create,articles:edit,articles:delete,articles:publish,reviews:list,reviews:delete,subscriptions:list,subscriptions:create,subscriptions:edit,newsletter:list,newsletter:send,newsletter:delete,leads:list,leads:contact,notifications:send,testimonials:list,testimonials:create,testimonials:edit,testimonials:delete,galerie:list,galerie:create,galerie:edit,galerie:delete,exports:list,exports:export,exports:global,exports:invoice}	t	#ff6b4a	2026-05-22 14:50:37.223	2026-06-03 12:09:17.961
\.


--
-- Data for Name: Temoignage; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."Temoignage" (id, texte, image, actif, "createdAt") FROM stdin;
cmpv6l7sc0000pv8g62zzv18p	\N	/uploads/temoignages/d868f597-77c1-4c75-a5f1-4cd1852593ac.jpg	t	2026-06-01 12:24:47.533
cmpv6ud3j0002pv8gcw115do1	\N	/uploads/temoignages/2c576731-14f3-4b45-ad17-d1e106a94801.jpg	t	2026-06-01 12:31:54.319
cmpv6urce0003pv8glo7y0rvj	\N	/uploads/temoignages/34035abc-f39a-473d-815e-8d6078c49e2a.jpg	t	2026-06-01 12:32:12.783
cmpv6ve2j0005pv8gxerm1rie	\N	/uploads/temoignages/3da81bcd-d75e-43d8-96b1-076b4127243e.jpg	t	2026-06-01 12:32:42.236
cmpv6vmr20006pv8g7u5jmbbm	\N	/uploads/temoignages/4d000045-9625-4bb9-bea7-45ba787e2c27.jpg	t	2026-06-01 12:32:53.487
cmpv6wi640007pv8g0l4jo6g0	\N	/uploads/temoignages/a9ec7cee-eb70-43d5-bc24-3cd9523fda43.jpg	t	2026-06-01 12:33:34.204
cmpv6wo8q0008pv8gcxoparyf	\N	/uploads/temoignages/7d944f42-8be4-461e-ae9a-c0b33be505f9.jpg	t	2026-06-01 12:33:42.074
cmpv6wyu30009pv8g06b975yk	\N	/uploads/temoignages/29178483-016c-4ee1-ad21-b47e17aa28ca.jpg	t	2026-06-01 12:33:55.804
\.


--
-- Data for Name: User; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."User" (id, email, password, nom, telephone, "photoUrl", "roleId", "permissionOverlays", bloque, "tokenVersion", "deletedAt", "createdAt", "updatedAt") FROM stdin;
cmph1e9ou0036dxqt2y574co4	aminata.ouedraogo@gmail.com	$2b$12$kVKV4BVzcL2m8XFDnh7XXeQL0fZjOqS/be2A6Qk4cX16dv/olmtOG	Aminata Ouédraogo	+22670123456	\N	cmph1e8g80004dxqtuu5yspqj	{}	f	0	\N	2026-05-22 14:50:38.862	2026-05-22 14:50:38.862
cmph1e9pf0039dxqtnrgge4q6	moussa.konate@yahoo.fr	$2b$12$kVKV4BVzcL2m8XFDnh7XXeQL0fZjOqS/be2A6Qk4cX16dv/olmtOG	Moussa Konaté	+22676543210	\N	cmph1e8g80004dxqtuu5yspqj	{}	f	0	\N	2026-05-22 14:50:38.883	2026-05-22 14:50:38.883
cmph1e9pp003cdxqt9q5zsw1g	fatima.traore@outlook.com	$2b$12$kVKV4BVzcL2m8XFDnh7XXeQL0fZjOqS/be2A6Qk4cX16dv/olmtOG	Fatima Traoré	+22665432109	\N	cmph1e8g80004dxqtuu5yspqj	{}	f	0	\N	2026-05-22 14:50:38.893	2026-05-22 14:50:38.893
cmph1e9q3003fdxqt0ji8nvta	ibrahim.sawadogo@gmail.com	$2b$12$kVKV4BVzcL2m8XFDnh7XXeQL0fZjOqS/be2A6Qk4cX16dv/olmtOG	Ibrahim Sawadogo	+22674567890	\N	cmph1e8g80004dxqtuu5yspqj	{}	f	0	\N	2026-05-22 14:50:38.907	2026-05-22 14:50:38.907
cmph1e9qd003idxqtjm4wiv6t	kofi.ouattara@gmail.com	$2b$12$kVKV4BVzcL2m8XFDnh7XXeQL0fZjOqS/be2A6Qk4cX16dv/olmtOG	Kofi Ouattara	+22671234567	\N	cmph1e8g80004dxqtuu5yspqj	{}	f	0	\N	2026-05-22 14:50:38.917	2026-05-22 14:50:38.917
cmph1e9qo003ldxqtv144jd8w	marie.compaore@gmail.com	$2b$12$kVKV4BVzcL2m8XFDnh7XXeQL0fZjOqS/be2A6Qk4cX16dv/olmtOG	Marie Compaoré	+22677654321	\N	cmph1e8g80004dxqtuu5yspqj	{}	f	0	\N	2026-05-22 14:50:38.928	2026-05-22 14:50:38.928
cmph1e9r2003odxqtbvx277nb	seydou.bah@gmail.com	$2b$12$kVKV4BVzcL2m8XFDnh7XXeQL0fZjOqS/be2A6Qk4cX16dv/olmtOG	Seydou Bah	+22666789012	\N	cmph1e8g80004dxqtuu5yspqj	{}	f	0	\N	2026-05-22 14:50:38.943	2026-05-22 14:50:38.943
cmph1e9rb003rdxqt8icopbhq	aissata.diallo@outlook.com	$2b$12$kVKV4BVzcL2m8XFDnh7XXeQL0fZjOqS/be2A6Qk4cX16dv/olmtOG	Aïssata Diallo	+22672345678	\N	cmph1e8g80004dxqtuu5yspqj	{}	f	0	\N	2026-05-22 14:50:38.951	2026-05-22 14:50:38.951
cmph1e9rp003udxqtobyjv46r	christian.tapsoba@gmail.com	$2b$12$kVKV4BVzcL2m8XFDnh7XXeQL0fZjOqS/be2A6Qk4cX16dv/olmtOG	Christian Tapsoba	+22675432198	\N	cmph1e8g80004dxqtuu5yspqj	{}	f	0	\N	2026-05-22 14:50:38.965	2026-05-22 14:50:38.965
cmph1e8qb0006dxqtpzx1sefm	admin@miamdiet.com	$2b$12$Bx87U5rplkHsPrIlNkTZFOFdZe6JJyTRgg/wNyCApiah/zaOe11IG	Admin MIAM DIET	\N	\N	cmph1e8es0000dxqty8nl5hzw	{}	f	0	\N	2026-05-22 14:50:37.619	2026-06-03 12:09:18.364
\.


--
-- Data for Name: UserPreferences; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."UserPreferences" (id, "userId", theme, "unitesMesure", langue, "emailActif", "whatsappActif", "inAppActif", "notifCommandes", "notifAbonnement", "notifRappelRepas", "notifNouveaux", "newsletterActif", "consentAnalytics", "consentMarketing", "createdAt", "updatedAt") FROM stdin;
\.


--
-- Name: Abonnement Abonnement_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Abonnement"
    ADD CONSTRAINT "Abonnement_pkey" PRIMARY KEY (id);


--
-- Name: ArticleSource ArticleSource_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."ArticleSource"
    ADD CONSTRAINT "ArticleSource_pkey" PRIMARY KEY (id);


--
-- Name: Article Article_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Article"
    ADD CONSTRAINT "Article_pkey" PRIMARY KEY (id);


--
-- Name: Avis Avis_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Avis"
    ADD CONSTRAINT "Avis_pkey" PRIMARY KEY (id);


--
-- Name: Commande Commande_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Commande"
    ADD CONSTRAINT "Commande_pkey" PRIMARY KEY (id);


--
-- Name: DiagnosticRapide DiagnosticRapide_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."DiagnosticRapide"
    ADD CONSTRAINT "DiagnosticRapide_pkey" PRIMARY KEY (id);


--
-- Name: FormuleMenu FormuleMenu_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."FormuleMenu"
    ADD CONSTRAINT "FormuleMenu_pkey" PRIMARY KEY (id);


--
-- Name: GalerieBanner GalerieBanner_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."GalerieBanner"
    ADD CONSTRAINT "GalerieBanner_pkey" PRIMARY KEY (id);


--
-- Name: GalerieMedia GalerieMedia_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."GalerieMedia"
    ADD CONSTRAINT "GalerieMedia_pkey" PRIMARY KEY (id);


--
-- Name: Ingredient Ingredient_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Ingredient"
    ADD CONSTRAINT "Ingredient_pkey" PRIMARY KEY (id);


--
-- Name: Lead Lead_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Lead"
    ADD CONSTRAINT "Lead_pkey" PRIMARY KEY (id);


--
-- Name: MenuDuJourAdmin MenuDuJourAdmin_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."MenuDuJourAdmin"
    ADD CONSTRAINT "MenuDuJourAdmin_pkey" PRIMARY KEY (id);


--
-- Name: Menu Menu_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Menu"
    ADD CONSTRAINT "Menu_pkey" PRIMARY KEY (id);


--
-- Name: NewsletterSubscriber NewsletterSubscriber_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."NewsletterSubscriber"
    ADD CONSTRAINT "NewsletterSubscriber_pkey" PRIMARY KEY (id);


--
-- Name: Notification Notification_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Notification"
    ADD CONSTRAINT "Notification_pkey" PRIMARY KEY (id);


--
-- Name: Pack Pack_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Pack"
    ADD CONSTRAINT "Pack_pkey" PRIMARY KEY (id);


--
-- Name: PasswordResetToken PasswordResetToken_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."PasswordResetToken"
    ADD CONSTRAINT "PasswordResetToken_pkey" PRIMARY KEY (id);


--
-- Name: PlanRepas PlanRepas_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."PlanRepas"
    ADD CONSTRAINT "PlanRepas_pkey" PRIMARY KEY (id);


--
-- Name: Poids Poids_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Poids"
    ADD CONSTRAINT "Poids_pkey" PRIMARY KEY (id);


--
-- Name: Produit Produit_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Produit"
    ADD CONSTRAINT "Produit_pkey" PRIMARY KEY (id);


--
-- Name: ProfilNutritionnel ProfilNutritionnel_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."ProfilNutritionnel"
    ADD CONSTRAINT "ProfilNutritionnel_pkey" PRIMARY KEY (id);


--
-- Name: ProgrammeFormule ProgrammeFormule_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."ProgrammeFormule"
    ADD CONSTRAINT "ProgrammeFormule_pkey" PRIMARY KEY (id);


--
-- Name: ProgrammeImage ProgrammeImage_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."ProgrammeImage"
    ADD CONSTRAINT "ProgrammeImage_pkey" PRIMARY KEY (id);


--
-- Name: ProgrammeMessage ProgrammeMessage_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."ProgrammeMessage"
    ADD CONSTRAINT "ProgrammeMessage_pkey" PRIMARY KEY (id);


--
-- Name: ProgrammeRappel ProgrammeRappel_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."ProgrammeRappel"
    ADD CONSTRAINT "ProgrammeRappel_pkey" PRIMARY KEY (id);


--
-- Name: Programme Programme_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Programme"
    ADD CONSTRAINT "Programme_pkey" PRIMARY KEY (id);


--
-- Name: PushSubscription PushSubscription_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."PushSubscription"
    ADD CONSTRAINT "PushSubscription_pkey" PRIMARY KEY (id);


--
-- Name: RecetteIngredient RecetteIngredient_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."RecetteIngredient"
    ADD CONSTRAINT "RecetteIngredient_pkey" PRIMARY KEY (id);


--
-- Name: RecetteNutrition RecetteNutrition_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."RecetteNutrition"
    ADD CONSTRAINT "RecetteNutrition_pkey" PRIMARY KEY ("recetteId");


--
-- Name: Recette Recette_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Recette"
    ADD CONSTRAINT "Recette_pkey" PRIMARY KEY (id);


--
-- Name: RegleSubstitutionPathologie RegleSubstitutionPathologie_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."RegleSubstitutionPathologie"
    ADD CONSTRAINT "RegleSubstitutionPathologie_pkey" PRIMARY KEY (id);


--
-- Name: ReponseQuestion ReponseQuestion_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."ReponseQuestion"
    ADD CONSTRAINT "ReponseQuestion_pkey" PRIMARY KEY (id);


--
-- Name: Role Role_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Role"
    ADD CONSTRAINT "Role_pkey" PRIMARY KEY (id);


--
-- Name: Temoignage Temoignage_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Temoignage"
    ADD CONSTRAINT "Temoignage_pkey" PRIMARY KEY (id);


--
-- Name: UserPreferences UserPreferences_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."UserPreferences"
    ADD CONSTRAINT "UserPreferences_pkey" PRIMARY KEY (id);


--
-- Name: User User_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."User"
    ADD CONSTRAINT "User_pkey" PRIMARY KEY (id);


--
-- Name: Abonnement_statut_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "Abonnement_statut_idx" ON public."Abonnement" USING btree (statut);


--
-- Name: Abonnement_userId_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "Abonnement_userId_idx" ON public."Abonnement" USING btree ("userId");


--
-- Name: ArticleSource_articleId_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "ArticleSource_articleId_idx" ON public."ArticleSource" USING btree ("articleId");


--
-- Name: Article_publie_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "Article_publie_idx" ON public."Article" USING btree (publie);


--
-- Name: Article_slug_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX "Article_slug_key" ON public."Article" USING btree (slug);


--
-- Name: Avis_userId_produitId_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX "Avis_userId_produitId_key" ON public."Avis" USING btree ("userId", "produitId");


--
-- Name: Commande_numeroFacture_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX "Commande_numeroFacture_key" ON public."Commande" USING btree ("numeroFacture");


--
-- Name: Commande_statut_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "Commande_statut_idx" ON public."Commande" USING btree (statut);


--
-- Name: Commande_telephoneInvite_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "Commande_telephoneInvite_idx" ON public."Commande" USING btree ("telephoneInvite");


--
-- Name: Commande_userId_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "Commande_userId_idx" ON public."Commande" USING btree ("userId");


--
-- Name: Commande_userId_statut_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "Commande_userId_statut_idx" ON public."Commande" USING btree ("userId", statut);


--
-- Name: FormuleMenu_formuleId_menuId_pathologieCible_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX "FormuleMenu_formuleId_menuId_pathologieCible_key" ON public."FormuleMenu" USING btree ("formuleId", "menuId", "pathologieCible");


--
-- Name: FormuleMenu_formuleId_pathologieCible_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "FormuleMenu_formuleId_pathologieCible_idx" ON public."FormuleMenu" USING btree ("formuleId", "pathologieCible");


--
-- Name: GalerieBanner_actif_ordre_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "GalerieBanner_actif_ordre_idx" ON public."GalerieBanner" USING btree (actif, ordre);


--
-- Name: GalerieMedia_bannerId_ordre_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "GalerieMedia_bannerId_ordre_idx" ON public."GalerieMedia" USING btree ("bannerId", ordre);


--
-- Name: GalerieMedia_type_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "GalerieMedia_type_idx" ON public."GalerieMedia" USING btree (type);


--
-- Name: Ingredient_slug_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX "Ingredient_slug_key" ON public."Ingredient" USING btree (slug);


--
-- Name: Lead_createdAt_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "Lead_createdAt_idx" ON public."Lead" USING btree ("createdAt");


--
-- Name: MenuDuJourAdmin_date_categorie_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "MenuDuJourAdmin_date_categorie_idx" ON public."MenuDuJourAdmin" USING btree (date, categorie);


--
-- Name: MenuDuJourAdmin_date_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "MenuDuJourAdmin_date_idx" ON public."MenuDuJourAdmin" USING btree (date);


--
-- Name: Menu_categorie_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "Menu_categorie_idx" ON public."Menu" USING btree (categorie);


--
-- Name: Menu_disponible_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "Menu_disponible_idx" ON public."Menu" USING btree (disponible);


--
-- Name: NewsletterSubscriber_actif_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "NewsletterSubscriber_actif_idx" ON public."NewsletterSubscriber" USING btree (actif);


--
-- Name: NewsletterSubscriber_email_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "NewsletterSubscriber_email_idx" ON public."NewsletterSubscriber" USING btree (email);


--
-- Name: NewsletterSubscriber_email_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX "NewsletterSubscriber_email_key" ON public."NewsletterSubscriber" USING btree (email);


--
-- Name: NewsletterSubscriber_source_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "NewsletterSubscriber_source_idx" ON public."NewsletterSubscriber" USING btree (source);


--
-- Name: NewsletterSubscriber_token_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX "NewsletterSubscriber_token_key" ON public."NewsletterSubscriber" USING btree (token);


--
-- Name: Notification_createdAt_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "Notification_createdAt_idx" ON public."Notification" USING btree ("createdAt");


--
-- Name: Notification_lu_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "Notification_lu_idx" ON public."Notification" USING btree (lu);


--
-- Name: Notification_userId_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "Notification_userId_idx" ON public."Notification" USING btree ("userId");


--
-- Name: Notification_userId_lu_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "Notification_userId_lu_idx" ON public."Notification" USING btree ("userId", lu);


--
-- Name: Pack_packType_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX "Pack_packType_key" ON public."Pack" USING btree ("packType");


--
-- Name: Pack_programmeId_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX "Pack_programmeId_key" ON public."Pack" USING btree ("programmeId");


--
-- Name: Pack_slug_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX "Pack_slug_key" ON public."Pack" USING btree (slug);


--
-- Name: PasswordResetToken_token_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX "PasswordResetToken_token_key" ON public."PasswordResetToken" USING btree (token);


--
-- Name: PlanRepas_abonnementId_jour_categorie_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX "PlanRepas_abonnementId_jour_categorie_key" ON public."PlanRepas" USING btree ("abonnementId", jour, categorie);


--
-- Name: PlanRepas_menuId_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "PlanRepas_menuId_idx" ON public."PlanRepas" USING btree ("menuId");


--
-- Name: ProfilNutritionnel_userId_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX "ProfilNutritionnel_userId_key" ON public."ProfilNutritionnel" USING btree ("userId");


--
-- Name: ProgrammeFormule_programmeId_actif_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "ProgrammeFormule_programmeId_actif_idx" ON public."ProgrammeFormule" USING btree ("programmeId", actif);


--
-- Name: ProgrammeImage_programmeId_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "ProgrammeImage_programmeId_idx" ON public."ProgrammeImage" USING btree ("programmeId");


--
-- Name: ProgrammeMessage_programmeId_declencheur_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "ProgrammeMessage_programmeId_declencheur_idx" ON public."ProgrammeMessage" USING btree ("programmeId", declencheur);


--
-- Name: ProgrammeRappel_programmeId_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "ProgrammeRappel_programmeId_idx" ON public."ProgrammeRappel" USING btree ("programmeId");


--
-- Name: Programme_actif_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "Programme_actif_idx" ON public."Programme" USING btree (actif);


--
-- Name: Programme_slug_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX "Programme_slug_key" ON public."Programme" USING btree (slug);


--
-- Name: PushSubscription_endpoint_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX "PushSubscription_endpoint_key" ON public."PushSubscription" USING btree (endpoint);


--
-- Name: PushSubscription_userId_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "PushSubscription_userId_idx" ON public."PushSubscription" USING btree ("userId");


--
-- Name: RecetteIngredient_recetteId_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "RecetteIngredient_recetteId_idx" ON public."RecetteIngredient" USING btree ("recetteId");


--
-- Name: Recette_slug_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX "Recette_slug_key" ON public."Recette" USING btree (slug);


--
-- Name: Recette_statut_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "Recette_statut_idx" ON public."Recette" USING btree (statut);


--
-- Name: Recette_typeRepas_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "Recette_typeRepas_idx" ON public."Recette" USING btree ("typeRepas");


--
-- Name: RegleSubstitutionPathologie_formuleId_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "RegleSubstitutionPathologie_formuleId_idx" ON public."RegleSubstitutionPathologie" USING btree ("formuleId");


--
-- Name: RegleSubstitutionPathologie_menuExcluId_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "RegleSubstitutionPathologie_menuExcluId_idx" ON public."RegleSubstitutionPathologie" USING btree ("menuExcluId");


--
-- Name: RegleSubstitutionPathologie_pathologieCible_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "RegleSubstitutionPathologie_pathologieCible_idx" ON public."RegleSubstitutionPathologie" USING btree ("pathologieCible");


--
-- Name: Role_nom_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "Role_nom_idx" ON public."Role" USING btree (nom);


--
-- Name: Role_nom_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX "Role_nom_key" ON public."Role" USING btree (nom);


--
-- Name: UserPreferences_userId_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX "UserPreferences_userId_key" ON public."UserPreferences" USING btree ("userId");


--
-- Name: User_email_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX "User_email_key" ON public."User" USING btree (email);


--
-- Name: User_roleId_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "User_roleId_idx" ON public."User" USING btree ("roleId");


--
-- Name: abonnement_actif_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX abonnement_actif_unique ON public."Abonnement" USING btree ("userId") WHERE (statut = 'ACTIF'::public."AbonnementStatus");


--
-- Name: Abonnement Abonnement_formuleId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Abonnement"
    ADD CONSTRAINT "Abonnement_formuleId_fkey" FOREIGN KEY ("formuleId") REFERENCES public."ProgrammeFormule"(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: Abonnement Abonnement_programmeId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Abonnement"
    ADD CONSTRAINT "Abonnement_programmeId_fkey" FOREIGN KEY ("programmeId") REFERENCES public."Programme"(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: Abonnement Abonnement_userId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Abonnement"
    ADD CONSTRAINT "Abonnement_userId_fkey" FOREIGN KEY ("userId") REFERENCES public."User"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: ArticleSource ArticleSource_articleId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."ArticleSource"
    ADD CONSTRAINT "ArticleSource_articleId_fkey" FOREIGN KEY ("articleId") REFERENCES public."Article"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: Article Article_auteurId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Article"
    ADD CONSTRAINT "Article_auteurId_fkey" FOREIGN KEY ("auteurId") REFERENCES public."User"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: Avis Avis_produitId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Avis"
    ADD CONSTRAINT "Avis_produitId_fkey" FOREIGN KEY ("produitId") REFERENCES public."Produit"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: Avis Avis_userId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Avis"
    ADD CONSTRAINT "Avis_userId_fkey" FOREIGN KEY ("userId") REFERENCES public."User"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: Commande Commande_menuId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Commande"
    ADD CONSTRAINT "Commande_menuId_fkey" FOREIGN KEY ("menuId") REFERENCES public."Menu"(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: Commande Commande_userId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Commande"
    ADD CONSTRAINT "Commande_userId_fkey" FOREIGN KEY ("userId") REFERENCES public."User"(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: FormuleMenu FormuleMenu_formuleId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."FormuleMenu"
    ADD CONSTRAINT "FormuleMenu_formuleId_fkey" FOREIGN KEY ("formuleId") REFERENCES public."ProgrammeFormule"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: FormuleMenu FormuleMenu_menuId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."FormuleMenu"
    ADD CONSTRAINT "FormuleMenu_menuId_fkey" FOREIGN KEY ("menuId") REFERENCES public."Menu"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: GalerieMedia GalerieMedia_bannerId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."GalerieMedia"
    ADD CONSTRAINT "GalerieMedia_bannerId_fkey" FOREIGN KEY ("bannerId") REFERENCES public."GalerieBanner"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: MenuDuJourAdmin MenuDuJourAdmin_menuId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."MenuDuJourAdmin"
    ADD CONSTRAINT "MenuDuJourAdmin_menuId_fkey" FOREIGN KEY ("menuId") REFERENCES public."Menu"(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: NewsletterSubscriber NewsletterSubscriber_userId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."NewsletterSubscriber"
    ADD CONSTRAINT "NewsletterSubscriber_userId_fkey" FOREIGN KEY ("userId") REFERENCES public."User"(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: Notification Notification_userId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Notification"
    ADD CONSTRAINT "Notification_userId_fkey" FOREIGN KEY ("userId") REFERENCES public."User"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: Pack Pack_programmeId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Pack"
    ADD CONSTRAINT "Pack_programmeId_fkey" FOREIGN KEY ("programmeId") REFERENCES public."Programme"(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: PasswordResetToken PasswordResetToken_userId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."PasswordResetToken"
    ADD CONSTRAINT "PasswordResetToken_userId_fkey" FOREIGN KEY ("userId") REFERENCES public."User"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: PlanRepas PlanRepas_abonnementId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."PlanRepas"
    ADD CONSTRAINT "PlanRepas_abonnementId_fkey" FOREIGN KEY ("abonnementId") REFERENCES public."Abonnement"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: PlanRepas PlanRepas_menuId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."PlanRepas"
    ADD CONSTRAINT "PlanRepas_menuId_fkey" FOREIGN KEY ("menuId") REFERENCES public."Menu"(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: Poids Poids_userId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Poids"
    ADD CONSTRAINT "Poids_userId_fkey" FOREIGN KEY ("userId") REFERENCES public."User"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: ProfilNutritionnel ProfilNutritionnel_userId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."ProfilNutritionnel"
    ADD CONSTRAINT "ProfilNutritionnel_userId_fkey" FOREIGN KEY ("userId") REFERENCES public."User"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: ProgrammeFormule ProgrammeFormule_programmeId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."ProgrammeFormule"
    ADD CONSTRAINT "ProgrammeFormule_programmeId_fkey" FOREIGN KEY ("programmeId") REFERENCES public."Programme"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: ProgrammeImage ProgrammeImage_programmeId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."ProgrammeImage"
    ADD CONSTRAINT "ProgrammeImage_programmeId_fkey" FOREIGN KEY ("programmeId") REFERENCES public."Programme"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: ProgrammeMessage ProgrammeMessage_programmeId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."ProgrammeMessage"
    ADD CONSTRAINT "ProgrammeMessage_programmeId_fkey" FOREIGN KEY ("programmeId") REFERENCES public."Programme"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: ProgrammeRappel ProgrammeRappel_programmeId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."ProgrammeRappel"
    ADD CONSTRAINT "ProgrammeRappel_programmeId_fkey" FOREIGN KEY ("programmeId") REFERENCES public."Programme"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: PushSubscription PushSubscription_userId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."PushSubscription"
    ADD CONSTRAINT "PushSubscription_userId_fkey" FOREIGN KEY ("userId") REFERENCES public."User"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: RecetteIngredient RecetteIngredient_ingredientId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."RecetteIngredient"
    ADD CONSTRAINT "RecetteIngredient_ingredientId_fkey" FOREIGN KEY ("ingredientId") REFERENCES public."Ingredient"(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: RecetteIngredient RecetteIngredient_recetteId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."RecetteIngredient"
    ADD CONSTRAINT "RecetteIngredient_recetteId_fkey" FOREIGN KEY ("recetteId") REFERENCES public."Recette"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: RecetteNutrition RecetteNutrition_recetteId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."RecetteNutrition"
    ADD CONSTRAINT "RecetteNutrition_recetteId_fkey" FOREIGN KEY ("recetteId") REFERENCES public."Recette"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: RegleSubstitutionPathologie RegleSubstitutionPathologie_formuleId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."RegleSubstitutionPathologie"
    ADD CONSTRAINT "RegleSubstitutionPathologie_formuleId_fkey" FOREIGN KEY ("formuleId") REFERENCES public."ProgrammeFormule"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: RegleSubstitutionPathologie RegleSubstitutionPathologie_menuExcluId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."RegleSubstitutionPathologie"
    ADD CONSTRAINT "RegleSubstitutionPathologie_menuExcluId_fkey" FOREIGN KEY ("menuExcluId") REFERENCES public."Menu"(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: RegleSubstitutionPathologie RegleSubstitutionPathologie_menuSubstitueId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."RegleSubstitutionPathologie"
    ADD CONSTRAINT "RegleSubstitutionPathologie_menuSubstitueId_fkey" FOREIGN KEY ("menuSubstitueId") REFERENCES public."Menu"(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: ReponseQuestion ReponseQuestion_profilId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."ReponseQuestion"
    ADD CONSTRAINT "ReponseQuestion_profilId_fkey" FOREIGN KEY ("profilId") REFERENCES public."ProfilNutritionnel"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: UserPreferences UserPreferences_userId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."UserPreferences"
    ADD CONSTRAINT "UserPreferences_userId_fkey" FOREIGN KEY ("userId") REFERENCES public."User"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: User User_roleId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."User"
    ADD CONSTRAINT "User_roleId_fkey" FOREIGN KEY ("roleId") REFERENCES public."Role"(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- PostgreSQL database dump complete
--

\unrestrict ZEG6AGWIzZcf39YGKeKdjJSqT1awVJ2dFNLB2GLS8SI93UpO6eyIhv6WfqGVfaw

