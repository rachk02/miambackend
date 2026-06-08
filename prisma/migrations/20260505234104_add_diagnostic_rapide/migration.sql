-- CreateTable
CREATE TABLE "DiagnosticRapide" (
    "id" TEXT NOT NULL,
    "pathologies" JSONB NOT NULL,
    "morphologie" TEXT NOT NULL,
    "eauQuotidienne" INTEGER NOT NULL,
    "fruitsJours" INTEGER NOT NULL,
    "legumesAssiette" INTEGER NOT NULL,
    "sportMinutes" INTEGER NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "DiagnosticRapide_pkey" PRIMARY KEY ("id")
);
