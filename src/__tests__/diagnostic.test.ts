import { calculerProfil } from '../modules/diagnostic/diagnosticEngine'
import { getRecommendations } from '../modules/diagnostic/recommendationEngine'

describe('diagnosticEngine', () => {
  it('retourne SANTE si pathologie détectée', () => {
    const result = calculerProfil([
      { questionKey: 'pathologie', reponse: 'diabète' },
      { questionKey: 'prefCuisine', reponse: 'cuisiner vous-même' },
      { questionKey: 'tempsCuisine', reponse: '30-60 min' },
    ])
    expect(result.profil).toBe('SANTE')
  })

  it('retourne MINCEUR + modifier PRATICITE si poids + temps cuisine faible', () => {
    const result = calculerProfil([
      { questionKey: 'pathologie', reponse: '' },
      { questionKey: 'objectif', reponse: '["Perdre du poids"]' },
      { questionKey: 'tempsCuisine', reponse: 'peu' },
      { questionKey: 'prefCuisine', reponse: 'cuisiner vous-même' },
    ])
    expect(result.profil).toBe('MINCEUR')
    expect(result.modifier).toBe('PRATICITE')
  })

  it('retourne RE_EQUILIBRAGE par défaut', () => {
    const result = calculerProfil([
      { questionKey: 'poids', reponse: 'Autre chose' },
      { questionKey: 'duree', reponse: 'Aucune' },
      { questionKey: 'fruits', reponse: '30-60 min' },
      { questionKey: 'prefCuisine', reponse: 'Non' },
    ])
    expect(result.profil).toBe('RE_EQUILIBRAGE')
  })

  it('retourne RE_EQUILIBRAGE par défaut', () => {
    const result = calculerProfil([
      { questionKey: 'poids', reponse: 'Autre chose' },
      { questionKey: 'duree', reponse: 'Aucune' },
      { questionKey: 'fruits', reponse: '30-60 min' },
      { questionKey: 'prefCuisine', reponse: 'Non' },
    ])
    expect(result.profil).toBe('RE_EQUILIBRAGE')
  })
})

describe('recommendationEngine', () => {
  it('SANTE : consultation requise', () => {
    const reco = getRecommendations({
        profil: 'SANTE',
        packRecommande: 'SANTE',
        optionRepas: 'LIVRAISON',
        consultationRequise: true,
        services: [],
        produits: []
    // eslint-disable-next-line @typescript-eslint/no-explicit-any
    } as any)
    expect(reco.consultationRequise).toBe(true)
    expect(reco.packs).toContain('SANTE')
  })

  it('MINCEUR + modifier PRATICITE : tags minceur + frais', () => {
    const reco = getRecommendations({
        profil: 'MINCEUR',
        modifier: 'PRATICITE',
        packRecommande: 'DETOX_MINCEUR',
        optionRepas: 'LIVRAISON',
        consultationRequise: false,
        services: [],
        produits: []
    // eslint-disable-next-line @typescript-eslint/no-explicit-any
    } as any)
    expect(reco.produitTags).toContain('minceur-equilibre')
    expect(reco.produitTags).toContain('frais')
  })
})
