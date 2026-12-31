import { PrismaPg } from '@prisma/adapter-pg';
import { env } from './env.js';
import { PrismaClient } from './generated/prisma/client.js';

export const db = new PrismaClient({
  adapter: new PrismaPg({
    host: env.DB_HOST,
    port: env.DB_PORT,
    database: env.DB_NAME,
    user: 'kiosk_app',
    password: env.APP_DB_PASSWORD,
  }),
});
