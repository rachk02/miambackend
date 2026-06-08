export interface DiagnosticRapideInput {
  pathologies: {
    hypertension: boolean
    diabete: boolean
    hypertensionYears?: string  // '0-5' | '5-10' | '10+'
    diabeteYears?: string
  }
  morphologie: 'NORMAL' | 'SURPOIDS' | 'OBESE' | string
  eauQuotidienne: number   // ml : 250 | 500 | 1000 | 1500
  fruitsJours: number      // 0 | 1 | 2
  legumesAssiette: number  // % : 0 | 25 | 50 | 100
  sportMinutes: number     // 0 | 20 | 60
}

export interface ResultAction {
  label: string
  href: string
  variant: 'primary' | 'secondary' | 'whatsapp'
}

export interface ResultItem {
  type: 'alert' | 'success'
  emojiCode: string   // OpenMoji codepoint
  category: string
  title: string
  message: string
  tip?: string
  actions?: ResultAction[]
}

export interface DiagnosticResult {
  score: number        // 0–100
  scoreLabel: string
  scoreColor: string   // hex
  globalMessage: string
  headline: string     // psycho headline for results page
  items: ResultItem[]
}

const RDV_LINK = '/packs'
const PACK_DETOX = '/packs/detox'
const WA_LINK  = 'https://wa.me/22506250740'
const MENU_LINK = 'https://wa.me/22506250740?text=Bonjour%2C%20je%20voudrais%20recevoir%20le%20menu%20du%20jour%20!'
const DIAGNOSTIC_LINK = '/login'

// ─── Calcul score ─────────────────────────────────────────────────────────────
function computeScore(data: DiagnosticRapideInput): number {
  let score = 0

  // Morphologie (25 pts)
  if (data.morphologie === 'NORMAL') score += 25
  else if (data.morphologie === 'SURPOIDS') score += 10
  else score += 0

  // Hydratation (20 pts)
  if (data.eauQuotidienne >= 1500) score += 20
  else if (data.eauQuotidienne >= 1000) score += 12
  else if (data.eauQuotidienne >= 500) score += 6
  else score += 0

  // Fruits (20 pts)
  if (data.fruitsJours >= 2) score += 20
  else if (data.fruitsJours === 1) score += 12
  else score += 0

  // Légumes (20 pts)
  if (data.legumesAssiette >= 100) score += 20
  else if (data.legumesAssiette >= 50) score += 15
  else if (data.legumesAssiette >= 25) score += 8
  else score += 0

  // Sport (15 pts)
  if (data.sportMinutes >= 60) score += 15
  else if (data.sportMinutes >= 20) score += 9
  else score += 0

  // Pathologies réduisent légèrement
  if (data.pathologies.hypertension) {
    const years = data.pathologies.hypertensionYears
    score -= years === '10+' ? 8 : years === '5-10' ? 5 : 3
  }
  if (data.pathologies.diabete) {
    const years = data.pathologies.diabeteYears
    score -= years === '10+' ? 8 : years === '5-10' ? 5 : 3
  }

  return Math.max(0, Math.min(100, score))
}

function scoreLabel(s: number): { label: string; color: string; headline: string; globalMessage: string } {
  if (s >= 80) return {
    label: 'Excellent',
    color: '#2e7d32',
    headline: 'Bravo — vous êtes sur la bonne voie ! 🎉',
    globalMessage: 'Votre hygiène de vie est globalement solide. Quelques ajustements ciblés et vous atteindrez votre plein potentiel santé.',
  }
  if (s >= 60) return {
    label: 'Bien',
    color: '#558b2f',
    headline: 'Bon départ — mais votre corps mérite mieux !',
    globalMessage: 'Vous avez de bons réflexes, mais quelques habitudes vous freinent sans que vous le sachiez. Un accompagnement personnalisé changera tout.',
  }
  if (s >= 40) return {
    label: 'À améliorer',
    color: '#f57c00',
    headline: 'Votre corps vous envoie des signaux — écoutez-les.',
    globalMessage: 'Des ajustements simples mais précis peuvent transformer votre énergie, votre poids et votre bien-être en quelques semaines.',
  }
  return {
    label: 'Risque élevé',
    color: '#c62828',
    headline: 'Action urgente — chaque semaine compte.',
    globalMessage: 'Vos habitudes actuelles exposent votre santé à des risques réels. Notre équipe est là pour inverser ça, rapidement et durablement.',
  }
}

