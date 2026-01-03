-- =====================================================
-- STEP 1: Clean up existing policies (run this first)
-- =====================================================
-- Drop existing policies if they exist
DROP POLICY IF EXISTS "company_profiles_select" ON company_profiles;
DROP POLICY IF EXISTS "company_profiles_insert" ON company_profiles;
DROP POLICY IF EXISTS "company_profiles_update" ON company_profiles;
DROP POLICY IF EXISTS "products_select" ON products;
DROP POLICY IF EXISTS "products_insert" ON products;
DROP POLICY IF EXISTS "products_update" ON products;
DROP POLICY IF EXISTS "products_delete" ON products;
DROP POLICY IF EXISTS "quotes_select" ON quotes;
DROP POLICY IF EXISTS "quotes_insert" ON quotes;
DROP POLICY IF EXISTS "quotes_update" ON quotes;
DROP POLICY IF EXISTS "quotes_delete" ON quotes;
DROP POLICY IF EXISTS "recurring_select" ON recurring_invoices;
DROP POLICY IF EXISTS "recurring_insert" ON recurring_invoices;
DROP POLICY IF EXISTS "recurring_update" ON recurring_invoices;
DROP POLICY IF EXISTS "recurring_delete" ON recurring_invoices;
-- =====================================================
-- STEP 2: Run setup_database.sql
-- =====================================================
-- After running this cleanup, run the setup_database.sql file