export function canonicalUrl(raw: string): string {
  const url = new URL(raw);
  url.hash = '';
  url.search = '';

  return url.toString().replace(/\/$/, '');
}

export function normaliseTitle(title: string): string {
  return title
    .toLocaleLowerCase()
    .replace(/[^\p{L}\p{N}\s]/gu, '')
    .replace(/\s+/g, ' ')
    .trim();
}
