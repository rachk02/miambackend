import { prisma } from '../../shared/config/database'

export async function listerTemoignages() {
  return prisma.temoignage.findMany({
    where: { actif: true },
    orderBy: { createdAt: 'asc' },
  })
}
