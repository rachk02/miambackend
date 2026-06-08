import { prisma } from '../../shared/config/database'
import { AbonnementStatus, MealCategory, ModeAbonnement, PathologieCible } from '@prisma/client'
import {
  notifierAbonnementExpire, notifierRappelRepas,
  notifierAbonnementSouscrit, notifierAbonnementRenouvele,
  notifierPlanRepasGenere,
  notifierAbonnementSuspendu, notifierAbonnementReactive,
} from '../../shared/services/notification.service'
import { logError } from '../../shared/utils/logger'
import { getReglesApplicables, getCurrentRegleVersion } from '../admin/reglePathologie.service'

// ─── Constantes ──────────────────────────────────────────────────────────────

const CATEGORIES_JOUR: MealCategory[] = [
  MealCategory.PETIT_DEJEUNER,
  MealCategory.DEJEUNER,
  MealCategory.COLLATION,
  MealCategory.DINER,
]

const MODE_PAR_TYPE_LIVRAISON: Record<string, ModeAbonnement> = {
  AUTONOME:  ModeAbonnement.AUTONOME,
  LIVRAISON: ModeAbonnement.LIVRAISON,
}

// ─── Génération du plan repas 21/30 jours ────────────────────────────────────

async function genererPlanRepas(abonnementId: string, duree: number, userId?: string, formuleId?: string) {
  // Récupérer les pathologies cibles de l'utilisateur (si disponibles)
  let pathologiesCibles: PathologieCible[] = [PathologieCible.TOUS]
  if (userId) {
    const profil = await prisma.profilNutritionnel.findUnique({
      where: { userId },
      select: { pathologiesCibles: true },
    })
    if (profil?.pathologiesCibles?.length) {
      pathologiesCibles = profil.pathologiesCibles as PathologieCible[]
    }
  }

  // Récupérer les catégories de repas de la formule (ou toutes par défaut)
  let categoriesActives: MealCategory[] = CATEGORIES_JOUR
  if (formuleId) {
    const formule = await prisma.programmeFormule.findUnique({
      where: { id: formuleId },
      select: { categoriesRepas: true },
    })
    if (formule?.categoriesRepas?.length) {
      categoriesActives = formule.categoriesRepas.filter(
        (c): c is MealCategory => Object.values(MealCategory).includes(c as MealCategory)
      )
    }
  }

  // Récupérer les menus disponibles par catégorie, filtrés par FormuleMenu si formuleId est fourni
  const menusByCategorie: Record<MealCategory, { id: string }[]> = {
    PETIT_DEJEUNER: [],
    DEJEUNER: [],
    DINER: [],
    COLLATION: [],
  }

  for (const cat of categoriesActives) {
    if (formuleId) {
      // Chercher des FormuleMenu correspondant à la formule + pathologie
      const fmEntries = await prisma.formuleMenu.findMany({
        where: {
          formuleId,
          pathologieCible: { in: pathologiesCibles },
          Menu: { categorie: cat, disponible: true },
        },
        select: { menuId: true },
        orderBy: [
          // Prioriser les correspondances spécifiques plutôt que TOUS
          { pathologieCible: 'asc' },
        ],
      })

      // Extraire les IDs de menus, dédupliqués, en gardant l'ordre (spécifique d'abord)
      const seen = new Set<string>()
      const menuIds: string[] = []
      for (const fm of fmEntries) {
        if (!seen.has(fm.menuId)) {
          seen.add(fm.menuId)
          menuIds.push(fm.menuId)
        }
      }

      menusByCategorie[cat] = menuIds.map(id => ({ id }))

      // Fallback : si aucun FormuleMenu trouvé, prendre tous les menus disponibles
      if (menuIds.length === 0) {
        menusByCategorie[cat] = await prisma.menu.findMany({
          where: { categorie: cat, disponible: true },
          select: { id: true },
        })
      }
    } else {
      // Pas de formule : prendre tous les menus disponibles
      menusByCategorie[cat] = await prisma.menu.findMany({
        where: { categorie: cat, disponible: true },
        select: { id: true },
      })
    }
  }

  // ── Appliquer les règles de substitution pathologie ────────────────────────
  // Map pour tracer menuOriginalId et regleAppliqueeId par menuId final
  const menuOriginalMap = new Map<string, string>()  // menuId final -> menuId original
  const regleAppliqueeMap = new Map<string, string>() // menuId final -> regleId

  if (pathologiesCibles.some(p => p !== PathologieCible.TOUS) && formuleId) {
    try {
      const regles = await getReglesApplicables(pathologiesCibles, formuleId)
      if (regles.length > 0) {
        for (const cat of categoriesActives) {
          const currentIds = menusByCategorie[cat].map(m => m.id)
          const reglesPourCat = regles.filter(r => currentIds.includes(r.menuExcluId))
          if (reglesPourCat.length === 0) continue

          const excludedIds = new Set(reglesPourCat.map(r => r.menuExcluId))

          // Construire substituteMap avec traçabilité de la règle
          const substituteMap = new Map<string, { subId: string; regleId: string }>()
          for (const r of reglesPourCat) {
            if (r.menuSubstitueId) {
              substituteMap.set(r.menuExcluId, { subId: r.menuSubstitueId, regleId: r.id })
            }
          }

          // Appliquer les substitutions avec traçage
          const newIds: string[] = []
          for (const id of currentIds) {
            if (excludedIds.has(id)) {
              if (substituteMap.has(id)) {
                const { subId, regleId } = substituteMap.get(id)!
                newIds.push(subId)
                menuOriginalMap.set(subId, id)
                regleAppliqueeMap.set(subId, regleId)
              }
              // sinon, le menu est simplement exclu (pas de substitut)
            } else {
              newIds.push(id)
            }
          }

          // Fallback : si tous les menus ont été exclus, garder au moins le premier
          if (newIds.length === 0 && currentIds.length > 0) {
            menusByCategorie[cat] = [{ id: currentIds[0] }]
          } else {
            menusByCategorie[cat] = newIds.map(id => ({ id }))
          }
        }
      }
    } catch {
      // Échec silencieux — on continue sans appliquer les règles
    }
  }

  // Construire les entrées PlanRepas en cyclant sur les menus disponibles
  const entries: {
    abonnementId: string; jour: number; menuId: string;
    categorie: MealCategory;
    menuOriginalId?: string; regleAppliqueeId?: string;
  }[] = []

  for (let jour = 1; jour <= duree; jour++) {
    for (const cat of categoriesActives) {
      const menus = menusByCategorie[cat]
      if (menus.length === 0) continue
      const menu = menus[(jour - 1) % menus.length]
      entries.push({
        abonnementId, jour, menuId: menu.id, categorie: cat,
        menuOriginalId: menuOriginalMap.get(menu.id) ?? undefined,
        regleAppliqueeId: regleAppliqueeMap.get(menu.id) ?? undefined,
      })
    }
  }

  if (entries.length > 0) {
    await prisma.planRepas.createMany({ data: entries, skipDuplicates: true })
  }
}

