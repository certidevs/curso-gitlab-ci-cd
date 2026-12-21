import { expect, test } from '@playwright/test';

test('añade una existencia de inventario', { tag: '@smoke' }, async ({ page }) => {
  await page.goto('/');
  await page.getByLabel('SKU').fill('chaqueta-01');
  await page.getByLabel('Nombre').fill('Chaqueta ligera');
  await page.getByRole('button', { name: 'Añadir existencia' }).click();

  await expect(page.getByRole('listitem')).toHaveText('CHAQUETA-01 — Chaqueta ligera');
  await expect(page.getByRole('status')).toHaveText('Existencia añadida.');
});

test('muestra el nombre del producto', async ({ page }) => {
  await page.goto('/');
  await page.getByLabel('SKU').fill('cable-01');
  await page.getByLabel('Nombre').fill('Cable de montaña');
  await page.getByRole('button', { name: 'Añadir existencia' }).click();

  await expect(page.getByRole('listitem')).toHaveText('CABLE-01 — Cable de montaña');
});

test('impide añadir dos veces el mismo SKU', async ({ page }) => {
  await page.goto('/');
  await page.getByLabel('SKU').fill('cable-01');
  await page.getByLabel('Nombre').fill('Cable de montaña');
  await page.getByRole('button', { name: 'Añadir existencia' }).click();
  await page.getByLabel('SKU').fill('CABLE-01');
  await page.getByLabel('Nombre').fill('Cable duplicado');
  await page.getByRole('button', { name: 'Añadir existencia' }).click();

  await expect(page.getByRole('listitem')).toHaveCount(1);
  await expect(page.getByRole('status')).toHaveText('El SKU CABLE-01 ya existe.');
});
