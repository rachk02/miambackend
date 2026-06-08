import { prisma } from '../../shared/config/database'
import { Prisma } from '@prisma/client'

export async function enregistrerDiagnosticRapide(data: {
  pathologies: Prisma.InputJsonValue
  morphologie: string
  eauQuotidienne: number
  fruitsJours: number
  legumesAssiette: number
  sportMinutes: number
}) {
  return prisma.diagnosticRapide.create({ data })
}
