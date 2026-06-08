import request from 'supertest'
import app from '../app'
import { prisma } from '../shared/config/database'

beforeAll(async () => {
  await prisma.user.deleteMany({ where: { email: { contains: '@jest-test.com' } } })
})

afterAll(async () => {
  await prisma.user.deleteMany({ where: { email: { contains: '@jest-test.com' } } })
  await prisma.$disconnect()
})

describe('POST /api/v1/auth/register', () => {
  it('crée un utilisateur et retourne un token', async () => {
    const res = await request(app).post('/api/v1/auth/register').send({
      email: 'user1@jest-test.com', password: 'Test@1234', nom: 'Jest User',
    })
    expect(res.status).toBe(201)
    expect(res.body.success).toBe(true)
    expect(res.body.data.accessToken).toBeDefined()
    expect(res.body.data.user.email).toBe('user1@jest-test.com')
  })

  it('retourne EMAIL_TAKEN si email déjà utilisé', async () => {
    await request(app).post('/api/v1/auth/register').send({ email: 'dup@jest-test.com', password: 'Test@1234', nom: 'Dup User' })
    const res = await request(app).post('/api/v1/auth/register').send({ email: 'dup@jest-test.com', password: 'Test@1234', nom: 'Dup User' })
    expect(res.status).toBe(409)
    expect(res.body.error.code).toBe('EMAIL_TAKEN')
  })

  it('retourne 400 si données invalides', async () => {
    const res = await request(app).post('/api/v1/auth/register').send({ email: 'not-an-email', password: '123', nom: 'X' })
    expect(res.status).toBe(400)
  })
})

describe('POST /api/v1/auth/login', () => {
  it('connecte et retourne un token', async () => {
    await request(app).post('/api/v1/auth/register').send({ email: 'login@jest-test.com', password: 'Test@1234', nom: 'Login User' })
    const res = await request(app).post('/api/v1/auth/login').send({ email: 'login@jest-test.com', password: 'Test@1234' })
    expect(res.status).toBe(200)
    expect(res.body.data.accessToken).toBeDefined()
  })

  it('retourne INVALID_CREDENTIALS si mauvais mot de passe', async () => {
    const res = await request(app).post('/api/v1/auth/login').send({ email: 'login@jest-test.com', password: 'wrong' })
    expect(res.status).toBe(401)
    expect(res.body.error.code).toBe('INVALID_CREDENTIALS')
  })
})

describe('GET /api/v1/auth/me', () => {
  it('retourne le profil avec token valide', async () => {
    const reg = await request(app).post('/api/v1/auth/register').send({ email: 'me@jest-test.com', password: 'Test@1234', nom: 'Me User' })
    const token = reg.body.data.accessToken
    const res = await request(app).get('/api/v1/auth/me').set('Authorization', `Bearer ${token}`)
    expect(res.status).toBe(200)
    expect(res.body.data.user.email).toBe('me@jest-test.com')
  })

  it('retourne 401 sans token', async () => {
    const res = await request(app).get('/api/v1/auth/me')
    expect(res.status).toBe(401)
  })
})
