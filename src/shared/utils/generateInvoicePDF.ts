import PDFDocument from 'pdfkit'

export type InvoiceItem = { name: string; quantity: number; unitPrice: number }
export type InvoiceData = {
  numeroFacture: string
  date: Date
  items: InvoiceItem[]
  total: number
  clientNom?: string | null
  clientTelephone?: string | null
}

const GREEN_DARK = '#1f3817'
const GREEN_MID  = '#437032'
const GREEN_LIGHT = '#f0f7ed'
const TEXT_DARK  = '#1a1d1a'
const TEXT_MID   = '#6b7268'
const BORDER     = '#e8f0e5'
const PAGE_W     = 595
const MARGIN     = 50
const R          = PAGE_W - MARGIN

function fmt(n: number): string {
  return Math.round(n).toString().replace(/\B(?=(\d{3})+(?!\d))/g, ' ')
}

export async function generateInvoicePDF(data: InvoiceData): Promise<Buffer> {
  return new Promise((resolve, reject) => {
    const doc = new PDFDocument({ size: 'A4', margin: MARGIN })
    const chunks: Buffer[] = []
    doc.on('data', c => chunks.push(c))
    doc.on('end', () => resolve(Buffer.concat(chunks)))
    doc.on('error', reject)

    doc.font('Helvetica-Bold').fontSize(18).fillColor(GREEN_DARK).text('MIAM DIET', MARGIN, 40)
    doc.font('Helvetica').fontSize(8).fillColor(TEXT_MID)
      .text('Ouagadougou, Burkina Faso . contact@miamdiet.bf . +226 06 25 07 40', MARGIN, 58)

    doc.moveTo(MARGIN, 68).lineTo(R, 68).strokeColor(BORDER).lineWidth(1).stroke()

    doc.font('Helvetica-Bold').fontSize(13).fillColor(TEXT_DARK).text('FACTURE', MARGIN, 80)

    doc.font('Helvetica').fontSize(9).fillColor(TEXT_MID)
    doc.text('N. ' + data.numeroFacture, MARGIN, 95)
    doc.text(data.date.toLocaleDateString('fr-FR', { day: 'numeric', month: 'long', year: 'numeric' }), MARGIN, 107)

    let ry = 80
    if (data.clientNom || data.clientTelephone) {
      doc.font('Helvetica-Bold').fillColor(TEXT_DARK).text('FACTURE A', R, ry, { align: 'right' })
      doc.font('Helvetica').fillColor(TEXT_MID)
      if (data.clientNom)      { ry += 14; doc.text(data.clientNom,      R, ry, { align: 'right' }) }
      if (data.clientTelephone) { ry += 14; doc.text(data.clientTelephone, R, ry, { align: 'right' }) }
    }

    let ty = 125
    doc.rect(MARGIN, ty - 4, R - MARGIN, 16).fill(GREEN_LIGHT)
    doc.font('Helvetica-Bold').fontSize(8).fillColor(GREEN_MID)
    doc.text('ARTICLE',       MARGIN + 4, ty)
    doc.text('QTE',            290,        ty, { align: 'right' })
    doc.text('P.U. (FCFA)',  380,        ty, { align: 'right' })
    doc.text('TOTAL (FCFA)',  R - 4,     ty, { align: 'right' })
    ty += 18

    doc.font('Helvetica').fontSize(9).fillColor(TEXT_DARK)
    data.items.forEach(item => {
      const name  = item.name.length > 42 ? item.name.slice(0, 42) + '...' : item.name
      const total = item.unitPrice * item.quantity
      doc.text(name,                                 MARGIN + 4, ty)
      doc.text(String(item.quantity),                  290,        ty, { align: 'right' })
      doc.text(fmt(item.unitPrice),                    380,        ty, { align: 'right' })
      doc.text(fmt(total),                             R - 4,     ty, { align: 'right' })
      ty += 14
      doc.moveTo(MARGIN, ty - 4).lineTo(R, ty - 4).strokeColor(BORDER).lineWidth(0.5).stroke()
    })

    ty += 6
    doc.rect(380, ty - 4, R - 380, 18).fill(GREEN_DARK)
    doc.font('Helvetica-Bold').fontSize(10).fillColor('white')
    doc.text('TOTAL', 385, ty)
    doc.text(fmt(data.total) + ' FCFA', R - 4, ty, { align: 'right' })
    ty += 24

    doc.font('Helvetica-Oblique').fontSize(8).fillColor(TEXT_MID)
      .text('Le paiement sera confirme via WhatsApp par notre equipe.', MARGIN, ty)

    doc.font('Helvetica').fontSize(7).fillColor('#aaaaaa')
      .text('Merci pour votre confiance . miamdiet.bf', PAGE_W / 2, 820, { align: 'center' })

    doc.end()
  })
}
