import { z } from 'zod';

const envSchema = z.object({
  PORT: z.coerce.number().int().min(1).max(65535),
  APP_DB_PASSWORD: z.string().min(1),
  DB_HOST: z.string().min(1).default('127.0.0.1'),
  DB_PORT: z.coerce.number().int().min(1).max(65535).default(5432),
  DB_NAME: z.string().min(1).default('kiosk_queue'),
});

const result = envSchema.safeParse(process.env);

if (!result.success) {
  // Chỉ báo tên biến, vì giá trị có thể là bí mật.
  const names = [...new Set(result.error.issues.map((issue) => issue.path.join('.')))];
  console.error(`Biến môi trường thiếu hoặc không hợp lệ: ${names.join(', ')}`);
  process.exit(1);
}

export const env = result.data;
