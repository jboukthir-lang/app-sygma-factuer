-- ==============================================================================
-- SYGMA CONSULT - DATABASE SYNCHRONIZATION SCRIPT (V2 - With Logo)
-- ==============================================================================
-- Purpose: 
-- This script creates a bi-directional link between the Mobile App data (company_profiles)
-- and the Web Admin data (companies).
--
-- 1. Updates in Mobile App -> Reflect in Web Admin Dashboard
-- 2. Updates in Web Dashboard -> Reflect in Mobile App Profile
--
-- Loop Prevention: Uses pg_trigger_depth() to prevent infinite update loops.
-- ==============================================================================
-- 0. Pre-requisite: Add logo_url to companies table if missing
ALTER TABLE public.companies
ADD COLUMN IF NOT EXISTS logo_url TEXT;
-- 1. Function: Sync from App (company_profiles) to Web (companies)
CREATE OR REPLACE FUNCTION public.sync_profile_to_company() RETURNS TRIGGER AS $$ BEGIN -- Prevent infinite recursion
    IF pg_trigger_depth() > 1 THEN RETURN NEW;
END IF;
-- Check if we have a linked company record (companies.owner_id = company_profiles.user_id)
IF EXISTS (
    SELECT 1
    FROM public.companies
    WHERE owner_id = NEW.user_id
) THEN -- UPDATE existing company record
UPDATE public.companies
SET name = NEW.company_name,
    siret = NEW.siret,
    tva_number = NEW.tva_number,
    legal_form = NEW.legal_form,
    address = NEW.address,
    phone = NEW.phone,
    email = NEW.email,
    logo_url = NEW.logo_url,
    -- Synced Logo
    updated_at = NOW()
WHERE owner_id = NEW.user_id;
ELSE -- INSERT new company record if it doesn't exist
INSERT INTO public.companies (
        owner_id,
        name,
        siret,
        tva_number,
        legal_form,
        address,
        phone,
        email,
        logo_url,
        subscription_plan,
        subscription_status,
        total_invoices_count,
        total_revenue_generated
    )
VALUES (
        NEW.user_id,
        NEW.company_name,
        NEW.siret,
        NEW.tva_number,
        NEW.legal_form,
        NEW.address,
        NEW.phone,
        NEW.email,
        NEW.logo_url,
        'FREE',
        -- Default plan for App users
        'ACTIVE',
        -- Default status
        0,
        0
    );
END IF;
RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
-- 2. Function: Sync from Web (companies) to App (company_profiles)
CREATE OR REPLACE FUNCTION public.sync_company_to_profile() RETURNS TRIGGER AS $$ BEGIN -- Prevent infinite recursion
    IF pg_trigger_depth() > 1 THEN RETURN NEW;
END IF;
-- Only proceed if there is an owner_id connected to a real user
IF NEW.owner_id IS NULL THEN RETURN NEW;
END IF;
-- Check if profile exists
IF EXISTS (
    SELECT 1
    FROM public.company_profiles
    WHERE user_id = NEW.owner_id
) THEN -- UPDATE existing profile
UPDATE public.company_profiles
SET company_name = NEW.name,
    siret = NEW.siret,
    tva_number = NEW.tva_number,
    legal_form = NEW.legal_form,
    address = NEW.address,
    phone = NEW.phone,
    email = NEW.email,
    logo_url = NEW.logo_url,
    -- Synced Logo
    updated_at = NOW()
WHERE user_id = NEW.owner_id;
ELSE -- INSERT new profile
INSERT INTO public.company_profiles (
        user_id,
        company_name,
        siret,
        tva_number,
        legal_form,
        address,
        phone,
        email,
        logo_url
    )
VALUES (
        NEW.owner_id,
        NEW.name,
        NEW.siret,
        NEW.tva_number,
        NEW.legal_form,
        NEW.address,
        NEW.phone,
        NEW.email,
        NEW.logo_url
    );
END IF;
RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
-- 3. Create Triggers
-- Drop existing triggers if they exist to avoid duplication
DROP TRIGGER IF EXISTS trigger_sync_profile_to_company ON public.company_profiles;
DROP TRIGGER IF EXISTS trigger_sync_company_to_profile ON public.companies;
-- Trigger 1: App -> Web
CREATE TRIGGER trigger_sync_profile_to_company
AFTER
INSERT
    OR
UPDATE ON public.company_profiles FOR EACH ROW EXECUTE FUNCTION public.sync_profile_to_company();
-- Trigger 2: Web -> App
CREATE TRIGGER trigger_sync_company_to_profile
AFTER
INSERT
    OR
UPDATE ON public.companies FOR EACH ROW EXECUTE FUNCTION public.sync_company_to_profile();
-- Verification Log
DO $$ BEGIN RAISE NOTICE 'Synchronization Triggers (with Logo) installed successfully.';
END $$;