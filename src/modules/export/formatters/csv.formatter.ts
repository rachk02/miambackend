import { Parser } from 'json2csv'

export interface CsvFormatterOptions {
  fields?: string[]
  withBom?: boolean
}

export class CsvFormatter {
  format<T extends Record<string, unknown>>(data: T[], options?: CsvFormatterOptions): string {
    if (!data || data.length === 0) {
      const header = options?.fields?.join(',') ?? ''
      return options?.withBom !== false ? '\ufeff' + header : header
    }

    const fields = options?.fields ?? Object.keys(data[0])
    const parser = new Parser({ fields })
    const csv = parser.parse(data)

    return options?.withBom !== false ? '\ufeff' + csv : csv
  }
}
