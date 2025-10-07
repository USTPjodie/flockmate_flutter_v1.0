import { createClient } from "@supabase/supabase-js";

// Extract Supabase URL from Vite env
const databaseUrl = import.meta.env.VITE_DATABASE_URL || "";
const match = databaseUrl.match(/postgres\.([^:]+)/);
const projectRef = match?.[1];

const supabaseUrl = projectRef ? `https://${projectRef}.supabase.co` : "";
const supabaseAnonKey = import.meta.env.VITE_SUPABASE_ANON_KEY || "";

export const supabase = createClient(supabaseUrl, supabaseAnonKey);
