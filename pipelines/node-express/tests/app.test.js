const request = require('supertest');
const { createApp } = require('../src/app');

describe('API de existencias', () => {
  let app;

  beforeEach(() => {
    app = createApp();
  });

  test('crea una existencia y normaliza el SKU', async () => {
    const response = await request(app)
      .post('/api/existencias')
      .send({ sku: 'chaqueta-01', name: 'Chaqueta ligera' });

    expect(response.status).toBe(201);
    expect(response.body).toEqual({ sku: 'CHAQUETA-01', name: 'Chaqueta ligera' });
    await expect(request(app).get('/api/existencias')).resolves.toMatchObject({ body: [response.body] });
  });

  test('rechaza SKU duplicado sin crear otra existencia', async () => {
    await request(app).post('/api/existencias').send({ sku: 'cable-01', name: 'Cable de montaña' });
    const duplicate = await request(app)
      .post('/api/existencias')
      .send({ sku: 'CABLE-01', name: 'Cable duplicado' });
    const list = await request(app).get('/api/existencias');

    expect(duplicate.status).toBe(409);
    expect(duplicate.body.error).toBe('El SKU CABLE-01 ya existe.');
    expect(list.body).toHaveLength(1);
  });
});
