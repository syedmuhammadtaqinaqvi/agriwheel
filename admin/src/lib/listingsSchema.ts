import { supabase } from './supabase';

let hasListingTypeColumnCache: boolean | null = null;

export function isMissingListingTypeError(message: string): boolean {
  const m = message.toLowerCase();
  return m.includes('listing_type') && (m.includes('does not exist') || m.includes('42703'));
}

/** True when `listings.listing_type` exists (migration applied). */
export async function hasListingTypeColumn(): Promise<boolean> {
  if (hasListingTypeColumnCache !== null) return hasListingTypeColumnCache;
  const { error } = await supabase.from('listings').select('listing_type').limit(1);
  if (error && isMissingListingTypeError(error.message)) {
    hasListingTypeColumnCache = false;
    return false;
  }
  if (error) {
    console.warn('listings listing_type probe:', error.message);
  }
  hasListingTypeColumnCache = true;
  return true;
}

export const LISTINGS_SELECT_BASE =
  'id, seller_id, title, category, brand, year, price, city, condition, hours_used, description, status, is_featured, created_at, image_urls';

export function listingsSelectColumns(hasType: boolean): string {
  return hasType ? `${LISTINGS_SELECT_BASE}, listing_type, rent_period` : LISTINGS_SELECT_BASE;
}

/** Strip rent columns for insert/update when DB has no migration yet. */
export function rowWithoutTypeColumns(row: Record<string, unknown>, listingType: 'sale' | 'rent'): Record<string, unknown> {
  const copy = { ...row };
  delete copy.listing_type;
  delete copy.rent_period;
  if (listingType === 'rent') {
    const title = String(copy.title ?? 'listing');
    if (!title.toLowerCase().startsWith('rent:')) {
      copy.title = `Rent: ${title}`;
    }
  }
  return copy;
}