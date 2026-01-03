-- Fix for clients table - Add missing vat_number column
-- Run this in Supabase SQL Editor
-- Add vat_number column if it doesn't exist
ALTER TABLE clients
ADD COLUMN IF NOT EXISTS vat_number TEXT;
-- Add other potentially missing columns for professional clients
ALTER TABLE clients
ADD COLUMN IF NOT EXISTS siret TEXT;
ALTER TABLE clients
ADD COLUMN IF NOT EXISTS siren TEXT;
ALTER TABLE clients
ADD COLUMN IF NOT EXISTS company_name TEXT;
ALTER TABLE clients
ADD COLUMN IF NOT EXISTS is_company BOOLEAN DEFAULT FALSE;
-- Create index for better performance
CREATE INDEX IF NOT EXISTS idx_clients_vat_number ON clients(vat_number);
CREATE INDEX IF NOT EXISTS idx_clients_siret ON clients(siret);