// ─── Souscription ─────────────────────────────────────────────────────────────

export async function souscrire(userId: string, programmeId: string, mode: ModeAbonnement = ModeAbonnement.AUTONOME, formuleId?: string) {
  const programme = await prisma.programme.findUnique({ where: { id: programmeId } })
  if (!programme) throw new Error('PROGRAMME_NOT_FOUND')

  let formule: Awaited<ReturnType<typeof prisma.programmeFormule.findUnique>> = null
  if (formuleId) {
    formule = await prisma.programmeFormule.findUnique({ where: { id: formuleId } })
    if (!formule || formule.programmeId !== programmeId) throw new Error('FORMULE_NOT_FOUND')
  } else {
    // Si aucune formule fournie, prendre la première formule active du programme
    formule = await prisma.programmeFormule.findFirst({
      where: { programmeId, actif: true },
      orderBy: { ordre: 'asc' },
    })
    if (!formule) throw new Error('FORMULE_REQUISE')
  }

  const actif = await prisma.abonnement.findFirst({ where: { userId, statut: AbonnementStatus.ACTIF } })
  if (actif) throw new Error('ABONNEMENT_ACTIF_EXISTANT')

  const duree = formule.duree
  const effectiveMode = formule.typeLivraison ? (MODE_PAR_TYPE_LIVRAISON[formule.typeLivraison] ?? mode) : mode
  const dateDebut = new Date()
  const dateFin = new Date(dateDebut)
  dateFin.setDate(dateFin.getDate() + duree)
  const regleVersion = await getCurrentRegleVersion()

  const abonnement = await prisma.abonnement.create({
    data: {
      userId, programmeId, formuleId: formule.id, mode: effectiveMode,
      dateDebut, dateFin, joursRestants: duree, regleVersion, repasValidations: [],
    },
    include: { User: { select: { nom: true, email: true, telephone: true } }, Programme: true },
  })

  const u = abonnement.User
  const debutStr = dateDebut.toLocaleDateString('fr-FR')
  const finStr = dateFin.toLocaleDateString('fr-FR')

  // Notifications fire-and-forget
  notifierAbonnementSouscrit(userId, u.nom ?? '', u.email, u.telephone, programme.nom, debutStr, finStr, effectiveMode).catch(() => null)

  genererPlanRepas(abonnement.id, duree, userId, formule.id)
    .then(() => notifierPlanRepasGenere(userId, u.nom ?? '', u.email, u.telephone, programme.nom).catch(() => null))
    .catch(err => {
      logError('[PlanRepas] Erreur génération', { message: err instanceof Error ? err.message : String(err) })
    })

  return abonnement
}

