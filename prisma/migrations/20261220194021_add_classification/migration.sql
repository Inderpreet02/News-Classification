/*
  Warnings:

  - A unique constraint covering the columns `[model,articleId,promptVersion]` on the table `Classification` will be added. If there are existing duplicate values, this will fail.
  - Added the required column `promptVersion` to the `Classification` table without a default value. This is not possible if the table is not empty.

*/
-- DropIndex
DROP INDEX "Classification_model_articleId_key";

-- AlterTable
ALTER TABLE "Classification" ADD COLUMN     "promptVersion" TEXT NOT NULL;

-- CreateIndex
CREATE UNIQUE INDEX "Classification_model_articleId_promptVersion_key" ON "Classification"("model", "articleId", "promptVersion");