// ─── Analyse principale ────────────────────────────────────────────────────────
export function analyzeDiagnostic(data: DiagnosticRapideInput): DiagnosticResult {
  const items: ResultItem[] = []
  const score = computeScore(data)
  const { label, color, headline, globalMessage } = scoreLabel(score)

  // 1. Pathologies
  if (data.pathologies.hypertension || data.pathologies.diabete) {
    const names: string[] = []
    if (data.pathologies.hypertension) names.push(`hypertension (${data.pathologies.hypertensionYears || '0-5'} ans)`)
    if (data.pathologies.diabete) names.push(`diabète (${data.pathologies.diabeteYears || '0-5'} ans)`)

    items.push({
      type: 'alert',
      emojiCode: '1FAC0',
      category: 'pathologies',
      title: `Pathologie(s) détectée(s) : ${names.join(' & ')}`,
      message: 'La durée d\'évolution de votre condition nécessite un suivi nutritionnel spécialisé. L\'alimentation est un levier puissant pour réduire vos médicaments et améliorer votre qualité de vie.',
      tip: '95 % de nos clients avec pathologies chroniques constatent une amélioration significative en 8 semaines d\'accompagnement.',
      actions: [
        { label: '🎯 Voir nos programmes santé', href: RDV_LINK, variant: 'primary' },
        { label: '💬 Nous contacter sur WhatsApp', href: WA_LINK, variant: 'whatsapp' },
      ],
    })
  }

  // 2. Morphologie
  if (data.morphologie === 'OBESE') {
    items.push({
      type: 'alert',
      emojiCode: '2696',
      category: 'morphologie',
      title: 'Morphologie — obésité détectée',
      message: 'L\'obésité augmente significativement les risques cardiovasculaires, de diabète et d\'hypertension. Une prise en charge nutritionnelle structurée est la première étape.',
      tip: 'Sans accompagnement, 95 % des personnes reprennent le poids perdu en moins de 2 ans. Avec nous, on construit des habitudes durables.',
      actions: [
        { label: '🌿 Découvrir notre programme', href: PACK_DETOX, variant: 'primary' },
        { label: '🔬 Faire le diagnostic complet', href: DIAGNOSTIC_LINK, variant: 'secondary' },
      ],
    })
  } else if (data.morphologie === 'SURPOIDS') {
    items.push({
      type: 'alert',
      emojiCode: '2696',
      category: 'morphologie',
      title: 'Morphologie — surpoids détecté',
      message: 'Le surpoids n\'est pas une fatalité. Avec les bons ajustements alimentaires, un retour à un poids santé est atteignable en quelques mois.',
      tip: 'Nos membres en surpoids perdent en moyenne 4–6 kg le premier mois avec notre programme minceur personnalisé.',
      actions: [
        { label: '🌿 Voir notre programme minceur', href: PACK_DETOX, variant: 'primary' },
        { label: '💬 Parler à une experte', href: WA_LINK, variant: 'whatsapp' },
      ],
    })
  } else {
    items.push({
      type: 'success',
      emojiCode: '1F4AA',
      category: 'morphologie',
      title: 'Morphologie — poids normal ✓',
      message: 'Félicitations ! Votre poids est dans les normes santé. Continuez à entretenir ce capital — un suivi régulier vous aidera à le maintenir sur le long terme.',
      tip: 'Maintenir un poids santé après 30 ans demande des stratégies précises. Notre programme équilibre vous y aide.',
    })
  }

  // 3. Hydratation
  if (data.eauQuotidienne < 1500) {
    const manque = 1500 - data.eauQuotidienne
    items.push({
      type: 'alert',
      emojiCode: '1F4A7',
      category: 'hydratation',
      title: 'Hydratation insuffisante',
      message: `Vous buvez ${data.eauQuotidienne} ml par jour — il vous manque ${manque} ml pour atteindre le minimum recommandé (1,5 L). La déshydratation chronique cause fatigue, maux de tête, prise de poids et accélère le vieillissement cellulaire.`,
      tip: '💡 Astuce : commencez chaque matin par 2 grands verres d\'eau avant le café. En 3 jours, votre énergie change.',
      actions: [
        { label: '🥤 Recevoir nos visuels d\'hydratation', href: WA_LINK + '?text=Bonjour%2C%20je%20voudrais%20recevoir%20les%20conseils%20hydratation%20!', variant: 'whatsapp' },
        { label: '🎯 Découvrir nos programmes', href: RDV_LINK, variant: 'primary' },
      ],
    })
  } else {
    items.push({
      type: 'success',
      emojiCode: '1F4A7',
      category: 'hydratation',
      title: 'Hydratation — objectif atteint ! 💧',
      message: `Excellent ! Vous buvez ${data.eauQuotidienne} ml par jour — votre corps est bien hydraté. Cela favorise un métabolisme efficace, une belle peau et une énergie stable.`,
      tip: 'Continuez ainsi ! Augmentez votre apport lors des journées chaudes ou sportives.',
      actions: [
        { label: '🍽️ Recevoir les menus du jour', href: MENU_LINK, variant: 'primary' },
      ],
    })
  }

  // 4. Fruits
  if (data.fruitsJours < 1) {
    items.push({
      type: 'alert',
      emojiCode: '1F96D',
      category: 'fruits',
      title: 'Consommation de fruits — insuffisante',
      message: 'Vous n\'avez consommé aucun fruit aujourd\'hui. Les fruits sont indispensables : vitamines, fibres, antioxydants. Sans eux, votre immunité et votre énergie s\'effondrent progressivement.',
      tip: '🥭 En Afrique de l\'Ouest, nous avons des fruits extraordinaires : mangue, papaye, ananas, baobab. 1 à 3 fruits/jour, c\'est simple et délicieux !',
      actions: [
        { label: '🍽️ Recevoir nos menus riches en fruits', href: MENU_LINK, variant: 'primary' },
        { label: '🎯 Découvrir nos programmes', href: RDV_LINK, variant: 'secondary' },
      ],
    })
  } else {
    items.push({
      type: 'success',
      emojiCode: '1F34D',
      category: 'fruits',
      title: 'Fruits — excellente consommation ! 🍍',
      message: 'Bravo ! 2+ fruits par jour, c\'est exactement ce que recommande l\'OMS. Votre apport en vitamines et antioxydants est optimal.',
      tip: 'Variez les fruits selon les saisons pour diversifier vos micronutriments.',
      actions: [
        { label: '🍽️ Découvrir nos menus équilibrés', href: MENU_LINK, variant: 'primary' },
      ],
    })
  }

  // 5. Légumes
  if (data.legumesAssiette < 50) {
    items.push({
      type: 'alert',
      emojiCode: '1F966',
      category: 'legumes',
      title: 'Légumes — part dans l\'assiette insuffisante',
      message: `Seulement ${data.legumesAssiette}% de légumes dans votre assiette. L'OMS recommande au minimum la moitié de l'assiette à chaque repas. Les légumes régulent votre glycémie, alimentent vos bonnes bactéries intestinales et préviennent l'inflammation.`,
      tip: '🥗 Commencez chaque repas par une salade — cela réduit naturellement votre appétit de 20% et augmente votre satiété.',
      actions: [
        { label: '🍽️ Recevoir nos menus riches en légumes', href: MENU_LINK, variant: 'primary' },
        { label: '🎯 Découvrir nos programmes', href: RDV_LINK, variant: 'secondary' },
      ],
    })
  } else {
    items.push({
      type: 'success',
      emojiCode: '1F957',
      category: 'legumes',
      title: `Légumes — ${data.legumesAssiette}% dans l'assiette ✓`,
      message: 'Très bien ! Vous donnez à votre corps les fibres et micronutriments dont il a besoin. Votre microbiote intestinal vous remercie.',
    })
  }

  // 6. Sport
  if (data.sportMinutes < 20) {
    items.push({
      type: 'alert',
      emojiCode: '1F6CB',
      category: 'sport',
      title: 'Activité physique — sédentarité détectée',
      message: 'Aucune activité physique régulière est l\'un des facteurs de risque les plus puissants pour les maladies chroniques. 30 minutes par jour suffisent pour transformer radicalement votre santé.',
      tip: '🚶 Commencez simplement : 15 min de marche rapide matin et soir. En 3 semaines, vous sentirez la différence.',
      actions: [
        { label: '🏋️ Rejoindre la communauté bien-être', href: WA_LINK + '?text=Bonjour%2C%20je%20souhaite%20rejoindre%20la%20communaut%C3%A9%20bien-%C3%AAtre%20!', variant: 'whatsapp' },
        { label: '🎯 Découvrir nos programmes', href: RDV_LINK, variant: 'primary' },
      ],
    })
  } else if (data.sportMinutes === 20) {
    items.push({
      type: 'alert',
      emojiCode: '1F6B6',
      category: 'sport',
      title: 'Activité physique — en bonne voie',
      message: '15–30 min de sport c\'est encourageant ! Pour des bénéfices santé optimaux (perte de poids, cardio, humeur), visez 45–60 min par jour.',
      tip: 'Rejoignez notre communauté pour découvrir nos partenaires sportifs à Ouagadougou.',
      actions: [
        { label: '🏃 Rejoindre la communauté sport', href: WA_LINK + '?text=Bonjour%2C%20je%20souhaite%20rejoindre%20la%20communaut%C3%A9%20sport%20!', variant: 'whatsapp' },
      ],
    })
  } else {
    items.push({
      type: 'success',
      emojiCode: '1F3C3',
      category: 'sport',
      title: 'Sport — niveau excellent ! 🏃',
      message: '1h+ de sport par jour, c\'est remarquable. Vous avez compris que le mouvement est la base de toute santé durable. Associez ça à une nutrition optimale pour décupler vos résultats.',
      actions: [
        { label: '🎯 Découvrir nos programmes', href: RDV_LINK, variant: 'primary' },
      ],
    })
  }

  return { score, scoreLabel: label, scoreColor: color, headline, globalMessage, items }
}