export async function getMenuDuJour(userId: string) {
  const ab = await prisma.abonnement.findFirst({
    where: { userId, statut: AbonnementStatus.ACTIF },
    include: { Programme: true }
  })
  if (!ab) throw new Error('NOT_FOUND')

  // Vérifier si les règles ont changé depuis la dernière génération du plan
  const currentVersion = await getCurrentRegleVersion()
  if (currentVersion > ab.regleVersion) {
    await prisma.planRepas.deleteMany({ where: { abonnementId: ab.id } })
    // Charger la durée totale depuis la formule (pas joursRestants qui décroît)
    const formuleForRegen = ab.formuleId
      ? await prisma.programmeFormule.findUnique({ where: { id: ab.formuleId }, select: { duree: true } })
      : null
    const dureePourRegen = formuleForRegen?.duree ?? ab.joursRestants
    await genererPlanRepas(ab.id, dureePourRegen, userId, ab.formuleId ?? undefined)
    await prisma.abonnement.update({
      where: { id: ab.id },
      data: { regleVersion: currentVersion },
    })
    // Recharger l'abonnement mis à jour
    const updated = await prisma.abonnement.findFirst({
      where: { id: ab.id },
      include: { Programme: true }
    })
    if (!updated) throw new Error('NOT_FOUND')
    return getMenuDuJour(userId) // récursion pour utiliser les nouvelles données
  }

  const joursTotal = Math.round(
    (new Date(ab.dateFin).getTime() - new Date(ab.dateDebut).getTime()) / (1000 * 60 * 60 * 24)
  )
  const jourActuel = Math.max(1, joursTotal - ab.joursRestants + 1)

  const planDuJour = await prisma.planRepas.findMany({
    where:   { abonnementId: ab.id, jour: jourActuel },
    include: { Menu: { select: { id: true, nom: true, categorie: true, prix: true, image: true } } },
    orderBy: { categorie: 'asc' },
  })

  return {
    jourActuel,
    joursTotal,
    mode: ab.mode,
    programmeNom: ab.Programme?.nom,
    repas: planDuJour,
  }
}

export async function getPlanSemaine(userId: string) {
  const ab = await prisma.abonnement.findFirst({
    where: { userId, statut: AbonnementStatus.ACTIF },
    include: { Programme: true },
  })
  if (!ab) throw new Error('NOT_FOUND')

  const joursTotal = Math.round(
    (new Date(ab.dateFin).getTime() - new Date(ab.dateDebut).getTime()) / (1000 * 60 * 60 * 24)
  )
  const jourActuel = Math.max(1, joursTotal - ab.joursRestants + 1)
  const jourFin = Math.min(jourActuel + 6, joursTotal)

  const plan = await prisma.planRepas.findMany({
    where: { abonnementId: ab.id, jour: { gte: jourActuel, lte: jourFin } },
    include: { Menu: { select: { id: true, nom: true, categorie: true, prix: true, image: true } } },
    orderBy: [{ jour: 'asc' }, { categorie: 'asc' }],
  })

  const parJour: Record<number, typeof plan> = {}
  for (const p of plan) {
    if (!parJour[p.jour]) parJour[p.jour] = []
    parJour[p.jour].push(p)
  }

  const semaine = Array.from({ length: jourFin - jourActuel + 1 }, (_, i) => {
    const jour = jourActuel + i
    const date = new Date(ab.dateDebut)
    date.setDate(date.getDate() + jour - 1)
    return {
      jour,
      date: date.toISOString().split('T')[0],
      estAujourdhui: jour === jourActuel,
      repas: parJour[jour] ?? [],
    }
  })

  return { jourActuel, joursTotal, programmeNom: ab.Programme?.nom, semaine }
}

