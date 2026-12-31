import express from 'express';
import request from 'supertest';
import { afterEach, describe, expect, it, vi } from 'vitest';
import { app } from './app.js';

afterEach(() => {
  vi.restoreAllMocks();
});

describe('app', () => {
  it('trả về trạng thái ok ở /api/v1/health', async () => {
    const res = await request(app).get('/api/v1/health');

    expect(res.status).toBe(200);
    expect(res.body).toEqual({ status: 'ok' });
  });

  it('có header của helmet và rate limiting', async () => {
    const res = await request(app).get('/api/v1/health');

    expect(res.headers).toHaveProperty('content-security-policy');
    expect(res.headers).toHaveProperty('ratelimit');
    expect(res.headers).not.toHaveProperty('x-powered-by');
  });

  it('trả JSON 404 khi đường dẫn không tồn tại', async () => {
    const res = await request(app).get('/api/v1/khong-ton-tai');

    expect(res.status).toBe(404);
    expect(res.body).toEqual({ error: 'Không tìm thấy' });
  });

  it('trả lỗi 500 chung, không lộ thông tin nội bộ', async () => {
    vi.spyOn(console, 'error').mockImplementation(() => {});
    // Gây lỗi ngay trong route có sẵn để không phải thêm route chỉ dùng cho test.
    vi.spyOn(express.response, 'json').mockImplementationOnce(() => {
      throw new Error('SELECT * FROM internal_table');
    });

    const res = await request(app).get('/api/v1/health');

    expect(res.status).toBe(500);
    expect(res.text).toBe(JSON.stringify({ error: 'Lỗi hệ thống' }));
  });
});
