# Kiosk Queue

Hệ thống kiosk cấp số cho bệnh viện, phòng khám.

## Yêu cầu

- Node.js 26 LTS (kèm npm)
- Docker Desktop
- Các cổng 3001, 5173 và 5432 còn trống

## Cách chạy

1. Chép `.env.example` thành `.env` rồi thay các mật khẩu mẫu, gồm cả `SEED_PASSWORD`.
2. Cài thư viện: `npm ci`
3. Bật PostgreSQL: `docker compose up -d --wait`
4. Tạo bảng: `npm run db:migrate`
5. Nạp dữ liệu mẫu: `npm run db:seed`
6. Chạy ứng dụng: `npm run dev`
7. Mở http://localhost:5173

Mật khẩu PostgreSQL chỉ được áp dụng ở lần đầu tạo volume. Sửa `.env` sau đó không đổi mật khẩu trong cơ sở dữ liệu.

## Biến môi trường

| Biến | Việc |
|---|---|
| `PORT` | Cổng của backend |
| `POSTGRES_PASSWORD` | Tài khoản quản trị PostgreSQL, ứng dụng không dùng |
| `MIGRATION_DB_PASSWORD` | Tài khoản `kiosk_migration`, dùng cho migrate và seed |
| `APP_DB_PASSWORD` | Tài khoản `kiosk_app`, dùng khi chạy backend |
| `SEED_PASSWORD` | Mật khẩu chung của các tài khoản mẫu, bắt buộc khi seed |
| `DB_HOST`, `DB_PORT`, `DB_NAME` | Không bắt buộc. Mặc định `127.0.0.1`, `5432`, `kiosk_queue` |

## Dữ liệu mẫu

Seed tạo hai cơ sở, chạy lại nhiều lần không tạo trùng. Cơ sở đã có thì được bỏ qua, nên đổi `SEED_PASSWORD` sau đó không đổi mật khẩu các tài khoản đã tạo.

| Vai trò | Bệnh viện ABC | Phòng khám CDF |
|---|---|---|
| Nhân viên | `nv.abc` | `nv.cdf` |
| Quản lý | `ql.abc` | `ql.cdf` |
| Cả hai | `nvql.abc` | `nvql.cdf` |

## Danh sách lệnh

| Lệnh | Việc |
|---|---|
| `npm run dev` | Chạy backend (3001) và frontend (5173) |
| `npm run build` | Build cả hai phần vào `dist` |
| `npm run typecheck` | Kiểm tra kiểu |
| `npm run lint` | Kiểm tra code |
| `npm test` | Chạy test |
| `npm run db:migrate` | Chạy các migration chưa áp dụng |
| `npm run db:seed` | Nạp dữ liệu mẫu |
| `docker compose up -d --wait` | Bật PostgreSQL và chờ sẵn sàng |
| `docker compose stop` | Dừng PostgreSQL, giữ dữ liệu |

Trước mỗi commit, Husky tự chạy lint, kiểm tra kiểu, test và `npm audit`.

Khi push lên `main` và khi có pull request, GitHub Actions chạy lại các kiểm tra này, build, thử migrate, seed và phân quyền PostgreSQL.