export async function getProgramme(userId: string) {
  const ab = await prisma.abonnement.findFirst({
    where: { userId, statut: AbonnementStatus.ACTIF },
    include: {
      Programme: true,
      PlanRepas: {
        include: { Menu: { select: { id: true, nom: true, categorie: true, prix: true, image: true, contenu: true } } },
        orderBy: [{ jour: 'asc' }, { categorie: 'asc' }],
      },
    },
  })
  if (!ab) throw new Error('NOT_FOUND')

  const parJour: Record<number, typeof ab.PlanRepas> = {}
  for (const repas of ab.PlanRepas) {
    if (!parJour[repas.jour]) parJour[repas.jour] = []
    parJour[repas.jour].push(repas)
  }

  return {
    programmeNom: ab.Programme?.nom,
    mode: ab.mode,
    dateDebut: ab.dateDebut,
    dateFin: ab.dateFin,
    joursRestants: ab.joursRestants,
    programme: parJour,
  }
}

export async function getAbonnements(userId: string) {
  return prisma.abonnement.findMany({ 
    where: { userId }, 
    include: { Programme: true },
    orderBy: { createdAt: 'desc' } 
  })
}

export async function getAbonnementActif(userId: string) {
  const ab = await prisma.abonnement.findFirst({ 
    where: { userId, statut: AbonnementStatus.ACTIF },
    include: { Programme: true }
  })
  if (!ab) throw new Error('NOT_FOUND')
  return ab
}

export async function annuler(abonnementId: string, userId: string) {
  const ab = await prisma.abonnement.findFirst({ where: { id: abonnementId, userId } })
  if (!ab) throw new Error('NOT_FOUND')
  if (ab.statut !== AbonnementStatus.ACTIF) throw new Error('NON_ACTIF')

  return prisma.abonnement.update({
    where: { id: abonnementId },
    data: { statut: AbonnementStatus.ANNULE },
  })
}

export async function validerRepas(abonnementId: string, userId: string, statut: 'CONSOMME' | 'NON_CONSOMME' | 'REPORT') {
  const ab = await prisma.abonnement.findFirst({ 
    where: { id: abonnementId, userId, statut: AbonnementStatus.ACTIF },
    include: { User: { select: { nom: true, email: true, telephone: true } }, Programme: true }
  })
  if (!ab) throw new Error('NOT_FOUND')

  const validations = Array.isArray(ab.repasValidations) ? ab.repasValidations as object[] : []
  const today = new Date().toISOString().split('T')[0]
  const dejaValide = validations.some(v => (v as { date: string }).date === today)
  if (dejaValide) throw new Error('DEJA_VALIDE_AUJOURD_HUI')

  const entry = { date: today, statut }
  const joursRestants = statut !== 'REPORT' ? Math.max(0, ab.joursRestants - 1) : ab.joursRestants
  const nouveauStatut = joursRestants === 0 ? AbonnementStatus.EXPIRE : AbonnementStatus.ACTIF

  const updated = await prisma.abonnement.update({
    where: { id: abonnementId },
    data: {
      repasValidations: [...validations, entry],
      joursRestants,
      statut: nouveauStatut,
    },
    include: { User: { select: { nom: true, email: true, telephone: true } }, Programme: true },
  })

  const streak = [...validations, entry]
    .filter(v => (v as {statut: string}).statut !== 'REPORT')
    .reverse()
    .reduce((acc, v) => (v as {statut: string}).statut === 'CONSOMME' ? acc + 1 : 0, 0)

  if (nouveauStatut === AbonnementStatus.EXPIRE) {
    notifierAbonnementExpire(userId, updated.User.nom ?? '', updated.User.email, updated.User.telephone, ab.Programme?.nom || 'Programme').catch(() => null)
  } else {
    notifierRappelRepas(userId, updated.User.nom ?? '', updated.User.email, streak).catch(() => null)
  }

  return updated
}

