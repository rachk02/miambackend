import { Request, Response } from 'express'
import { CsvFormatter } from './formatters/csv.formatter'
import { JsonFormatter } from './formatters/json.formatter'
import { ExcelFormatter } from './formatters/excel.formatter'
import { PdfFormatter } from './formatters/pdf.formatter'
import {
  EXPORT_CATEGORIES, ENTITY_FIELD_LABELS,
} from './export.types'
import {
  ALL_EXPORT_FUNCTIONS, exportFacture, ExportFilters,
} from './export.service'
import { successResponse, errorResponse } from '../../shared/utils/response'
import archiver from 'archiver'

function qs(val: unknown): string | undefined {
  if (typeof val === 'string') return val
  if (Array.isArray(val) && typeof val[0] === 'string') return val[0]
  return undefined
}

const csvFormatter = new CsvFormatter()
const jsonFormatter = new JsonFormatter()
const excelFormatter = new ExcelFormatter()
const pdfFormatter = new PdfFormatter()

function parseFilters(req: Request): ExportFilters {
  return {
    from: qs(req.query.from),
    to: qs(req.query.to),
    ids: qs(req.query.ids)?.split(',').filter(Boolean),
  }
}

function getFormat(req: Request): string {
  return qs(req.query.format) ?? 'csv'
}

function getEntity(req: Request): string {
  return String(req.params.entity)
}

function filename(entity: string, format: string): string {
  return `miam-diet-${entity}-${new Date().toISOString().split('T')[0]}.${format}`
}

// ── Get categories ───────────────────────────────────────────────

export async function getCategories(_req: Request, res: Response) {
  try {
    successResponse(res, EXPORT_CATEGORIES)
  } catch {
    errorResponse(res, 'Erreur serveur', 500, 'SERVER_ERROR')
  }
}

// ── Export single entity ─────────────────────────────────────────

export async function exportEntity(req: Request, res: Response) {
  try {
    const entity = getEntity(req)
    const format = getFormat(req)
    const filters = parseFilters(req)

    const exportFn = ALL_EXPORT_FUNCTIONS[entity]
    if (!exportFn) {
      return errorResponse(res, `Type d'export invalide: ${entity}`, 400, 'TYPE_INVALIDE')
    }

    const data = await exportFn(filters)
    const fields = ENTITY_FIELD_LABELS[entity] ?? {}

    if (format === 'json') {
      res.setHeader('Content-Type', 'application/json')
      res.setHeader('Content-Disposition', `attachment; filename="${filename(entity, 'json')}"`)
      return res.send(jsonFormatter.format(data))
    }

    if (format === 'xlsx') {
      const fieldList = Object.keys(fields).length > 0 ? Object.keys(fields) : undefined
      const buf = await excelFormatter.format(data as Record<string, unknown>[], {
        sheetName: entity,
        fields: fieldList,
        fieldLabels: fields,
      })
      res.setHeader('Content-Type', 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet')
      res.setHeader('Content-Disposition', `attachment; filename="${filename(entity, 'xlsx')}"`)
      return res.send(buf)
    }

    // Default: CSV
    const fieldList = Object.keys(fields).length > 0 ? Object.keys(fields) : undefined
    const csv = csvFormatter.format(data as Record<string, unknown>[], { fields: fieldList })
    res.setHeader('Content-Type', 'text/csv; charset=utf-8')
    res.setHeader('Content-Disposition', `attachment; filename="${filename(entity, 'csv')}"`)
    return res.send(csv)
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'TYPE_INVALIDE') {
      return errorResponse(res, 'Type d\'export invalide', 400, 'TYPE_INVALIDE')
    }
    return errorResponse(res, 'Erreur export', 500, 'SERVER_ERROR')
  }
}

// ── Facture PDF ──────────────────────────────────────────────────

