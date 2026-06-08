import { prisma } from '../../shared/config/database'

const PROGRAMME_LIST_SELECT = {
  id: true, slug: true, nom: true, tagline: true, description: true,
  icon: true, couleur: true, couleurFond: true, badge: true,
  consultationRequise: true, actif: true,
  images: { select: { url: true, leg: true, ordre: true }, orderBy: { ordre: 'asc' as const }, take: 3 },
  formules: {
    where: { actif: true },
    select: { id: true, nom: true, duree: true, prix: true, repasInclus: true, typeLivraison: true },
    orderBy: { ordre: 'asc' as const },
  },
} as const

export async function listerProgrammes() {
  const programmes = await prisma.programme.findMany({
    where: { actif: true },
    select: PROGRAMME_LIST_SELECT,
    orderBy: { nom: 'asc' },
  })
  return programmes
}

export async function getProgramme(slug: string) {
  const programme = await prisma.programme.findUnique({
    where: { slug, actif: true },
    include: {
      images: { orderBy: { ordre: 'asc' } },
      formules: {
        where: { actif: true },
        orderBy: { ordre: 'asc' },
      },
    },
  })
  return programme
}
