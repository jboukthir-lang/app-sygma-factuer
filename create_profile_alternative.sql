-- Check if company profile exists and create one
-- Run this in Supabase SQL Editor
-- First, check what users exist
SELECT id,
    email
FROM auth.users;
-- Then check if company_profiles exist
SELECT *
FROM company_profiles;
-- If no profile exists, create one manually
-- Replace YOUR_USER_ID with the id from the first query
INSERT INTO company_profiles (
        id,
        user_id,
        company_name,
        invoice_prefix,
        last_invoice_number,
        default_payment_terms,
        default_late_penalty_rate,
        default_recovery_fee,
        created_at,
        updated_at
    )
SELECT gen_random_uuid(),
    id,
    'Mon Entreprise',
    'FACT',
    0,
    30,
    10.0,
    40.0,
    NOW(),
    NOW()
FROM auth.users
WHERE NOT EXISTS (
        SELECT 1
        FROM company_profiles
        WHERE user_id = auth.users.id
    )
LIMIT 1;