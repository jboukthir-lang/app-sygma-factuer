# 🚀 Quick Fix - Company Profile Not Found

## Problem

Error: "Failed to generate invoice number: Exception: Company profile not found"

## Solution (Choose One)

### Option 1: Run SQL Script (Recommended)

1. Open Supabase Dashboard
2. Go to SQL Editor
3. Run this script:

```sql
DO $$
DECLARE
  v_user_id UUID;
  v_exists BOOLEAN;
BEGIN
  SELECT id INTO v_user_id FROM auth.users LIMIT 1;
  
  IF v_user_id IS NOT NULL THEN
    SELECT EXISTS(
      SELECT 1 FROM company_profiles WHERE user_id = v_user_id
    ) INTO v_exists;
    
    IF NOT v_exists THEN
      INSERT INTO company_profiles (
        id, user_id, company_name, invoice_prefix,
        last_invoice_number, default_payment_terms,
        default_late_penalty_rate, default_recovery_fee,
        created_at, updated_at
      ) VALUES (
        gen_random_uuid(), v_user_id, 'Mon Entreprise', 'FACT',
        0, 30, 10.0, 40.0, NOW(), NOW()
      );
    END IF;
  END IF;
END $$;
```

### Option 2: Use the App

1. Go to Settings/Paramètres
2. Fill in company information
3. Save
4. Return to create invoice

## Files to Run

- `auto_create_profile.sql` (in project root)
- `fix_clients_table.sql` (for client features)

**After running SQL, refresh the app and try again!** ✅
