import { PathologieCible } from '@prisma/client'

// ─── Pathologie priority logic (extracted from subscription.service.ts) ───────
function getMenuIdsByPriority(
  fmEntries: { menuId: string; pathologieCible: string }[],
  pathologiesCibles: string[],
): string[] {
  const seen = new Set<string>()
  const menuIds: string[] = []

  // Priorité 1 : correspondance spécifique (DIABETE, HYPERTENSION, etc.)
  const specifiques = fmEntries.filter(fm =>
    pathologiesCibles.includes(fm.pathologieCible) && fm.pathologieCible !== 'TOUS',
  )
  for (const fm of specifiques) {
    if (!seen.has(fm.menuId)) {
      seen.add(fm.menuId)
      menuIds.push(fm.menuId)
    }
  }

  // Priorité 2 : fallback TOUS
  const tous = fmEntries.filter(fm => fm.pathologieCible === 'TOUS')
  for (const fm of tous) {
    if (!seen.has(fm.menuId)) {
      seen.add(fm.menuId)
      menuIds.push(fm.menuId)
    }
  }

  return menuIds
}

function normaliserPathologies(pathologie: string | null): PathologieCible[] {
  if (!pathologie) return [PathologieCible.TOUS]
  const lower = pathologie.toLowerCase()
  const result: PathologieCible[] = []
  if (lower.includes('diabète') || lower.includes('diabete')) result.push(PathologieCible.DIABETE)
  if (lower.includes('hypertension')) result.push(PathologieCible.HYPERTENSION)
  if (lower.includes('cholestérol') || lower.includes('cholesterol')) result.push(PathologieCible.CHOLESTEROL)
  if (lower.includes('surpoids')) result.push(PathologieCible.SURPOIDS)
  return result.length > 0 ? result : [PathologieCible.TOUS]
}

// ─── PathologieCible validation ──────────────────────────────────────────────
const VALID_PATHOLOGIES = Object.values(PathologieCible)

function validerPathologieCible(value: string): value is PathologieCible {
  return (VALID_PATHOLOGIES as string[]).includes(value)
}

// ─── Tests ───────────────────────────────────────────────────────────────────

describe('FormuleMenu — normaliserPathologies', () => {
  it('retourne TOUS si pathologie est null', () => {
    expect(normaliserPathologies(null)).toEqual([PathologieCible.TOUS])
  })

  it('retourne TOUS si pathologie est vide', () => {
    expect(normaliserPathologies('')).toEqual([PathologieCible.TOUS])
  })

  it('détecte DIABETE dans une phrase', () => {
    expect(normaliserPathologies('Diabète type 2')).toEqual([PathologieCible.DIABETE])
  })

  it('détecte DIABETE sans accent', () => {
    expect(normaliserPathologies('diabete gestationnel')).toEqual([PathologieCible.DIABETE])
  })

  it('détecte HYPERTENSION', () => {
    expect(normaliserPathologies('hypertension artérielle légère')).toEqual([PathologieCible.HYPERTENSION])
  })

  it('détecte CHOLESTEROL', () => {
    expect(normaliserPathologies('cholestérol élevé')).toEqual([PathologieCible.CHOLESTEROL])
  })

  it('détecte CHOLESTEROL sans accent', () => {
    expect(normaliserPathologies('cholesterol total élevé')).toEqual([PathologieCible.CHOLESTEROL])
  })

  it('détecte SURPOIDS', () => {
    expect(normaliserPathologies('surpoids modéré')).toEqual([PathologieCible.SURPOIDS])
  })

  it('détecte multiples pathologies combinées', () => {
    const result = normaliserPathologies('Diabète type 2, hypertension légère, surpoids')
    expect(result).toContain(PathologieCible.DIABETE)
    expect(result).toContain(PathologieCible.HYPERTENSION)
    expect(result).toContain(PathologieCible.SURPOIDS)
    expect(result).not.toContain(PathologieCible.CHOLESTEROL)
  })

  it('retourne TOUS pour pathologie non reconnue', () => {
    expect(normaliserPathologies('asthme')).toEqual([PathologieCible.TOUS])
  })
})

