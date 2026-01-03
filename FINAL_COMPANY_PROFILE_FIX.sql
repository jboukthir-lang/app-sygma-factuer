-- FINAL FIX: Create Company Profile
-- Copy your user ID from Supabase Dashboard > Authentication > Users
-- Then replace USER_ID_HERE below and run this
-- Step 1: Check your user ID
SELECT id,
    email
FROM auth.users;
-- Step 2: Copy the id from above, then run this (replace USER_ID_HERE):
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
        'USER_ID_HERE',
        -- REPLACE THIS WITH YOUR USER ID
        'Mon Entreprise',
        'FACT',
        0,
        30,
        10.0,
        40.0,
        NOW(),
        NOW()
    );
-- Step 3: Verify it was created
SELECT *
FROM company_profiles;