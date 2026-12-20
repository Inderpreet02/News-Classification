import { Injectable, Logger, OnApplicationBootstrap } from '@nestjs/common';
import { PrismaService } from '../prisma.service.js';
import Parser from 'rss-parser';
import { canonicalUrl, normaliseTitle } from './utils.js';
import { Cron, CronExpression } from '@nestjs/schedule';

@Injectable()
export class IngestService implements OnApplicationBootstrap {
  private readonly log = new Logger(IngestService.name);
  private parser = new Parser({ timeout: 15000 });
  constructor(private prisma: PrismaService) {}
  onApplicationBootstrap() {
    this.log.log(`Ingestion Started`);
    this.run();
  }

  @Cron(CronExpression.EVERY_HOUR)
  async run() {
    const outlets = await this.prisma.outlet.findMany();
    const results = await Promise.allSettled(
      outlets.map((outlet: { id: number; slug: string; feedUrl: string }) =>
        this.ingest(outlet),
      ),
    );
    results.forEach((response, index) => {
      if (response.status === 'rejected')
        this.log.error(`${outlets[index].slug} failed: ${response.reason}`);
    });
  }

  private async ingest(outlet: { id: number; slug: string; feedUrl: string }) {
    const feed = await this.parser.parseURL(outlet.feedUrl);
    const rows = feed.items
      .filter((item) => item.link && item.title)
      .map((item) => ({
        outletId: outlet.id,
        url: canonicalUrl(item.link!),
        title: item.title!.trim(),
        titleNorm: normaliseTitle(item.title!),
        publishedAt: item.isoDate ? new Date(item.isoDate) : null,
      }));
    const response = await this.prisma.article.createMany({
      data: rows,
      skipDuplicates: true,
    });
    this.log.log(
      `${outlet.slug}: ${response.count} new of ${rows.length} fetched`,
    );
  }
}
