export interface Question {
  id: number
  key: string
  section: string
  question: string
  type: 'select' | 'multiselect' | 'number' | 'text'
  options?: string[]
  required: boolean
  dependsOn?: { key: string; value: string | string[] }[]
}

export interface QuestionsResponse {
  questions: Question[]
  questionnaireVersion: string
}

export const QUESTIONS_25: Question[] = [
  // SECTION 1: Profil de base (Q1-Q5)
  { id: 1, key: 'sexe', section: 'profil', question: 'Quel est votre sexe ?', type: 'select', options: ['Homme', 'Femme'], required: true },
  { id: 2, key: 'age', section: 'profil', question: 'Quel est votre âge ?', type: 'number', required: true },
  { id: 3, key: 'taille', section: 'profil', question: 'Quelle est votre taille (cm) ?', type: 'number', required: true },
  { id: 4, key: 'poids', section: 'profil', question: 'Quel est votre poids actuel (kg) ?', type: 'number', required: true },
  { id: 5, key: 'objectif', section: 'profil', question: 'Quel est votre objectif principal ?', type: 'multiselect', options: ['Perdre du poids', 'Maintenir mon poids', 'Améliorer ma santé', 'Manger plus sainement', 'Gagner du temps pour manger'], required: true },

  // SECTION 2: Objectif nutritionnel (Q6-Q8)
  { id: 6, key: 'kilos', section: 'objectif', question: 'Combien de kilos souhaitez-vous perdre ?', type: 'number', required: false, dependsOn: [{ key: 'objectif', value: 'Perdre du poids' }] },
  { id: 7, key: 'duree', section: 'objectif', question: 'Depuis combien de temps avez-vous ce problème ?', type: 'select', options: ['0-1 an', '1 à 5 ans', 'plus de 5 ans'], required: false, dependsOn: [{ key: 'objectif', value: ['Perdre du poids'] }] },
  { id: 8, key: 'dejaProgramme', section: 'objectif', question: 'Avez-vous déjà suivi un programme alimentaire ?', type: 'select', options: ['oui', 'non'], required: false },

  // SECTION 3: Santé (Q9-Q10)
  { id: 9, key: 'pathologie', section: 'sante', question: 'Avez-vous un problème de santé ?', type: 'select', options: ['aucun', 'diabète', 'hypertension', 'cholestérol', 'surpoids'], required: true },
  { id: 10, key: 'traitement', section: 'sante', question: 'Prenez-vous un traitement médical ?', type: 'select', options: ['oui', 'non'], required: true, dependsOn: [{ key: 'pathologie', value: ['diabète', 'hypertension', 'cholestérol', 'surpoids'] }] },
  // { id: 11, key: 'allergie', section: 'sante', question: 'Avez-vous des allergies alimentaires ?', type: 'select', options: ['aucune', 'arachides', 'lait', 'gluten', 'autre'], required: true },
  // { id: 12, key: 'restriction', section: 'sante', question: 'Avez-vous des restrictions alimentaires ?', type: 'select', options: ['aucune', 'végétarien', 'végan', 'halal', 'casher', 'autre'], required: true },

  // SECTION 4: Habitudes alimentaires (Q1-Q15)
  { id: 11, key: 'nbRepas', section: 'habitudes', question: 'Combien de repas prenez-vous par jour ?', type: 'select', options: ['1', '2', '3', 'plus de 3'], required: true },
  { id: 12, key: 'petitDej', section: 'habitudes', question: 'Prenez-vous un petit déjeuner ?', type: 'select', options: ['toujours', 'parfois', 'jamais'], required: true },
  { id: 13, key: 'fruits', section: 'habitudes', question: 'Mangez-vous souvent des fruits ?', type: 'select', options: ['tous les jours', 'parfois', 'rarement'], required: true },
  { id: 14, key: 'legumes', section: 'habitudes', question: 'Mangez-vous souvent des légumes ?', type: 'select', options: ['tous les jours', 'parfois', 'rarement'], required: true },
  { id: 15, key: 'boissonsSucrees', section: 'habitudes', question: 'Consommez-vous des boissons sucrées ?', type: 'select', options: ['régulièrement', 'parfois', 'rarement'], required: true },

  // SECTION 5: Mode de vie (Q16-Q18)
  { id: 16, key: 'tempsCuisine', section: 'vie', question: 'Combien de temps avez-vous pour cuisiner ?', type: 'select', options: ['beaucoup', 'peu', 'presque pas'], required: true },
  { id: 17, key: 'prefCuisine', section: 'vie', question: 'Préférez-vous :', type: 'select', options: ['cuisiner vous-même', 'recevoir des repas livrés'], required: true },
  { id: 18, key: 'travail', section: 'vie', question: 'Travaillez-vous :', type: 'select', options: ['au bureau', 'sur le terrain', 'à domicile', 'non'], required: true },

  // SECTION 6: Motivation (Q19-Q20)
  { id: 19, key: 'motivation', section: 'motivation', question: 'Êtes-vous motivé pour changer votre alimentation ?', type: 'select', options: ['très motivé', 'moyennement', 'peu motivé'], required: true },
  { id: 20, key: 'accompagnement', section: 'motivation', question: 'Aimeriez-vous être accompagné par une nutritionniste ?', type: 'select', options: ['oui', 'non'], required: true },

  // SECTION 7: Préférences alimentaires (Q21-Q23)
  { id: 21, key: 'platsLocaux', section: 'preferences', question: 'Aimez-vous les plats locaux ?', type: 'select', options: ['oui', 'non'], required: false },
  { id: 22, key: 'aimeFruits', section: 'preferences', question: 'Aimez-vous les fruits ?', type: 'select', options: ['oui', 'non'], required: false },
  { id: 23, key: 'portion', section: 'preferences', question: 'Préférez-vous manger :', type: 'select', options: ['léger', 'équilibré', 'copieux'], required: false },

  // SECTION 8: Objectif pratique (Q24-Q25)
  { id: 24, key: 'recommandations', section: 'objectifPratique', question: 'Souhaitez-vous recevoir :', type: 'select', options: ['un menu personnalisé', 'des repas livrés', 'des conseils nutrition'], required: false },
  { id: 25, key: 'produitsMiam', section: 'objectifPratique', question: 'Souhaitez-vous recevoir des produits de santé MIAM DIET ?', type: 'select', options: ['oui', 'non'], required: false },
]

export const questions = QUESTIONS_25
export const PATHOLOGIES_SANTE = ['diabète', 'hypertension', 'cholestérol', 'surpoids']

export function getDiagnosticTree(): QuestionsResponse {
  return {
    questions: QUESTIONS_25,
    questionnaireVersion: '3.0.0',
  }
}

export function getQuestions() {
  return { questions: QUESTIONS_25, questionnaireVersion: '3.0.0' }
}