-- =================================================================
-- FIX DATABASE CONSTRAINTS (Length & Checks)
-- =================================================================
-- 1. Remove restrictive CHECK constraints
ALTER TABLE public.invoices DROP CONSTRAINT IF EXISTS check_operation_type;
ALTER TABLE public.invoices DROP CONSTRAINT IF EXISTS invoices_operation_type_check;
-- 2. Relax Column Lengths (VARCHAR -> TEXT)
-- Invoices
ALTER TABLE public.invoices
ALTER COLUMN invoice_number TYPE TEXT;
ALTER TABLE public.invoices
ALTER COLUMN status TYPE TEXT;
ALTER TABLE public.invoices
ALTER COLUMN operation_type TYPE TEXT;
-- Company Profiles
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
-- Clients
ALTER TABLE public.clients
ALTER COLUMN phone TYPE TEXT;
ALTER TABLE public.clients
ALTER COLUMN siret TYPE TEXT;
ALTER TABLE public.clients
ALTER COLUMN siren TYPE TEXT;
ALTER TABLE public.clients
ALTER COLUMN vat_number TYPE TEXT;