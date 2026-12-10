import { createClient, type SupabaseClient } from '@supabase/supabase-js';

import { readSupabaseAnonKey, readSupabaseUrl } from './env';

const url = readSupabaseUrl();
const anonKey = readSupabaseAnonKey();

function envError(): string {
  if (!url || url.length < 10) {
    return 'Missing Supabase URL. Local: set VITE_SUPABASE_URL in admin/.env (same as Flutter SUPABASE_URL). Vercel: VITE_SUPABASE_URL or SUPABASE_URL.';
  }
  if (!anonKey || anonKey.includes('your_publishable') || anonKey.length < 20) {
    return 'Missing Supabase anon key. Local: set VITE_SUPABASE_ANON_KEY in admin/.env (same as Flutter SUPABASE_ANON_KEY). Vercel: VITE_SUPABASE_ANON_KEY or SUPABASE_ANON_KEY.';
  }
  return '';
}

const envErr = envError();

export const supabaseConfigError = envErr;

export const supabase: SupabaseClient = envErr
  ? (null as unknown as SupabaseClient)
  : createClient(url, anonKey, {
      auth: { detectSessionInUrl: true, persistSession: true },
    });

export function mapSupabaseAuthError(message: string): string {
  if (message.toLowerCase().includes('invalid api key')) {
    return 'Invalid API key — copy the anon key from Flutter .env into admin/.env as VITE_SUPABASE_ANON_KEY (must match the same Supabase project).';
  }
  return message;
}
