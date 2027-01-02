import type { SupabaseClient } from '@supabase/supabase-js';

const supabaseUrl = (import.meta.env?.VITE_SUPABASE_URL || '').trim();
const supabaseAnonKey = (
  import.meta.env?.VITE_SUPABASE_ANON_KEY ||
  import.meta.env?.VITE_SUPABASE_PUBLISHABLE_KEY ||
  ''
).trim();

export const STORAGE_BUCKET = (import.meta.env?.VITE_SUPABASE_STORAGE_BUCKET || 'autoparts-media').trim();
export const RAZORPAY_KEY_ID = (import.meta.env?.VITE_RAZORPAY_KEY_ID || '').trim();

export const isSupabaseConfigured = Boolean(
  supabaseUrl &&
    supabaseAnonKey &&
    supabaseUrl.startsWith('https://') &&
    !supabaseUrl.includes('your-project')
);

export const isRazorpayConfigured = Boolean(RAZORPAY_KEY_ID && isSupabaseConfigured);

export function hasSupabaseSessionToken(): boolean {
  if (!isSupabaseConfigured || typeof window === 'undefined') return false;
  try {
    for (let i = 0; i < localStorage.length; i++) {
      const k = localStorage.key(i);
      if (k && k.startsWith('sb-') && k.endsWith('-auth-token')) {
        const val = localStorage.getItem(k);
        if (val && val !== 'null' && val !== '{}') return true;
      }
    }
  } catch {
    // Ignore storage errors
  }
  return false;
}

let clientPromise: Promise<SupabaseClient | null> | null = null;

// Lazily import @supabase/supabase-js ONLY when live credentials are configured
export function getSupabase(): Promise<SupabaseClient | null> {
  if (!isSupabaseConfigured) return Promise.resolve(null);
  if (!clientPromise) {
    clientPromise = import('@supabase/supabase-js').then(({ createClient }) =>
      createClient(supabaseUrl, supabaseAnonKey, {
        auth: {
          persistSession: true,
          autoRefreshToken: true,
          detectSessionInUrl: true,
        },
      })
    );
  }
  return clientPromise;
}
