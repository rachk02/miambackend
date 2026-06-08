export class JsonFormatter {
  format(data: unknown): string {
    return JSON.stringify(data, null, 2)
  }

  formatCompact(data: unknown): string {
    return JSON.stringify(data)
  }
}
