/*
  Warnings:

  - You are about to drop the column `branch_id` on the `biometric_devices` table. All the data in the column will be lost.
  - You are about to drop the column `home_branch_id` on the `users` table. All the data in the column will be lost.
  - A unique constraint covering the columns `[biometric_id]` on the table `users` will be added. If there are existing duplicate values, this will fail.

*/
-- DropForeignKey
ALTER TABLE "biometric_devices" DROP CONSTRAINT "biometric_devices_branch_id_fkey";

-- DropForeignKey
ALTER TABLE "users" DROP CONSTRAINT "users_home_branch_id_fkey";

-- DropIndex
DROP INDEX "idx_users_branch";

-- AlterTable
ALTER TABLE "biometric_devices" DROP COLUMN "branch_id";

-- AlterTable
ALTER TABLE "users" DROP COLUMN "home_branch_id",
ADD COLUMN     "biometric_id" VARCHAR(50),
ADD COLUMN     "current_year" VARCHAR(20),
ADD COLUMN     "department" VARCHAR(100),
ADD COLUMN     "designation" VARCHAR(100),
ADD COLUMN     "enrollment_no" VARCHAR(50),
ADD COLUMN     "father_name" VARCHAR(100),
ADD COLUMN     "program" VARCHAR(100);

-- CreateTable
CREATE TABLE "cancellation_requests" (
    "id" SERIAL NOT NULL,
    "subscription_id" INTEGER NOT NULL,
    "reason" TEXT,
    "requested_by" INTEGER NOT NULL,
    "status" VARCHAR(20) DEFAULT 'pending',
    "approved_by" INTEGER,
    "request_proof_url" TEXT,
    "approval_proof_url" TEXT,
    "created_at" TIMESTAMPTZ(6) DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "cancellation_requests_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "idx_cancellation_requests_subscription_id" ON "cancellation_requests"("subscription_id");

-- CreateIndex
CREATE INDEX "idx_cancellation_requests_status" ON "cancellation_requests"("status");

-- CreateIndex
CREATE UNIQUE INDEX "users_biometric_id_key" ON "users"("biometric_id");

-- AddForeignKey
ALTER TABLE "cancellation_requests" ADD CONSTRAINT "cancellation_requests_subscription_id_fkey" FOREIGN KEY ("subscription_id") REFERENCES "subscriptions"("id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "cancellation_requests" ADD CONSTRAINT "cancellation_requests_requested_by_fkey" FOREIGN KEY ("requested_by") REFERENCES "users"("id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "cancellation_requests" ADD CONSTRAINT "cancellation_requests_approved_by_fkey" FOREIGN KEY ("approved_by") REFERENCES "users"("id") ON DELETE NO ACTION ON UPDATE NO ACTION;
