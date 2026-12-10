import type { ListingRow } from './types';
import { formatRs } from './format';

export function listingTypeOf(row: ListingRow): 'sale' | 'rent' {
  if (row.listing_type === 'rent' || row.listing_type === 'sale') return row.listing_type;
  return row.title.toLowerCase().startsWith('rent:') ? 'rent' : 'sale';
}

export function formatListingPrice(row: ListingRow): string {
  const base = formatRs(row.price);
  if (listingTypeOf(row) === 'rent' && row.rent_period) return `${base} / ${row.rent_period}`;
  return base;
}