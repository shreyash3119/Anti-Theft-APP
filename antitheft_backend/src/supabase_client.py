# src/supabase_client.py
from supabase import create_client
from src.config import SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, SUPABASE_ANON_KEY

# Create two clients: one with service role key, one with anon key
service_supabase = create_client(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY) if SUPABASE_SERVICE_ROLE_KEY else None
anon_supabase = create_client(SUPABASE_URL, SUPABASE_ANON_KEY) if SUPABASE_ANON_KEY else None

# shorthand PostgREST interface (service role)
db = service_supabase.postgrest if service_supabase else None
