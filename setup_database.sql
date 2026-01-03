-- =====================================================
-- Sygma Invoice - Simplified Database Setup
-- Run this in Supabase SQL Editor
-- =====================================================
-- Step 1: Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
-- Step 2: Create tables (without RLS for now)
CREATE TABLE IF NOT EXISTS company_profiles (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL,
    company_name TEXT NOT NULL,
    siret TEXT,
    siren TEXT,
    tva_number TEXT,
    legal_form TEXT,
    capital DECIMAL,
    rcs_city TEXT,
    rcs_number TEXT,
    address TEXT,
    postal_code TEXT,
    city TEXT,
    country TEXT DEFAULT 'France',
    phone TEXT,
    email TEXT,
    website TEXT,
    logo_url TEXT,
    primary_color TEXT,
    secondary_color TEXT,
    iban TEXT,
    bic TEXT,
    bank_name TEXT,
    default_payment_terms INTEGER DEFAULT 30,
    default_late_penalty_rate DECIMAL DEFAULT 10.0,
    default_recovery_fee DECIMAL DEFAULT 40.0,
    invoice_prefix TEXT DEFAULT 'FACT',
    last_invoice_number INTEGER DEFAULT 0,
    invoice_footer_text TEXT,
    default_notes TEXT,
    is_tva_exempt BOOLEAN DEFAULT FALSE,
    tva_exemption_reason TEXT,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);
CREATE TABLE IF NOT EXISTS products (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL,
    name TEXT NOT NULL,
    description TEXT,
    sku TEXT,
    category TEXT,
    unit_price DECIMAL NOT NULL,
    tva_rate DECIMAL DEFAULT 20.0,
    unit TEXT DEFAULT 'unité',
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);
CREATE TABLE IF NOT EXISTS quotes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL,
    client_id UUID NOT NULL,
    quote_number TEXT NOT NULL,
    issue_date DATE NOT NULL,
    valid_until DATE NOT NULL,
    total_amount DECIMAL NOT NULL,
    status TEXT DEFAULT 'draft',
    items JSONB NOT NULL,
    notes TEXT,
    terms TEXT,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW(),
    converted_to_invoice_id UUID
);
CREATE TABLE IF NOT EXISTS recurring_invoices (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL,
    client_id UUID NOT NULL,
    template_name TEXT NOT NULL,
    frequency TEXT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE,
    next_generation_date DATE NOT NULL,
    last_generated_date DATE,
    is_active BOOLEAN DEFAULT TRUE,
    items JSONB NOT NULL,
    notes TEXT,
    payment_terms_days INTEGER DEFAULT 30,
    late_payment_penalty_rate DECIMAL DEFAULT 10.0,
    recovery_fee DECIMAL DEFAULT 40.0,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);
-- Step 3: Enable RLS with proper type casting
ALTER TABLE company_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
ALTER TABLE quotes ENABLE ROW LEVEL SECURITY;
ALTER TABLE recurring_invoices ENABLE ROW LEVEL SECURITY;
-- Company Profiles Policies
CREATE POLICY "company_profiles_select" ON company_profiles FOR
SELECT USING (auth.uid()::text = user_id::text);
CREATE POLICY "company_profiles_insert" ON company_profiles FOR
INSERT WITH CHECK (auth.uid()::text = user_id::text);
CREATE POLICY "company_profiles_update" ON company_profiles FOR
UPDATE USING (auth.uid()::text = user_id::text);
-- Products Policies
CREATE POLICY "products_select" ON products FOR
SELECT USING (auth.uid()::text = user_id::text);
CREATE POLICY "products_insert" ON products FOR
INSERT WITH CHECK (auth.uid()::text = user_id::text);
CREATE POLICY "products_update" ON products FOR
UPDATE USING (auth.uid()::text = user_id::text);
CREATE POLICY "products_delete" ON products FOR DELETE USING (auth.uid()::text = user_id::text);
-- Quotes Policies
CREATE POLICY "quotes_select" ON quotes FOR
SELECT USING (auth.uid()::text = user_id::text);
CREATE POLICY "quotes_insert" ON quotes FOR
INSERT WITH CHECK (auth.uid()::text = user_id::text);
CREATE POLICY "quotes_update" ON quotes FOR
UPDATE USING (auth.uid()::text = user_id::text);
CREATE POLICY "quotes_delete" ON quotes FOR DELETE USING (auth.uid()::text = user_id::text);
-- Recurring Invoices Policies
CREATE POLICY "recurring_select" ON recurring_invoices FOR
SELECT USING (auth.uid()::text = user_id::text);
CREATE POLICY "recurring_insert" ON recurring_invoices FOR
INSERT WITH CHECK (auth.uid()::text = user_id::text);
CREATE POLICY "recurring_update" ON recurring_invoices FOR
UPDATE USING (auth.uid()::text = user_id::text);
CREATE POLICY "recurring_delete" ON recurring_invoices FOR DELETE USING (auth.uid()::text = user_id::text);
-- Step 4: Create indexes
CREATE INDEX IF NOT EXISTS idx_products_user_id ON products(user_id);
CREATE INDEX IF NOT EXISTS idx_quotes_user_id ON quotes(user_id);
CREATE INDEX IF NOT EXISTS idx_recurring_user_id ON recurring_invoices(user_id);
-- Done! ✅