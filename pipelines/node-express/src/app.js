const express = require('express');

function createApp() {
  const app = express();
  const items = [];
  app.use(express.json());

  app.get('/api/existencias', (_request, response) => {
    response.json(items);
  });

  app.post('/api/existencias', (request, response) => {
    const sku = String(request.body.sku ?? '').trim().toUpperCase();
    const name = String(request.body.name ?? '').trim();
    if (!sku || !name) {
      return response.status(400).json({ error: 'El SKU y el nombre son obligatorios.' });
    }
    if (items.some((item) => item.sku === sku)) {
      return response.status(409).json({ error: `El SKU ${sku} ya existe.` });
    }

    const item = { sku, name };
    items.push(item);
    return response.status(201).json(item);
  });

  return app;
}

module.exports = { createApp };
