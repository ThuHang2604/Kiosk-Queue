import { existsSync } from 'node:fs';
import { resolve } from 'node:path';
import { defineConfig } from 'prisma/config';

const envFile = resolve(import.meta.dirname, '../.env');
if (existsSync(envFile)) {
  process.loadEnvFile(envFile);
}

const {
  MIGRATION_DB_PASSWORD: password,
  DB_HOST: host = '127.0.0.1',
  DB_PORT: port = '5432',
  DB_NAME: name = 'kiosk_queue',
} = process.env;

export default defineConfig({
  schema: 'prisma/schema.prisma',
  migrations: { path: 'prisma/migrations', seed: 'tsx prisma/seed.ts' },
  datasource: {
    // Để trống khi thiếu mật khẩu, vì prisma generate phải chạy được khi không có .env.
    url: password
      ? `postgresql://kiosk_migration:${encodeURIComponent(password)}@${host}:${port}/${name}`
      : undefined,
  },
});
