CREATE TYPE "RegistrationVerificationChannel" AS ENUM ('EMAIL', 'PHONE');
ALTER TABLE "users" ADD COLUMN "phoneVerifiedAt" TIMESTAMP(3);
CREATE TABLE "registration_verifications" (
  "id" TEXT NOT NULL,
  "channel" "RegistrationVerificationChannel" NOT NULL,
  "identifier" TEXT NOT NULL,
  "codeHash" TEXT NOT NULL,
  "attempts" INTEGER NOT NULL DEFAULT 0,
  "expiresAt" TIMESTAMP(3) NOT NULL,
  "verifiedAt" TIMESTAMP(3),
  "tokenHash" TEXT,
  "tokenExpiresAt" TIMESTAMP(3),
  "consumedAt" TIMESTAMP(3),
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "registration_verifications_pkey" PRIMARY KEY ("id")
);
CREATE UNIQUE INDEX "registration_verifications_tokenHash_key" ON "registration_verifications"("tokenHash");
CREATE INDEX "registration_verifications_channel_identifier_createdAt_idx" ON "registration_verifications"("channel", "identifier", "createdAt");
CREATE INDEX "registration_verifications_expiresAt_idx" ON "registration_verifications"("expiresAt");
