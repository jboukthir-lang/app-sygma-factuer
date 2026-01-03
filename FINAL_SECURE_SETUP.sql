-- Enable RLS
ALTER TABLE public.company_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.clients ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.invoices ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.invoice_items ENABLE ROW LEVEL SECURITY;
-- Clean old policies
DROP POLICY IF EXISTS "Enable all for users based on user_id" ON public.company_profiles;
DROP POLICY IF EXISTS "Enable all for users based on user_id" ON public.clients;
DROP POLICY IF EXISTS "Enable all for users based on user_id" ON public.products;
DROP POLICY IF EXISTS "Enable all for users based on user_id" ON public.invoices;
DROP POLICY IF EXISTS "Enable all for users based on invoice_id" ON public.invoice_items;
-- Create Policies
CREATE POLICY "Users can manage own profile" ON public.company_profiles USING (auth.uid() = user_id);
CREATE POLICY "Users can manage own clients" ON public.clients USING (auth.uid() = user_id);
CREATE POLICY "Users can manage own products" ON public.products USING (auth.uid() = user_id);
CREATE POLICY "Users can manage own invoices" ON public.invoices USING (auth.uid() = user_id);
-- Invoice Items Policy (Indirect access via Invoice)
CREATE POLICY "Users can manage own invoice items" ON public.invoice_items USING (
    EXISTS (
        SELECT 1
        FROM public.invoices
        WHERE public.invoices.id = public.invoice_items.invoice_id
            AND public.invoices.user_id = auth.uid()
    )
) WITH CHECK (
    EXISTS (
        SELECT 1
        FROM public.invoices
        WHERE public.invoices.id = public.invoice_items.invoice_id
            AND public.invoices.user_id = auth.uid()
    )
);
-- Trigger for New User Signup
CREATE OR REPLACE FUNCTION public.handle_new_user() RETURNS TRIGGER AS $$ BEGIN
INSERT INTO public.company_profiles (user_id, company_name)
VALUES (new.id, 'Mon Entreprise');
RETURN new;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
-- Drop trigger if exists
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
-- Create trigger
CREATE TRIGGER on_auth_user_created
AFTER
INSERT ON auth.users FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();