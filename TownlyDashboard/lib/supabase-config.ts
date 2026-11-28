export const SUPABASE_CONFIG_KEY = 'supabase-config';

export interface SupabaseConfig {
  url: string;
  anonKey: string;
}

const DEFAULT_URL = process.env.NEXT_PUBLIC_SUPABASE_URL || '';
const DEFAULT_KEY =
  process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY ||
  process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY ||
  '';

export function getConfig(): SupabaseConfig {
  if (typeof window !== 'undefined') {
    const stored = window.localStorage.getItem(SUPABASE_CONFIG_KEY);
    if (stored) {
      try {
        const parsed = JSON.parse(stored) as SupabaseConfig;
        if (parsed.url && parsed.anonKey) return parsed;
      } catch {
        // fall through to defaults
      }
    }
  }
  return { url: DEFAULT_URL, anonKey: DEFAULT_KEY };
}

export function saveConfig(config: SupabaseConfig): void {
  if (typeof window !== 'undefined') {
    window.localStorage.setItem(SUPABASE_CONFIG_KEY, JSON.stringify(config));
  }
}

export function isConfigured(): boolean {
  const { url, anonKey } = getConfig();
  return Boolean(url && anonKey);
}
