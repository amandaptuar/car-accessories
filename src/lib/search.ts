import type { Product } from '../types/database';

const STOP_WORDS = new Set([
  'maruti',
  'suzuki',
  'car',
  'part',
  'parts',
  'spare',
  'spares',
  'accessories',
  'accessory',
  'for',
  'of',
  'the',
  'and',
  'with',
  'ka',
  'ke',
  'ki',
]);

function normalizeSingular(tok: string): string {
  if (tok.endsWith('ies') && tok.length > 5) return `${tok.slice(0, -3)}y`;
  if (tok.endsWith('es') && tok.length > 5 && !tok.endsWith('brakes')) return tok.slice(0, -2);
  if (tok.endsWith('s') && tok.length > 4 && !tok.endsWith('ss')) return tok.slice(0, -1);
  return tok;
}

export function searchProducts(products: Product[], searchQuery: string): Product[] {
  const trimmed = searchQuery.trim();
  if (!trimmed) return products;

  const rawTokens = trimmed
    .toLowerCase()
    .split(/[\s,]+/)
    .filter(Boolean);
  const meaningfulTokens = rawTokens.filter((t) => !STOP_WORDS.has(t));
  const tokensToMatch = meaningfulTokens.length > 0 ? meaningfulTokens : rawTokens;
  const compactFullQuery = trimmed.toLowerCase().replace(/[^a-z0-9]/g, '');

  const scored: { product: Product; score: number }[] = [];
  for (const p of products) {
    const partNoLower = (p.oem_number || '').toLowerCase();
    const partNoCompact = partNoLower.replace(/[^a-z0-9]/g, '');
    const nameLower = p.name.toLowerCase();
    const carText = p.compatibility
      .map((c) => `maruti suzuki ${c.car_name || ''} ${c.generation_name || ''} ${c.fuel_type || ''}`)
      .join(' ')
      .toLowerCase();
    const haystack = [
      nameLower,
      p.internal_sku.toLowerCase(),
      partNoLower,
      partNoCompact,
      (p.category_name || '').toLowerCase(),
      (p.subcategory_name || '').toLowerCase(),
      carText,
    ].join(' ');

    const allMatched = tokensToMatch.every((tok) => {
      const singular = normalizeSingular(tok);
      const compactTok = tok.replace(/[^a-z0-9]/g, '');
      return (
        haystack.includes(tok) ||
        haystack.includes(singular) ||
        (compactTok.length >= 3 && partNoCompact.includes(compactTok))
      );
    });

    if (!allMatched) continue;

    let score = p.popularity_score || 0;
    if (compactFullQuery && partNoCompact === compactFullQuery) score += 10000;
    else if (compactFullQuery && partNoCompact.includes(compactFullQuery)) score += 5000;
    if (nameLower.includes(trimmed.toLowerCase())) score += 1000;
    scored.push({ product: p, score });
  }

  scored.sort((a, b) => b.score - a.score);
  return scored.map((s) => s.product);
}
