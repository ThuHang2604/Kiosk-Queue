import { z } from 'zod';

const envSchema = z.object({
  PORT: z.coerce.number().int().min(1).max(65535),
});

const result = envSchema.safeParse(process.env);

if (!result.success) {
  // Chỉ báo tên biến, vì giá trị có thể là bí mật.
  const names = [...new Set(result.error.issues.map((issue) => issue.path.join('.')))];
  console.error(`Biến môi trường thiếu hoặc không hợp lệ: ${names.join(', ')}`);
  process.exit(1);
}

export const env = result.data;
