import { createClient, SupabaseClient } from '@supabase/supabase-js';
import { getConfig } from './supabase-config';

let cachedClient: SupabaseClient | null = null;
let cachedKey = '';

export function getSupabase(): SupabaseClient {
  const config = getConfig();
  const cacheKey = `${config.url}::${config.anonKey}`;

  if (cachedClient && cachedKey === cacheKey) {
    return cachedClient;
  }

  cachedClient = createClient(config.url, config.anonKey);
  cachedKey = cacheKey;
  return cachedClient;
}

export function resetSupabaseClient(): void {
  cachedClient = null;
  cachedKey = '';
}

export interface Report {
  id: string;
  name: string;
  description: string | null;
  location: string | null;
  is_resolved: boolean;
  user_id: string | null;
  created_at: string;
}