export async function exportFacturePdf(req: Request, res: Response) {
  try {
    const commandeId = String(req.params.commandeId)
    const data = await exportFacture(commandeId)
    const pdf = await pdfFormatter.generateInvoice(data)

    res.setHeader('Content-Type', 'application/pdf')
    res.setHeader('Content-Disposition', `attachment; filename="facture-${data.numeroFacture}.pdf"`)
    return res.send(pdf)
  } catch (err: unknown) {
    if (err instanceof Error && err.message === 'NOT_FOUND') {
      return errorResponse(res, 'Commande introuvable', 404, 'NOT_FOUND')
    }
    return errorResponse(res, 'Erreur génération facture', 500, 'SERVER_ERROR')
  }
}

// ── Global ZIP ───────────────────────────────────────────────────

export async function exportGlobalZip(req: Request, res: Response) {
  try {
    const filters = parseFilters(req)
    const archive = archiver('zip', { zlib: { level: 6 } })

    res.setHeader('Content-Type', 'application/zip')
    res.setHeader('Content-Disposition', `attachment; filename="miam-diet-export-complet-${new Date().toISOString().split('T')[0]}.zip"`)
    archive.pipe(res)

    const entries = Object.entries(ALL_EXPORT_FUNCTIONS)
    for (const [entity, exportFn] of entries) {
      const data = await exportFn(filters)
      const fields = ENTITY_FIELD_LABELS[entity] ?? {}
      const fieldList = Object.keys(fields).length > 0 ? Object.keys(fields) : undefined
      const csv = csvFormatter.format(data as Record<string, unknown>[], { fields: fieldList })
      archive.append(csv, { name: `${entity}.csv` })
    }

    await archive.finalize()
  } catch {
    if (!res.headersSent) {
      errorResponse(res, 'Erreur export global', 500, 'SERVER_ERROR')
    }
  }
}

// ── Global JSON ──────────────────────────────────────────────────

export async function exportGlobalJson(req: Request, res: Response) {
  try {
    const filters = parseFilters(req)
    const result: Record<string, unknown[]> = {}

    const entries = Object.entries(ALL_EXPORT_FUNCTIONS)
    for (const [entity, exportFn] of entries) {
      result[entity] = await exportFn(filters)
    }

    res.setHeader('Content-Type', 'application/json')
    res.setHeader('Content-Disposition', `attachment; filename="miam-diet-export-complet-${new Date().toISOString().split('T')[0]}.json"`)
    return res.send(jsonFormatter.format(result))
  } catch {
    errorResponse(res, 'Erreur export global JSON', 500, 'SERVER_ERROR')
  }
}

// ── Export by category ───────────────────────────────────────────

export async function exportByCategory(req: Request, res: Response) {
  try {
    const categoryName = String(req.params.category)
    const category = EXPORT_CATEGORIES.find(c => c.name === categoryName)
    if (!category) {
      return errorResponse(res, 'Catégorie invalide', 400, 'CATEGORY_INVALIDE')
    }

    const filters = parseFilters(req)
    const archive = archiver('zip', { zlib: { level: 6 } })

    res.setHeader('Content-Type', 'application/zip')
    res.setHeader('Content-Disposition', `attachment; filename="miam-diet-${categoryName}-${new Date().toISOString().split('T')[0]}.zip"`)
    archive.pipe(res)

    for (const t of category.types) {
      const exportFn = ALL_EXPORT_FUNCTIONS[t.entity]
      if (!exportFn) continue
      const data = await exportFn(filters)
      const fields = ENTITY_FIELD_LABELS[t.entity] ?? {}
      const fieldList = Object.keys(fields).length > 0 ? Object.keys(fields) : undefined
      const csv = csvFormatter.format(data as Record<string, unknown>[], { fields: fieldList })
      archive.append(csv, { name: `${t.entity}.csv` })
    }

    await archive.finalize()
  } catch {
    if (!res.headersSent) {
      errorResponse(res, 'Erreur export catégorie', 500, 'SERVER_ERROR')
    }
  }
}
