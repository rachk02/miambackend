import PDFDocument from 'pdfkit'

interface InvoiceItem {
  nom: string
  quantite: number
  prix: number
}

interface InvoiceData {
  id: string
  numeroFacture: string
  montant: number
  createdAt: Date
  User?: { nom?: string | null; email?: string; telephone?: string | null } | null
  items?: InvoiceItem[]
}

const PRIMARY = '#1f3817'
const ACCENT = '#ff6b4a'

export class PdfFormatter {
  generateInvoice(commande: InvoiceData): Promise<Buffer> {
    return new Promise((resolve, reject) => {
      const doc = new PDFDocument({ margin: 50, size: 'A4' })
      const chunks: Buffer[] = []

      doc.on('data', (chunk: Buffer) => chunks.push(chunk))
      doc.on('end', () => resolve(Buffer.concat(chunks)))
      doc.on('error', reject)

      const pageWidth = doc.page.width - 100

      // --- Header bandeau ---
      doc.rect(0, 0, doc.page.width, 120)
        .fill(PRIMARY)

      doc.fillColor('#ffffff')
        .fontSize(24)
        .font('Helvetica-Bold')
        .text('MIAM DIET', 50, 30)

      doc.fontSize(10)
        .font('Helvetica')
        .text('Nutrition intelligente - Burkina Faso', 50, 60)
        .text('F CFA', 50, 75)

      doc.fontSize(16)
        .font('Helvetica-Bold')
        .text('FACTURE', pageWidth - 100 + 50, 30, { width: 200, align: 'right' })

      doc.fontSize(9)
        .font('Helvetica')
        .text(`N° ${commande.numeroFacture}`, pageWidth - 100 + 50, 55, { width: 200, align: 'right' })
        .text(`Date: ${new Date(commande.createdAt).toLocaleDateString('fr-FR')}`, pageWidth - 100 + 50, 70, { width: 200, align: 'right' })

      // --- Client info ---
      doc.fillColor('#1a1d1a')
        .fontSize(11)
        .font('Helvetica-Bold')
        .text('Client', 50, 150)

      doc.fontSize(10)
        .font('Helvetica')
      if (commande.User?.nom) doc.text(`Nom: ${commande.User.nom}`, 50, 170)
      if (commande.User?.email) doc.text(`Email: ${commande.User.email}`, 50, 185)
      if (commande.User?.telephone) doc.text(`Tél: ${commande.User.telephone}`, 50, 200)

      // --- Articles table ---
      const tableTop = 250
      const colX = { article: 50, quantite: 300, pu: 370, total: 450 }

      doc.rect(50, tableTop - 6, pageWidth, 20)
        .fill(PRIMARY)

      doc.fillColor('#ffffff')
        .fontSize(10)
        .font('Helvetica-Bold')
        .text('Article', colX.article, tableTop)
        .text('Qté', colX.quantite, tableTop, { width: 60, align: 'center' })
        .text('P.U. (FCFA)', colX.pu, tableTop, { width: 80, align: 'right' })
        .text('Total (FCFA)', colX.total, tableTop, { width: 100, align: 'right' })

      doc.fillColor('#1a1d1a')
        .font('Helvetica')
        .fontSize(9)

      let y = tableTop + 25
      const items = commande.items ?? []
      for (const item of items) {
        doc.text(item.nom, colX.article, y)
          .text(String(item.quantite), colX.quantite, y, { width: 60, align: 'center' })
          .text(item.prix.toLocaleString('fr-FR'), colX.pu, y, { width: 80, align: 'right' })
          .text((item.prix * item.quantite).toLocaleString('fr-FR'), colX.total, y, { width: 100, align: 'right' })
        y += 20
      }

      // --- Total line ---
      y += 10
      doc.rect(300, y - 6, 250, 30)
        .fill(ACCENT)

      doc.fillColor('#ffffff')
        .fontSize(12)
        .font('Helvetica-Bold')
        .text('TOTAL :', 310, y + 2)
        .text(`${commande.montant.toLocaleString('fr-FR')} FCFA`, 380, y + 2, { width: 160, align: 'right' })

      // --- Footer ---
      const footerY = doc.page.height - 80
      doc.fillColor('rgba(0,0,0,0.45)')
        .fontSize(8)
        .font('Helvetica')
        .text('MIAM DIET - Nutrition intelligente', 50, footerY)
        .text('Burkina Faso | Contact: contact@miamdiet.bf', 50, footerY + 12)
        .text(`Facture générée le ${new Date().toLocaleDateString('fr-FR')}`, 50, footerY + 24)

      doc.end()
    })
  }
}

export type { InvoiceData, InvoiceItem }
