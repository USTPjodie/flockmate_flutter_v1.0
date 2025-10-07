import { createClient } from "@supabase/supabase-js";

if (!process.env.DATABASE_URL) {
  throw new Error("DATABASE_URL is required");
}

// Extract Supabase URL and anon key from DATABASE_URL
// Format: postgresql://postgres.[project-ref]:[password]@aws-0-[region].pooler.supabase.com:6543/postgres
const dbUrl = process.env.DATABASE_URL;
const match = dbUrl.match(/postgres\.([^:]+)/);
const projectRef = match?.[1];

if (!projectRef) {
  throw new Error("Could not extract project reference from DATABASE_URL");
}

const supabaseUrl = `https://${projectRef}.supabase.co`;
// For now, we'll use the service role key which should be provided separately
// In production, you'd want to use the anon key for client-side and service role for server
const supabaseKey = process.env.SUPABASE_SERVICE_ROLE_KEY || process.env.SUPABASE_ANON_KEY || "";

export const supabase = createClient(supabaseUrl, supabaseKey);
