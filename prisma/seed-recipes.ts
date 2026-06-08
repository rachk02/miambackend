import { PrismaClient } from '@prisma/client'
const prisma = new PrismaClient()

async function main() {
  console.log('🌱 Création des recettes démo...')

  const recettes = [
    {
      slug: 'bowl-poisson-braise-plantain',
      titre: 'Bowl Poisson Braisé & Plantain',
      sousTitre: 'Le classique revisité',
      intro: 'Un mélange savoureux de tilapia braisé, de bananes plantains frites et de crudités croquantes.',
      image: 'https://images.unsplash.com/photo-1519708227418-c8fd9a32b7a2?auto=format&fit=crop&q=80&w=800',
      emoji: '🐟',
      typeRepas: 'DEJEUNER',
      cuisine: 'Camerounaise',
      portions: 2,
      tempsPrepa: 20,
      tempsCuisson: 15,
      difficulte: 2,
      miamScore: 'A',
      statut: 'PUBLISHED',
      isFeatured: true,
      tags: ['SANS_GLUTEN', 'RICHE_EN_PROTEINES'],
      astuceChef: 'Pour un plantain plus fondant, choisissez-le bien mûr avec des taches noires.'
    },
    {
      slug: 'salade-fonio-mangue',
      titre: 'Salade de Fonio à la Mangue',
      sousTitre: 'Fraîcheur tropicale',
      intro: 'Une salade légère et nutritive à base de fonio, mangue fraîche et herbes aromatiques.',
      image: 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&q=80&w=800',
      emoji: '🥗',
      typeRepas: 'DEJEUNER',
      cuisine: 'Ouest-Africaine',
      portions: 2,
      tempsPrepa: 15,
      tempsCuisson: 5,
      difficulte: 1,
      miamScore: 'A+',
      statut: 'PUBLISHED',
      tags: ['VEGETARIEN', 'SANS_GLUTEN'],
      astuceChef: 'Le fonio cuit très vite, surveillez bien pour garder une texture perlée.'
    },
    {
      slug: 'smoothie-baobab-banane',
      titre: 'Smoothie Boost Baobab',
      sousTitre: 'Énergie naturelle',
      intro: 'Un smoothie onctueux riche en vitamine C grâce à la poudre de baobab.',
      image: 'https://images.unsplash.com/photo-1536304993881-ff6e9eefa2a6?auto=format&fit=crop&q=80&w=800',
      emoji: '🥤',
      typeRepas: 'PETIT_DEJ',
      cuisine: 'Fusion',
      portions: 1,
      tempsPrepa: 5,
      tempsCuisson: 0,
      difficulte: 1,
      miamScore: 'A',
      statut: 'PUBLISHED',
      tags: ['VEGAN', 'BOOST_ENERGIE'],
      astuceChef: 'Ajoutez une pincée de curcuma pour ses propriétés anti-inflammatoires.'
    }
  ]

  for (const r of recettes) {
    await prisma.recette.upsert({
      where: { slug: r.slug },
      update: r as any,
      create: r as any
    })
  }

  console.log('✅ Recettes démo créées !')
}

main()
  .catch(e => {
    console.error(e)
    process.exit(1)
  })
  .finally(async () => {
    await prisma.$disconnect()
  })
