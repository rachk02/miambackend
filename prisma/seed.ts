import { PrismaClient, MealCategory, ProductCategory, PackType, MediaType, GalerieTag, PathologieCible } from '@prisma/client'
import bcrypt from 'bcrypt'

const prisma = new PrismaClient()

function addDays(date: Date, days: number): Date {
  const d = new Date(date)
  d.setDate(d.getDate() + days)
  return d
}


async function main() {
  console.log('🌱 Démarrage du seed MIAM DIET...')

  // ── Rôles ──────────────────────────────────────────────────────────────────
  const rolesData = [
    { nom: 'ADMIN',         description: 'Accès complet à toutes les fonctionnalités', permissions: ['*'],                               isSystem: true,  couleur: '#1f3817' },
    { nom: 'GESTIONNAIRE',  description: 'Gère le catalogue, les commandes, les contenus et la galerie', permissions: [
        'dashboard:view', 'stats:view',
        'users:list', 'users:view', 'users:create', 'users:edit', 'users:block', 'users:delete',
        'orders:list', 'orders:view', 'orders:edit', 'orders:export', 'orders:preparation',
        'menus:list', 'menus:create', 'menus:edit', 'menus:delete',
        'recipes:list', 'recipes:create', 'recipes:edit', 'recipes:delete', 'recipes:feature',
        'products:list', 'products:create', 'products:edit', 'products:delete', 'products:stock',
        'articles:list', 'articles:create', 'articles:edit', 'articles:delete', 'articles:publish',
        'reviews:list', 'reviews:delete',
        'subscriptions:list', 'subscriptions:create', 'subscriptions:edit',
        'newsletter:list', 'newsletter:send', 'newsletter:delete',
        'leads:list', 'leads:contact',
        'notifications:send',
        'testimonials:list', 'testimonials:create', 'testimonials:edit', 'testimonials:delete',
        'galerie:list', 'galerie:create', 'galerie:edit', 'galerie:delete',
        'exports:list', 'exports:export', 'exports:global', 'exports:invoice',
      ], isSystem: true, couleur: '#ff6b4a' },
    { nom: 'CAISSIER',     description: 'Consulte les commandes et gère les paiements', permissions: [
        'dashboard:view', 'stats:view',
        'orders:list', 'orders:view', 'orders:edit', 'orders:export', 'orders:preparation',
        'products:list',
      ], isSystem: true, couleur: '#e8a838' },
    { nom: 'SUPPORT',      description: 'Gère les utilisateurs, les avis et le support', permissions: [
        'dashboard:view', 'stats:view',
        'users:list', 'users:view', 'users:edit', 'users:block',
        'orders:list', 'orders:view',
        'reviews:list', 'reviews:delete',
        'subscriptions:list', 'subscriptions:create', 'subscriptions:edit',
        'notifications:send',
        'newsletter:list',
        'leads:list', 'leads:contact',
        'articles:list',
        'products:list',
        'menus:list',
        'galerie:list',
      ], isSystem: true, couleur: '#4a90d9' },
    { nom: 'UTILISATEUR',  description: 'Rôle par défaut des utilisateurs inscrits',      permissions: [],                               isSystem: true,  couleur: '#6b7280' },
  ]

  const roleMap: Record<string, string> = {}
  for (const r of rolesData) {
    const existing = await prisma.role.findUnique({ where: { nom: r.nom } })
    if (existing) {
      roleMap[r.nom] = existing.id
      await prisma.role.update({ where: { id: existing.id }, data: r })
    } else {
      const created = await prisma.role.create({ data: r })
      roleMap[r.nom] = created.id
    }
  }
  console.log('✓ Rôles créés : ' + rolesData.map(r => r.nom).join(', '))

  // ── Admin ──────────────────────────────────────────────────────────────────
  const adminPassword = await bcrypt.hash('Admin@2024!', 12)
  await prisma.user.upsert({
    where: { email: 'admin@miamdiet.com' },
    update: { roleId: roleMap['ADMIN'] },
    create: { email: 'admin@miamdiet.com', password: adminPassword, nom: 'Admin MIAM DIET', roleId: roleMap['ADMIN'] },
  })
  console.log('✓ Admin créé')

  // ── Menus ──────────────────────────────────────────────────────────────────
  const menusData = [
    // ── Bouillies Locales ──
    { nom: 'Petit Mil 0,5L', categorie: MealCategory.PETIT_DEJEUNER, prix: 500, image: 'https://images.unsplash.com/photo-1579954115560-575971439903?auto=format&fit=crop&q=80&w=800', description: 'Bouillie de petit mil allégée en sucre. Servie avec ou sans graines de Chia ou Lin.', contenu: {} },
    { nom: 'Petit Mil 1L', categorie: MealCategory.PETIT_DEJEUNER, prix: 1000, image: 'https://images.unsplash.com/photo-1579954115560-575971439903?auto=format&fit=crop&q=80&w=800', description: 'Bouillie de petit mil allégée en sucre (1L). Servie avec ou sans graines de Chia ou Lin.', contenu: {} },
    { nom: 'Concassée de Petit Mil 0,5L', categorie: MealCategory.PETIT_DEJEUNER, prix: 500, image: 'https://images.unsplash.com/photo-1563805042-7684c019e1cb?auto=format&fit=crop&q=80&w=800', description: 'Bouillie de concassée de petit mil allégée en sucre. Servie avec ou sans graines de Chia ou Lin.', contenu: {} },
    { nom: 'Concassée de Petit Mil 1L', categorie: MealCategory.PETIT_DEJEUNER, prix: 1000, image: 'https://images.unsplash.com/photo-1563805042-7684c019e1cb?auto=format&fit=crop&q=80&w=800', description: 'Bouillie de concassée de petit mil allégée en sucre (1L). Servie avec ou sans graines de Chia ou Lin.', contenu: {} },
    { nom: 'Sorgho Rouge 0,5L', categorie: MealCategory.PETIT_DEJEUNER, prix: 500, image: 'https://images.unsplash.com/photo-1550583724-b2692b85b150?auto=format&fit=crop&q=80&w=800', description: 'Bouillie de sorgho rouge allégée en sucre. Servie avec ou sans graines de Chia ou Lin.', contenu: {} },
    { nom: 'Sorgho Rouge 1L', categorie: MealCategory.PETIT_DEJEUNER, prix: 1000, image: 'https://images.unsplash.com/photo-1550583724-b2692b85b150?auto=format&fit=crop&q=80&w=800', description: 'Bouillie de sorgho rouge allégée en sucre (1L). Servie avec ou sans graines de Chia ou Lin.', contenu: {} },
    { nom: 'Fonio 0,5L', categorie: MealCategory.PETIT_DEJEUNER, prix: 500, image: 'https://images.unsplash.com/photo-1574484284002-952d92456975?auto=format&fit=crop&q=80&w=800', description: 'Bouillie de fonio allégée en sucre. Servie avec ou sans graines de Chia ou Lin.', contenu: {} },
    { nom: 'Fonio 1L', categorie: MealCategory.PETIT_DEJEUNER, prix: 1000, image: 'https://images.unsplash.com/photo-1574484284002-952d92456975?auto=format&fit=crop&q=80&w=800', description: 'Bouillie de fonio allégée en sucre (1L). Servie avec ou sans graines de Chia ou Lin.', contenu: {} },

    // ── Bouillies Exotiques ──
    { nom: 'Flocons d\'Avoine 0,5L', categorie: MealCategory.PETIT_DEJEUNER, prix: 2000, image: 'https://images.unsplash.com/photo-1517673400267-0251440c45dc?auto=format&fit=crop&q=80&w=800', description: 'Flocons d\'avoine au lait sans lactose. Allégé en sucre. Servi avec ou sans graines de Chia ou Lin.', contenu: {} },
    { nom: 'Flocons d\'Avoine 1L', categorie: MealCategory.PETIT_DEJEUNER, prix: 4000, image: 'https://images.unsplash.com/photo-1517673400267-0251440c45dc?auto=format&fit=crop&q=80&w=800', description: 'Flocons d\'avoine au lait sans lactose (1L). Allégé en sucre. Servi avec ou sans graines de Chia ou Lin.', contenu: {} },
    { nom: 'Flocons d\'Avoine au Cacao 0,5L', categorie: MealCategory.PETIT_DEJEUNER, prix: 2000, image: 'https://images.unsplash.com/photo-1542990253-0d0f5be5f0ed?auto=format&fit=crop&q=80&w=800', description: 'Flocons d\'avoine au cacao et lait sans lactose. Allégé en sucre. Servi avec ou sans graines de Chia ou Lin.', contenu: {} },
    { nom: 'Flocons d\'Avoine au Cacao 1L', categorie: MealCategory.PETIT_DEJEUNER, prix: 4000, image: 'https://images.unsplash.com/photo-1542990253-0d0f5be5f0ed?auto=format&fit=crop&q=80&w=800', description: 'Flocons d\'avoine au cacao et lait sans lactose (1L). Allégé en sucre. Servi avec ou sans graines de Chia ou Lin.', contenu: {} },

    // ── Omelettes ──
    { nom: 'Omelette aux Légumes', categorie: MealCategory.PETIT_DEJEUNER, prix: 2500, image: 'https://images.unsplash.com/photo-1525351484163-7529414344d8?auto=format&fit=crop&q=80&w=800', description: 'Omelette aux oignons, tomates et poivrons. Servie avec ¼ de pain complet ou pain complet aux céréales.', contenu: {} },
    { nom: 'Omelette aux Légumes + Légumes Supplémentaires', categorie: MealCategory.PETIT_DEJEUNER, prix: 2700, image: 'https://images.unsplash.com/photo-1525351484163-7529414344d8?auto=format&fit=crop&q=80&w=800', description: 'Omelette aux légumes + épinards, poireaux, brocoli ou chou-fleur. Servie avec ¼ de pain complet.', contenu: {} },
    { nom: 'Omelette aux Légumes + Pain Complet ¼', categorie: MealCategory.PETIT_DEJEUNER, prix: 2750, image: 'https://images.unsplash.com/photo-1525351484163-7529414344d8?auto=format&fit=crop&q=80&w=800', description: 'Omelette aux légumes + ¼ de pain complet supplémentaire.', contenu: {} },
    { nom: 'Omelette aux Légumes + Œuf Supplémentaire', categorie: MealCategory.PETIT_DEJEUNER, prix: 3000, image: 'https://images.unsplash.com/photo-1525351484163-7529414344d8?auto=format&fit=crop&q=80&w=800', description: 'Omelette aux légumes + un œuf supplémentaire.', contenu: {} },
    { nom: 'Omelette aux Légumes & Avocat', categorie: MealCategory.PETIT_DEJEUNER, prix: 3000, image: 'https://images.unsplash.com/photo-1525351484163-7529414344d8?auto=format&fit=crop&q=80&w=800', description: 'Omelette aux oignons, tomates, poivrons et avocat. Servie avec ¼ de pain complet.', contenu: {} },
    { nom: 'Omelette aux Légumes & Avocat + Légumes Supplémentaires', categorie: MealCategory.PETIT_DEJEUNER, prix: 3200, image: 'https://images.unsplash.com/photo-1525351484163-7529414344d8?auto=format&fit=crop&q=80&w=800', description: 'Omelette aux légumes & avocat + épinards, poireaux, brocoli ou chou-fleur.', contenu: {} },
    { nom: 'Omelette aux Légumes & Avocat + Pain Complet ¼', categorie: MealCategory.PETIT_DEJEUNER, prix: 3250, image: 'https://images.unsplash.com/photo-1525351484163-7529414344d8?auto=format&fit=crop&q=80&w=800', description: 'Omelette aux légumes & avocat + ¼ de pain complet supplémentaire.', contenu: {} },

    // ── Salades ──
    { nom: 'Salade Végétarienne', categorie: MealCategory.DEJEUNER, prix: 3000, image: 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&q=80&w=800', description: 'Salade verte, tomate, carotte, betterave, avocat, concombre, pomme de terre. Vinaigrette moutarde ou italienne. Servie avec ¼ de pain complet.', contenu: {} },
    { nom: 'Salade Vegan', categorie: MealCategory.DEJEUNER, prix: 3500, image: 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&q=80&w=800', description: 'Salade 100% végétale : salade, tomate, carotte, betterave, avocat, concombre. Vinaigrette moutarde ou italienne. Servie avec ¼ de pain complet.', contenu: {} },
    { nom: 'Salade aux Œufs', categorie: MealCategory.DEJEUNER, prix: 3500, image: 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&q=80&w=800', description: 'Salade verte, tomate, carotte, betterave, avocat, concombre + œufs. Vinaigrette moutarde ou italienne. Servie avec ¼ de pain complet.', contenu: {} },
    { nom: 'Salade au Tofu / Soja', categorie: MealCategory.DEJEUNER, prix: 3500, image: 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&q=80&w=800', description: 'Salade verte, tomate, carotte, betterave, avocat, concombre + tofu/soja. Vinaigrette moutarde ou italienne. Servie avec ¼ de pain complet.', contenu: {} },
    { nom: 'Salade aux 2 Haricots', categorie: MealCategory.DEJEUNER, prix: 3500, image: 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&q=80&w=800', description: 'Salade verte, tomate, carotte, betterave, avocat, concombre + 2 haricots. Vinaigrette moutarde ou italienne. Servie avec ¼ de pain complet.', contenu: {} },
    { nom: 'Salade au Thon / Poulet / Filet', categorie: MealCategory.DEJEUNER, prix: 4000, image: 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&q=80&w=800', description: 'Salade verte + thon, poulet ou filet de bœuf. Vinaigrette moutarde ou italienne. Servie avec ¼ de pain complet.', contenu: {} },
    { nom: 'Salade au Saucisse de Poulet', categorie: MealCategory.DEJEUNER, prix: 4000, image: 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&q=80&w=800', description: 'Salade verte + saucisse de poulet. Vinaigrette moutarde ou italienne. Servie avec ¼ de pain complet.', contenu: {} },
    { nom: 'Salade au Poulet', categorie: MealCategory.DEJEUNER, prix: 4000, image: 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&q=80&w=800', description: 'Salade verte + poulet. Vinaigrette moutarde ou italienne. Servie avec ¼ de pain complet.', contenu: {} },
    { nom: 'Salade au Filet de Bœuf', categorie: MealCategory.DEJEUNER, prix: 4000, image: 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&q=80&w=800', description: 'Salade verte + filet de bœuf. Vinaigrette moutarde ou italienne. Servie avec ¼ de pain complet.', contenu: {} },
    { nom: 'Salade aux Crevettes', categorie: MealCategory.DEJEUNER, prix: 4500, image: 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&q=80&w=800', description: 'Salade verte + crevettes. Vinaigrette moutarde ou italienne. Servie avec ¼ de pain complet.', contenu: {} },
    { nom: 'Macédoine au choix', categorie: MealCategory.DEJEUNER, prix: 3500, image: 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&q=80&w=800', description: 'Macédoine de légumes au choix. Vinaigrette moutarde ou italienne. Servie avec ¼ de pain complet.', contenu: {} },
    { nom: 'Salade de Quinoa Simple', categorie: MealCategory.DEJEUNER, prix: 4500, image: 'https://images.unsplash.com/photo-1505576399279-565b52d4ac71?auto=format&fit=crop&q=80&w=800', description: 'Salade de quinoa aux légumes frais. Vinaigrette moutarde ou italienne. Servie avec ¼ de pain complet.', contenu: {} },
    { nom: 'Salade de Quinoa au Poulet / Filet', categorie: MealCategory.DEJEUNER, prix: 5500, image: 'https://images.unsplash.com/photo-1505576399279-565b52d4ac71?auto=format&fit=crop&q=80&w=800', description: 'Salade de quinoa + poulet ou filet de bœuf. Vinaigrette moutarde ou italienne. Servie avec ¼ de pain complet.', contenu: {} },
    { nom: 'Mix Grill + Salade Mix', categorie: MealCategory.DEJEUNER, prix: 4500, image: 'https://images.unsplash.com/photo-1555939594-58d7cb561ad1?auto=format&fit=crop&q=80&w=800', description: '1 brochette poulet + 1 brochette filet de bœuf + salade mix. Vinaigrette moutarde ou italienne.', contenu: {} },
    { nom: 'Tabouleh de Fonio au Poulet local', categorie: MealCategory.DEJEUNER, prix: 3500, image: 'https://images.unsplash.com/photo-1514320291840-2e0a9bf2a9ae?auto=format&fit=crop&q=80&w=800', description: 'Taboulé de fonio au poulet local. Vinaigrette moutarde ou italienne. Servi avec ¼ de pain complet.', contenu: {} },
    { nom: 'Tabouleh de Fonio au Blanc de Poulet', categorie: MealCategory.DEJEUNER, prix: 4000, image: 'https://images.unsplash.com/photo-1514320291840-2e0a9bf2a9ae?auto=format&fit=crop&q=80&w=800', description: 'Taboulé de fonio au blanc de poulet. Vinaigrette moutarde ou italienne. Servi avec ¼ de pain complet.', contenu: {} },
    { nom: 'Tabouleh de Fonio au Filet de Bœuf', categorie: MealCategory.DEJEUNER, prix: 4500, image: 'https://images.unsplash.com/photo-1514320291840-2e0a9bf2a9ae?auto=format&fit=crop&q=80&w=800', description: 'Taboulé de fonio au filet de bœuf. Vinaigrette moutarde ou italienne. Servi avec ¼ de pain complet.', contenu: {} },

    // ── Plats Locaux ──
    { nom: 'Babenda 1L', categorie: MealCategory.DEJEUNER, prix: 1000, image: 'https://images.unsplash.com/photo-1585032226651-759b368d7246?auto=format&fit=crop&q=80&w=800', description: 'Plat traditionnel allégé en sel et huile végétale. Peut être servi sans sel/huile/sauce oignon.', contenu: {} },
    { nom: 'Zamnin 1L', categorie: MealCategory.DEJEUNER, prix: 1500, image: 'https://images.unsplash.com/photo-1585032226651-759b368d7246?auto=format&fit=crop&q=80&w=800', description: 'Plat traditionnel allégé en sel et huile végétale. Peut être servi sans sel/huile/sauce oignon.', contenu: {} },
    { nom: 'Gonré 1L', categorie: MealCategory.DEJEUNER, prix: 1500, image: 'https://images.unsplash.com/photo-1585032226651-759b368d7246?auto=format&fit=crop&q=80&w=800', description: 'Plat traditionnel allégé en sel et huile végétale. Peut être servi sans sel/huile/sauce oignon.', contenu: {} },
    { nom: 'Boule de Tôt de maïs complet', categorie: MealCategory.DEJEUNER, prix: 300, image: 'https://images.unsplash.com/photo-1585032226651-759b368d7246?auto=format&fit=crop&q=80&w=800', description: 'Boule de tôt de maïs complet. Accompagnement pour plats locaux.', contenu: {} },

    // ── Déjeuners ──
    { nom: 'Riz ou Tôt Local + Poulet / Carpe / Shinshar', categorie: MealCategory.DEJEUNER, prix: 3000, image: 'https://images.unsplash.com/photo-1603133872878-684f208fb84b?auto=format&fit=crop&q=80&w=800', description: 'Riz ou tôt local + poulet, carpe ou shinshar. Sauce au choix : légumes, courgettes, aubergines, goyo, épinards, yassa, oseille, gombo, boulvanka, kinnebdo, feuilles de moringa.', contenu: {} },
    { nom: 'Riz Basmati + Poulet / Carpe / Shinshar', categorie: MealCategory.DEJEUNER, prix: 3500, image: 'https://images.unsplash.com/photo-1603133872878-684f208fb84b?auto=format&fit=crop&q=80&w=800', description: 'Riz basmati + poulet, carpe ou shinshar. Sauce au choix : légumes, courgettes, aubergines, goyo, épinards, yassa, oseille, gombo, boulvanka, kinnebdo, feuilles de moringa.', contenu: {} },
    { nom: 'Riz / Couscous / Spaghetti Complet + Poulet / Carpe / Shinshar', categorie: MealCategory.DEJEUNER, prix: 4000, image: 'https://images.unsplash.com/photo-1603133872878-684f208fb84b?auto=format&fit=crop&q=80&w=800', description: 'Riz complet, couscous complet ou spaghetti complet + poulet, carpe ou shinshar. Sauce au choix.', contenu: {} },

    // ── Soupes ──
    { nom: 'Soupe Carpe ou Poulet + légumes + ¼ pain complet 1L', categorie: MealCategory.DINER, prix: 3000, image: 'https://images.unsplash.com/photo-1547592166-23ac45744acd?auto=format&fit=crop&q=80&w=800', description: 'Soupe carpe ou poulet + légumes + pomme de terre + ¼ pain complet. Allégée en sel et huile végétale.', contenu: {} },
    { nom: 'Soupe Pintade 1L', categorie: MealCategory.DINER, prix: 3500, image: 'https://images.unsplash.com/photo-1547592166-23ac45744acd?auto=format&fit=crop&q=80&w=800', description: 'Soupe pintade + légumes + pomme de terre + ¼ pain complet. Allégée en sel et huile végétale.', contenu: {} },

    // ── Sandwichs ──
    { nom: 'Sandwich Thon / Œufs + Crudités ¼', categorie: MealCategory.DEJEUNER, prix: 2000, image: 'https://images.unsplash.com/photo-1528735602780-2552fd46c7af?auto=format&fit=crop&q=80&w=800', description: 'Sandwich thon ou œufs + crudités (tomate, carotte, concombre) + sauce moutarde. ¼ miche.', contenu: {} },
    { nom: 'Sandwich Thon / Œufs + Crudités ½', categorie: MealCategory.DEJEUNER, prix: 3000, image: 'https://images.unsplash.com/photo-1528735602780-2552fd46c7af?auto=format&fit=crop&q=80&w=800', description: 'Sandwich thon ou œufs + crudités (tomate, carotte, concombre) + sauce moutarde. ½ miche.', contenu: {} },
    { nom: 'Sandwich Thon / Œufs Sans Salade ¼', categorie: MealCategory.DEJEUNER, prix: 1000, image: 'https://images.unsplash.com/photo-1528735602780-2552fd46c7af?auto=format&fit=crop&q=80&w=800', description: 'Sandwich thon ou œufs sans salade. ¼ miche.', contenu: {} },
    { nom: 'Sandwich Thon / Œufs Sans Salade ½', categorie: MealCategory.DEJEUNER, prix: 2000, image: 'https://images.unsplash.com/photo-1528735602780-2552fd46c7af?auto=format&fit=crop&q=80&w=800', description: 'Sandwich thon ou œufs sans salade. ½ miche.', contenu: {} },
    { nom: 'Sandwich Poulet / Filet + Crudités ¼', categorie: MealCategory.DEJEUNER, prix: 2500, image: 'https://images.unsplash.com/photo-1528735602780-2552fd46c7af?auto=format&fit=crop&q=80&w=800', description: 'Sandwich poulet ou filet de bœuf + crudités (tomate, carotte, concombre) + sauce moutarde. ¼ miche.', contenu: {} },
    { nom: 'Sandwich Poulet / Filet + Crudités ½', categorie: MealCategory.DEJEUNER, prix: 3500, image: 'https://images.unsplash.com/photo-1528735602780-2552fd46c7af?auto=format&fit=crop&q=80&w=800', description: 'Sandwich poulet ou filet de bœuf + crudités (tomate, carotte, concombre) + sauce moutarde. ½ miche.', contenu: {} },
    { nom: 'Sandwich Poulet / Filet Sans Salade ¼', categorie: MealCategory.DEJEUNER, prix: 1500, image: 'https://images.unsplash.com/photo-1528735602780-2552fd46c7af?auto=format&fit=crop&q=80&w=800', description: 'Sandwich poulet ou filet de bœuf sans salade. ¼ miche.', contenu: {} },
    { nom: 'Sandwich Poulet / Filet Sans Salade ½', categorie: MealCategory.DEJEUNER, prix: 2500, image: 'https://images.unsplash.com/photo-1528735602780-2552fd46c7af?auto=format&fit=crop&q=80&w=800', description: 'Sandwich poulet ou filet de bœuf sans salade. ½ miche.', contenu: {} },

    // ── Shawarma ──
    { nom: 'Shawarma Poulet / Filet sans Salade Mix', categorie: MealCategory.DEJEUNER, prix: 2500, image: 'https://images.unsplash.com/photo-1555939594-58d7cb561ad1?auto=format&fit=crop&q=80&w=800', description: 'Shawarma poulet ou filet de bœuf sans salade mix.', contenu: {} },
    { nom: 'Shawarma Poulet / Filet avec Salade Mix', categorie: MealCategory.DEJEUNER, prix: 4500, image: 'https://images.unsplash.com/photo-1555939594-58d7cb561ad1?auto=format&fit=crop&q=80&w=800', description: 'Shawarma poulet ou filet de bœuf avec salade mix (salade, tomate, carotte, concombre, avocat ou olives).', contenu: {} },

    // ── Jus de Fruits Nature ──
    { nom: 'Jus de Fruits Nature 0,5L', categorie: MealCategory.COLLATION, prix: 1000, image: 'https://images.unsplash.com/photo-1610970881699-44a5587cabec?auto=format&fit=crop&q=80&w=800', description: 'Jus de fruits nature sans sucre ajouté ni additif chimique. Saveur au choix : tangelo, pamplemousse, tangor, orange, mix fruits.', contenu: {} },
    { nom: 'Jus de Fruits Nature 1L', categorie: MealCategory.COLLATION, prix: 2000, image: 'https://images.unsplash.com/photo-1610970881699-44a5587cabec?auto=format&fit=crop&q=80&w=800', description: 'Jus de fruits nature sans sucre ajouté ni additif chimique (1L). Saveur au choix : tangelo, pamplemousse, tangor, orange, mix fruits.', contenu: {} },

    // ── Yaourts Maigres ──
    { nom: 'Yaourt Simple ou au Coco Râpée 350g', categorie: MealCategory.COLLATION, prix: 1500, image: 'https://images.unsplash.com/photo-1488477181946-6428a0291777?auto=format&fit=crop&q=80&w=800', description: 'Yaourt maigre allégé en sucre. Nature ou à la noix de coco râpée. Servi avec ou sans graines de Chia ou Lin.', contenu: {} },
    { nom: 'Yaourt aux Fruits ou Fruits & Coco Râpée 500g', categorie: MealCategory.COLLATION, prix: 2500, image: 'https://images.unsplash.com/photo-1488477181946-6428a0291777?auto=format&fit=crop&q=80&w=800', description: 'Yaourt maigre aux fruits ou fruits & noix de coco râpée. Allégé en sucre. Servi avec ou sans graines de Chia ou Lin.', contenu: {} },
    { nom: 'Yaourt aux Fruits & Granola 560g', categorie: MealCategory.COLLATION, prix: 3500, image: 'https://images.unsplash.com/photo-1488477181946-6428a0291777?auto=format&fit=crop&q=80&w=800', description: 'Yaourt maigre aux fruits & granola. Allégé en sucre. Servi avec ou sans graines de Chia ou Lin.', contenu: {} },
  ]

  let menusCreated = 0
  for (const m of menusData) {
    const exists = await prisma.menu.findFirst({ where: { nom: m.nom } })
    if (!exists) {
      await prisma.menu.create({ data: m as Parameters<typeof prisma.menu.create>[0]['data'] })
      menusCreated++
    }
  }
  console.log(`✓ ${menusCreated} menus créés (${menusData.length - menusCreated} existants)`)

  // ── Produits ───────────────────────────────────────────────────────────────
  const produitsData = [
    // CÉRÉALES
    {
      nom: 'Fonio bio du Burkina',
      description: 'Céréale ancestrale sans gluten, riche en fer, zinc et acides aminés essentiels. Idéal régime minceur et diabétiques.',
      categorie: ProductCategory.CEREALES, tags: ['cerealiers', 'minceur-equilibre'], prix: 3500, stock: 100,
      valeurNutritionnelle: {
        portionG: 30, energie: '118 kcal', proteines: '4 g', glucides: '24 g', sucres: '0.5 g',
        lipides: '0.5 g', satures: '0.1 g', fibres: '1.2 g', sel: '0 g',
        aminoAcides: [
          { nom: 'Méthionine', valeur: '1.8 g', pct: 72 },
          { nom: 'Cystéine',   valeur: '1.4 g', pct: 56 },
          { nom: 'Leucine',    valeur: '0.9 g', pct: 36 },
          { nom: 'Lysine',     valeur: '0.7 g', pct: 28 },
          { nom: 'Valine',     valeur: '0.6 g', pct: 24 },
        ],
      },
      composition: [
        { ingredient: 'Fonio décortiqué', quantite: '100%' },
      ],
    },
    {
      nom: 'Farine de patate douce orange',
      description: 'Farine naturelle à index glycémique bas, riche en bêta-carotène et vitamine A. Alternative saine à la farine blanche.',
      categorie: ProductCategory.CEREALES, tags: ['cerealiers', 'minceur-equilibre'], prix: 2800, stock: 80,
      valeurNutritionnelle: {
        portionG: 30, energie: '105 kcal', proteines: '1.5 g', glucides: '24 g', sucres: '4 g',
        lipides: '0.2 g', satures: '0.05 g', fibres: '2.5 g', sel: '0.02 g',
      },
      composition: [
        { ingredient: 'Patate douce orange séchée', quantite: '100%' },
      ],
    },
    {
      nom: 'Sorgho décortiqué bio',
      description: 'Grain sans gluten, riche en antioxydants, fibres et protéines végétales. En bouillie, couscous ou farine.',
      categorie: ProductCategory.CEREALES, tags: ['cerealiers'], prix: 2200, stock: 150,
      valeurNutritionnelle: {
        portionG: 50, energie: '172 kcal', proteines: '5.5 g', glucides: '36 g', sucres: '1 g',
        lipides: '1.8 g', satures: '0.3 g', fibres: '3.2 g', sel: '0 g',
      },
      composition: [
        { ingredient: 'Sorgho blanc décortiqué', quantite: '100%' },
      ],
    },
    {
      nom: 'Couscous de mil artisanal',
      description: 'Couscous traditionnel fait à la main à base de mil local. Pré-cuit et séché. Prêt en 5 minutes.',
      categorie: ProductCategory.CEREALES, tags: ['cerealiers'], prix: 3000, stock: 90,
      valeurNutritionnelle: {
        portionG: 80, energie: '290 kcal', proteines: '9 g', glucides: '58 g', sucres: '1.5 g',
        lipides: '3.5 g', satures: '0.6 g', fibres: '4 g', sel: '0 g',
      },
      composition: [
        { ingredient: 'Mil local', quantite: '95%' },
        { ingredient: 'Farine de mil', quantite: '5%' },
      ],
    },
    // BOISSONS
    {
      nom: 'Café baobab bio torréfié',
      description: 'Poudre de baobab torréfié. Vitamine C 6× supérieure à l\'orange. Sans caféine, goût acidulé et fruité.',
      categorie: ProductCategory.BOISSONS, tags: ['naturels-immunite'], prix: 4500, stock: 60,
      valeurNutritionnelle: {
        portionG: 10, energie: '22 kcal', proteines: '0.5 g', glucides: '5 g', sucres: '3.5 g',
        lipides: '0.1 g', satures: '0 g', fibres: '2.8 g', sel: '0.01 g',
      },
      composition: [
        { ingredient: 'Pulpe de baobab séchée', quantite: '100%' },
      ],
    },
    {
      nom: 'Infusion bio détox — 20 sachets',
      description: 'Mélange moringa, citronnelle, gingembre, menthe. Favorise la digestion, certifié bio.',
      categorie: ProductCategory.BOISSONS, tags: ['minceur-equilibre', 'naturels-immunite'], prix: 2500, stock: 120,
      valeurNutritionnelle: {
        portionG: 2, energie: '3 kcal', proteines: '0.2 g', glucides: '0.5 g', sucres: '0 g',
        lipides: '0 g', satures: '0 g', fibres: '0.3 g', sel: '0 g',
      },
      composition: [
        { ingredient: 'Feuilles de moringa', quantite: '40%' },
        { ingredient: 'Citronnelle', quantite: '25%' },
        { ingredient: 'Gingembre', quantite: '20%' },
        { ingredient: 'Menthe', quantite: '15%' },
      ],
    },
    {
      nom: 'Jus de bissap naturel 50cl',
      description: 'Jus d\'hibiscus sans sucre ajouté, pressé à froid. Réduit cholestérol et tension artérielle.',
      categorie: ProductCategory.BOISSONS, tags: ['frais', 'minceur-equilibre', 'naturels-immunite'], prix: 1500, stock: 200,
      valeurNutritionnelle: {
        portionG: 100, energie: '18 kcal', proteines: '0 g', glucides: '4.5 g', sucres: '4 g',
        lipides: '0 g', satures: '0 g', fibres: '0.1 g', sel: '0.01 g',
      },
      composition: [
        { ingredient: 'Fleurs d\'hibiscus', quantite: '100%' },
      ],
    },
    {
      nom: 'Jus de tamarin concentré',
      description: 'Concentré 100% naturel, reminéralisant et digestif. Diluer dans l\'eau ou en cuisine.',
      categorie: ProductCategory.BOISSONS, tags: ['frais', 'naturels-immunite'], prix: 2000, stock: 85,
      valeurNutritionnelle: {
        portionG: 30, energie: '72 kcal', proteines: '0.8 g', glucides: '18 g', sucres: '10 g',
        lipides: '0.2 g', satures: '0 g', fibres: '1.5 g', sel: '0.02 g',
      },
      composition: [
        { ingredient: 'Pulpe de tamarin', quantite: '100%' },
      ],
    },
    {
      nom: 'Eau de coco naturelle 33cl',
      description: 'Eau de coco pure, riche en électrolytes naturels. Isotonique naturelle après le sport.',
      categorie: ProductCategory.BOISSONS, tags: ['frais', 'naturels-immunite'], prix: 1200, stock: 300,
      valeurNutritionnelle: {
        portionG: 100, energie: '19 kcal', proteines: '0.2 g', glucides: '3.7 g', sucres: '2.6 g',
        lipides: '0.2 g', satures: '0.2 g', fibres: '1.1 g', sel: '0.1 g',
      },
      composition: [
        { ingredient: 'Eau de coco fraîche', quantite: '100%' },
      ],
    },
    // SANTÉ
    {
      nom: 'Miel naturel du Burkina 500g',
      description: 'Miel de brousse artisanal sans pesticides, non chauffé. Riche en enzymes et flavonoïdes.',
      categorie: ProductCategory.SANTE, tags: ['naturels-immunite'], prix: 5000, stock: 50,
      valeurNutritionnelle: {
        portionG: 15, energie: '47 kcal', proteines: '0 g', glucides: '12.5 g', sucres: '12.2 g',
        lipides: '0 g', satures: '0 g', fibres: '0 g', sel: '0 g',
      },
      composition: [
        { ingredient: 'Miel de brousse pur', quantite: '100%' },
      ],
    },
    {
      nom: 'Vinaigre d\'ail fermenté',
      description: 'Vinaigre de canne infusé à l\'ail noir fermenté. Antibactérien naturel, régule le cholestérol.',
      categorie: ProductCategory.SANTE, tags: ['minceur-equilibre', 'culinaires'], prix: 3000, stock: 75,
      valeurNutritionnelle: {
        portionG: 15, energie: '4 kcal', proteines: '0.1 g', glucides: '0.5 g', sucres: '0.2 g',
        lipides: '0 g', satures: '0 g', fibres: '0 g', sel: '0.01 g',
      },
      composition: [
        { ingredient: 'Vinaigre de canne', quantite: '80%' },
        { ingredient: 'Ail noir fermenté', quantite: '20%' },
      ],
    },
    {
      nom: 'Beurre de karité alimentaire 200g',
      description: 'Karité brut de première pression, usage alimentaire. Acides gras insaturés, excellent pour cuisson et salades.',
      categorie: ProductCategory.SANTE, tags: ['naturels-immunite', 'culinaires'], prix: 3500, stock: 65,
      valeurNutritionnelle: {
        portionG: 10, energie: '90 kcal', proteines: '0 g', glucides: '0 g', sucres: '0 g',
        lipides: '10 g', satures: '4.5 g', fibres: '0 g', sel: '0 g',
      },
      composition: [
        { ingredient: 'Beurre de karité vierge', quantite: '100%' },
      ],
    },
    {
      nom: 'Poudre de moringa bio 100g',
      description: '"Arbre miracle" : 9× plus de protéines que le yaourt, 25× plus de fer que les épinards. À ajouter aux smoothies.',
      categorie: ProductCategory.SANTE, tags: ['minceur-equilibre', 'naturels-immunite'], prix: 4000, stock: 90,
      valeurNutritionnelle: {
        portionG: 5, energie: '18 kcal', proteines: '2 g', glucides: '1.5 g', sucres: '0.5 g',
        lipides: '0.4 g', satures: '0 g', fibres: '1 g', sel: '0.03 g',
        aminoAcides: [
          { nom: 'Isoleucine', valeur: '0.3 g', pct: 88 },
          { nom: 'Leucine',    valeur: '0.5 g', pct: 75 },
          { nom: 'Lysine',     valeur: '0.3 g', pct: 65 },
          { nom: 'Méthionine', valeur: '0.1 g', pct: 40 },
          { nom: 'Thréonine',  valeur: '0.2 g', pct: 55 },
          { nom: 'Valine',     valeur: '0.4 g', pct: 70 },
        ],
      },
      composition: [
        { ingredient: 'Feuilles de moringa séchées', quantite: '100%' },
      ],
    },
    {
      nom: 'Vinaigrette légère citron-gingembre',
      description: 'Vinaigrette artisanale faible en calories : citron, gingembre, moutarde, vinaigre de cidre. Flacon 250ml.',
      categorie: ProductCategory.SANTE, tags: ['minceur-equilibre', 'culinaires'], prix: 2500, stock: 55,
      valeurNutritionnelle: {
        portionG: 15, energie: '22 kcal', proteines: '0.1 g', glucides: '1 g', sucres: '0.8 g',
        lipides: '2 g', satures: '0.3 g', fibres: '0 g', sel: '0.2 g',
      },
      composition: [
        { ingredient: 'Jus de citron', quantite: '35%' },
        { ingredient: 'Vinaigre de cidre', quantite: '30%' },
        { ingredient: 'Gingembre frais', quantite: '15%' },
        { ingredient: 'Huile d\'olive', quantite: '15%' },
        { ingredient: 'Moutarde', quantite: '5%' },
      ],
    },
    // FRAIS
    {
      nom: 'Yaourt nature artisanal 500g',
      description: 'Yaourt fermenté artisanalement au lait local. Probiotiques vivants, sans conservateurs.',
      categorie: ProductCategory.FRAIS, tags: ['frais'], prix: 1500, stock: 60,
      valeurNutritionnelle: {
        portionG: 125, energie: '75 kcal', proteines: '5 g', glucides: '8 g', sucres: '7 g',
        lipides: '2.5 g', satures: '1.5 g', fibres: '0 g', sel: '0.15 g',
      },
      composition: [
        { ingredient: 'Lait entier local', quantite: '98%' },
        { ingredient: 'Ferments lactiques', quantite: '2%' },
      ],
    },
    {
      nom: 'Salade de fruits tropicaux de saison',
      description: 'Fruits tropicaux découpés frais : mangue, papaye, ananas, banane. Préparé le matin, livré le jour même.',
      categorie: ProductCategory.FRAIS, tags: ['frais', 'minceur-equilibre'], prix: 1200, stock: 40,
      valeurNutritionnelle: {
        portionG: 150, energie: '85 kcal', proteines: '1 g', glucides: '20 g', sucres: '18 g',
        lipides: '0.3 g', satures: '0 g', fibres: '2.5 g', sel: '0 g',
      },
      composition: [
        { ingredient: 'Mangue', quantite: '30%' },
        { ingredient: 'Papaye', quantite: '25%' },
        { ingredient: 'Ananas', quantite: '25%' },
        { ingredient: 'Banane', quantite: '20%' },
      ],
    },
    {
      nom: 'Fromage de vache local 200g',
      description: 'Fromage frais artisanal de Banfora. Fabrication traditionnelle. Riche en protéines et calcium.',
      categorie: ProductCategory.FRAIS, tags: ['frais'], prix: 2200, stock: 25,
      valeurNutritionnelle: {
        portionG: 30, energie: '72 kcal', proteines: '5 g', glucides: '0.3 g', sucres: '0.3 g',
        lipides: '5.5 g', satures: '3.5 g', fibres: '0 g', sel: '0.3 g',
      },
      composition: [
        { ingredient: 'Lait de vache local', quantite: '98%' },
        { ingredient: 'Présure naturelle', quantite: '2%' },
      ],
    },
    // ÉPICES
    {
      nom: 'Épices du Sahel — mélange signature',
      description: 'Mélange exclusif de 7 épices : cumin, coriandre, gingembre, poivre, cardamome, piment, fenugrec. Pot 80g.',
      categorie: ProductCategory.EPICES, tags: ['culinaires'], prix: 2000, stock: 200,
      valeurNutritionnelle: {
        portionG: 3, energie: '8 kcal', proteines: '0.3 g', glucides: '1.3 g', sucres: '0.1 g',
        lipides: '0.3 g', satures: '0 g', fibres: '0.5 g', sel: '0.01 g',
      },
      composition: [
        { ingredient: 'Cumin', quantite: '20%' },
        { ingredient: 'Coriandre', quantite: '20%' },
        { ingredient: 'Gingembre', quantite: '15%' },
        { ingredient: 'Poivre noir', quantite: '15%' },
        { ingredient: 'Cardamome', quantite: '10%' },
        { ingredient: 'Piment', quantite: '10%' },
        { ingredient: 'Fenugrec', quantite: '10%' },
      ],
    },
    {
      nom: 'Piment de Kayès séché 50g',
      description: 'Piment local à saveur fruitée et chaleur douce-intense. Séché au soleil, broyé grossièrement.',
      categorie: ProductCategory.EPICES, tags: ['culinaires'], prix: 1200, stock: 180,
      valeurNutritionnelle: {
        portionG: 2, energie: '6 kcal', proteines: '0.2 g', glucides: '1 g', sucres: '0.5 g',
        lipides: '0.1 g', satures: '0 g', fibres: '0.4 g', sel: '0 g',
      },
      composition: [
        { ingredient: 'Piment de Kayès séché', quantite: '100%' },
      ],
    },
    {
      nom: 'Curcuma frais râpé 100g',
      description: 'Racines de curcuma fraîches cultivées au Burkina, conditionnées râpées. Anti-inflammatoire naturel.',
      categorie: ProductCategory.EPICES, tags: ['culinaires', 'naturels-immunite'], prix: 1800, stock: 70,
      valeurNutritionnelle: {
        portionG: 5, energie: '16 kcal', proteines: '0.4 g', glucides: '3 g', sucres: '0.3 g',
        lipides: '0.2 g', satures: '0 g', fibres: '0.5 g', sel: '0 g',
      },
      composition: [
        { ingredient: 'Racine de curcuma fraîche', quantite: '100%' },
      ],
    },
  ]

  let produitsCreated = 0
  let produitsUpdated = 0
  for (const p of produitsData) {
    const exists = await prisma.produit.findFirst({ where: { nom: p.nom } })
    if (!exists) {
      await prisma.produit.create({ data: p })
      produitsCreated++
    } else {
      await prisma.produit.update({
        where: { id: exists.id },
        data: { valeurNutritionnelle: p.valeurNutritionnelle ?? undefined, composition: p.composition ?? undefined },
      })
      produitsUpdated++
    }
  }
  console.log(`✓ ${produitsCreated} produits créés, ${produitsUpdated} mis à jour`)

  // ── Articles ───────────────────────────────────────────────────────────────
  const admin = await prisma.user.findUnique({ where: { email: 'admin@miamdiet.com' } })
  if (!admin) throw new Error('Admin introuvable')

  const articlesData = [
    {
      titre: 'Le fonio : la super-céréale africaine que vous ne connaissez pas encore',
      slug: 'fonio-super-cereale-africaine',
      extrait: 'Cultivé depuis 5 000 ans en Afrique de l\'Ouest, le fonio est bien plus qu\'une céréale. Découvrez pourquoi les nutritionnistes du monde entier s\'y intéressent.',
      contenu: `Le fonio (Digitaria exilis) est l'une des plus anciennes céréales cultivées en Afrique de l'Ouest. Au Burkina Faso, il constitue depuis des millénaires la base de nombreux repas traditionnels.

**Pourquoi le fonio est exceptionnel**

Contrairement aux céréales modernes, le fonio présente une composition nutritionnelle remarquable :
- **Sans gluten** : idéal pour les personnes intolérantes
- **Acides aminés essentiels** : méthionine et cystéine, absents du blé et du riz
- **Index glycémique bas** : énergie progressive, parfait pour les diabétiques
- **Riche en fer et zinc** : essentiel contre l'anémie

**Comment le cuisiner ?**

Rincez le fonio, cuisez dans 2× son volume d'eau pendant 5 minutes. Texture légèrement granuleuse, s'accompagne de sauces, légumes ou poisson.

Chez MIAM DIET, nous l'intégrons dans nos programmes MINCEUR et SANTÉ : bouillie au petit-déjeuner, couscous au déjeuner, soupe légère au dîner.`,
      publie: true,
    },
    {
      titre: '5 recettes minceur à base de produits burkinabè',
      slug: '5-recettes-minceur-produits-burkinabe',
      extrait: 'Perdre du poids ne rime pas avec manger fade. Ces 5 recettes utilisent des ingrédients locaux, délicieux et scientifiquement validés pour la perte de poids.',
      contenu: `La perte de poids durable repose sur un principe simple : moins de calories, suffisamment de nutriments. Voici 5 recettes minceur 100% burkinabè.

**1. Smoothie bissap-gingembre (matin)**
200ml jus de bissap non sucré, gingembre frais, citron, glaçons. 45 calories, anthocyanines qui favorisent le métabolisme.

**2. Salade de fonio aux légumes verts (déjeuner)**
150g fonio cuit, concombre, tomates, persil, citron, 1 c. huile. 320 calories, protéines complètes, fibres rassasiantes.

**3. Soupe de moringa et légumes (dîner)**
Bouillon léger, 1 c. poudre de moringa, épinards, carottes. 180 calories, densité nutritionnelle maximale.

**4. Noix de cajou-baobab (16h)**
30g cajou + verre d'eau de baobab. 200 calories, coupe la faim jusqu'au dîner.

**5. Tisane minceur du soir**
Citronnelle, gingembre, moringa, citron. 0 calorie, drainage naturel.

Ces recettes correspondent exactement à notre programme **DÉTOX MINCEUR 21 jours**.`,
      publie: true,
    },
    {
      titre: 'Diabète et alimentation au Burkina Faso : ce que votre médecin ne vous dit pas',
      slug: 'diabete-alimentation-burkina-faso',
      extrait: 'Le diabète de type 2 touche 12% des adultes au Burkina Faso. L\'alimentation locale peut être votre meilleure alliée.',
      contenu: `Le diabète de type 2 est devenu une épidémie silencieuse au Burkina Faso. L'urbanisation et les aliments ultra-transformés importés en sont les principales causes.

**Les aliments locaux à index glycémique bas**

| Aliment | Index glycémique |
|---------|-----------------|
| Fonio | 58 |
| Sorgho | 55 |
| Haricots niébé | 42 |
| Patate douce | 63 |
| Riz blanc | 73 (à limiter) |

**3 changements simples**

1. Remplacez le riz blanc par du fonio ou du sorgho
2. Buvez du bissap non sucré au lieu des jus industriels
3. Ajoutez des haricots niébé à chaque repas pour ralentir l'absorption du sucre

Notre programme **SANTÉ** est conçu pour les personnes diabétiques, en collaboration avec des nutritionnistes locaux.`,
      publie: true,
    },
    {
      titre: 'Le jeûne du Ramadan : comment rompre le jeûne intelligemment',
      slug: 'ramadan-nutrition-rompre-jeune',
      extrait: 'Durant le Ramadan, le corps subit des changements métaboliques importants. Voici comment bien s\'alimenter à l\'Iftar pour maintenir son énergie.',
      contenu: `Le Ramadan présente des défis nutritionnels spécifiques. En Afrique de l'Ouest où les températures dépassent 40°C, ces défis sont amplifiés.

**L'Iftar idéal selon MIAM DIET**

1. **Dattes (2-3)** : sucres naturels pour normaliser la glycémie
2. **Soupe légère** : réhydrate et prépare l'estomac
3. **Protéines maigres** : poulet, poisson, légumineuses
4. **Légumes** : fibres pour ralentir l'absorption
5. **Glucides complexes** : fonio, mil, sorgho — pas de riz blanc

**À éviter** : fritures, sucreries, sodas sucrés

Notre **menu Iftar complet** est formulé par notre nutritionniste : dattes, harira, jus de tamarin, riz au poulet. 820 calories parfaitement équilibrées.`,
      publie: true,
    },
    {
      titre: 'Pourquoi le moringa est l\'arbre miracle de votre santé',
      slug: 'moringa-arbre-miracle-sante',
      extrait: 'Le moringa pousse partout au Burkina Faso mais reste sous-utilisé. Sa composition nutritionnelle dépasse les "super-aliments" importés vendus à prix d\'or.',
      contenu: `Le moringa est un arbre que vous avez probablement vu sans jamais savoir que ses feuilles constituent l'un des aliments les plus nutritifs au monde.

**Composition pour 100g de feuilles fraîches**

- Protéines : 9g (vs 3,5g épinards)
- Fer : 4mg (25× plus que les épinards)
- Vitamine C : 220mg (7× plus que l'orange)
- Calcium : 440mg (4× plus que le lait)

**Comment l'utiliser**

En poudre : 1 c. à café dans un smoothie le matin, ou dans une sauce en fin de cuisson.
En feuilles fraîches : soupes, salades, omelettes.

**Pour qui ?**

Femmes enceintes, enfants en croissance, personnes anémiques, diabétiques.

Notre **poudre de moringa bio** est cueillie et séchée à basse température pour préserver tous les nutriments.`,
      publie: true,
    },
    {
      titre: 'Programme rééquilibrage alimentaire 30 jours : votre plan semaine par semaine',
      slug: 'programme-reequilibrage-alimentaire-30-jours',
      extrait: 'Un rééquilibrage alimentaire n\'est pas un régime. C\'est une transformation durable de vos habitudes. Notre protocole 30 jours adapté à la cuisine burkinabè.',
      contenu: `Le rééquilibrage alimentaire ne se concentre pas sur la restriction calorique mais sur la qualité et la régularité. Pas d'effet yoyo.

**Semaine 1 — Nettoyage**
Supprimer : sodas, biscuits, pain blanc, friture quotidienne.
Ajouter : 2L d'eau/jour, tisane de moringa matin, 1 fruit au goûter.

**Semaine 2 — Rééquilibrage des macronutriments**
La règle de l'assiette MIAM :
- 1/2 assiette : légumes
- 1/4 assiette : protéines
- 1/4 assiette : glucides complexes (fonio, sorgho, patate douce)

**Semaine 3 — Gestion des fringales**
Fringales : eau, noix de cajou, fruit. Jamais de sucre blanc.

**Semaine 4 — Ancrage et autonomie**
Évaluez vos progrès : énergie, sommeil, digestion, humeur.

Notre programme **RE-ÉQUILIBRAGE 30 jours** reprend exactement ce protocole avec des menus préparés par notre équipe.`,
      publie: false,
    },
  ]

  let articlesCreated = 0
  for (const a of articlesData) {
    const exists = await prisma.article.findUnique({ where: { slug: a.slug } })
    if (!exists) {
      await prisma.article.create({ data: { ...a, auteurId: admin.id } })
      articlesCreated++
    }
  }
  console.log(`✓ ${articlesCreated} articles créés (${articlesData.length - articlesCreated} existants)`)

  // ── Programmes ────────────────────────────────────────────────────────────
  const programmesData = [
    {
      slug: 'maintien', nom: 'Pack Maintien',
      tagline: 'Stabilisez vos acquis',
      description: 'Pour celles et ceux qui ont atteint leur objectif et veulent conserver leurs résultats tout en mangeant équilibré.',
      icon: '🎯', couleur: '#1f3817', couleurFond: '#f0f7ed',
      badge: null,
      consultationRequise: false,
      formules: [
        { nom: 'Petit Déjeuner', duree: 21, prix: 80000, categoriesRepas: ['PETIT_DEJEUNER'] },
        { nom: 'Déjeuner', duree: 21, prix: 90000, categoriesRepas: ['DEJEUNER'] },
        { nom: 'Dîner', duree: 21, prix: 80000, categoriesRepas: ['DINER'] },
        { nom: 'Déjeuner + Dîner', duree: 21, prix: 170000, repasInclus: 42, categoriesRepas: ['DEJEUNER', 'DINER'] },
        { nom: 'Petit Déjeuner + Déjeuner + Dîner', duree: 21, prix: 250000, repasInclus: 63, categoriesRepas: ['PETIT_DEJEUNER', 'DEJEUNER', 'DINER'] },
        { nom: 'Petit Déjeuner', duree: 7, prix: 28000, categoriesRepas: ['PETIT_DEJEUNER'] },
        { nom: 'Déjeuner', duree: 7, prix: 31500, categoriesRepas: ['DEJEUNER'] },
        { nom: 'Dîner', duree: 7, prix: 28000, categoriesRepas: ['DINER'] },
        { nom: 'Salade Complète', duree: 7, prix: 31500, categoriesRepas: ['DEJEUNER'] },
        { nom: 'Petit Déjeuner', duree: 5, prix: 20000, categoriesRepas: ['PETIT_DEJEUNER'] },
        { nom: 'Déjeuner', duree: 5, prix: 22500, categoriesRepas: ['DEJEUNER'] },
        { nom: 'Dîner', duree: 5, prix: 20000, categoriesRepas: ['DINER'] },
        { nom: 'Salade Complète', duree: 5, prix: 22500, categoriesRepas: ['DEJEUNER'] },
      ],
    },
    {
      slug: 'detox', nom: 'Challenge Détox',
      tagline: 'Purifiez votre corps',
      description: 'Un challenge pour éliminer les toxines, réduire les inflammations et retrouver de l\'énergie avec des recettes simples à base de produits locaux.',
      icon: '🌿', couleur: '#ff6b4a', couleurFond: '#fff5f0',
      consultationRequise: true,
      formules: [
        { nom: 'Cuisiner soi-même', duree: 21, prix: 40000, description: 'Cuisiner sainement avec des recettes faciles à reproduire.', typeLivraison: 'AUTONOME', categoriesRepas: [] },
        { nom: 'Livraison Petit Déjeuner + Déjeuner', duree: 21, prix: 110000, typeLivraison: 'LIVRAISON', categoriesRepas: ['PETIT_DEJEUNER', 'DEJEUNER'] },
        { nom: 'Livraison Déjeuner + Dîner', duree: 21, prix: 110000, typeLivraison: 'LIVRAISON', categoriesRepas: ['DEJEUNER', 'DINER'] },
        { nom: 'Livraison Petit Déjeuner + Déjeuner + Dîner', duree: 21, prix: 155000, repasInclus: 63, typeLivraison: 'LIVRAISON', categoriesRepas: ['PETIT_DEJEUNER', 'DEJEUNER', 'DINER'] },
      ],
    },
    {
      slug: 'sante', nom: 'Pack Santé',
      tagline: 'Équilibre & vitalité',
      description: 'Un programme supervisé pour les personnes avec des pathologies spécifiques (diabète, hypertension). Consultation nutritionnelle obligatoire avant souscription.',
      icon: '❤️', couleur: '#437032', couleurFond: '#eef6ea',
      badge: 'Consultation requise',
      consultationRequise: true,
      formules: [
        { nom: 'Petit Déjeuner + Déjeuner + Dîner', duree: 21, prix: 230000, repasInclus: 63, categoriesRepas: ['PETIT_DEJEUNER', 'DEJEUNER', 'DINER'] },
        { nom: 'Déjeuner + Dîner', duree: 21, prix: 160000, repasInclus: 42, categoriesRepas: ['DEJEUNER', 'DINER'] },
        { nom: 'Petit Déjeuner', duree: 21, prix: 84000, categoriesRepas: ['PETIT_DEJEUNER'] },
        { nom: 'Déjeuner', duree: 21, prix: 95000, categoriesRepas: ['DEJEUNER'] },
        { nom: 'Dîner', duree: 21, prix: 84000, categoriesRepas: ['DINER'] },
        { nom: 'Petit Déjeuner + Déjeuner + Dîner', duree: 30, prix: 330000, repasInclus: 90, categoriesRepas: ['PETIT_DEJEUNER', 'DEJEUNER', 'DINER'] },
        { nom: 'Déjeuner + Dîner', duree: 30, prix: 230000, repasInclus: 60, categoriesRepas: ['DEJEUNER', 'DINER'] },
        { nom: 'Petit Déjeuner', duree: 30, prix: 120000, categoriesRepas: ['PETIT_DEJEUNER'] },
        { nom: 'Déjeuner', duree: 30, prix: 142000, categoriesRepas: ['DEJEUNER'] },
        { nom: 'Dîner', duree: 30, prix: 120000, categoriesRepas: ['DINER'] },
      ],
    },
  ]

  for (const p of programmesData) {
    const { formules, ...progData } = p
    const prog = await prisma.programme.upsert({
      where: { slug: p.slug },
      update: progData,
      create: progData,
    })

    // Seed formules pour ce programme
    const existingFormules = await prisma.programmeFormule.findMany({ where: { programmeId: prog.id } })
    for (let i = 0; i < formules.length; i++) {
      const f = formules[i]
      const exists = existingFormules[i]
      const data = { ...f, programmeId: prog.id, ordre: i, actif: true }
      if (exists) {
        await prisma.programmeFormule.update({ where: { id: exists.id }, data })
      } else {
        await prisma.programmeFormule.create({ data })
      }
    }
    // Supprimer les formules en trop si la liste a réduit
    if (existingFormules.length > formules.length) {
      for (let i = formules.length; i < existingFormules.length; i++) {
        await prisma.programmeFormule.delete({ where: { id: existingFormules[i].id } })
      }
    }

    // Seed messages de notification
    const messagesData = [
      { declencheur: 'SOUSCRIPTION', canal: 'EMAIL', sujet: `Confirmation — ${progData.nom}`, corps: `Bonjour,\n\nVotre souscription au ${progData.nom} a bien été prise en compte.\n\nÉquipe Miam Diet` },
      { declencheur: 'SOUSCRIPTION', canal: 'WHATSAPP', corps: `✅ Souscription confirmée au ${progData.nom} Miam Diet ! Vous recevrez bientôt vos premiers repas.` },
      { declencheur: 'EXPIRATION', canal: 'EMAIL', sujet: `Votre ${progData.nom} arrive à expiration`, corps: `Bonjour,\n\nVotre programme arrive bientôt à terme. Renouvelez dès maintenant pour continuer vos progrès.\n\nÉquipe Miam Diet` },
      { declencheur: 'EXPIRATION', canal: 'WHATSAPP', corps: `⏳ Votre ${progData.nom} se termine bientôt. Souhaitez-vous le renouveler ?` },
      { declencheur: 'RENOUVELLEMENT', canal: 'EMAIL', sujet: `Renouvellement — ${progData.nom}`, corps: `Bonjour,\n\nVotre abonnement au ${progData.nom} a été renouvelé avec succès.\n\nÉquipe Miam Diet` },
      { declencheur: 'RENOUVELLEMENT', canal: 'WHATSAPP', corps: `🔄 Bonne nouvelle ! Votre ${progData.nom} a été renouvelé automatiquement.` },
    ]
    for (const msg of messagesData) {
      await prisma.programmeMessage.upsert({
        where: { id: `msg-${prog.slug}-${msg.declencheur}-${msg.canal}` },
        update: { ...msg, programmeId: prog.id },
        create: { id: `msg-${prog.slug}-${msg.declencheur}-${msg.canal}`, ...msg, programmeId: prog.id },
      })
    }

    // Seed rappels
    const rappelsData = [
      { declencheur: 'J-7', canal: 'WHATSAPP' },
      { declencheur: 'J-7', canal: 'EMAIL' },
      { declencheur: 'J-3', canal: 'WHATSAPP' },
      { declencheur: 'J-1', canal: 'WHATSAPP' },
    ]
    for (const r of rappelsData) {
      await prisma.programmeRappel.upsert({
        where: { id: `rappel-${prog.slug}-${r.declencheur}-${r.canal}` },
        update: { ...r, programmeId: prog.id },
        create: { id: `rappel-${prog.slug}-${r.declencheur}-${r.canal}`, ...r, programmeId: prog.id },
      })
    }

    // Seed images (placeholders — à remplacer par des vraies photos plus tard)
    const imagesData = [
      { url: `https://images.unsplash.com/photo-1498837167922-d075dd25d352?auto=format&fit=crop&w=1200&q=80`, leg: 'hero', ordre: 0 },
      { url: `https://images.unsplash.com/photo-1490645935967-10de6ba17061?auto=format&fit=crop&w=600&q=80`, leg: 'card', ordre: 1 },
    ]
    for (const img of imagesData) {
      await prisma.programmeImage.upsert({
        where: { id: `img-${prog.slug}-${img.leg}` },
        update: { ...img, programmeId: prog.id },
        create: { id: `img-${prog.slug}-${img.leg}`, ...img, programmeId: prog.id },
      })
    }

  }
  console.log('✓ Programmes, formules, messages, rappels créés')

  // ── Recettes ────────────────────────────────────────────────────────────────
  const recettesData = [
    {
      slug: 'bouillie-fonio-lait',
      titre: 'Bouillie de fonio au lait',
      sousTitre: 'Petit-déjeuner énergétique',
      intro: 'Une bouillie onctueuse au fonio, parfaite pour bien démarrer la journée.',
      image: 'https://images.unsplash.com/photo-1579954115560-575971439903?auto=format&fit=crop&q=80&w=800',
      emoji: '🥣',
      couleurFond: '#fff0c9',
      typeRepas: 'PETIT_DEJ',
      cuisine: 'Burkinabè',
      portions: 2,
      tempsPrepa: 10,
      tempsCuisson: 15,
      difficulte: 1,
      astuceChef: 'Ajoutez une pincée de cannelle pour plus de saveur.',
      statut: 'PUBLISHED',
      isFeatured: true,
      tags: ['cerealiers', 'minceur-equilibre'],
      etapes: JSON.parse('[{"n":1,"title":"Rincer le fonio","description":"Rincer abondamment à l\'eau froide dans une passoire fine."},{"n":2,"title":"Cuire le fonio","description":"Verser le fonio dans 2x son volume d\'eau bouillante. Cuire 10 min à feu doux."},{"n":3,"title":"Ajouter le lait","description":"Incorporer le lait chaud, remuer jusqu\'à consistance crémeuse."},{"n":4,"title":"Servir","description":"Verser dans des bols, ajouter une cuillère de miel."}]'),
    },
    {
      slug: 'salade-fonio-legumes',
      titre: 'Salade de fonio aux légumes verts',
      sousTitre: 'Déjeuner léger & équilibré',
      intro: 'Une salade complète et rafraîchissante, riche en fibres et en protéines.',
      image: 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&q=80&w=800',
      emoji: '🥗',
      couleurFond: '#e8f5e9',
      typeRepas: 'DEJEUNER',
      cuisine: 'Burkinabè',
      portions: 2,
      tempsPrepa: 15,
      tempsCuisson: 10,
      difficulte: 2,
      astuceChef: 'Ajoutez des dés de mangue verte pour une touche sucrée-acidulée.',
      statut: 'PUBLISHED',
      isFeatured: true,
      tags: ['cerealiers', 'minceur-equilibre', 'frais'],
      etapes: JSON.parse('[{"n":1,"title":"Cuire le fonio","description":"Cuire le fonio dans de l\'eau salée 8 min. Égoutter et laisser refroidir."},{"n":2,"title":"Préparer les légumes","description":"Couper concombre, tomates cerise, oignon rouge en petits dés."},{"n":3,"title":"Assaisonner","description":"Mélanger jus de citron, huile d\'olive, sel, poivre."},{"n":4,"title":"Assembler","description":"Mélanger le fonio refroidi avec les légumes et la vinaigrette."}]'),
    },
    {
      slug: 'soupe-moringa',
      titre: 'Soupe de moringa et légumes',
      sousTitre: 'Dîner détox & vitaminé',
      intro: 'Une soupe légère et nutritive riche en fer et en vitamines.',
      image: 'https://images.unsplash.com/photo-1547592166-23ac45744acd?auto=format&fit=crop&q=80&w=800',
      emoji: '🍜',
      couleurFond: '#e0f2f1',
      typeRepas: 'DINER',
      cuisine: 'Burkinabè',
      portions: 4,
      tempsPrepa: 10,
      tempsCuisson: 25,
      difficulte: 1,
      astuceChef: 'Ajoutez la poudre de moringa en fin de cuisson pour préserver ses nutriments.',
      statut: 'PUBLISHED',
      isFeatured: true,
      tags: ['naturels-immunite', 'minceur-equilibre'],
      etapes: JSON.parse('[{"n":1,"title":"Faire revenir les oignons","description":"Faire revenir l\'oignon émincé dans un peu d\'huile."},{"n":2,"title":"Ajouter les légumes","description":"Ajouter carottes, courgettes et pommes de terre coupées en dés."},{"n":3,"title":"Cuire le bouillon","description":"Couvrir d\'eau, ajouter le bouillon cube, cuire 20 min."},{"n":4,"title":"Ajouter le moringa","description":"Hors du feu, ajouter la poudre de moringa et mélanger."}]'),
    },
    {
      slug: 'poisson-braise-herbes',
      titre: 'Poisson braisé aux herbes du Sahel',
      sousTitre: 'Dîner protéiné & savoureux',
      intro: 'Un poisson entier mariné aux herbes fraîches, grillé à la perfection.',
      image: 'https://images.unsplash.com/photo-1519708227418-c8fd9a32b7a2?auto=format&fit=crop&q=80&w=800',
      emoji: '🐟',
      couleurFond: '#fff3e0',
      typeRepas: 'DINER',
      cuisine: 'Burkinabè',
      portions: 2,
      tempsPrepa: 20,
      tempsCuisson: 30,
      difficulte: 3,
      astuceChef: 'Marinez au moins 2h pour que les saveurs pénètrent bien la chair.',
      statut: 'PUBLISHED',
      isFeatured: false,
      tags: ['frais', 'culinaires'],
      etapes: JSON.parse('[{"n":1,"title":"Préparer la marinade","description":"Mixer persil, coriandre, ail, gingembre, jus de citron."},{"n":2,"title":"Mariner le poisson","description":"Badigeonner le poisson de marinade, laisser reposer."},{"n":3,"title":"Griller","description":"Griller le poisson au four ou au barbecue 15 min de chaque côté."},{"n":4,"title":"Servir","description":"Accompagner de riz ou de légumes vapeur."}]'),
    },
    {
      slug: 'jus-bissap-gingembre',
      titre: 'Jus de bissap au gingembre',
      sousTitre: 'Boisson rafraîchissante',
      intro: 'Le bissap, riche en antioxydants, relevé d\'une touche de gingembre frais.',
      image: 'https://images.unsplash.com/photo-1544145945-f90425340c7e?auto=format&fit=crop&q=80&w=800',
      emoji: '🍹',
      couleurFond: '#fce4ec',
      typeRepas: 'BOISSON',
      cuisine: 'Burkinabè',
      portions: 6,
      tempsPrepa: 10,
      tempsCuisson: 20,
      difficulte: 1,
      astuceChef: 'Filtrez à travers un linge fin pour un jus bien clair.',
      statut: 'PUBLISHED',
      isFeatured: false,
      tags: ['naturels-immunite', 'minceur-equilibre', 'frais'],
      etapes: JSON.parse('[{"n":1,"title":"Infuser le bissap","description":"Faire bouillir les fleurs de bissap dans 1L d\'eau 15 min."},{"n":2,"title":"Ajouter le gingembre","description":"Râper le gingembre, l\'ajouter à l\'infusion chaude."},{"n":3,"title":"Sucrer et filtrer","description":"Ajouter le sucre de canne, filtrer. Laisser refroidir."},{"n":4,"title":"Servir frais","description":"Verser sur des glaçons, décorer de menthe."}]'),
    },
    {
      slug: 'omelette-epices',
      titre: 'Omelette aux épices du Sahel',
      sousTitre: 'Petit-déjeuner rapide & protéiné',
      intro: 'Une omelette moelleuse aux épices locales, prête en 10 minutes.',
      image: 'https://images.unsplash.com/photo-1525351484163-7529414344d8?auto=format&fit=crop&q=80&w=800',
      emoji: '🍳',
      couleurFond: '#fff8e1',
      typeRepas: 'PETIT_DEJ',
      cuisine: 'Burkinabè',
      portions: 1,
      tempsPrepa: 5,
      tempsCuisson: 8,
      difficulte: 1,
      astuceChef: 'N\'oubliez pas le piment en poudre pour une touche locale.',
      statut: 'PUBLISHED',
      isFeatured: false,
      tags: ['culinaires', 'frais'],
      etapes: JSON.parse('[{"n":1,"title":"Battre les œufs","description":"Battre 3 œufs avec sel, poivre, cumin et coriandre."},{"n":2,"title":"Cuire l\'omelette","description":"Verser dans une poêle chaude huilée. Cuire 3-4 min de chaque côté."},{"n":3,"title":"Servir","description":"Accompagner de pain de mil ou de fonio."}]'),
    },
    {
      slug: 'yaourt-miel-fruits',
      titre: 'Yaourt au miel et fruits tropicaux',
      sousTitre: 'Petit-déjeuner gourmand & sain',
      intro: 'Un yaourt artisanal nappé de miel du Burkina et de fruits frais.',
      image: 'https://images.unsplash.com/photo-1488477181946-6428a0291777?auto=format&fit=crop&q=80&w=800',
      emoji: '🥛',
      couleurFond: '#e8f5e9',
      typeRepas: 'PETIT_DEJ',
      cuisine: 'Burkinabè',
      portions: 1,
      tempsPrepa: 5,
      tempsCuisson: 0,
      difficulte: 1,
      astuceChef: 'Utilisez du miel naturel de wèrè pour un goût authentique.',
      statut: 'PUBLISHED',
      isFeatured: false,
      tags: ['frais', 'naturels-immunite'],
      etapes: JSON.parse('[{"n":1,"title":"Préparer les fruits","description":"Couper la mangue, la papaye et la banane en dés."},{"n":2,"title":"Monter le yaourt","description":"Verser le yaourt dans un bol."},{"n":3,"title":"Ajouter les toppings","description":"Disposer les fruits, arroser de miel."}]'),
    },
    {
      slug: 'riz-gras-legumes',
      titre: 'Riz au gras et légumes',
      sousTitre: 'Déjeuner complet & traditionnel',
      intro: 'Un riz parfumé cuit dans un bouillon de viande aux épices et légumes de saison.',
      image: 'https://images.unsplash.com/photo-1603133872878-684f208fb84b?auto=format&fit=crop&q=80&w=800',
      emoji: '🍚',
      couleurFond: '#fff8e1',
      typeRepas: 'DEJEUNER',
      cuisine: 'Burkinabè',
      portions: 4,
      tempsPrepa: 15,
      tempsCuisson: 35,
      difficulte: 2,
      astuceChef: 'Faites griller le riz à sec avant d\'ajouter le bouillon pour plus de saveur.',
      statut: 'PUBLISHED',
      isFeatured: false,
      tags: ['cerealiers', 'culinaires'],
      etapes: JSON.parse('[{"n":1,"title":"Préparer le bouillon","description":"Faire revenir la viande avec oignon, ail et épices."},{"n":2,"title":"Ajouter l\'eau","description":"Couvrir d\'eau, ajouter les légumes coupés. Cuire 20 min."},{"n":3,"title":"Cuire le riz","description":"Ajouter le riz, couvrir et cuire 15 min à feu doux."},{"n":4,"title":"Servir","description":"Dresser dans un plat, décorer de persil frais."}]'),
    },
    {
      slug: 'jus-detox-concombre-menthe',
      titre: 'Jus détox concombre-menthe',
      sousTitre: 'Boisson drainante',
      intro: 'Un jus vert rafraîchissant pour purifier l\'organisme naturellement.',
      image: 'https://images.unsplash.com/photo-1544145945-f90425340c7e?auto=format&fit=crop&q=80&w=800',
      emoji: '🥒',
      couleurFond: '#e0f2f1',
      typeRepas: 'BOISSON',
      cuisine: 'Burkinabè',
      portions: 2,
      tempsPrepa: 10,
      tempsCuisson: 0,
      difficulte: 1,
      astuceChef: 'Ajoutez un peu de gingembre pour un effet brûle-graisses.',
      statut: 'PUBLISHED',
      isFeatured: false,
      tags: ['minceur-equilibre', 'naturels-immunite'],
      etapes: JSON.parse('[{"n":1,"title":"Mixer","description":"Mixer concombre, menthe fraîche, jus de citron et gingembre."},{"n":2,"title":"Ajouter de l\'eau","description":"Ajouter un verre d\'eau, bien mélanger."},{"n":3,"title":"Servir","description":"Verser sur des glaçons. Boire immédiatement."}]'),
    },
    {
      slug: 'beignets-patate-douce',
      titre: 'Beignets de patate douce au four',
      sousTitre: 'Snack sain & croustillant',
      intro: 'Des beignets cuits au four, sans friture, pour un plaisir léger.',
      image: 'https://images.unsplash.com/photo-1558961363-fa8fdf82db35?auto=format&fit=crop&q=80&w=800',
      emoji: '🍠',
      couleurFond: '#f3e5f5',
      typeRepas: 'SNACK',
      cuisine: 'Burkinabè',
      portions: 4,
      tempsPrepa: 15,
      tempsCuisson: 25,
      difficulte: 2,
      astuceChef: 'Ajoutez une pincée de muscade pour parfumer la pâte.',
      statut: 'PUBLISHED',
      isFeatured: false,
      tags: ['frais', 'minceur-equilibre'],
      etapes: JSON.parse('[{"n":1,"title":"Préparer la purée","description":"Cuire les patates douces à l\'eau, réduire en purée."},{"n":2,"title":"Assaisonner","description":"Mélanger la purée avec œuf, farine, épices."},{"n":3,"title":"Former les beignets","description":"Façonner des petites galettes."},{"n":4,"title":"Cuire au four","description":"Enfourner à 180°C 20 min jusqu\'à doré."}]'),
    },
    {
      slug: 'infusion-moringa-citronnelle',
      titre: 'Infusion moringa-citronnelle',
      sousTitre: 'Boisson bien-être du soir',
      intro: 'Une tisane apaisante pour renforcer l\'immunité et bien digérer.',
      image: 'https://images.unsplash.com/photo-1556679343-c7306c1976bc?auto=format&fit=crop&q=80&w=800',
      emoji: '🍵',
      couleurFond: '#e8f5e9',
      typeRepas: 'BOISSON',
      cuisine: 'Burkinabè',
      portions: 2,
      tempsPrepa: 5,
      tempsCuisson: 7,
      difficulte: 1,
      astuceChef: 'Laissez infuser 7 min pour libérer tous les principes actifs.',
      statut: 'PUBLISHED',
      isFeatured: false,
      tags: ['naturels-immunite'],
      etapes: JSON.parse('[{"n":1,"title":"Faire bouillir l\'eau","description":"Porter 500ml d\'eau à ébullition."},{"n":2,"title":"Ajouter les plantes","description":"Ajouter la poudre de moringa et la citronnelle fraîche."},{"n":3,"title":"Infuser","description":"Laisser infuser 7 min. Filtrer."},{"n":4,"title":"Déguster","description":"Boire chaud, éventuellement sucré au miel."}]'),
    },
    {
      slug: 'epinards-ail-vinaigrette',
      titre: 'Épinards à l\'ail et vinaigrette maison',
      sousTitre: 'Accompagnement léger',
      intro: 'Des épinards sautés à l\'ail, relevés d\'une vinaigrette maison.',
      image: 'https://images.unsplash.com/photo-1576045057995-568f588f82fb?auto=format&fit=crop&q=80&w=800',
      emoji: '🥬',
      couleurFond: '#e8f5e9',
      typeRepas: 'DINER',
      cuisine: 'Burkinabè',
      portions: 2,
      tempsPrepa: 5,
      tempsCuisson: 8,
      difficulte: 1,
      astuceChef: 'Ne cuisez pas trop les épinards pour garder leurs vitamines.',
      statut: 'PUBLISHED',
      isFeatured: false,
      tags: ['minceur-equilibre', 'culinaires'],
      etapes: JSON.parse('[{"n":1,"title":"Préparer la vinaigrette","description":"Mélanger vinaigre, huile d\'olive, moutarde, sel et poivre."},{"n":2,"title":"Cuire les épinards","description":"Faire revenir l\'ail dans l\'huile. Ajouter les épinards 3 min."},{"n":3,"title":"Servir","description":"Arroser de vinaigrette avant de servir."}]'),
    },
  ]

  let recettesCreated = 0
  for (const r of recettesData) {
    const exists = await prisma.recette.findUnique({ where: { slug: r.slug } })
    if (!exists) {
      await prisma.recette.create({ data: r as any })
      recettesCreated++
    }
  }
  console.log(`✓ ${recettesCreated} recettes créées (${recettesData.length - recettesCreated} existantes)`)

  // ── FormuleMenus (menus TOUS par défaut pour chaque formule) ────────────────
  const formulesActives = await prisma.programmeFormule.findMany({ where: { actif: true }, select: { id: true } })
  const menusDispos = await prisma.menu.findMany({ where: { disponible: true }, select: { id: true } })
  const fmData = formulesActives.flatMap(f =>
      menusDispos.map(m => ({ formuleId: f.id, menuId: m.id, pathologieCible: PathologieCible.TOUS }))
  )
  const fmResult = await prisma.formuleMenu.createMany({ data: fmData, skipDuplicates: true })
  console.log(`✓ FormuleMenus : ${fmResult.count} créés / ${fmData.length} total (${formulesActives.length} formules × ${menusDispos.length} menus)`)

  // ── Packs ──────────────────────────────────────────────────────────────────
  const packsData = [
    {
      slug: 'minceur-detox',
      progSlug: 'detox',
      nom: 'Minceur / Detox',
      tagline: 'Perte de poids & détox',
      description: 'Perte de poids, détox, discipline alimentaire. Idéal pour perdre du poids et installer de bonnes habitudes.',
      packType: PackType.DETOX_MINCEUR,
      icon: '🌿',
      couleur: '#1f3817',
      couleurFond: '#f0f7ed',
      badge: 'Le + populaire',
      avantages: [
        'Plan alimentaire adapté',
        '3 consultations',
        'Journal photo + rappels',
        '50 recettes personnalisées',
        'Suivi WhatsApp quotidien',
      ],
      menuSample: [
        'Bouillie de petit mil + yaourt aux raisins',
        'Babenda + tô complet',
        'Poulet grillé + taboulé de fonio',
        'Salade protéinée + soupe légumes',
      ],
      ideal: 'Pour perdre du poids durablement et installer une discipline alimentaire saine.',
      options: [
        { label: 'Cuisiner moi-même', prix: 40000, sub: 'Plans + recettes' },
        { label: 'Petit-déjeuner + déjeuner', prix: 110000, sub: '2 repas/jour livré' },
        { label: 'Déjeuner + dîner', prix: 110000, sub: '2 repas/jour livré' },
        { label: 'Journée complète', prix: 155000, sub: '3 repas/jour livré' },
      ],
    },
    {
      slug: 'sante',
      progSlug: 'sante',
      nom: 'Santé',
      tagline: 'Diabète, hypertension, cholestérol',
      description: 'Pour les personnes avec des problèmes de santé. Consultation initiale obligatoire avec notre nutritionniste.',
      packType: PackType.SANTE,
      icon: '🏥',
      couleur: '#1a1d1a',
      couleurFond: '#f5f5f0',
      badge: 'Médicalisé',
      avantages: [
        'Consultation initiale obligatoire',
        'Suivi médicalisé',
        'Plan alimentaire adapté',
        'Consultations illimitées',
        'Groupe WhatsApp privé',
      ],
      menuSample: [
        'Bouillie de patate douce + infusions',
        'Tô complet + sauce feuilles',
        '1/4 poulet grillé + taboulé fonio',
        'Jus sans sucre + vinaigre d\'ail',
      ],
      ideal: 'Pour personnes diabétiques, hypertendues ou avec cholestérol. Accompagnement spécialisé.',
      consultationRequise: true,
    },
    {
      slug: 'maintien',
      progSlug: 'maintien',
      nom: 'Maintien',
      tagline: 'Stabiliser & continuer',
      description: 'Pour stabiliser votre poids et maintenir une bonne alimentation. Idéal après un programme detox.',
      packType: PackType.MAINTIEN,
      icon: '⚖️',
      couleur: '#437032',
      couleurFond: '#f0f7ed',
      badge: 'Équilibre',
      avantages: [
        'Plan alimentaire équilibré',
        '1 consultation par semaine',
        'Journal simple',
        'Rappels hebdo',
        'Accès boutique prioritaire',
      ],
      menuSample: [
        'Yaourt aux fruits + infusions bio',
        'Fonio + épices + vinaigrettes',
        'Salade de fruits frais',
        'Jus naturels & miel',
      ],
      ideal: 'Pour stabiliser votre poids et continuer une bonne alimentation sur le long terme.',
    },
  ]

  const progBySlug: Record<string, { id: string }> = {}
  for (const prog of await prisma.programme.findMany({ select: { id: true, slug: true } })) {
    progBySlug[prog.slug] = prog
  }

  let packsCreated = 0
  for (const raw of packsData) {
    const { progSlug, ...p } = raw
    const progId = progSlug ? progBySlug[progSlug]?.id : undefined
    const exists = await prisma.pack.findUnique({ where: { slug: p.slug } })
    if (exists) {
      if (progId) await prisma.pack.update({ where: { id: exists.id }, data: { programmeId: progId } })
      packsCreated++
    } else {
      await prisma.pack.create({ data: progId ? { ...p, programmeId: progId } : p })
      packsCreated++
    }
  }
  console.log(`✓ ${packsData.length} packs vérifiés (${packsCreated} traités)`)

  // ── Témoignages ────────────────────────────────────────────────────────────
  const temoignagesData = [
    { texte: "En 21 jours, j'ai perdu 4 kg sans jamais avoir faim. Le plus beau : je cuisine ce que j'aime." },
    { texte: "Les rappels sur WhatsApp changent tout. J'ai enfin une discipline sans effort." },
    { texte: "Dr Mbarga écoute vraiment. Pour la première fois, je comprends mon corps." },
  ]

  const existingTemos = await prisma.temoignage.count()
  if (existingTemos === 0) {
    await prisma.temoignage.createMany({ data: temoignagesData })
    console.log(`✓ ${temoignagesData.length} témoignages créés`)
  } else {
    console.log(`✓ ${existingTemos} témoignages existants`)
  }

  // ── Galerie ────────────────────────────────────────────────────────────────
  const now = new Date()
  const galerieData = [
    {
      titre: 'Ateliers cuisine Miam Diet',
      description: 'Nos ateliers hebdomadaires de cuisine saine à base de produits locaux du Burkina Faso.',
      actif: true,
      ordre: 0,
      lieu: 'Ouagadougou, Secteur 15',
      auteur: 'Équipe Miam Diet',
      medias: [
        { type: MediaType.IMAGE, url: 'https://images.unsplash.com/photo-1556909114-f6e7ad7d3136?auto=format&fit=crop&w=1200&q=80', titre: 'Atelier fonio', tags: [GalerieTag.ATELIER_CUISINE], ordre: 0 },
        { type: MediaType.IMAGE, url: 'https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&fit=crop&w=1200&q=80', titre: 'Préparation sauce légumes', tags: [GalerieTag.ATELIER_CUISINE, GalerieTag.PREPARATION], ordre: 1 },
        { type: MediaType.IMAGE, url: 'https://images.unsplash.com/photo-1607631568010-a87245c0daf8?auto=format&fit=crop&w=1200&q=80', titre: 'Cours de cuisine collectif', tags: [GalerieTag.ATELIER_CUISINE, GalerieTag.EQUIPE], ordre: 2 },
      ],
    },
    {
      titre: 'Résultats clients — Transformations',
      description: 'Les incroyables transformations de nos clients après leurs programmes Miam Diet.',
      actif: true,
      ordre: 1,
      lieu: 'Burkina Faso',
      auteur: 'Équipe Miam Diet',
      medias: [
        { type: MediaType.IMAGE, url: 'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?auto=format&fit=crop&w=1200&q=80', titre: 'Résultat après 21j', tags: [GalerieTag.CLIENT], ordre: 0 },
        { type: MediaType.IMAGE, url: 'https://images.unsplash.com/photo-1545205597-3d9d02c29597?auto=format&fit=crop&w=1200&q=80', titre: 'Témoignage client satisfait', tags: [GalerieTag.CLIENT], ordre: 1 },
      ],
    },
    {
      titre: 'Événement Nutrition & Santé 2025',
      description: 'Conférence et exposition sur la nutrition africaine moderne. Plus de 200 participants.',
      actif: true,
      ordre: 2,
      dateEvenement: addDays(now, -30),
      lieu: 'Salle des conférences de Ouaga 2000',
      auteur: 'Dr. Mariam Ouédraogo',
      medias: [
        { type: MediaType.IMAGE, url: 'https://images.unsplash.com/photo-1540575467063-178a50c2df87?auto=format&fit=crop&w=1200&q=80', titre: 'Ouverture de l\'événement', tags: [GalerieTag.EVENEMENT], ordre: 0 },
        { type: MediaType.IMAGE, url: 'https://images.unsplash.com/photo-1587825140708-dfaf72ae4b04?auto=format&fit=crop&w=1200&q=80', titre: 'Stand Miam Diet', tags: [GalerieTag.EVENEMENT, GalerieTag.EQUIPE], ordre: 1 },
        { type: MediaType.IMAGE, url: 'https://images.unsplash.com/photo-1475721027785-f74eccf877e2?auto=format&fit=crop&w=1200&q=80', titre: 'Conférence nutrition', tags: [GalerieTag.EVENEMENT, GalerieTag.PRESSE], ordre: 2 },
        { type: MediaType.IMAGE, url: 'https://images.unsplash.com/photo-1578496780896-7259674a9f6c?auto=format&fit=crop&w=1200&q=80', titre: 'Prise de photo groupe', tags: [GalerieTag.EVENEMENT, GalerieTag.EQUIPE], ordre: 3 },
      ],
    },
  ]

  let galerieCreated = 0
  const existingBanners = await prisma.galerieBanner.count()
  if (existingBanners === 0) {
    for (const b of galerieData) {
      const { medias, ...bannerData } = b
      const banner = await prisma.galerieBanner.create({ data: bannerData })
      for (const m of medias) {
        await prisma.galerieMedia.create({ data: { ...m, bannerId: banner.id } })
      }
      galerieCreated++
    }
    console.log(`✓ ${galerieCreated} bannières galerie créées`)
  } else {
    console.log(`✓ ${existingBanners} bannières galerie existantes`)
  }

  // ── Contrainte DB : un seul abonnement ACTIF par utilisateur ────────────
  try {
    await prisma.$executeRawUnsafe(
        `CREATE UNIQUE INDEX IF NOT EXISTS "abonnement_actif_unique" ON "Abonnement" ("userId") WHERE "statut" = 'ACTIF'`
    )
    console.log('✓ Index unique partiel abonnement_actif_unique créé')
  } catch (e: any) {
    console.warn('⚠️ Index abonnement_actif_unique :', e.message)
  }

  // ── Règles globales de substitution pathologie ──────────────────────────
  const reglesPathologie = [
    { pathologieCible: PathologieCible.DIABETE, nomExclu: 'Fonio 0,5L', description: 'Éviter les glucides à index glycémique élevé (bouillie de céréale)' },
    { pathologieCible: PathologieCible.DIABETE, nomExclu: 'Yaourt aux Fruits ou Fruits & Coco Râpée 500g', description: 'Éviter les sucres naturels des fruits' },
    { pathologieCible: PathologieCible.HYPERTENSION, nomExclu: 'Soupe Carpe ou Poulet + légumes + ¼ pain complet 1L', description: 'Limiter l\'apport en sodium (bouillon)' },
    { pathologieCible: PathologieCible.CHOLESTEROL, nomExclu: 'Omelette aux Légumes', description: 'Limiter le cholestérol alimentaire (œufs)' },
    { pathologieCible: PathologieCible.SURPOIDS, nomExclu: 'Riz Basmati + Poulet / Carpe / Shinshar', description: 'Plat calorique à limiter (riz + protéine)' },
    { pathologieCible: PathologieCible.SURPOIDS, nomExclu: 'Yaourt aux Fruits & Granola 560g', description: 'Limiter les calories (granola)' },
  ]

  let reglesCreated = 0
  for (const r of reglesPathologie) {
    const menu = await prisma.menu.findFirst({ where: { nom: r.nomExclu } })
    if (!menu) {
      console.warn(`⚠️ Menu "${r.nomExclu}" introuvable pour la règle ${r.pathologieCible}`)
      continue
    }
    const existing = await prisma.regleSubstitutionPathologie.findFirst({
      where: { pathologieCible: r.pathologieCible, menuExcluId: menu.id, formuleId: null },
    })
    if (!existing) {
      await prisma.regleSubstitutionPathologie.create({
        data: {
          pathologieCible: r.pathologieCible,
          menuExcluId: menu.id,
          description: r.description,
          actif: true,
        },
      })
      reglesCreated++
    }
  }
  console.log(`✓ ${reglesCreated} règles pathologie globales créées`)

  console.log('\n✅ Seed MIAM DIET terminé !')
  console.log('   admin@miamdiet.com / Admin@2024!')
}

main()
    .catch(e => { console.error('❌ Seed échoué :', e); process.exit(1) })
    .finally(() => prisma.$disconnect())