export async function renouveler(abonnementId: string, userId: string) {
  const ab = await prisma.abonnement.findFirst({ 
    where: { id: abonnementId, userId },
    include: { Programme: true }
  })
  if (!ab) throw new Error('NOT_FOUND')
  if (ab.statut === AbonnementStatus.ACTIF) throw new Error('DEJA_ACTIF')

  const autreActif = await prisma.abonnement.findFirst({
    where: { userId, statut: AbonnementStatus.ACTIF, id: { not: abonnementId } },
    select: { id: true },
  })
  if (autreActif) throw new Error('ABONNEMENT_ACTIF_EXISTANT')

  // La durée est toujours définie par la formule
  const formule = ab.formuleId
    ? await prisma.programmeFormule.findUnique({ where: { id: ab.formuleId }, select: { duree: true } })
    : await prisma.programmeFormule.findFirst({
        where: { programmeId: ab.programmeId ?? '', actif: true },
        orderBy: { ordre: 'asc' },
        select: { duree: true },
      })
  if (!formule) throw new Error('FORMULE_REQUISE')
  const duree = formule.duree
  const dateDebut = new Date()
  const dateFin   = new Date(dateDebut)
  dateFin.setDate(dateFin.getDate() + duree)

  await prisma.planRepas.deleteMany({ where: { abonnementId } })
  const regleVersion = await getCurrentRegleVersion()

  const renewed = await prisma.abonnement.update({
    where: { id: abonnementId },
    data: { statut: AbonnementStatus.ACTIF, dateDebut, dateFin, joursRestants: duree, regleVersion, repasValidations: [] },
    include: { User: { select: { nom: true, email: true, telephone: true } }, Programme: true },
  })

  const finStr = dateFin.toLocaleDateString('fr-FR')
  notifierAbonnementRenouvele(userId, renewed.User.nom ?? '', renewed.User.email, renewed.User.telephone, ab.Programme?.nom || 'Programme', finStr).catch(() => null)

  genererPlanRepas(abonnementId, duree, userId, ab.formuleId ?? undefined)
    .then(() => notifierPlanRepasGenere(userId, renewed.User.nom ?? '', renewed.User.email, renewed.User.telephone, ab.Programme?.nom || 'Programme').catch(() => null))
    .catch(err => {
      logError('[PlanRepas] Renouvellement', { message: err instanceof Error ? err.message : String(err) })
    })

  return renewed
}

export async function getAbonnementById(abonnementId: string, userId: string) {
  const ab = await prisma.abonnement.findFirst({
    where: { id: abonnementId, userId },
    include: { Programme: true },
  })
  if (!ab) throw new Error('NOT_FOUND')
  return ab
}

export async function updateAutoRenouvellement(abonnementId: string, userId: string, autoRenouvellement: boolean) {
  const ab = await prisma.abonnement.findFirst({ where: { id: abonnementId, userId } })
  if (!ab) throw new Error('NOT_FOUND')
  return prisma.abonnement.update({ where: { id: abonnementId }, data: { autoRenouvellement } })
}

export async function pauserAbonnement(abonnementId: string, userId: string) {
  const ab = await prisma.abonnement.findFirst({
    where: { id: abonnementId, userId, statut: AbonnementStatus.ACTIF },
    include: { User: { select: { nom: true, email: true, telephone: true } }, Programme: true },
  })
  if (!ab) throw new Error('NOT_FOUND')
  const updated = await prisma.abonnement.update({ where: { id: abonnementId }, data: { statut: AbonnementStatus.SUSPENDU } })
  notifierAbonnementSuspendu(userId, ab.User.nom ?? '', ab.User.email, ab.User.telephone, ab.Programme?.nom || 'Programme').catch(() => null)
  return updated
}

export async function reprendreAbonnement(abonnementId: string, userId: string) {
  const ab = await prisma.abonnement.findFirst({
    where: { id: abonnementId, userId, statut: AbonnementStatus.SUSPENDU },
    include: { User: { select: { nom: true, email: true, telephone: true } }, Programme: true },
  })
  if (!ab) throw new Error('NOT_FOUND')

  const pauseMs = Date.now() - new Date(ab.updatedAt).getTime()
  const pauseJours = Math.max(1, Math.round(pauseMs / (1000 * 60 * 60 * 24)))
  const nouvelleDateFin = new Date(ab.dateFin)
  nouvelleDateFin.setDate(nouvelleDateFin.getDate() + pauseJours)

  const updated = await prisma.abonnement.update({
    where: { id: abonnementId },
    data: { statut: AbonnementStatus.ACTIF, dateFin: nouvelleDateFin },
  })
  notifierAbonnementReactive(userId, ab.User.nom ?? '', ab.User.email, ab.User.telephone, ab.Programme?.nom || 'Programme').catch(() => null)
  return updated
}


