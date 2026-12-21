import { defineConfig, devices } from '@playwright/test';
import path from 'node:path';

const mode = process.env.PLAYWRIGHT_MODE ?? 'service';
const baseURL = process.env.PLAYWRIGHT_BASE_URL ?? (
  mode === 'webserver' ? 'http://127.0.0.1:4173' : 'http://tienda'
);
const browserLabel = process.env.BROWSER ?? 'local';
const shardLabel = process.env.SHARD ?? 'full';
const reportName = `${browserLabel}-${shardLabel}`;
const authFile = path.resolve('playwright/.auth/user.json');
const reporters = mode === 'webserver'
  ? [['list'], ['junit', { outputFile: `reports/junit-${reportName}.xml` }]]
  : [
      ['list'],
      ['blob', { outputDir: 'blob-report', fileName: `report-${reportName}.zip` }],
      ['junit', { outputFile: `reports/junit-${reportName}.xml` }],
    ];

export default defineConfig({
  testDir: './tests',
  fullyParallel: true,
  retries: process.env.CI ? 1 : 0,
  failOnFlakyTests: Boolean(process.env.CI),
  forbidOnly: Boolean(process.env.CI),
  workers: process.env.CI ? 1 : undefined,
  reporter: reporters,
  outputDir: 'test-results',
  use: {
    baseURL,
    screenshot: 'only-on-failure',
    video: 'retain-on-failure',
    trace: 'retain-on-failure',
  },
  webServer: mode === 'webserver' ? {
    command: 'node app/server.js',
    url: baseURL,
    reuseExistingServer: !process.env.CI,
    timeout: 30_000,
    env: { PORT: '4173' },
  } : undefined,
  projects: [
    {
      name: 'setup',
      testMatch: '**/auth.setup.js',
      use: {
        ...devices['Desktop Chrome'],
        launchOptions: process.env.CI ? { args: ['--disable-dev-shm-usage'] } : undefined,
      },
    },
    ...['chromium', 'firefox', 'webkit'].map((browserName) => ({
      name: browserName,
      testMatch: '**/*.spec.js',
      dependencies: ['setup'],
      use: {
        ...devices['Desktop Chrome'],
        browserName,
        storageState: authFile,
        launchOptions: browserName === 'chromium' && process.env.CI
          ? { args: ['--disable-dev-shm-usage'] }
          : undefined,
      },
    })),
  ],
});
