-- AUTOMATIC COMPANY PROFILE CREATION
-- Just run this - no need to replace anything!
DO $$
DECLARE v_user_id UUID;
v_exists BOOLEAN;
BEGIN -- Get the first user's ID automatically
SELECT id INTO v_user_id
FROM auth.users
ORDER BY created_at ASC
LIMIT 1;
IF v_user_id IS NULL THEN RAISE NOTICE 'No users found in auth.users table';
RETURN;
END IF;
-- Check if profile already exists
SELECT EXISTS(
        SELECT 1
        FROM company_profiles
        WHERE user_id = v_user_id
    ) INTO v_exists;
IF v_exists THEN RAISE NOTICE 'Company profile already exists for user: %',
v_user_id;
ELSE -- Create the profile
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
RAISE NOTICE 'Company profile created successfully for user: %',
v_user_id;
END IF;
END $$;
-- Verify the profile was created
SELECT cp.id,
    cp.user_id,
    cp.company_name,
    au.email as user_email
FROM company_profiles cp
    JOIN auth.users au ON cp.user_id = au.id;