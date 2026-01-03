-- Quick fix: Create a default company profile
-- Run this in Supabase SQL Editor
-- OPTION 1: Get your user ID first
-- Run this to see your user ID:
SELECT id,
    email
FROM auth.users;
-- OPTION 2: Then create profile (replace YOUR_USER_ID)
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
VALUES (
        gen_random_uuid(),
        'YOUR_USER_ID_HERE',
        -- Replace with your user ID from above query
        'Mon Entreprise',
        'FACT',
        0,
        30,
        10.0,
        40.0,
        NOW(),
        NOW()
    ) ON CONFLICT (user_id) DO NOTHING;
-- ALTERNATIVE: Use the app to create profile
-- Go to Settings > Company Settings and fill in the form