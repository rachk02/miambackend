import ExcelJS from 'exceljs'

export interface ExcelFormatterOptions {
  fields?: string[]
  sheetName?: string
  fieldLabels?: Record<string, string>
}

const PRIMARY = '1f3817'
const BORDER_COLOR = 'e8f0e5'

export class ExcelFormatter {
  async format<T extends Record<string, unknown>>(data: T[], options?: ExcelFormatterOptions): Promise<Buffer> {
    const workbook = new ExcelJS.Workbook()
    const sheet = workbook.addWorksheet(options?.sheetName ?? 'Export')

    const records = data ?? []
    const fields = options?.fields ?? (records.length > 0 ? Object.keys(records[0]) : [])
    const labels = options?.fieldLabels ?? {}

    // Header style
    const headerStyle: Partial<ExcelJS.Style> = {
      font: { bold: true, color: { argb: 'FFFFFFFF' }, size: 11 },
      fill: { type: 'pattern', pattern: 'solid', fgColor: { argb: `FF${PRIMARY}` } },
      alignment: { horizontal: 'left', vertical: 'middle' },
      border: {
        top: { style: 'thin', color: { argb: `FF${BORDER_COLOR}` } },
        bottom: { style: 'thin', color: { argb: `FF${BORDER_COLOR}` } },
        left: { style: 'thin', color: { argb: `FF${BORDER_COLOR}` } },
        right: { style: 'thin', color: { argb: `FF${BORDER_COLOR}` } },
      },
    }

    const headerRow = sheet.addRow(fields.map(f => labels[f] ?? f))
    headerRow.eachCell(cell => {
      cell.style = headerStyle
    })

    // Data rows
    const dataStyle: Partial<ExcelJS.Style> = {
      font: { size: 10 },
      border: {
        top: { style: 'thin', color: { argb: `FF${BORDER_COLOR}` } },
        bottom: { style: 'thin', color: { argb: `FF${BORDER_COLOR}` } },
        left: { style: 'thin', color: { argb: `FF${BORDER_COLOR}` } },
        right: { style: 'thin', color: { argb: `FF${BORDER_COLOR}` } },
      },
    }

    for (const record of records) {
      const row = sheet.addRow(fields.map(f => {
        const val = record[f]
        return val === null || val === undefined ? '' : val
      }))
      row.eachCell(cell => {
        cell.style = dataStyle
      })
    }

    // Auto-fit columns
    sheet.columns.forEach(column => {
      let maxLength = 10
      if (column.eachCell) {
        column.eachCell({ includeEmpty: true }, cell => {
          const val = cell.value?.toString() ?? ''
          maxLength = Math.max(maxLength, val.length + 2)
        })
      }
      column.width = Math.min(maxLength, 50)
    })

    // Metadata sheet
    const metaSheet = workbook.addWorksheet('Info')
    metaSheet.addRow(['Export MIAM DIET'])
    metaSheet.addRow(['Généré le', new Date().toISOString()])
    metaSheet.addRow(['Type', options?.sheetName ?? 'Export'])
    metaSheet.addRow(['Lignes', records.length])

    const buf = await workbook.xlsx.writeBuffer()
    return Buffer.from(buf)
  }
}
