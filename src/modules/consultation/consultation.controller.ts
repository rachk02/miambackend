import { Request, Response } from 'express'
import { successResponse } from '../../shared/utils/response'

export function getConsultationInfo(_req: Request, res: Response) {
  successResponse(res, {
    calendarLink: process.env.CONSULTATION_CALENDAR_LINK || 'https://calendar.google.com/calendar/u/0/appointments/schedules/AcZssZ3KIZ9PfL1rksUJBTXuZqeKymnnbArH6bPAGjRvh776IxSXCOVegKLuUdYFUcho_WKd_SrF6gUh',
    whatsapp: {
      numero: process.env.WHATSAPP_BUSINESS_NUMBER || '22606250740',
      lien: `https://wa.me/${process.env.WHATSAPP_BUSINESS_NUMBER || '22606250740'}`,
      communaute: process.env.WHATSAPP_COMMUNITY_LINK || 'https://chat.whatsapp.com/CdJHUpQAcSl75vdY91Symt',
    },
    telephone: ['75 23 67 18', '06 25 07 40'],
    description: 'Consultation nutritionnelle avec notre Nutritionniste Experte — cabinet ou en ligne selon vos disponibilités.',
  })
}
