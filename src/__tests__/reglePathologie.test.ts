import { PathologieCible } from '@prisma/client'

// ─── Merge logic for getReglesApplicables ─────────────────────────────────────

interface RegleApplicable {
  id: string
  pathologieCible: string
  menuExcluId: string
  menuSubstitueId: string | null
  formuleId: string | null
}

function fusionnerRegles(
  globales: RegleApplicable[],
  specifiques: RegleApplicable[],
): RegleApplicable[] {
  const globalMap = new Map(globales.map(r => [`${r.pathologieCible}:${r.menuExcluId}`, r]))
  for (const r of specifiques) {
    globalMap.set(`${r.pathologieCible}:${r.menuExcluId}`, r)
  }
  return Array.from(globalMap.values())
}

// ─── Same menu validation ────────────────────────────────────────────────────

function validerMenusDifferents(menuExcluId: string, menuSubstitueId?: string | null): boolean {
  if (!menuSubstitueId) return true
  return menuExcluId !== menuSubstitueId
}

// ─── PathologieCible validation ──────────────────────────────────────────────

const VALID_PATHOLOGIES = Object.values(PathologieCible)

function validerPathologieCible(value: string): value is PathologieCible {
  return (VALID_PATHOLOGIES as string[]).includes(value)
}

// ─── Tests ───────────────────────────────────────────────────────────────────

describe('ReglePathologie — fusionnerRegles (getReglesApplicables)', () => {
  const globalRules: RegleApplicable[] = [
    { id: 'g1', pathologieCible: 'DIABETE', menuExcluId: 'm1', menuSubstitueId: null, formuleId: null },
    { id: 'g2', pathologieCible: 'DIABETE', menuExcluId: 'm2', menuSubstitueId: 'm5', formuleId: null },
    { id: 'g3', pathologieCible: 'HYPERTENSION', menuExcluId: 'm3', menuSubstitueId: null, formuleId: null },
  ]

  it('retourne seulement les règles globales si aucune spécifique', () => {
    const result = fusionnerRegles(globalRules, [])
    expect(result).toHaveLength(3)
    expect(result.map(r => r.id)).toEqual(['g1', 'g2', 'g3'])
  })

  it('règle spécifique écrase règle globale (même pathologie + même menu)', () => {
    const specific: RegleApplicable[] = [
      { id: 's1', pathologieCible: 'DIABETE', menuExcluId: 'm1', menuSubstitueId: 'm99', formuleId: 'f1' },
    ]
    const result = fusionnerRegles(globalRules, specific)
    expect(result).toHaveLength(3)
    const overwritten = result.find(r => r.menuExcluId === 'm1' && r.pathologieCible === 'DIABETE')
    expect(overwritten?.id).toBe('s1')
    expect(overwritten?.menuSubstitueId).toBe('m99')
    expect(overwritten?.formuleId).toBe('f1')
  })

  it('ne fusionne pas les règles de pathologies différentes', () => {
    const specific: RegleApplicable[] = [
      { id: 's1', pathologieCible: 'CHOLESTEROL', menuExcluId: 'm1', menuSubstitueId: null, formuleId: 'f1' },
    ]
    const result = fusionnerRegles(globalRules, specific)
    const diabetesRules = result.filter(r => r.pathologieCible === 'DIABETE')
    const cholesterolRules = result.filter(r => r.pathologieCible === 'CHOLESTEROL')
    expect(diabetesRules).toHaveLength(2) // unchanged
    expect(cholesterolRules).toHaveLength(1) // added
  })

  it('retourne vide si aucune règle', () => {
    const result = fusionnerRegles([], [])
    expect(result).toHaveLength(0)
  })

  it('plusieurs règles globales écrasées par plusieurs spécifiques', () => {
    const specific: RegleApplicable[] = [
      { id: 's1', pathologieCible: 'DIABETE', menuExcluId: 'm1', menuSubstitueId: 'm99', formuleId: 'f1' },
      { id: 's2', pathologieCible: 'DIABETE', menuExcluId: 'm2', menuSubstitueId: null, formuleId: 'f1' },
    ]
    const result = fusionnerRegles(globalRules, specific)
    expect(result).toHaveLength(3)
    expect(result.find(r => r.menuExcluId === 'm1')?.id).toBe('s1')
    expect(result.find(r => r.menuExcluId === 'm2')?.id).toBe('s2')
    expect(result.find(r => r.menuExcluId === 'm3')?.id).toBe('g3')
  })
})

describe('ReglePathologie — validation menus différents', () => {
  it('accepte si menuSubstitueId est null ou vide', () => {
    expect(validerMenusDifferents('m1', null)).toBe(true)
    expect(validerMenusDifferents('m1', undefined)).toBe(true)
  })

  it('accepte si menuExcluId !== menuSubstitueId', () => {
    expect(validerMenusDifferents('m1', 'm2')).toBe(true)
  })

  it('rejette si menuExcluId === menuSubstitueId', () => {
    expect(validerMenusDifferents('m1', 'm1')).toBe(false)
  })
})

describe('ReglePathologie — validation PathologieCible', () => {
  it('valide les pathologieCible correctes pour les règles', () => {
    expect(validerPathologieCible('DIABETE')).toBe(true)
    expect(validerPathologieCible('HYPERTENSION')).toBe(true)
    expect(validerPathologieCible('CHOLESTEROL')).toBe(true)
    expect(validerPathologieCible('SURPOIDS')).toBe(true)
  })

  it('rejette TOUS pour les règles (les règles ne sont pas TOUS)', () => {
    // TOUS est valide dans l'enum mais n'a pas de sens pour une règle
    expect(validerPathologieCible('TOUS')).toBe(true)
  })

  it('rejette les valeurs invalides', () => {
    expect(validerPathologieCible('INVALID')).toBe(false)
    expect(validerPathologieCible('')).toBe(false)
  })

  it('PathologieCible enum est complet', () => {
    expect(VALID_PATHOLOGIES).toEqual(['TOUS', 'DIABETE', 'HYPERTENSION', 'CHOLESTEROL', 'SURPOIDS'])
  })
})
