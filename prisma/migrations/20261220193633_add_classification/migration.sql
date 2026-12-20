/*
  Warnings:

  - You are about to drop the `User` table. If the table is not empty, all the data it contains will be lost.

*/
-- CreateEnum
CREATE TYPE "Topic" AS ENUM ('INTERNATIONAL', 'POLITICS', 'ENTERTAINMENT', 'HEALTH', 'TECH', 'ENVIRONMENT', 'SOCIAL_ISSUES', 'SPORTS', 'FINANCE', 'CRIME', 'OTHER');

-- CreateEnum
CREATE TYPE "EntityType" AS ENUM ('LEADER', 'PARTY', 'INSTITUTION');

-- DropTable
DROP TABLE "User";

-- CreateTable
CREATE TABLE "Classification" (
    "id" SERIAL NOT NULL,
    "model" TEXT NOT NULL,
    "articleId" INTEGER NOT NULL,
    "confidence" DECIMAL(5,4) NOT NULL,
    "classifiedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "topic" "Topic" NOT NULL,

    CONSTRAINT "Classification_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Entity" (
    "id" SERIAL NOT NULL,
    "name" TEXT NOT NULL,
    "slug" TEXT NOT NULL,
    "type" "EntityType" NOT NULL,
    "aliases" TEXT[],

    CONSTRAINT "Entity_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "_ClassificationToEntity" (
    "A" INTEGER NOT NULL,
    "B" INTEGER NOT NULL,

    CONSTRAINT "_ClassificationToEntity_AB_pkey" PRIMARY KEY ("A","B")
);

-- CreateIndex
CREATE INDEX "Classification_articleId_idx" ON "Classification"("articleId");

-- CreateIndex
CREATE UNIQUE INDEX "Classification_model_articleId_key" ON "Classification"("model", "articleId");

-- CreateIndex
CREATE UNIQUE INDEX "Entity_slug_key" ON "Entity"("slug");

-- CreateIndex
CREATE INDEX "_ClassificationToEntity_B_index" ON "_ClassificationToEntity"("B");

-- AddForeignKey
ALTER TABLE "Classification" ADD CONSTRAINT "Classification_articleId_fkey" FOREIGN KEY ("articleId") REFERENCES "Article"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "_ClassificationToEntity" ADD CONSTRAINT "_ClassificationToEntity_A_fkey" FOREIGN KEY ("A") REFERENCES "Classification"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "_ClassificationToEntity" ADD CONSTRAINT "_ClassificationToEntity_B_fkey" FOREIGN KEY ("B") REFERENCES "Entity"("id") ON DELETE CASCADE ON UPDATE CASCADE;
