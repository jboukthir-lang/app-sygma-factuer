-- =====================================================
-- Sygma Invoice - Complete Database Schema
-- =====================================================
-- 1. COMPANY PROFILES TABLE
CREATE TABLE IF NOT EXISTS company_profiles (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES auth.users(id) NOT NULL UNIQUE,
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
-- 2. PRODUCTS TABLE
CREATE TABLE IF NOT EXISTS products (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES auth.users(id) NOT NULL,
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
-- 3. QUOTES TABLE
CREATE TABLE IF NOT EXISTS quotes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES auth.users(id) NOT NULL,
    client_id UUID REFERENCES clients(id) NOT NULL,
    quote_number TEXT NOT NULL,
    issue_date DATE NOT NULL,
    valid_until DATE NOT NULL,
    total_amount DECIMAL NOT NULL,
    status TEXT DEFAULT 'draft',
    -- draft, sent, accepted, rejected, expired
    items JSONB NOT NULL,
    notes TEXT,
    terms TEXT,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW(),
    converted_to_invoice_id UUID REFERENCES invoices(id)
);
-- 4. RECURRING INVOICES TABLE
CREATE TABLE IF NOT EXISTS recurring_invoices (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES auth.users(id) NOT NULL,
    client_id UUID REFERENCES clients(id) NOT NULL,
    template_name TEXT NOT NULL,
    frequency TEXT NOT NULL,
    -- weekly, monthly, quarterly, yearly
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
-- 5. PAYMENTS TABLE
CREATE TABLE IF NOT EXISTS payments (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    invoice_id UUID REFERENCES invoices(id) NOT NULL,
    amount DECIMAL NOT NULL,
    payment_method TEXT,
    -- stripe, paypal, bank_transfer, cash, check
    payment_date TIMESTAMP DEFAULT NOW(),
    status TEXT DEFAULT 'pending',
    -- pending, completed, failed, refunded
    stripe_payment_intent_id TEXT,
    transaction_id TEXT,
    notes TEXT,
    metadata JSONB,
    created_at TIMESTAMP DEFAULT NOW()
);
-- 6. PAYMENT REMINDERS TABLE
CREATE TABLE IF NOT EXISTS payment_reminders (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    invoice_id UUID REFERENCES invoices(id) NOT NULL,
    reminder_type TEXT NOT NULL,
    -- before_due, on_due, after_due_7, after_due_14
    sent_at TIMESTAMP,
    status TEXT DEFAULT 'scheduled',
    -- scheduled, sent, failed
    email_subject TEXT,
    email_body TEXT,
    created_at TIMESTAMP DEFAULT NOW()
);
-- 7. CLIENT NOTES TABLE
CREATE TABLE IF NOT EXISTS client_notes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    client_id UUID REFERENCES clients(id) NOT NULL,
    user_id UUID REFERENCES auth.users(id) NOT NULL,
    note TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT NOW()
);
-- 8. CLIENT DOCUMENTS TABLE
CREATE TABLE IF NOT EXISTS client_documents (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    client_id UUID REFERENCES clients(id) NOT NULL,
    user_id UUID REFERENCES auth.users(id) NOT NULL,
    document_name TEXT NOT NULL,
    document_url TEXT NOT NULL,
    document_type TEXT,
    file_size INTEGER,
    created_at TIMESTAMP DEFAULT NOW()
);
-- =====================================================
-- ROW LEVEL SECURITY POLICIES
-- =====================================================
-- Company Profiles
ALTER TABLE company_profiles ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view own company profile" ON company_profiles FOR
SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert own company profile" ON company_profiles FOR
INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can update own company profile" ON company_profiles FOR
UPDATE USING (auth.uid() = user_id);
-- Products
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view own products" ON products FOR
SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert own products" ON products FOR
INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can update own products" ON products FOR
UPDATE USING (auth.uid() = user_id);
CREATE POLICY "Users can delete own products" ON products FOR DELETE USING (auth.uid() = user_id);
-- Quotes
ALTER TABLE quotes ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view own quotes" ON quotes FOR
SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert own quotes" ON quotes FOR
INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can update own quotes" ON quotes FOR
UPDATE USING (auth.uid() = user_id);
CREATE POLICY "Users can delete own quotes" ON quotes FOR DELETE USING (auth.uid() = user_id);
-- Recurring Invoices
ALTER TABLE recurring_invoices ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view own recurring invoices" ON recurring_invoices FOR
SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert own recurring invoices" ON recurring_invoices FOR
INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can update own recurring invoices" ON recurring_invoices FOR
UPDATE USING (auth.uid() = user_id);
CREATE POLICY "Users can delete own recurring invoices" ON recurring_invoices FOR DELETE USING (auth.uid() = user_id);
-- Payments
ALTER TABLE payments ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view payments for own invoices" ON payments FOR
SELECT USING (
        EXISTS (
            SELECT 1
            FROM invoices
            WHERE invoices.id = payments.invoice_id
                AND invoices.user_id = auth.uid()
        )
    );
CREATE POLICY "Users can insert payments for own invoices" ON payments FOR
INSERT WITH CHECK (
        EXISTS (
            SELECT 1
            FROM invoices
            WHERE invoices.id = payments.invoice_id
                AND invoices.user_id = auth.uid()
        )
    );
-- Payment Reminders
ALTER TABLE payment_reminders ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view reminders for own invoices" ON payment_reminders FOR
SELECT USING (
        EXISTS (
            SELECT 1
            FROM invoices
            WHERE invoices.id = payment_reminders.invoice_id
                AND invoices.user_id = auth.uid()
        )
    );
-- Client Notes
ALTER TABLE client_notes ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view notes for own clients" ON client_notes FOR
SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert notes for own clients" ON client_notes FOR
INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can delete own notes" ON client_notes FOR DELETE USING (auth.uid() = user_id);
-- Client Documents
ALTER TABLE client_documents ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view documents for own clients" ON client_documents FOR
SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert documents for own clients" ON client_documents FOR
INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can delete own documents" ON client_documents FOR DELETE USING (auth.uid() = user_id);
-- =====================================================
-- INDEXES FOR PERFORMANCE
-- =====================================================
CREATE INDEX idx_products_user_id ON products(user_id);
CREATE INDEX idx_products_category ON products(category);
CREATE INDEX idx_quotes_user_id ON quotes(user_id);
CREATE INDEX idx_quotes_client_id ON quotes(client_id);
CREATE INDEX idx_quotes_status ON quotes(status);
CREATE INDEX idx_recurring_user_id ON recurring_invoices(user_id);
CREATE INDEX idx_recurring_active ON recurring_invoices(is_active);
CREATE INDEX idx_payments_invoice_id ON payments(invoice_id);
CREATE INDEX idx_payments_status ON payments(status);
CREATE INDEX idx_reminders_invoice_id ON payment_reminders(invoice_id);
CREATE INDEX idx_client_notes_client_id ON client_notes(client_id);
CREATE INDEX idx_client_docs_client_id ON client_documents(client_id);
-- =====================================================
-- FUNCTIONS
-- =====================================================
-- Function to auto-update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column() RETURNS TRIGGER AS $$ BEGIN NEW.updated_at = NOW();
RETURN NEW;
END;
$$ LANGUAGE plpgsql;
-- Apply trigger to tables
CREATE TRIGGER update_company_profiles_updated_at BEFORE
UPDATE ON company_profiles FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_products_updated_at BEFORE
UPDATE ON products FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_quotes_updated_at BEFORE
UPDATE ON quotes FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_recurring_updated_at BEFORE
UPDATE ON recurring_invoices FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();