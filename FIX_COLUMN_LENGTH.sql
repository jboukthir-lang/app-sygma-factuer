-- =================================================================
-- FIX COLUMN LENGTH ISSUES
-- =================================================================
-- Change commonly restricted columns to TEXT (unlimited length)
-- 1. Invoices Table
ALTER TABLE public.invoices
ALTER COLUMN invoice_number TYPE TEXT;
ALTER TABLE public.invoices
ALTER COLUMN status TYPE TEXT;
ALTER TABLE public.invoices
ALTER COLUMN operation_type TYPE TEXT;
-- 2. Company Profiles Table
ALTER TABLE public.company_profiles
ALTER COLUMN phone TYPE TEXT;
ALTER TABLE public.company_profiles
ALTER COLUMN siret TYPE TEXT;
ALTER TABLE public.company_profiles
ALTER COLUMN siren TYPE TEXT;
ALTER TABLE public.company_profiles
ALTER COLUMN tva_number TYPE TEXT;
ALTER TABLE public.company_profiles
ALTER COLUMN invoice_prefix TYPE TEXT;
-- 3. Clients Table
ALTER TABLE public.clients
ALTER COLUMN phone TYPE TEXT;
ALTER TABLE public.clients
ALTER COLUMN siret TYPE TEXT;
ALTER TABLE public.clients
ALTER COLUMN siren TYPE TEXT;
ALTER TABLE public.clients
ALTER COLUMN vat_number TYPE TEXT;
-- 4. Quotes Table (if exists)
ALTER TABLE IF EXISTS public.quotes
ALTER COLUMN quote_number TYPE TEXT;
ALTER TABLE IF EXISTS public.quotes
ALTER COLUMN status TYPE TEXT;