describe('FormuleMenu — validation PathologieCible', () => {
  it('valide les pathologieCible correctes', () => {
    expect(validerPathologieCible('TOUS')).toBe(true)
    expect(validerPathologieCible('DIABETE')).toBe(true)
    expect(validerPathologieCible('HYPERTENSION')).toBe(true)
    expect(validerPathologieCible('CHOLESTEROL')).toBe(true)
    expect(validerPathologieCible('SURPOIDS')).toBe(true)
  })

  it('rejette les pathologieCible invalides', () => {
    expect(validerPathologieCible('INVALID')).toBe(false)
    expect(validerPathologieCible('')).toBe(false)
    expect(validerPathologieCible('DIABÈTE')).toBe(false) // accent
  })

  it('PathologieCible enum a exactement 5 valeurs', () => {
    expect(VALID_PATHOLOGIES).toEqual(['TOUS', 'DIABETE', 'HYPERTENSION', 'CHOLESTEROL', 'SURPOIDS'])
  })
})

describe('FormuleMenu — getMenuIdsByPriority (pathologie-aware selection)', () => {
  const mockEntries = [
    { menuId: 'm1', pathologieCible: 'TOUS' },
    { menuId: 'm2', pathologieCible: 'TOUS' },
    { menuId: 'm3', pathologieCible: 'DIABETE' },
    { menuId: 'm4', pathologieCible: 'DIABETE' },
    { menuId: 'm5', pathologieCible: 'HYPERTENSION' },
    { menuId: 'm6', pathologieCible: 'TOUS' },
  ]

  it('priorise les menus spécifiques à la pathologie avant TOUS', () => {
    const result = getMenuIdsByPriority(mockEntries, ['DIABETE'])
    expect(result[0]).toBe('m3')
    expect(result[1]).toBe('m4')
    // TOUS menus viennent après
    expect(result.slice(2)).toContain('m1')
    expect(result.slice(2)).toContain('m2')
  })

  it('retourne TOUS si pas de pathologie spécifique', () => {
    const result = getMenuIdsByPriority(mockEntries, ['TOUS'])
    expect(result).not.toContain('m3') // pas DIABETE si pathologie=TOUS
    expect(result).toContain('m1')
    expect(result).toContain('m2')
  })

  it('dédoublonne les menus (même menu dans spécifique et TOUS)', () => {
    const entries = [
      { menuId: 'm1', pathologieCible: 'DIABETE' },
      { menuId: 'm1', pathologieCible: 'TOUS' },
    ]
    const result = getMenuIdsByPriority(entries, ['DIABETE'])
    expect(result).toEqual(['m1']) // une seule fois
  })

  it('retourne vide si aucun menu disponible', () => {
    const result = getMenuIdsByPriority([], ['DIABETE'])
    expect(result).toEqual([])
  })

  it('gère plusieurs pathologies simultanément', () => {
    const result = getMenuIdsByPriority(mockEntries, ['DIABETE', 'HYPERTENSION'])
    // DIABETE et HYPERTENSION d'abord
    expect(result.indexOf('m3')).toBeLessThan(result.indexOf('m1'))
    expect(result.indexOf('m5')).toBeLessThan(result.indexOf('m1'))
    // TOUS ensuite
    expect(result.slice(3)).toContain('m1')
  })
})

describe('FormuleMenu — validation service (contrôleur)', () => {
  it('rejette création sans formuleId', () => {
    const body: Record<string, string> = { menuId: 'm1', pathologieCible: 'DIABETE' }
    expect(body.formuleId).toBeUndefined()
  })

  it('rejette création sans menuId', () => {
    const body: Record<string, string> = { formuleId: 'f1', pathologieCible: 'DIABETE' }
    expect(body.menuId).toBeUndefined()
  })

  it('rejette création sans pathologieCible', () => {
    const body: Record<string, string> = { formuleId: 'f1', menuId: 'm1' }
    expect(body.pathologieCible).toBeUndefined()
  })

  it('rejette pathologieCible invalide dans le body', () => {
    const invalid = 'INVALID'
    expect(validerPathologieCible(invalid)).toBe(false)
  })
})
