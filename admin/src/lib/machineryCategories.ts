export const MACHINERY_CATEGORIES = [
  'Tractors',
  'Harvesters',
  'Tillage',
  'Planters',
  'Fertilizer sprayers',
  'Transport vehicles',
  'Feeding systems',
  'Municipal vehicle',
] as const;

export type MachineryCategory = (typeof MACHINERY_CATEGORIES)[number];

export const ALL_CATEGORIES_FILTER = 'all';

export function normalizeMachineryCategory(raw: string | null | undefined): MachineryCategory | string {
  if (!raw?.trim()) return 'Tractors';
  const key = raw.trim().toLowerCase();
  const found = MACHINERY_CATEGORIES.find((c) => c.toLowerCase() === key);
  if (found) return found;
  if (key.includes('tractor')) return 'Tractors';
  if (key.includes('harvest')) return 'Harvesters';
  if (key.includes('truck') || key.includes('trolley') || key.includes('transport')) {
    return 'Transport vehicles';
  }
  if (key.includes('implement') || key.includes('tillage')) return 'Tillage';
  if (key.includes('planter')) return 'Planters';
  if (key.includes('spray') || key.includes('fertil')) return 'Fertilizer sprayers';
  if (key.includes('feed')) return 'Feeding systems';
  if (key.includes('municipal') || key.includes('commercial')) return 'Municipal vehicle';
  return raw.trim();
}