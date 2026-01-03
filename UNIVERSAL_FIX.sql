-- =================================================================
-- UNIVERSAL FIX SCRIPT
-- =================================================================
-- 1. Enable RLS on company_profiles to be safe/standard
ALTER TABLE public.company_profiles ENABLE ROW LEVEL SECURITY;
-- 2. DROP existing policies to start fresh
DROP POLICY IF EXISTS "Enable read for users based on user_id" ON public.company_profiles;
DROP POLICY IF EXISTS "Enable insert for users based on user_id" ON public.company_profiles;
DROP POLICY IF EXISTS "Enable update for users based on user_id" ON public.company_profiles;
DROP POLICY IF EXISTS "company_profiles_select" ON public.company_profiles;
DROP POLICY IF EXISTS "company_profiles_insert" ON public.company_profiles;
DROP POLICY IF EXISTS "company_profiles_update" ON public.company_profiles;
-- 3. CREATE permissive policies (Users can manage their OWN profile)
CREATE POLICY "company_profiles_select" ON public.company_profiles FOR
SELECT USING (auth.uid() = user_id);
CREATE POLICY "company_profiles_insert" ON public.company_profiles FOR
INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "company_profiles_update" ON public.company_profiles FOR
UPDATE USING (auth.uid() = user_id);
-- 4. INSERT Missing Profiles for ALL users (Safe Insert)
INSERT INTO public.company_profiles (
        user_id,
        company_name,
        address,
        phone,
        email,
        siret,
        siren,
        tva_number,
        logo_url,
        website,
        invoice_prefix,
        last_invoice_number
    )
SELECT id,
    'Sygma Consult',
    '123 Avenue des Champs-Elysées, 75008 Paris',
    '+33 1 23 45 67 89',
    'contact@sygmaconsult.com',
    '123 456 789 00012',
    '123 456 789',
    'FR 12 123456789',
    'https://via.placeholder.com/150',
    'www.sygmaconsult.com',
    'FACT',
    0
FROM auth.users
WHERE NOT EXISTS (
        SELECT 1
        FROM public.company_profiles
        WHERE user_id = auth.users.id
    );