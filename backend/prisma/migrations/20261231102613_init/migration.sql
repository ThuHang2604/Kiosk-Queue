-- CreateEnum
CREATE TYPE "status_group" AS ENUM ('WAITING', 'CALLING', 'PROCESSING', 'PAUSED', 'CLOSED');

-- CreateEnum
CREATE TYPE "builtin_code" AS ENUM ('DOI', 'GOI', 'XU_LY', 'KET_THUC', 'HET_HAN');

-- CreateEnum
CREATE TYPE "emergency_level" AS ENUM ('CRITICAL', 'URGENT');

-- CreateEnum
CREATE TYPE "language" AS ENUM ('vi', 'en');

-- CreateTable
CREATE TABLE "facility" (
    "id" SERIAL NOT NULL,
    "code" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "name_en" TEXT,
    "day_end_time" TIME(0) NOT NULL,
    "priority_limit" INTEGER NOT NULL DEFAULT 3,

    CONSTRAINT "facility_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "user_account" (
    "id" SERIAL NOT NULL,
    "facility_id" INTEGER NOT NULL,
    "username" TEXT NOT NULL,
    "password_hash" TEXT NOT NULL,
    "full_name" TEXT NOT NULL,
    "is_staff" BOOLEAN NOT NULL DEFAULT false,
    "is_manager" BOOLEAN NOT NULL DEFAULT false,

    CONSTRAINT "user_account_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "staff_assignment" (
    "user_id" INTEGER NOT NULL,
    "location_id" INTEGER NOT NULL,

    CONSTRAINT "staff_assignment_pkey" PRIMARY KEY ("user_id","location_id")
);

-- CreateTable
CREATE TABLE "location" (
    "id" SERIAL NOT NULL,
    "facility_id" INTEGER NOT NULL,
    "parent_id" INTEGER,
    "kind" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "name_en" TEXT,
    "is_service_point" BOOLEAN NOT NULL DEFAULT false,
    "point_code" TEXT,
    "is_open" BOOLEAN NOT NULL DEFAULT true,
    "priority_streak" INTEGER NOT NULL DEFAULT 0,

    CONSTRAINT "location_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "service" (
    "id" SERIAL NOT NULL,
    "facility_id" INTEGER NOT NULL,
    "name" TEXT NOT NULL,
    "name_en" TEXT,
    "is_active" BOOLEAN NOT NULL DEFAULT true,

    CONSTRAINT "service_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "location_service" (
    "location_id" INTEGER NOT NULL,
    "service_id" INTEGER NOT NULL,

    CONSTRAINT "location_service_pkey" PRIMARY KEY ("location_id","service_id")
);

-- CreateTable
CREATE TABLE "kiosk" (
    "id" SERIAL NOT NULL,
    "facility_id" INTEGER NOT NULL,
    "location_id" INTEGER NOT NULL,
    "code" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "default_lang" "language" NOT NULL DEFAULT 'vi',
    "is_active" BOOLEAN NOT NULL DEFAULT true,

    CONSTRAINT "kiosk_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "display" (
    "id" SERIAL NOT NULL,
    "facility_id" INTEGER NOT NULL,
    "code" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "show_all" BOOLEAN NOT NULL DEFAULT false,

    CONSTRAINT "display_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "display_location" (
    "display_id" INTEGER NOT NULL,
    "location_id" INTEGER NOT NULL,

    CONSTRAINT "display_location_pkey" PRIMARY KEY ("display_id","location_id")
);

