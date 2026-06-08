import { prisma } from '../../shared/config/database'
import { PlateformeSource } from '@prisma/client'

function genererSlug(titre: string): string {
  const slug = titre
    .toLowerCase()
    .normalize('NFD')
    .replace(/\p{Mn}/gu, '')        // supprimer les diacritiques (accents) — Unicode-aware
    .replace(/[^a-z0-9\s-]/g, '')   // supprimer caractères spéciaux résiduels
    .trim()
    .replace(/\s+/g, '-')
    .slice(0, 80)
  // Loop C — fallback : titre uniquement composé de caractères spéciaux → slug "" invalide
  return slug || 'article'
}

// Loops 5-10 — unicité garantie : suffixe numérique si slug déjà pris (article-2, article-3...)
// excludeId : lors d'un updateArticle, l'article lui-même ne compte pas comme conflit
async function genererSlugUnique(titre: string, excludeId?: string): Promise<string> {
  const base = genererSlug(titre)
  let slug = base
  let n = 1
  while (true) {
    const existing = await prisma.article.findUnique({ where: { slug }, select: { id: true } })
    if (!existing || existing.id === excludeId) break
    slug = `${base}-${++n}`
  }
  return slug
}

// ─── Public ───────────────────────────────────────────────────────────────────

export async function listerArticles(page = 1, limit = 10) {
  // Loop D — cap à 20 sur les routes publiques
  const cappedLimit = Math.min(limit, 20)
  const skip = (page - 1) * cappedLimit
  const [articles, total] = await Promise.all([
    prisma.article.findMany({
      where:   { publie: true },
      select:  { id: true, titre: true, slug: true, extrait: true, image: true, createdAt: true, User: { select: { nom: true } } },
      orderBy: { createdAt: 'desc' },
      skip,
      take:    cappedLimit,
    }),
    prisma.article.count({ where: { publie: true } }),
  ])
  return { articles, pagination: { page, limit: cappedLimit, total, totalPages: Math.ceil(total / cappedLimit) } }
}

export async function getArticleParSlug(slug: string) {
  const article = await prisma.article.findUnique({
    where:   { slug },
    include: {
      User: { select: { nom: true } },
      sources: { select: { id: true, url: true, plateforme: true }, orderBy: { createdAt: 'asc' } },
    },
  })
  if (!article || !article.publie) throw new Error('NOT_FOUND')
  return article
}

// ─── Admin ────────────────────────────────────────────────────────────────────

export async function getArticleParId(id: string) {
  const article = await prisma.article.findUnique({
    where: { id },
    include: {
      User: { select: { nom: true } },
      sources: { select: { id: true, url: true, plateforme: true }, orderBy: { createdAt: 'asc' } },
    },
  })
  if (!article) throw new Error('NOT_FOUND')
  return article
}

export async function listerArticlesAdmin(page = 1, limit = 20) {
  // Loop D — cap à 50 pour l'admin
  const cappedLimit = Math.min(limit, 50)
  const skip = (page - 1) * cappedLimit
  const [articles, total] = await Promise.all([
    prisma.article.findMany({
      select:  { id: true, titre: true, slug: true, image: true, publie: true, createdAt: true, User: { select: { nom: true } } },
      orderBy: { createdAt: 'desc' },
      skip,
      take:    cappedLimit,
    }),
    prisma.article.count(),
  ])
  return { articles, pagination: { page, limit: cappedLimit, total, totalPages: Math.ceil(total / cappedLimit) } }
}

export async function creerArticle(auteurId: string, data: {
  titre: string
  contenu: string
  extrait?: string | null
  image?: string | null
  publie?: boolean
}) {
  // Loop A — slug unique garanti : pas de P2002 en cas de titre dupliqué
  const slug = await genererSlugUnique(data.titre)
  return prisma.article.create({ data: { ...data, slug, auteurId } })
}

export async function updateArticle(id: string, data: Partial<{
  titre: string
  contenu: string
  extrait: string | null
  image: string | null
  publie: boolean
}>) {
  const article = await prisma.article.findUnique({ where: { id } })
  if (!article) throw new Error('NOT_FOUND')

  // Loop B — exclure l'article lui-même du check d'unicité (excludeId = id)
  const slug = data.titre ? await genererSlugUnique(data.titre, id) : undefined

  return prisma.article.update({ where: { id }, data: { ...data, ...(slug && { slug }) } })
}

export async function togglePublier(id: string) {
  const article = await prisma.article.findUnique({ where: { id } })
  if (!article) throw new Error('NOT_FOUND')
  return prisma.article.update({ where: { id }, data: { publie: !article.publie } })
}

export async function supprimerArticle(id: string) {
  const article = await prisma.article.findUnique({ where: { id } })
  if (!article) throw new Error('NOT_FOUND')
  return prisma.article.delete({ where: { id } })
}

// ─── Sources ─────────────────────────────────────────────────────────────────

export async function ajouterSource(articleId: string, url: string, plateforme: string) {
  const article = await prisma.article.findUnique({ where: { id: articleId } })
  if (!article) throw new Error('NOT_FOUND')
  return prisma.articleSource.create({ data: { articleId, url, plateforme: plateforme as PlateformeSource } })
}

export async function supprimerSource(id: string) {
  const source = await prisma.articleSource.findUnique({ where: { id } })
  if (!source) throw new Error('NOT_FOUND')
  return prisma.articleSource.delete({ where: { id } })
}
