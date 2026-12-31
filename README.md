# Kiosk Queue

Hệ thống kiosk cấp số cho bệnh viện, phòng khám.

## Yêu cầu

- Node.js 26 LTS (kèm npm)
- Docker Desktop
- Các cổng 3001, 5173 và 5432 còn trống

## Cách chạy

1. Chép `.env.example` thành `.env` rồi thay các mật khẩu mẫu.
2. Cài thư viện: `npm ci`
3. Bật PostgreSQL: `docker compose up -d --wait`
4. Chạy ứng dụng: `npm run dev`
5. Mở http://localhost:5173

Mật khẩu PostgreSQL chỉ được áp dụng ở lần đầu tạo volume. Sửa `.env` sau đó không đổi mật khẩu trong cơ sở dữ liệu.

## Danh sách lệnh

| Lệnh | Việc |
|---|---|
| `npm run dev` | Chạy backend (3001) và frontend (5173) |
| `npm run build` | Build cả hai phần vào `dist` |
| `npm run typecheck` | Kiểm tra kiểu |
| `npm run lint` | Kiểm tra code |
| `npm test` | Chạy test |
| `docker compose up -d --wait` | Bật PostgreSQL và chờ sẵn sàng |
| `docker compose stop` | Dừng PostgreSQL, giữ dữ liệu |

Trước mỗi commit, Husky tự chạy lint, kiểm tra kiểu, test và `npm audit`.

Khi push lên `main` và khi có pull request, GitHub Actions chạy lại các kiểm tra này, build và thử phân quyền PostgreSQL.