-- CreateTable
CREATE TABLE "status" (
    "id" SERIAL NOT NULL,
    "facility_id" INTEGER NOT NULL,
    "name" TEXT NOT NULL,
    "status_group" "status_group" NOT NULL,
    "builtin_code" "builtin_code",
    "deleted_at" TIMESTAMPTZ(3),

    CONSTRAINT "status_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "transition_rule" (
    "id" SERIAL NOT NULL,
    "from_status_id" INTEGER NOT NULL,
    "to_status_id" INTEGER NOT NULL,
    "staff_can_click" BOOLEAN NOT NULL DEFAULT false,
    "auto_after_min" INTEGER,

    CONSTRAINT "transition_rule_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "priority_group" (
    "id" SERIAL NOT NULL,
    "facility_id" INTEGER,
    "code" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "name_en" TEXT,
    "level" INTEGER NOT NULL,
    "condition_text" TEXT,
    "legal_basis" TEXT,
    "is_active" BOOLEAN NOT NULL DEFAULT true,

    CONSTRAINT "priority_group_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ticket" (
    "id" SERIAL NOT NULL,
    "location_id" INTEGER NOT NULL,
    "service_id" INTEGER NOT NULL,
    "status_id" INTEGER NOT NULL,
    "priority_group_id" INTEGER,
    "kiosk_id" INTEGER,
    "created_by" INTEGER,
    "emergency_level" "emergency_level",
    "ticket_code" TEXT NOT NULL,
    "issue_date" DATE NOT NULL,
    "seq_no" INTEGER NOT NULL,
    "customer_name" TEXT,
    "issued_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "status_since" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "version" INTEGER NOT NULL DEFAULT 1,

    CONSTRAINT "ticket_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ticket_history" (
    "id" SERIAL NOT NULL,
    "ticket_id" INTEGER NOT NULL,
    "from_status_id" INTEGER,
    "to_status_id" INTEGER NOT NULL,
    "user_id" INTEGER,
    "changed_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "ticket_history_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "facility_code_key" ON "facility"("code");

-- CreateIndex
CREATE UNIQUE INDEX "user_account_username_key" ON "user_account"("username");

-- CreateIndex
CREATE UNIQUE INDEX "location_facility_id_point_code_key" ON "location"("facility_id", "point_code");

-- CreateIndex
CREATE UNIQUE INDEX "kiosk_facility_id_code_key" ON "kiosk"("facility_id", "code");

-- CreateIndex
CREATE UNIQUE INDEX "display_facility_id_code_key" ON "display"("facility_id", "code");

-- CreateIndex
CREATE UNIQUE INDEX "status_facility_id_builtin_code_key" ON "status"("facility_id", "builtin_code");

-- CreateIndex
CREATE UNIQUE INDEX "transition_rule_from_status_id_to_status_id_key" ON "transition_rule"("from_status_id", "to_status_id");

-- CreateIndex
CREATE INDEX "ticket_location_id_issue_date_status_id_idx" ON "ticket"("location_id", "issue_date", "status_id");

-- CreateIndex
CREATE UNIQUE INDEX "ticket_location_id_issue_date_seq_no_key" ON "ticket"("location_id", "issue_date", "seq_no");

-- CreateIndex
CREATE INDEX "ticket_history_ticket_id_idx" ON "ticket_history"("ticket_id");

-- AddForeignKey
ALTER TABLE "user_account" ADD CONSTRAINT "user_account_facility_id_fkey" FOREIGN KEY ("facility_id") REFERENCES "facility"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "staff_assignment" ADD CONSTRAINT "staff_assignment_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "user_account"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "staff_assignment" ADD CONSTRAINT "staff_assignment_location_id_fkey" FOREIGN KEY ("location_id") REFERENCES "location"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "location" ADD CONSTRAINT "location_facility_id_fkey" FOREIGN KEY ("facility_id") REFERENCES "facility"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "location" ADD CONSTRAINT "location_parent_id_fkey" FOREIGN KEY ("parent_id") REFERENCES "location"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "service" ADD CONSTRAINT "service_facility_id_fkey" FOREIGN KEY ("facility_id") REFERENCES "facility"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "location_service" ADD CONSTRAINT "location_service_location_id_fkey" FOREIGN KEY ("location_id") REFERENCES "location"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "location_service" ADD CONSTRAINT "location_service_service_id_fkey" FOREIGN KEY ("service_id") REFERENCES "service"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "kiosk" ADD CONSTRAINT "kiosk_facility_id_fkey" FOREIGN KEY ("facility_id") REFERENCES "facility"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "kiosk" ADD CONSTRAINT "kiosk_location_id_fkey" FOREIGN KEY ("location_id") REFERENCES "location"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "display" ADD CONSTRAINT "display_facility_id_fkey" FOREIGN KEY ("facility_id") REFERENCES "facility"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "display_location" ADD CONSTRAINT "display_location_display_id_fkey" FOREIGN KEY ("display_id") REFERENCES "display"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "display_location" ADD CONSTRAINT "display_location_location_id_fkey" FOREIGN KEY ("location_id") REFERENCES "location"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "status" ADD CONSTRAINT "status_facility_id_fkey" FOREIGN KEY ("facility_id") REFERENCES "facility"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "transition_rule" ADD CONSTRAINT "transition_rule_from_status_id_fkey" FOREIGN KEY ("from_status_id") REFERENCES "status"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "transition_rule" ADD CONSTRAINT "transition_rule_to_status_id_fkey" FOREIGN KEY ("to_status_id") REFERENCES "status"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "priority_group" ADD CONSTRAINT "priority_group_facility_id_fkey" FOREIGN KEY ("facility_id") REFERENCES "facility"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ticket" ADD CONSTRAINT "ticket_location_id_fkey" FOREIGN KEY ("location_id") REFERENCES "location"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ticket" ADD CONSTRAINT "ticket_service_id_fkey" FOREIGN KEY ("service_id") REFERENCES "service"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ticket" ADD CONSTRAINT "ticket_status_id_fkey" FOREIGN KEY ("status_id") REFERENCES "status"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ticket" ADD CONSTRAINT "ticket_priority_group_id_fkey" FOREIGN KEY ("priority_group_id") REFERENCES "priority_group"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ticket" ADD CONSTRAINT "ticket_kiosk_id_fkey" FOREIGN KEY ("kiosk_id") REFERENCES "kiosk"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ticket" ADD CONSTRAINT "ticket_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "user_account"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ticket_history" ADD CONSTRAINT "ticket_history_ticket_id_fkey" FOREIGN KEY ("ticket_id") REFERENCES "ticket"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ticket_history" ADD CONSTRAINT "ticket_history_from_status_id_fkey" FOREIGN KEY ("from_status_id") REFERENCES "status"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ticket_history" ADD CONSTRAINT "ticket_history_to_status_id_fkey" FOREIGN KEY ("to_status_id") REFERENCES "status"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ticket_history" ADD CONSTRAINT "ticket_history_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "user_account"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- Prisma không khai báo được CHECK trong schema nên viết tay.
ALTER TABLE "facility" ADD CONSTRAINT "facility_priority_limit_check" CHECK ("priority_limit" >= 1);

ALTER TABLE "location" ADD CONSTRAINT "location_point_code_check" CHECK (NOT "is_service_point" OR "point_code" IS NOT NULL);
ALTER TABLE "location" ADD CONSTRAINT "location_priority_streak_check" CHECK ("priority_streak" >= 0);

ALTER TABLE "transition_rule" ADD CONSTRAINT "transition_rule_auto_after_min_check" CHECK ("auto_after_min" > 0);

ALTER TABLE "ticket" ADD CONSTRAINT "ticket_source_check" CHECK (num_nonnulls("kiosk_id", "created_by") = 1);
ALTER TABLE "ticket" ADD CONSTRAINT "ticket_seq_no_check" CHECK ("seq_no" >= 1);

-- Quyền mặc định cho kiosk_app ghi mọi bảng mới, kể cả lịch sử migration.
-- Shadow database của migrate dev không có bảng này nên phải kiểm tra trước.
DO $$
BEGIN
  IF to_regclass('public._prisma_migrations') IS NOT NULL THEN
    REVOKE ALL ON "_prisma_migrations" FROM kiosk_app;
  END IF;
END
$$;
