#!/bin/bash
set -e

# \getenv đọc mật khẩu từ biến môi trường, không để lộ trong tham số dòng lệnh.
psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" <<'SQL'
\getenv migration_password MIGRATION_DB_PASSWORD
\getenv app_password APP_DB_PASSWORD

CREATE ROLE kiosk_migration LOGIN CREATEDB PASSWORD :'migration_password';
CREATE ROLE kiosk_app LOGIN PASSWORD :'app_password';

-- Bỏ quyền mặc định của PUBLIC, trong đó có quyền tạo bảng tạm.
REVOKE ALL ON DATABASE :"DBNAME" FROM PUBLIC;
GRANT CONNECT, TEMPORARY ON DATABASE :"DBNAME" TO kiosk_migration;
GRANT CONNECT ON DATABASE :"DBNAME" TO kiosk_app;

ALTER SCHEMA public OWNER TO kiosk_migration;
REVOKE ALL ON SCHEMA public FROM PUBLIC;
GRANT USAGE ON SCHEMA public TO kiosk_app;

ALTER DEFAULT PRIVILEGES FOR ROLE kiosk_migration IN SCHEMA public
  GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO kiosk_app;
ALTER DEFAULT PRIVILEGES FOR ROLE kiosk_migration IN SCHEMA public
  GRANT USAGE, SELECT ON SEQUENCES TO kiosk_app;
SQL
