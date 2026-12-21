import { mkdir } from 'node:fs/promises';
import { expect, test as setup } from '@playwright/test';

const authFile = 'playwright/.auth/user.json';

setup('prepara la sesión de demostración', { tag: '@smoke' }, async ({ page }) => {
  await mkdir('playwright/.auth', { recursive: true });
  await page.goto('/');
  await page.getByLabel('Correo').fill('ana@brujula.invalid');
  await page.getByLabel('Clave').fill('brujula-demo');
  await page.getByRole('button', { name: 'Entrar' }).click();
  await expect(page.getByRole('heading', { name: 'Existencias de Brújula' })).toBeVisible();
  await page.context().storageState({ path: authFile });
});
