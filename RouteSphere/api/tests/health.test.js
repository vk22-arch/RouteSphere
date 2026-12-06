const request=require('supertest');const app=require('../src/app');
describe('health endpoint',()=>{it('reports service health',async()=>{const r=await request(app).get('/health');expect(r.status).toBe(200);expect(r.body.status).toBe('ok')})});
