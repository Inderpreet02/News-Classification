import { PrismaPg } from '@prisma/adapter-pg';
import { PrismaClient } from '../src/generated/prisma/client.js';
import 'dotenv/config';

const prisma = new PrismaClient({
  adapter: new PrismaPg({ connectionString: process.env.DATABASE_URL! }),
});

const outlets = [
  {
    slug: 'the-hindu',
    name: 'The Hindu',
    feedUrl: 'https://www.thehindu.com/news/national/feeder/default.rss',
  },
  {
    slug: 'indian-express',
    name: 'Indian Express',
    feedUrl: 'https://indianexpress.com/section/india/feed/',
  },
  {
    slug: 'ndtv',
    name: 'NDTV',
    feedUrl: 'https://feeds.feedburner.com/ndtvnews-india-news',
  },
  {
    slug: 'hindustan-times',
    name: 'Hindustan Times',
    feedUrl: 'https://www.hindustantimes.com/feeds/rss/india-news/rssfeed.xml',
  },
  {
    slug: 'times-of-india',
    name: 'Times of India',
    feedUrl: 'https://timesofindia.indiatimes.com/rssfeeds/-2128936835.cms',
  },
];

async function main() {
  for (const outlet of outlets) {
    await prisma.outlet.upsert({
      where: { slug: outlet.slug },
      update: outlet,
      create: outlet,
    });
  }
}

main().finally(() => prisma.$disconnect());
