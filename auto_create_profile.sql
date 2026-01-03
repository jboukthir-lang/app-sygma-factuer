-- Simple Company Profile Creation (No Conflict Check)
-- Run this in Supabase SQL Editor
DO $$
DECLARE v_user_id UUID;
v_exists BOOLEAN;
BEGIN -- Get the first user's ID
SELECT id INTO v_user_id
FROM auth.users
LIMIT 1;
IF v_user_id IS NOT NULL THEN -- Check if profile already exists
SELECT EXISTS(
        SELECT 1
        FROM company_profiles
        WHERE user_id = v_user_id
    ) INTO v_exists;
-- Only insert if doesn't exist
IF NOT v_exists THEN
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
        v_user_id,
        'Mon Entreprise',
        'FACT',
        0,
        30,
        10.0,
        40.0,
        NOW(),
        NOW()
    );
RAISE NOTICE 'Company profile created successfully!';
ELSE RAISE NOTICE 'Company profile already exists';
END IF;
ELSE RAISE NOTICE 'No users found';
END IF;
END $$;