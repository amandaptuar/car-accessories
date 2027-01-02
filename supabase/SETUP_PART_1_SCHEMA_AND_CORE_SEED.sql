-- ============================================================================
-- AutoParts Hub — SUPABASE SETUP PART 1 OF 3 (Run FIRST in SQL Editor)
-- Schema + RLS + Atomic RPCs + Storage + Roles/Settings + 25 Cars +
-- 390 Variants + 37 Categories + 339 Spare Parts + 637 Images + Inventory
-- ============================================================================

-- ============================================================================
-- AutoParts Hub — Clean Focused Supabase PostgreSQL Schema
-- Keeps: Cars/Configs, Categories/Subcategories, Products/Images/Compatibility/
-- Inventory, Orders/Items/History/Shipments/Returns, Admin RBAC & Store Config.
-- Cart & Wishlist are stored strictly in browser localStorage.
-- ============================================================================

CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- 1. Roles (Admin RBAC)
CREATE TABLE IF NOT EXISTS public.roles (
  id SERIAL PRIMARY KEY,
  name TEXT NOT NULL UNIQUE,
  description TEXT,
  permissions JSONB NOT NULL DEFAULT '[]'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 2. Users (linked to Supabase auth.users for Admin login / optional customer tracking)
CREATE TABLE IF NOT EXISTS public.users (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  role_id INT NOT NULL REFERENCES public.roles(id) DEFAULT 1,
  full_name TEXT NOT NULL,
  email TEXT NOT NULL UNIQUE,
  phone TEXT,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 3. Cars (Maruti Suzuki catalogue — editable in Admin)
CREATE TABLE IF NOT EXISTS public.cars (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  slug TEXT NOT NULL UNIQUE,
  body_type TEXT NOT NULL DEFAULT 'Hatchback',
  image_url TEXT NOT NULL,
  summary TEXT,
  year_start INT NOT NULL,
  year_end INT,
  is_discontinued BOOLEAN NOT NULL DEFAULT FALSE,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  display_order INT NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 4. Car Generations (editable in Admin)
CREATE TABLE IF NOT EXISTS public.car_generations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  car_id UUID NOT NULL REFERENCES public.cars(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  code TEXT,
  year_from INT NOT NULL,
  year_to INT,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 5. Car Variants (Petrol / Diesel / CNG / Hybrid — editable in Admin)
CREATE TABLE IF NOT EXISTS public.car_variants (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  car_id UUID NOT NULL REFERENCES public.cars(id) ON DELETE CASCADE,
  generation_id UUID REFERENCES public.car_generations(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  fuel_type TEXT NOT NULL,
  engine_spec TEXT NOT NULL,
  transmission TEXT NOT NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 6. Vehicle Configurations
CREATE TABLE IF NOT EXISTS public.vehicle_configurations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  car_id UUID NOT NULL REFERENCES public.cars(id) ON DELETE CASCADE,
  generation_id UUID NOT NULL REFERENCES public.car_generations(id) ON DELETE CASCADE,
  variant_id UUID NOT NULL REFERENCES public.car_variants(id) ON DELETE CASCADE,
  model_year INT NOT NULL,
  fuel_type TEXT NOT NULL,
  engine_code TEXT,
  transmission TEXT NOT NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (car_id, generation_id, variant_id, model_year, fuel_type, transmission)
);

-- 7. Categories (14 editable spare part categories)
CREATE TABLE IF NOT EXISTS public.categories (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  slug TEXT NOT NULL UNIQUE,
  description TEXT,
  image_url TEXT,
  icon_name TEXT DEFAULT 'Wrench',
  display_order INT NOT NULL DEFAULT 0,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 8. Subcategories (editable in Admin)
CREATE TABLE IF NOT EXISTS public.subcategories (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  category_id UUID NOT NULL REFERENCES public.categories(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  slug TEXT NOT NULL,
  display_order INT NOT NULL DEFAULT 0,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (category_id, slug)
);

-- 9. Products (editable in Admin)
CREATE TABLE IF NOT EXISTS public.products (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  slug TEXT NOT NULL UNIQUE,
  description TEXT NOT NULL,
  internal_sku TEXT NOT NULL UNIQUE,
  oem_number TEXT,
  manufacturer_part_number TEXT,
  category_id UUID NOT NULL REFERENCES public.categories(id) ON DELETE RESTRICT,
  subcategory_id UUID REFERENCES public.subcategories(id) ON DELETE SET NULL,
  brand TEXT NOT NULL,
  purchase_price NUMERIC(10, 2) NOT NULL DEFAULT 0,
  selling_price NUMERIC(10, 2) NOT NULL CHECK (selling_price >= 0),
  discount_percent NUMERIC(5, 2) NOT NULL DEFAULT 0 CHECK (discount_percent >= 0 AND discount_percent <= 95),
  gst_rate NUMERIC(5, 2) NOT NULL DEFAULT 18 CHECK (gst_rate >= 0 AND gst_rate <= 28),
  weight_grams INT,
  dimensions_cm TEXT,
  material TEXT,
  warranty_info TEXT,
  return_eligible BOOLEAN NOT NULL DEFAULT TRUE,
  return_window_days INT NOT NULL DEFAULT 7,
  product_type TEXT NOT NULL DEFAULT 'OEM Equivalent',
  specifications JSONB NOT NULL DEFAULT '{}'::jsonb,
  status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'draft', 'archived')),
  is_featured BOOLEAN NOT NULL DEFAULT FALSE,
  is_demo BOOLEAN NOT NULL DEFAULT FALSE,
  popularity_score INT NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 10. Product Images
CREATE TABLE IF NOT EXISTS public.product_images (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  product_id UUID NOT NULL REFERENCES public.products(id) ON DELETE CASCADE,
  image_url TEXT NOT NULL,
  alt_text TEXT,
  is_primary BOOLEAN NOT NULL DEFAULT FALSE,
  sort_order INT NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 11. Product Compatibility (strict relational car/generation/year/fuel mapping)
CREATE TABLE IF NOT EXISTS public.product_compatibility (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  product_id UUID NOT NULL REFERENCES public.products(id) ON DELETE CASCADE,
  car_id UUID NOT NULL REFERENCES public.cars(id) ON DELETE CASCADE,
  generation_id UUID REFERENCES public.car_generations(id) ON DELETE CASCADE,
  variant_id UUID REFERENCES public.car_variants(id) ON DELETE CASCADE,
  year_from INT,
  year_to INT,
  fuel_type TEXT,
  engine_spec TEXT,
  notes TEXT,
  is_verified BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 12. Inventory (non-negative stock control)
CREATE TABLE IF NOT EXISTS public.inventory (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  product_id UUID NOT NULL UNIQUE REFERENCES public.products(id) ON DELETE CASCADE,
  stock_quantity INT NOT NULL DEFAULT 0 CHECK (stock_quantity >= 0),
  reserved_quantity INT NOT NULL DEFAULT 0 CHECK (reserved_quantity >= 0),
  min_stock_level INT NOT NULL DEFAULT 5 CHECK (min_stock_level >= 0),
  warehouse_location TEXT DEFAULT 'Main Warehouse',
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 13. Inventory Transactions (Stock In / Out / Order Audit Ledger)
CREATE TABLE IF NOT EXISTS public.inventory_transactions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  product_id UUID NOT NULL REFERENCES public.products(id) ON DELETE CASCADE,
  transaction_type TEXT NOT NULL CHECK (transaction_type IN ('stock_in', 'stock_out', 'adjustment', 'order_deduct', 'order_restore')),
  quantity_change INT NOT NULL,
  stock_before INT NOT NULL,
  stock_after INT NOT NULL,
  reference_type TEXT,
  reference_id UUID,
  notes TEXT,
  created_by UUID REFERENCES public.users(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 14. Orders
CREATE TABLE IF NOT EXISTS public.orders (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  order_number TEXT NOT NULL UNIQUE,
  user_id UUID REFERENCES public.users(id) ON DELETE SET NULL,
  customer_name TEXT NOT NULL,
  customer_email TEXT NOT NULL,
  customer_phone TEXT NOT NULL,
  shipping_address JSONB NOT NULL,
  subtotal NUMERIC(10, 2) NOT NULL,
  discount_amount NUMERIC(10, 2) NOT NULL DEFAULT 0,
  shipping_charge NUMERIC(10, 2) NOT NULL DEFAULT 0,
  tax_amount NUMERIC(10, 2) NOT NULL DEFAULT 0,
  total_amount NUMERIC(10, 2) NOT NULL,
  coupon_code TEXT,
  payment_method TEXT NOT NULL DEFAULT 'cod' CHECK (payment_method IN ('razorpay', 'cod')),
  payment_status TEXT NOT NULL DEFAULT 'pending' CHECK (payment_status IN ('pending', 'confirmed', 'failed', 'refunded')),
  order_status TEXT NOT NULL DEFAULT 'Order Placed' CHECK (
    order_status IN (
      'Order Placed',
      'Payment Confirmed',
      'Processing',
      'Packed',
      'Shipped',
      'Out for Delivery',
      'Delivered',
      'Cancelled',
      'Return Requested',
      'Refunded'
    )
  ),
  internal_notes TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 15. Order Items (Full line-item details for every order)
CREATE TABLE IF NOT EXISTS public.order_items (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id UUID NOT NULL REFERENCES public.orders(id) ON DELETE CASCADE,
  product_id UUID REFERENCES public.products(id) ON DELETE SET NULL,
  product_name TEXT NOT NULL,
  internal_sku TEXT NOT NULL,
  oem_number TEXT,
  image_url TEXT,
  quantity INT NOT NULL CHECK (quantity > 0),
  unit_price NUMERIC(10, 2) NOT NULL,
  gst_rate NUMERIC(5, 2) NOT NULL DEFAULT 18,
  tax_amount NUMERIC(10, 2) NOT NULL DEFAULT 0,
  line_total NUMERIC(10, 2) NOT NULL
);

-- 16. Order Status History (Tracking timeline)
CREATE TABLE IF NOT EXISTS public.order_status_history (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id UUID NOT NULL REFERENCES public.orders(id) ON DELETE CASCADE,
  status TEXT NOT NULL,
  note TEXT,
  changed_by UUID REFERENCES public.users(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 17. Shipments (Courier partner & AWB tracking)
CREATE TABLE IF NOT EXISTS public.shipments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id UUID NOT NULL UNIQUE REFERENCES public.orders(id) ON DELETE CASCADE,
  courier_name TEXT,
  tracking_number TEXT,
  tracking_url TEXT,
  estimated_delivery_date DATE,
  shipped_at TIMESTAMPTZ,
  delivered_at TIMESTAMPTZ,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 18. Returns
CREATE TABLE IF NOT EXISTS public.returns (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id UUID NOT NULL REFERENCES public.orders(id) ON DELETE CASCADE,
  user_id UUID REFERENCES public.users(id) ON DELETE SET NULL,
  reason TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'requested' CHECK (status IN ('requested', 'approved', 'rejected', 'received', 'completed')),
  admin_notes TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 19. Coupons & Shipping Rules
CREATE TABLE IF NOT EXISTS public.coupons (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  code TEXT NOT NULL UNIQUE,
  description TEXT,
  discount_type TEXT NOT NULL CHECK (discount_type IN ('percentage', 'fixed')),
  discount_value NUMERIC(10, 2) NOT NULL CHECK (discount_value > 0),
  min_order_value NUMERIC(10, 2) NOT NULL DEFAULT 0,
  max_discount NUMERIC(10, 2),
  usage_limit INT,
  used_count INT NOT NULL DEFAULT 0,
  per_customer_limit INT NOT NULL DEFAULT 1,
  applicable_category_ids UUID[] DEFAULT '{}',
  applicable_product_ids UUID[] DEFAULT '{}',
  starts_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  expires_at TIMESTAMPTZ,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.shipping_rules (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  pin_prefix TEXT NOT NULL,
  region_name TEXT NOT NULL,
  base_charge NUMERIC(10, 2) NOT NULL DEFAULT 99,
  free_shipping_threshold NUMERIC(10, 2) NOT NULL DEFAULT 1999,
  estimated_days_min INT NOT NULL DEFAULT 3,
  estimated_days_max INT NOT NULL DEFAULT 6,
  cod_available BOOLEAN NOT NULL DEFAULT TRUE,
  is_serviceable BOOLEAN NOT NULL DEFAULT TRUE,
  courier_partner TEXT DEFAULT 'Delhivery Surface',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 20. Support Requests (Contact Us form) & Admin Logs & Website Settings
CREATE TABLE IF NOT EXISTS public.support_requests (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES public.users(id) ON DELETE SET NULL,
  name TEXT NOT NULL,
  email TEXT NOT NULL,
  phone TEXT,
  subject TEXT NOT NULL,
  message TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'open' CHECK (status IN ('open', 'in_progress', 'resolved')),
  admin_reply TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.admin_activity_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  admin_user_id UUID REFERENCES public.users(id) ON DELETE SET NULL,
  action TEXT NOT NULL,
  entity_type TEXT NOT NULL,
  entity_id TEXT,
  details JSONB DEFAULT '{}'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.website_settings (
  id INT PRIMARY KEY DEFAULT 1 CHECK (id = 1),
  site_name TEXT NOT NULL DEFAULT 'AutoParts Hub',
  tagline TEXT NOT NULL DEFAULT 'Maruti Suzuki Genuine Spare Parts Marketplace',
  logo_url TEXT DEFAULT '',
  favicon_url TEXT DEFAULT '',
  support_phone TEXT NOT NULL DEFAULT '+91 1800-000-0000',
  support_email TEXT NOT NULL DEFAULT 'support@autopartshub.in',
  business_address TEXT NOT NULL DEFAULT 'Plot 42, Auto Ancillary Industrial Area, Gurugram, Haryana 122015',
  gstin TEXT NOT NULL DEFAULT 'Pending Live GSTIN Verification',
  social_links JSONB NOT NULL DEFAULT '{"instagram":"","facebook":"","youtube":"","linkedin":""}'::jsonb,
  default_shipping_charge NUMERIC(10, 2) NOT NULL DEFAULT 99,
  free_shipping_threshold NUMERIC(10, 2) NOT NULL DEFAULT 1999,
  default_gst_rate NUMERIC(5, 2) NOT NULL DEFAULT 18,
  cod_enabled BOOLEAN NOT NULL DEFAULT TRUE,
  razorpay_enabled BOOLEAN NOT NULL DEFAULT FALSE,
  return_policy_days INT NOT NULL DEFAULT 7,
  homepage_hero_title TEXT NOT NULL DEFAULT 'Find the Right Spare Part for Your Car',
  homepage_hero_subtitle TEXT NOT NULL DEFAULT 'Select your car model, year, and variant to browse verified spare parts.',
  footer_note TEXT NOT NULL DEFAULT 'AutoParts Hub — Complete spare parts data mapped by car model, part type, year, and variant.',
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 21. Customer Product Reviews
CREATE TABLE IF NOT EXISTS public.reviews (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  product_id UUID NOT NULL REFERENCES public.products(id) ON DELETE CASCADE,
  user_id UUID REFERENCES public.users(id) ON DELETE SET NULL,
  user_name TEXT NOT NULL DEFAULT 'Verified Customer',
  rating INT NOT NULL CHECK (rating >= 1 AND rating <= 5),
  title TEXT NOT NULL DEFAULT '',
  comment TEXT NOT NULL,
  is_verified_purchase BOOLEAN NOT NULL DEFAULT FALSE,
  is_approved BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_reviews_prod ON public.reviews(product_id);
CREATE INDEX IF NOT EXISTS idx_cars_slug ON public.cars(slug);
CREATE INDEX IF NOT EXISTS idx_cars_order ON public.cars(display_order);
CREATE INDEX IF NOT EXISTS idx_car_generations_car ON public.car_generations(car_id);
CREATE INDEX IF NOT EXISTS idx_car_variants_car ON public.car_variants(car_id);
CREATE INDEX IF NOT EXISTS idx_vehicle_configs_car ON public.vehicle_configurations(car_id);
CREATE INDEX IF NOT EXISTS idx_categories_slug ON public.categories(slug);
CREATE INDEX IF NOT EXISTS idx_subcategories_cat ON public.subcategories(category_id);
CREATE INDEX IF NOT EXISTS idx_products_slug ON public.products(slug);
CREATE INDEX IF NOT EXISTS idx_products_sku ON public.products(internal_sku);
CREATE INDEX IF NOT EXISTS idx_products_oem ON public.products(oem_number);
CREATE INDEX IF NOT EXISTS idx_products_mpn ON public.products(manufacturer_part_number);
CREATE INDEX IF NOT EXISTS idx_products_cat ON public.products(category_id, subcategory_id);
CREATE INDEX IF NOT EXISTS idx_product_images_prod ON public.product_images(product_id);
CREATE INDEX IF NOT EXISTS idx_compat_prod ON public.product_compatibility(product_id);
CREATE INDEX IF NOT EXISTS idx_compat_car ON public.product_compatibility(car_id, generation_id);
CREATE INDEX IF NOT EXISTS idx_orders_user ON public.orders(user_id);
CREATE INDEX IF NOT EXISTS idx_orders_number ON public.orders(order_number);
CREATE INDEX IF NOT EXISTS idx_order_items_order ON public.order_items(order_id);

-- ============================================================================
-- AutoParts Hub — Row Level Security (RLS), Auth Triggers & Atomic RPCs
-- Clean COD & Catalog/Order Architecture (Cart & Wishlist live in localStorage)
-- ============================================================================

-- Helper: Check if current authenticated user is an active admin
CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.users u
    JOIN public.roles r ON r.id = u.role_id
    WHERE u.id = auth.uid()
      AND u.is_active = TRUE
      AND r.name IN ('admin', 'super_admin', 'inventory_manager', 'order_manager')
  );
$$;

-- Trigger: Automatically create public.users profile when auth.users signs up
CREATE OR REPLACE FUNCTION public.handle_new_auth_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  customer_role_id INT;
BEGIN
  SELECT id INTO customer_role_id FROM public.roles WHERE name = 'customer' LIMIT 1;
  IF customer_role_id IS NULL THEN
    INSERT INTO public.roles (name, description) VALUES ('customer', 'Standard customer') RETURNING id INTO customer_role_id;
  END IF;

  INSERT INTO public.users (id, role_id, full_name, email, phone)
  VALUES (
    NEW.id,
    customer_role_id,
    COALESCE(NEW.raw_user_meta_data->>'full_name', split_part(NEW.email, '@', 1)),
    NEW.email,
    NEW.raw_user_meta_data->>'phone'
  )
  ON CONFLICT (id) DO NOTHING;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_auth_user();

-- Enable RLS on all tables
ALTER TABLE public.roles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cars ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.car_generations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.car_variants ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.vehicle_configurations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.subcategories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.product_images ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.product_compatibility ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.inventory ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.inventory_transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.order_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.order_status_history ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.coupons ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.returns ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.shipments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.shipping_rules ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.support_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.admin_activity_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.website_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reviews ENABLE ROW LEVEL SECURITY;

-- Public catalogue read policies
DROP POLICY IF EXISTS "Public read active cars" ON public.cars;
CREATE POLICY "Public read active cars" ON public.cars FOR SELECT USING (is_active = TRUE OR public.is_admin());
DROP POLICY IF EXISTS "Public read generations" ON public.car_generations;
CREATE POLICY "Public read generations" ON public.car_generations FOR SELECT USING (is_active = TRUE OR public.is_admin());
DROP POLICY IF EXISTS "Public read variants" ON public.car_variants;
CREATE POLICY "Public read variants" ON public.car_variants FOR SELECT USING (is_active = TRUE OR public.is_admin());
DROP POLICY IF EXISTS "Public read configurations" ON public.vehicle_configurations;
CREATE POLICY "Public read configurations" ON public.vehicle_configurations FOR SELECT USING (is_active = TRUE OR public.is_admin());
DROP POLICY IF EXISTS "Public read categories" ON public.categories;
CREATE POLICY "Public read categories" ON public.categories FOR SELECT USING (is_active = TRUE OR public.is_admin());
DROP POLICY IF EXISTS "Public read subcategories" ON public.subcategories;
CREATE POLICY "Public read subcategories" ON public.subcategories FOR SELECT USING (is_active = TRUE OR public.is_admin());
DROP POLICY IF EXISTS "Public read active products" ON public.products;
CREATE POLICY "Public read active products" ON public.products FOR SELECT USING (status = 'active' OR public.is_admin());
DROP POLICY IF EXISTS "Public read product images" ON public.product_images;
CREATE POLICY "Public read product images" ON public.product_images FOR SELECT USING (TRUE);
DROP POLICY IF EXISTS "Public read compatibility" ON public.product_compatibility;
CREATE POLICY "Public read compatibility" ON public.product_compatibility FOR SELECT USING (TRUE);
DROP POLICY IF EXISTS "Public read inventory availability" ON public.inventory;
CREATE POLICY "Public read inventory availability" ON public.inventory FOR SELECT USING (TRUE);
DROP POLICY IF EXISTS "Public read website settings" ON public.website_settings;
CREATE POLICY "Public read website settings" ON public.website_settings FOR SELECT USING (TRUE);
DROP POLICY IF EXISTS "Public read shipping rules" ON public.shipping_rules;
CREATE POLICY "Public read shipping rules" ON public.shipping_rules FOR SELECT USING (TRUE);
DROP POLICY IF EXISTS "Public read roles" ON public.roles;
CREATE POLICY "Public read roles" ON public.roles FOR SELECT USING (TRUE);
DROP POLICY IF EXISTS "Public read approved reviews" ON public.reviews;
CREATE POLICY "Public read approved reviews" ON public.reviews FOR SELECT USING (is_approved = TRUE OR public.is_admin());

-- Admin full management policies for Cars, Categories, Products, Inventory & Settings
DROP POLICY IF EXISTS "Admin manage cars" ON public.cars;
CREATE POLICY "Admin manage cars" ON public.cars FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "Admin manage generations" ON public.car_generations;
CREATE POLICY "Admin manage generations" ON public.car_generations FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "Admin manage variants" ON public.car_variants;
CREATE POLICY "Admin manage variants" ON public.car_variants FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "Admin manage configurations" ON public.vehicle_configurations;
CREATE POLICY "Admin manage configurations" ON public.vehicle_configurations FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "Admin manage categories" ON public.categories;
CREATE POLICY "Admin manage categories" ON public.categories FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "Admin manage subcategories" ON public.subcategories;
CREATE POLICY "Admin manage subcategories" ON public.subcategories FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "Admin manage products" ON public.products;
CREATE POLICY "Admin manage products" ON public.products FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "Admin manage product images" ON public.product_images;
CREATE POLICY "Admin manage product images" ON public.product_images FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "Admin manage compatibility" ON public.product_compatibility;
CREATE POLICY "Admin manage compatibility" ON public.product_compatibility FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "Admin manage inventory" ON public.inventory;
CREATE POLICY "Admin manage inventory" ON public.inventory FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "Admin manage inventory transactions" ON public.inventory_transactions;
CREATE POLICY "Admin manage inventory transactions" ON public.inventory_transactions FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "Admin manage coupons" ON public.coupons;
CREATE POLICY "Admin manage coupons" ON public.coupons FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "Admin manage shipping rules" ON public.shipping_rules;
CREATE POLICY "Admin manage shipping rules" ON public.shipping_rules FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "Admin manage website settings" ON public.website_settings;
CREATE POLICY "Admin manage website settings" ON public.website_settings FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "Admin manage activity logs" ON public.admin_activity_logs;
CREATE POLICY "Admin manage activity logs" ON public.admin_activity_logs FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "Anyone can submit review" ON public.reviews;
CREATE POLICY "Anyone can submit review" ON public.reviews FOR INSERT WITH CHECK (TRUE);
DROP POLICY IF EXISTS "Admin manage reviews" ON public.reviews;
CREATE POLICY "Admin manage reviews" ON public.reviews FOR UPDATE USING (public.is_admin()) WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "Admin delete reviews" ON public.reviews;
CREATE POLICY "Admin delete reviews" ON public.reviews FOR DELETE USING (public.is_admin());

-- User profile policies (prevent privilege escalation on role_id)
DROP POLICY IF EXISTS "Users read own profile or admin" ON public.users;
CREATE POLICY "Users read own profile or admin" ON public.users FOR SELECT USING (auth.uid() = id OR public.is_admin());
DROP POLICY IF EXISTS "Users update own profile safe" ON public.users;
CREATE POLICY "Users update own profile safe" ON public.users FOR UPDATE
  USING (auth.uid() = id OR public.is_admin())
  WITH CHECK (
    public.is_admin() OR (
      auth.uid() = id AND role_id = (SELECT u.role_id FROM public.users u WHERE u.id = auth.uid())
    )
  );

-- Orders, Items, History, Returns, Shipments, Support Requests
DROP POLICY IF EXISTS "Users read own orders or admin" ON public.orders;
CREATE POLICY "Users read own orders or admin" ON public.orders FOR SELECT USING (auth.uid() = user_id OR public.is_admin());
DROP POLICY IF EXISTS "Admin manage orders" ON public.orders;
CREATE POLICY "Admin manage orders" ON public.orders FOR UPDATE USING (public.is_admin()) WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "Users read own order items or admin" ON public.order_items;
CREATE POLICY "Users read own order items or admin" ON public.order_items FOR SELECT
  USING (EXISTS (SELECT 1 FROM public.orders o WHERE o.id = order_id AND (o.user_id = auth.uid() OR public.is_admin())));
DROP POLICY IF EXISTS "Users read own order history or admin" ON public.order_status_history;
CREATE POLICY "Users read own order history or admin" ON public.order_status_history FOR SELECT
  USING (EXISTS (SELECT 1 FROM public.orders o WHERE o.id = order_id AND (o.user_id = auth.uid() OR public.is_admin())));
DROP POLICY IF EXISTS "Users manage own returns or admin" ON public.returns;
CREATE POLICY "Users manage own returns or admin" ON public.returns FOR ALL USING (auth.uid() = user_id OR public.is_admin()) WITH CHECK (auth.uid() = user_id OR public.is_admin());
DROP POLICY IF EXISTS "Users read own shipments or admin" ON public.shipments;
CREATE POLICY "Users read own shipments or admin" ON public.shipments FOR SELECT
  USING (EXISTS (SELECT 1 FROM public.orders o WHERE o.id = order_id AND (o.user_id = auth.uid() OR public.is_admin())));
DROP POLICY IF EXISTS "Admin manage shipments" ON public.shipments;
CREATE POLICY "Admin manage shipments" ON public.shipments FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS "Anyone can create support request" ON public.support_requests;
CREATE POLICY "Anyone can create support request" ON public.support_requests FOR INSERT WITH CHECK (TRUE);
DROP POLICY IF EXISTS "Users read own or admin manages support" ON public.support_requests;
CREATE POLICY "Users read own or admin manages support" ON public.support_requests FOR SELECT USING (auth.uid() = user_id OR public.is_admin());
DROP POLICY IF EXISTS "Admin update support" ON public.support_requests;
CREATE POLICY "Admin update support" ON public.support_requests FOR UPDATE USING (public.is_admin()) WITH CHECK (public.is_admin());

-- ============================================================================
-- Guest-Safe RPC: Track Single Order by Exact Order Number
-- Allows COD checkout confirmation & Contact page order tracking without exposing orders table
-- ============================================================================
CREATE OR REPLACE FUNCTION public.get_order_tracking_by_number(p_order_number TEXT)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_order public.orders%ROWTYPE;
  v_items JSONB;
  v_history JSONB;
  v_shipment JSONB;
BEGIN
  SELECT * INTO v_order
  FROM public.orders
  WHERE UPPER(order_number) = UPPER(TRIM(p_order_number))
  LIMIT 1;

  IF NOT FOUND THEN
    RETURN NULL;
  END IF;

  SELECT COALESCE(jsonb_agg(row_to_json(oi)), '[]'::jsonb) INTO v_items
  FROM public.order_items oi
  WHERE oi.order_id = v_order.id;

  SELECT COALESCE(jsonb_agg(row_to_json(oh) ORDER BY oh.created_at ASC), '[]'::jsonb) INTO v_history
  FROM public.order_status_history oh
  WHERE oh.order_id = v_order.id;

  SELECT row_to_json(s)::jsonb INTO v_shipment
  FROM public.shipments s
  WHERE s.order_id = v_order.id
  LIMIT 1;

  RETURN to_jsonb(v_order) || jsonb_build_object(
    'items', v_items,
    'history', v_history,
    'shipment', v_shipment
  );
END;
$$;

-- ============================================================================
-- Atomic RPC: Validate Coupon
-- ============================================================================
CREATE OR REPLACE FUNCTION public.validate_coupon(
  p_code TEXT,
  p_subtotal NUMERIC,
  p_user_id UUID DEFAULT auth.uid()
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_coupon public.coupons%ROWTYPE;
  v_user_uses INT := 0;
  v_discount NUMERIC := 0;
BEGIN
  SELECT * INTO v_coupon
  FROM public.coupons
  WHERE UPPER(code) = UPPER(TRIM(p_code))
    AND is_active = TRUE
  LIMIT 1;

  IF NOT FOUND THEN
    RETURN jsonb_build_object('valid', FALSE, 'error', 'Invalid or inactive coupon code.');
  END IF;

  IF v_coupon.starts_at > NOW() THEN
    RETURN jsonb_build_object('valid', FALSE, 'error', 'This coupon is not active yet.');
  END IF;

  IF v_coupon.expires_at IS NOT NULL AND v_coupon.expires_at < NOW() THEN
    RETURN jsonb_build_object('valid', FALSE, 'error', 'This coupon has expired.');
  END IF;

  IF v_coupon.usage_limit IS NOT NULL AND v_coupon.used_count >= v_coupon.usage_limit THEN
    RETURN jsonb_build_object('valid', FALSE, 'error', 'Coupon usage limit has been reached.');
  END IF;

  IF p_subtotal < v_coupon.min_order_value THEN
    RETURN jsonb_build_object('valid', FALSE, 'error', format('Minimum order value of ₹%s required.', v_coupon.min_order_value));
  END IF;

  IF p_user_id IS NOT NULL THEN
    SELECT COUNT(*) INTO v_user_uses
    FROM public.orders
    WHERE user_id = p_user_id AND UPPER(coupon_code) = UPPER(v_coupon.code) AND order_status <> 'Cancelled';

    IF v_user_uses >= v_coupon.per_customer_limit THEN
      RETURN jsonb_build_object('valid', FALSE, 'error', 'You have already reached the usage limit for this coupon.');
    END IF;
  END IF;

  IF v_coupon.discount_type = 'percentage' THEN
    v_discount := ROUND((p_subtotal * v_coupon.discount_value / 100.0), 2);
    IF v_coupon.max_discount IS NOT NULL AND v_discount > v_coupon.max_discount THEN
      v_discount := v_coupon.max_discount;
    END IF;
  ELSE
    v_discount := LEAST(v_coupon.discount_value, p_subtotal);
  END IF;

  RETURN jsonb_build_object(
    'valid', TRUE,
    'code', v_coupon.code,
    'discount_type', v_coupon.discount_type,
    'discount_value', v_coupon.discount_value,
    'discount_amount', v_discount
  );
END;
$$;

-- ============================================================================
-- Atomic RPC: Place COD Order (Locks inventory FOR UPDATE to prevent overselling)
-- ============================================================================
CREATE OR REPLACE FUNCTION public.place_order_atomic(
  p_customer_name TEXT,
  p_customer_email TEXT,
  p_customer_phone TEXT,
  p_shipping_address JSONB,
  p_items JSONB,
  p_payment_method TEXT,
  p_coupon_code TEXT DEFAULT NULL
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user_id UUID := auth.uid();
  v_settings public.website_settings%ROWTYPE;
  v_rule public.shipping_rules%ROWTYPE;
  v_has_rule BOOLEAN := FALSE;
  v_pin TEXT := COALESCE(p_shipping_address->>'pin_code', '');
  v_item JSONB;
  v_product RECORD;
  v_inv public.inventory%ROWTYPE;
  v_qty INT;
  v_unit_price NUMERIC;
  v_line_total NUMERIC;
  v_line_tax NUMERIC;
  v_subtotal NUMERIC := 0;
  v_tax_total NUMERIC := 0;
  v_discount NUMERIC := 0;
  v_shipping NUMERIC := 0;
  v_total NUMERIC := 0;
  v_coupon_res JSONB;
  v_order_id UUID;
  v_order_number TEXT;
  v_primary_img TEXT;
BEGIN
  IF jsonb_array_length(COALESCE(p_items, '[]'::jsonb)) = 0 THEN
    RAISE EXCEPTION 'Order must contain at least one item';
  END IF;

  SELECT * INTO v_settings FROM public.website_settings WHERE id = 1;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Website settings not initialized';
  END IF;

  IF p_payment_method = 'cod' AND NOT v_settings.cod_enabled THEN
    RAISE EXCEPTION 'Cash on Delivery is currently disabled by store administration';
  END IF;

  -- Check PIN code serviceability rule (longest prefix match fallback to DEFAULT)
  SELECT * INTO v_rule
  FROM public.shipping_rules
  WHERE is_serviceable = TRUE AND (v_pin LIKE pin_prefix || '%' OR pin_prefix = 'DEFAULT')
  ORDER BY CASE WHEN pin_prefix = 'DEFAULT' THEN 0 ELSE LENGTH(pin_prefix) END DESC
  LIMIT 1;

  v_has_rule := FOUND;
  IF v_has_rule THEN
    IF NOT v_rule.is_serviceable THEN
      RAISE EXCEPTION 'Delivery is currently unserviceable for PIN code %', v_pin;
    END IF;
    IF p_payment_method = 'cod' AND NOT v_rule.cod_available THEN
      RAISE EXCEPTION 'Cash on Delivery is not available for PIN code %', v_pin;
    END IF;
  END IF;

  v_order_number := 'APH-' || to_char(NOW(), 'YYMMDD') || '-' || upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 6));

  -- Lock inventory rows in deterministic product_id order
  FOR v_item IN
    SELECT value FROM jsonb_array_elements(p_items) AS value ORDER BY (value->>'product_id')::uuid
  LOOP
    v_qty := (v_item->>'quantity')::INT;
    IF v_qty <= 0 THEN
      RAISE EXCEPTION 'Invalid item quantity';
    END IF;

    SELECT p.*, i.stock_quantity
    INTO v_product
    FROM public.products p
    JOIN public.inventory i ON i.product_id = p.id
    WHERE p.id = (v_item->>'product_id')::UUID
      AND p.status = 'active'
    FOR UPDATE OF i;

    IF NOT FOUND THEN
      RAISE EXCEPTION 'Product % not found or unavailable', v_item->>'product_id';
    END IF;

    IF v_product.stock_quantity < v_qty THEN
      RAISE EXCEPTION 'Insufficient stock for % (available: %)', v_product.name, v_product.stock_quantity;
    END IF;

    v_unit_price := ROUND(v_product.selling_price * (1 - v_product.discount_percent / 100.0), 2);
    v_line_total := ROUND(v_unit_price * v_qty, 2);
    v_line_tax := ROUND(v_line_total - (v_line_total / (1 + v_product.gst_rate / 100.0)), 2);

    v_subtotal := v_subtotal + v_line_total;
    v_tax_total := v_tax_total + v_line_tax;
  END LOOP;

  -- Coupon validation
  IF p_coupon_code IS NOT NULL AND TRIM(p_coupon_code) <> '' THEN
    v_coupon_res := public.validate_coupon(p_coupon_code, v_subtotal, v_user_id);
    IF NOT (v_coupon_res->>'valid')::BOOLEAN THEN
      RAISE EXCEPTION '%', v_coupon_res->>'error';
    END IF;
    v_discount := (v_coupon_res->>'discount_amount')::NUMERIC;
  END IF;

  -- Shipping charge
  IF v_has_rule THEN
    IF (v_subtotal - v_discount) >= v_rule.free_shipping_threshold THEN
      v_shipping := 0;
    ELSE
      v_shipping := v_rule.base_charge;
    END IF;
  ELSE
    IF (v_subtotal - v_discount) >= v_settings.free_shipping_threshold THEN
      v_shipping := 0;
    ELSE
      v_shipping := v_settings.default_shipping_charge;
    END IF;
  END IF;

  v_total := GREATEST(0, ROUND(v_subtotal - v_discount + v_shipping, 2));

  INSERT INTO public.orders (
    order_number, user_id, customer_name, customer_email, customer_phone,
    shipping_address, subtotal, discount_amount, shipping_charge, tax_amount,
    total_amount, coupon_code, payment_method, payment_status, order_status
  ) VALUES (
    v_order_number, v_user_id, p_customer_name, p_customer_email, p_customer_phone,
    p_shipping_address, v_subtotal, v_discount, v_shipping, v_tax_total,
    v_total, NULLIF(UPPER(TRIM(COALESCE(p_coupon_code, ''))), ''),
    p_payment_method,
    'pending',
    'Order Placed'
  ) RETURNING id INTO v_order_id;

  -- Insert order items and deduct stock atomically
  FOR v_item IN SELECT value FROM jsonb_array_elements(p_items) AS value
  LOOP
    v_qty := (v_item->>'quantity')::INT;
    SELECT * INTO v_product FROM public.products WHERE id = (v_item->>'product_id')::UUID;
    SELECT * INTO v_inv FROM public.inventory WHERE product_id = v_product.id;

    SELECT image_url INTO v_primary_img
    FROM public.product_images
    WHERE product_id = v_product.id
    ORDER BY is_primary DESC, sort_order ASC
    LIMIT 1;

    v_unit_price := ROUND(v_product.selling_price * (1 - v_product.discount_percent / 100.0), 2);
    v_line_total := ROUND(v_unit_price * v_qty, 2);
    v_line_tax := ROUND(v_line_total - (v_line_total / (1 + v_product.gst_rate / 100.0)), 2);

    INSERT INTO public.order_items (
      order_id, product_id, product_name, internal_sku, oem_number,
      image_url, quantity, unit_price, gst_rate, tax_amount, line_total
    ) VALUES (
      v_order_id, v_product.id, v_product.name, v_product.internal_sku, v_product.oem_number,
      v_primary_img, v_qty, v_unit_price, v_product.gst_rate, v_line_tax, v_line_total
    );

    UPDATE public.inventory
    SET stock_quantity = stock_quantity - v_qty, updated_at = NOW()
    WHERE product_id = v_product.id;

    INSERT INTO public.inventory_transactions (
      product_id, transaction_type, quantity_change, stock_before, stock_after,
      reference_type, reference_id, notes, created_by
    ) VALUES (
      v_product.id, 'order_deduct', -v_qty, v_inv.stock_quantity, v_inv.stock_quantity - v_qty,
      'order', v_order_id, 'Reserved for order ' || v_order_number, v_user_id
    );
  END LOOP;

  IF v_discount > 0 AND p_coupon_code IS NOT NULL THEN
    UPDATE public.coupons SET used_count = used_count + 1 WHERE UPPER(code) = UPPER(TRIM(p_coupon_code));
  END IF;

  INSERT INTO public.order_status_history (order_id, status, note, changed_by)
  VALUES (v_order_id, 'Order Placed', 'Order submitted via ' || upper(p_payment_method), v_user_id);

  RETURN jsonb_build_object(
    'order_id', v_order_id,
    'order_number', v_order_number,
    'total_amount', v_total,
    'subtotal', v_subtotal,
    'discount_amount', v_discount,
    'shipping_charge', v_shipping,
    'tax_amount', v_tax_total
  );
END;
$$;

-- ============================================================================
-- Atomic RPC: Admin Inventory Adjustment
-- ============================================================================
CREATE OR REPLACE FUNCTION public.adjust_inventory_admin(
  p_product_id UUID,
  p_transaction_type TEXT,
  p_quantity_delta INT,
  p_notes TEXT DEFAULT NULL
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_inv public.inventory%ROWTYPE;
  v_after INT;
BEGIN
  IF NOT public.is_admin() THEN
    RAISE EXCEPTION 'Unauthorized: admin access required';
  END IF;

  SELECT * INTO v_inv FROM public.inventory WHERE product_id = p_product_id FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Inventory record not found';
  END IF;

  v_after := v_inv.stock_quantity + p_quantity_delta;
  IF v_after < 0 THEN
    RAISE EXCEPTION 'Stock cannot become negative (current: %, delta: %)', v_inv.stock_quantity, p_quantity_delta;
  END IF;

  UPDATE public.inventory SET stock_quantity = v_after, updated_at = NOW() WHERE product_id = p_product_id;

  INSERT INTO public.inventory_transactions (
    product_id, transaction_type, quantity_change, stock_before, stock_after,
    reference_type, notes, created_by
  ) VALUES (
    p_product_id, p_transaction_type, p_quantity_delta, v_inv.stock_quantity, v_after,
    'admin_manual', p_notes, auth.uid()
  );

  INSERT INTO public.admin_activity_logs (admin_user_id, action, entity_type, entity_id, details)
  VALUES (auth.uid(), 'inventory_' || p_transaction_type, 'inventory', p_product_id::text, jsonb_build_object('before', v_inv.stock_quantity, 'after', v_after, 'notes', p_notes));

  RETURN jsonb_build_object('stock_before', v_inv.stock_quantity, 'stock_after', v_after);
END;
$$;

-- ============================================================================
-- Atomic RPC: Admin Order Status Update (restores stock on cancel/refund)
-- ============================================================================
CREATE OR REPLACE FUNCTION public.update_order_status_admin(
  p_order_id UUID,
  p_new_status TEXT,
  p_note TEXT DEFAULT NULL
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_order public.orders%ROWTYPE;
  v_oi public.order_items%ROWTYPE;
  v_inv public.inventory%ROWTYPE;
BEGIN
  IF NOT public.is_admin() THEN
    RAISE EXCEPTION 'Unauthorized: admin access required';
  END IF;

  SELECT * INTO v_order FROM public.orders WHERE id = p_order_id FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Order not found';
  END IF;

  IF p_new_status IN ('Cancelled', 'Refunded') AND v_order.order_status NOT IN ('Cancelled', 'Refunded') THEN
    FOR v_oi IN SELECT * FROM public.order_items WHERE order_id = p_order_id
    LOOP
      IF v_oi.product_id IS NOT NULL THEN
        SELECT * INTO v_inv FROM public.inventory WHERE product_id = v_oi.product_id FOR UPDATE;
        IF FOUND THEN
          UPDATE public.inventory
          SET stock_quantity = stock_quantity + v_oi.quantity, updated_at = NOW()
          WHERE product_id = v_oi.product_id;

          INSERT INTO public.inventory_transactions (
            product_id, transaction_type, quantity_change, stock_before, stock_after,
            reference_type, reference_id, notes, created_by
          ) VALUES (
            v_oi.product_id, 'order_restore', v_oi.quantity, v_inv.stock_quantity, v_inv.stock_quantity + v_oi.quantity,
            'order', p_order_id, 'Stock restored on ' || p_new_status || ' for ' || v_order.order_number, auth.uid()
          );
        END IF;
      END IF;
    END LOOP;
  END IF;

  UPDATE public.orders
  SET order_status = p_new_status,
      updated_at = NOW()
  WHERE id = p_order_id;

  INSERT INTO public.order_status_history (order_id, status, note, changed_by)
  VALUES (p_order_id, p_new_status, COALESCE(p_note, 'Updated by administrator'), auth.uid());

  INSERT INTO public.admin_activity_logs (admin_user_id, action, entity_type, entity_id, details)
  VALUES (auth.uid(), 'order_status_update', 'order', p_order_id::text, jsonb_build_object('from', v_order.order_status, 'to', p_new_status, 'note', p_note));

  RETURN jsonb_build_object('order_id', p_order_id, 'order_status', p_new_status);
END;
$$;

-- ============================================================================
-- AutoParts Hub — Core Seed Data (Roles, Store Settings, Shipping Rules, Coupons)
-- Catalog rows (25 Maruti Models, 37 Exact Part Types, 390 Variants, 339 Parts,
-- 637 Images, 6,735 Year-Variant Compatibility Records) are synced in 006.
-- ============================================================================

-- 1. Roles (Admin RBAC)
INSERT INTO public.roles (id, name, description, permissions) VALUES
  (1, 'customer', 'Registered shopper account', '["shop","orders:own","wishlist:own","profile:own"]'),
  (2, 'admin', 'Store administrator with full catalog and order permissions', '["admin:*"]'),
  (3, 'super_admin', 'Super administrator including sensitive website and payment settings', '["admin:*","settings:sensitive"]'),
  (4, 'inventory_manager', 'Manages stock, products, and inventory transactions', '["admin:products","admin:inventory"]'),
  (5, 'order_manager', 'Manages orders, shipments, returns, and refunds', '["admin:orders","admin:shipments"]')
ON CONFLICT (name) DO NOTHING;

SELECT setval('public.roles_id_seq', (SELECT MAX(id) FROM public.roles));

-- 2. Website Settings (Synced verbatim with frontend SEED_SETTINGS)
INSERT INTO public.website_settings (
  id, site_name, tagline, logo_url, favicon_url, support_phone, support_email,
  business_address, gstin, default_shipping_charge, free_shipping_threshold,
  default_gst_rate, cod_enabled, razorpay_enabled, return_policy_days,
  homepage_hero_title, homepage_hero_subtitle, footer_note
) VALUES (
  1,
  'AutoParts Hub',
  'Maruti Suzuki Genuine Spare Parts Marketplace',
  '',
  '',
  '+91 1800-000-0000',
  'support@autopartshub.in',
  'Plot 42, Auto Ancillary Industrial Area, Gurugram, Haryana 122015',
  'Pending Live GSTIN Verification',
  99,
  1999,
  18,
  TRUE,
  FALSE,
  7,
  'Find the Right Spare Part for Your Car',
  'Select your car model, year, and variant to browse verified spare parts.',
  'AutoParts Hub — Complete spare parts data mapped by car model, part type, year, and variant.'
)
ON CONFLICT (id) DO UPDATE SET
  site_name = EXCLUDED.site_name,
  tagline = EXCLUDED.tagline,
  homepage_hero_title = EXCLUDED.homepage_hero_title,
  homepage_hero_subtitle = EXCLUDED.homepage_hero_subtitle,
  footer_note = EXCLUDED.footer_note;

-- 3. Shipping Rules (Synced verbatim with frontend SEED_SHIPPING_RULES)
INSERT INTO public.shipping_rules (pin_prefix, region_name, base_charge, free_shipping_threshold, estimated_days_min, estimated_days_max, cod_available, is_serviceable, courier_partner)
SELECT * FROM (VALUES
  ('110', 'Delhi NCR', 69, 1499, 2, 3, TRUE, TRUE, 'Delhivery Express'),
  ('122', 'Gurugram / Haryana NCR', 59, 1499, 1, 2, TRUE, TRUE, 'Bluedart Surface'),
  ('400', 'Mumbai Metro', 79, 1999, 2, 4, TRUE, TRUE, 'Delhivery Surface'),
  ('560', 'Bengaluru Metro', 89, 1999, 3, 5, TRUE, TRUE, 'Xpressbees Surface'),
  ('DEFAULT', 'Rest of India', 99, 1999, 4, 7, TRUE, TRUE, 'Delhivery Surface')
) AS v(pin_prefix, region_name, base_charge, free_shipping_threshold, estimated_days_min, estimated_days_max, cod_available, is_serviceable, courier_partner)
WHERE NOT EXISTS (SELECT 1 FROM public.shipping_rules);

-- 4. Active Store Coupon
INSERT INTO public.coupons (code, description, discount_type, discount_value, min_order_value, max_discount, usage_limit, per_customer_limit, is_active)
VALUES ('MARUTI10', '10% off on orders above ₹999 (max ₹500)', 'percentage', 10, 999, 500, 1000, 3, TRUE)
ON CONFLICT (code) DO NOTHING;

-- 5. Remove any legacy placeholder demo products from earlier setups
DELETE FROM public.products WHERE is_demo = TRUE OR internal_sku LIKE 'APH-DEMO-%';

-- ============================================================================
-- AutoParts Hub — Supabase Storage Bucket & Policies
-- ============================================================================

INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'autoparts-media',
  'autoparts-media',
  TRUE,
  5242880, -- 5 MB
  ARRAY['image/jpeg', 'image/png', 'image/webp']
)
ON CONFLICT (id) DO NOTHING;

DROP POLICY IF EXISTS "Public read autoparts media" ON storage.objects;
CREATE POLICY "Public read autoparts media"
  ON storage.objects FOR SELECT
  USING (bucket_id = 'autoparts-media');

DROP POLICY IF EXISTS "Admin upload autoparts media" ON storage.objects;
CREATE POLICY "Admin upload autoparts media"
  ON storage.objects FOR INSERT
  WITH CHECK (bucket_id = 'autoparts-media' AND public.is_admin());

DROP POLICY IF EXISTS "Admin update autoparts media" ON storage.objects;
CREATE POLICY "Admin update autoparts media"
  ON storage.objects FOR UPDATE
  USING (bucket_id = 'autoparts-media' AND public.is_admin());

DROP POLICY IF EXISTS "Admin delete autoparts media" ON storage.objects;
CREATE POLICY "Admin delete autoparts media"
  ON storage.objects FOR DELETE
  USING (bucket_id = 'autoparts-media' AND public.is_admin());

-- ============================================================================
-- AutoParts Hub — Authoritative Catalog Sync (25 Models, 37 Exact Sheet Part-Type Categories, 339 Unique Parts, 6735 Year-Variant Fitment Rows)
-- Generated directly from update.txt
-- ============================================================================

-- 1. Sync 25 Exact Models from update.txt
UPDATE public.cars SET is_active = FALSE WHERE slug NOT IN ('a-star', 'alto-800', 'alto-k10', 'baleno', 'brezza', 'celerio', 'ciaz', 'dzire', 'eeco', 'ertiga', 'fronx', 'grand-vitara', 'ignis', 'invicto', 'jimny', 'ritz', 's-cross', 's-presso', 'super-carry', 'swift', 'sx4', 'victoris', 'wagon-r', 'xl6', 'zen-estilo');
INSERT INTO public.cars (name, slug, body_type, image_url, summary, year_start, year_end, is_discontinued, is_active, display_order)
VALUES
  ('A-STAR', 'a-star', 'Hatchback', '/images/cars/a-star.jpg', '16 unique parts • 14 part types • 60 variant matches', 2008, NULL, TRUE, TRUE, 1),
  ('ALTO 800', 'alto-800', 'Hatchback', '/images/cars/alto-800.jpg', '39 unique parts • 22 part types • 221 variant matches', 2012, 2019, TRUE, TRUE, 2),
  ('ALTO K10', 'alto-k10', 'Hatchback', '/images/cars/alto-k10.jpg', '49 unique parts • 26 part types • 318 variant matches', 2010, NULL, FALSE, TRUE, 3),
  ('BALENO', 'baleno', 'Hatchback', '/images/cars/baleno.jpg', '67 unique parts • 31 part types • 582 variant matches', 2015, NULL, FALSE, TRUE, 4),
  ('BREZZA', 'brezza', 'Compact SUV', '/images/cars/brezza.jpg', '38 unique parts • 21 part types • 441 variant matches', 2016, NULL, FALSE, TRUE, 5),
  ('CELERIO', 'celerio', 'Hatchback', '/images/cars/celerio.jpg', '35 unique parts • 19 part types • 266 variant matches', 2013, NULL, FALSE, TRUE, 6),
  ('CIAZ', 'ciaz', 'Sedan', '/images/cars/ciaz.jpg', '28 unique parts • 16 part types • 138 variant matches', 2014, NULL, FALSE, TRUE, 7),
  ('DZIRE', 'dzire', 'Sedan', '/images/cars/dzire.jpg', '86 unique parts • 29 part types • 660 variant matches', 2008, NULL, FALSE, TRUE, 8),
  ('EECO', 'eeco', 'Van', '/images/cars/eeco.jpg', '17 unique parts • 9 part types • 82 variant matches', 2010, NULL, FALSE, TRUE, 9),
  ('ERTIGA', 'ertiga', 'MPV', '/images/cars/ertiga.jpg', '57 unique parts • 27 part types • 458 variant matches', 2012, NULL, FALSE, TRUE, 10),
  ('FRONX', 'fronx', 'Compact SUV', '/images/cars/fronx.jpg', '22 unique parts • 19 part types • 160 variant matches', 2023, NULL, FALSE, TRUE, 11),
  ('GRAND VITARA', 'grand-vitara', 'SUV', '/images/cars/grand-vitara.jpg', '24 unique parts • 11 part types • 241 variant matches', 2022, NULL, FALSE, TRUE, 12),
  ('IGNIS', 'ignis', 'Hatchback', '/images/cars/ignis.jpg', '24 unique parts • 17 part types • 193 variant matches', 2016, NULL, FALSE, TRUE, 13),
  ('INVICTO', 'invicto', 'MPV', '/images/cars/invicto.jpg', '4 unique parts • 3 part types • 12 variant matches', 2023, NULL, FALSE, TRUE, 14),
  ('JIMNY', 'jimny', 'SUV', '/images/cars/jimny.jpg', '11 unique parts • 8 part types • 44 variant matches', 2023, NULL, FALSE, TRUE, 15),
  ('RITZ', 'ritz', 'Hatchback', '/images/cars/ritz.jpg', '27 unique parts • 12 part types • 124 variant matches', 2009, NULL, TRUE, TRUE, 16),
  ('S-CROSS', 's-cross', 'Compact SUV', '/images/cars/s-cross.jpg', '26 unique parts • 19 part types • 185 variant matches', 2015, NULL, TRUE, TRUE, 17),
  ('S-PRESSO', 's-presso', 'Hatchback', '/images/cars/s-presso.jpg', '36 unique parts • 22 part types • 486 variant matches', 2019, NULL, FALSE, TRUE, 18),
  ('SUPER CARRY', 'super-carry', 'Commercial', '/images/cars/super-carry.jpg', '22 unique parts • 14 part types • 46 variant matches', 2015, NULL, FALSE, TRUE, 19),
  ('SWIFT', 'swift', 'Hatchback', '/images/cars/swift.jpg', '68 unique parts • 29 part types • 672 variant matches', 2011, NULL, FALSE, TRUE, 20),
  ('SX4', 'sx4', 'Sedan', '/images/cars/sx4.jpg', '25 unique parts • 16 part types • 119 variant matches', 2007, NULL, TRUE, TRUE, 21),
  ('VICTORIS', 'victoris', 'SUV', '/images/cars/victoris.jpg', '23 unique parts • 12 part types • 318 variant matches', 2025, NULL, FALSE, TRUE, 22),
  ('WagonR', 'wagon-r', 'Hatchback', '/images/cars/wagon-r.jpg', '45 unique parts • 22 part types • 608 variant matches', 2010, NULL, FALSE, TRUE, 23),
  ('XL6', 'xl6', 'MPV', '/images/cars/xl6.jpg', '21 unique parts • 17 part types • 171 variant matches', 2019, NULL, FALSE, TRUE, 24),
  ('ZEN ESTILO', 'zen-estilo', 'Hatchback', '/images/cars/estilo.jpg', '20 unique parts • 16 part types • 130 variant matches', 2006, NULL, TRUE, TRUE, 25)
ON CONFLICT (slug) DO UPDATE SET name = EXCLUDED.name, body_type = EXCLUDED.body_type, image_url = EXCLUDED.image_url, summary = EXCLUDED.summary, year_start = EXCLUDED.year_start, year_end = EXCLUDED.year_end, is_discontinued = EXCLUDED.is_discontinued, is_active = TRUE, display_order = EXCLUDED.display_order;

-- 2. Generations & Exact Variants per Model
INSERT INTO public.car_generations (car_id, name, code, year_from, year_to, is_active)
SELECT c.id, c.year_start::text || '–' || COALESCE(c.year_end::text, 'Present'), upper(left(replace(c.slug, '-', ''), 4)), c.year_start, c.year_end, TRUE
FROM public.cars c
WHERE c.is_active = TRUE
  AND NOT EXISTS (SELECT 1 FROM public.car_generations g WHERE g.car_id = c.id);

WITH v_data(car_slug, v_name, fuel_type, transmission) AS (
  VALUES
    ('a-star', 'LXI', 'Petrol', 'Manual'),
    ('a-star', 'VXI ABS', 'Petrol', 'Manual'),
    ('a-star', 'ZXI', 'Petrol', 'Manual'),
    ('a-star', 'AT', 'Petrol', 'Automatic'),
    ('alto-800', 'CNG LXI', 'CNG', 'Manual'),
    ('alto-800', 'CNG LXI AIRBAG', 'CNG', 'Manual'),
    ('alto-800', 'LX', 'Petrol', 'Manual'),
    ('alto-800', 'LXI', 'Petrol', 'Manual'),
    ('alto-800', 'LXI AIRBAG', 'Petrol', 'Manual'),
    ('alto-800', 'STD', 'Petrol', 'Manual'),
    ('alto-800', 'VXI AIR BAG', 'Petrol', 'Manual'),
    ('alto-k10', 'LXI MT', 'Petrol', 'Manual'),
    ('alto-k10', 'STD (O)', 'Petrol', 'Manual'),
    ('alto-k10', 'VXI AGS', 'Petrol', 'AGS / AMT'),
    ('alto-k10', 'VXI MT', 'Petrol', 'Manual'),
    ('alto-k10', 'VXI MT CNG', 'CNG', 'Manual'),
    ('alto-k10', 'VXI+ AGS', 'Petrol', 'AGS / AMT'),
    ('alto-k10', 'VXI+ MT', 'Petrol', 'Manual'),
    ('alto-k10', 'LXI', 'Petrol', 'Manual'),
    ('alto-k10', 'VXI', 'Petrol', 'Manual'),
    ('alto-k10', 'LX', 'Petrol', 'Manual'),
    ('alto-k10', 'LXI AMT', 'Petrol', 'AGS / AMT'),
    ('alto-k10', 'LXI CNG', 'CNG', 'Manual'),
    ('alto-k10', 'VXI AIR BAG', 'Petrol', 'Manual'),
    ('alto-k10', 'VXI AMT', 'Petrol', 'AGS / AMT'),
    ('baleno', 'ALPHA 5AGS', 'Petrol', 'AGS / AMT'),
    ('baleno', 'ALPHA 5MT', 'Petrol', 'Manual'),
    ('baleno', 'DELTA 5AGS', 'Petrol', 'AGS / AMT'),
    ('baleno', 'DELTA 5MT', 'Petrol', 'Manual'),
    ('baleno', 'DELTA CNG', 'CNG', 'Manual'),
    ('baleno', 'SIGMA 5MT', 'Petrol', 'Manual'),
    ('baleno', 'ZETA 5AGS', 'Petrol', 'AGS / AMT'),
    ('baleno', 'ZETA 5MT', 'Petrol', 'Manual'),
    ('baleno', 'ZETA CNG', 'CNG', 'Manual'),
    ('baleno', 'ALPHA Z12E 5AGS', 'Petrol', 'AGS / AMT'),
    ('baleno', 'ALPHA Z12E 5MT', 'Petrol', 'Manual'),
    ('baleno', 'ALPHA(O) Z12E 5AGS', 'Petrol', 'AGS / AMT'),
    ('baleno', 'ALPHA(O) Z12E 5MT', 'Petrol', 'Manual'),
    ('baleno', 'DELTA Z12E 5AGS', 'Petrol', 'AGS / AMT'),
    ('baleno', 'DELTA Z12E 5MT', 'Petrol', 'Manual'),
    ('baleno', 'DELTA Z12E 5MT CNG', 'CNG', 'Manual'),
    ('baleno', 'SIGMA Z12E 5MT', 'Petrol', 'Manual'),
    ('baleno', 'ZETA Z12E 5AGS', 'Petrol', 'AGS / AMT'),
    ('baleno', 'ZETA Z12E 5MT', 'Petrol', 'Manual'),
    ('baleno', 'ZETA Z12E 5MT CNG', 'CNG', 'Manual'),
    ('baleno', 'K10C ALPHA', 'Petrol', 'Manual'),
    ('baleno', 'K12M ALPHA', 'Petrol', 'Manual'),
    ('baleno', 'K12M CVT', 'Petrol', 'e-CVT / CVT'),
    ('baleno', 'K12M DELTA(O)', 'Petrol', 'Manual'),
    ('baleno', 'K12M SIGMA(O)', 'Petrol', 'Manual'),
    ('baleno', 'K12M ZETA', 'Petrol', 'Manual'),
    ('baleno', 'K12N DELTA', 'Petrol', 'Manual'),
    ('baleno', 'K12N ZETA', 'Petrol', 'Manual'),
    ('baleno', 'D13A ALPHA', 'Diesel', 'Manual'),
    ('baleno', 'D13A DELTA(O)', 'Diesel', 'Manual'),
    ('baleno', 'D13A SIGMA(O)', 'Diesel', 'Manual'),
    ('baleno', 'D13A ZETA', 'Diesel', 'Manual'),
    ('brezza', 'LXI 5MT', 'Petrol', 'Manual'),
    ('brezza', 'VXI 5MT', 'Petrol', 'Manual'),
    ('brezza', 'VXI 6AT', 'Petrol', 'Automatic'),
    ('brezza', 'ZXI 5MT', 'Petrol', 'Manual'),
    ('brezza', 'ZXI 6AT', 'Petrol', 'Automatic'),
    ('brezza', 'ZXI+ 5MT', 'Petrol', 'Manual'),
    ('brezza', 'ZXI+ 6AT', 'Petrol', 'Automatic'),
    ('brezza', 'K15C:LXI:6MT', 'Petrol', 'Manual'),
    ('brezza', 'K15C:VXI:6MT', 'Petrol', 'Manual'),
    ('brezza', 'K15C:ZXI:6MT', 'Petrol', 'Manual'),
    ('brezza', 'K15B LXI MT', 'Petrol', 'Manual'),
    ('brezza', 'K15B VXI AT', 'Petrol', 'Automatic'),
    ('brezza', 'K15B VXI MT', 'Petrol', 'Manual'),
    ('brezza', 'K15B ZXI AT', 'Petrol', 'Automatic'),
    ('brezza', 'K15B ZXI+ AT', 'Petrol', 'Automatic'),
    ('brezza', 'K15B ZXI+ MT', 'Petrol', 'Manual'),
    ('brezza', 'K10C:LXI:6MT', 'Petrol', 'Manual'),
    ('brezza', 'K10C:VXI:6MT', 'Petrol', 'Manual'),
    ('brezza', 'K10C:ZXI:6MT', 'Petrol', 'Manual'),
    ('brezza', 'K10C:ZXI+:6MT', 'Petrol', 'Manual'),
    ('brezza', 'LDI', 'Diesel', 'Manual'),
    ('brezza', 'LDI(Optional)', 'Diesel', 'Manual'),
    ('brezza', 'VDI', 'Diesel', 'Manual'),
    ('brezza', 'VDI(Optional)', 'Diesel', 'Manual'),
    ('brezza', 'ZDI', 'Diesel', 'Manual'),
    ('brezza', 'ZDI+', 'Diesel', 'Manual'),
    ('brezza', 'VDI(O) 5AGS', 'Diesel', 'AGS / AMT'),
    ('brezza', 'ZDI 5AGS', 'Diesel', 'AGS / AMT'),
    ('brezza', 'ZDI+ 5AGS', 'Diesel', 'AGS / AMT'),
    ('brezza', 'CNG:LXI:6MT', 'CNG', 'Manual'),
    ('brezza', 'CNG:VXI:6MT', 'CNG', 'Manual'),
    ('brezza', 'CNG:ZXI:6MT', 'CNG', 'Manual'),
    ('celerio', 'LXI MT', 'Petrol', 'Manual'),
    ('celerio', 'VXI AGS', 'Petrol', 'AGS / AMT'),
    ('celerio', 'VXI CNG', 'CNG', 'Manual'),
    ('celerio', 'VXI MT', 'Petrol', 'Manual'),
    ('celerio', 'ZXI AGS', 'Petrol', 'AGS / AMT'),
    ('celerio', 'ZXI MT', 'Petrol', 'Manual'),
    ('celerio', 'ZXI+ AGS', 'Petrol', 'AGS / AMT'),
    ('celerio', 'ZXI+ MT', 'Petrol', 'Manual'),
    ('celerio', 'AMT VXI', 'Petrol', 'AGS / AMT'),
    ('celerio', 'CNG VXI', 'CNG', 'Manual'),
    ('celerio', 'DUAL A B', 'Petrol', 'Manual'),
    ('celerio', 'LXI', 'Petrol', 'Manual'),
    ('celerio', 'VXI', 'Petrol', 'Manual'),
    ('celerio', 'ZXI', 'Petrol', 'Manual'),
    ('celerio', 'ZXI AMT', 'Petrol', 'AGS / AMT'),
    ('celerio', 'LDI', 'Diesel', 'Manual'),
    ('celerio', 'VDI', 'Diesel', 'Manual'),
    ('celerio', 'ZDI', 'Diesel', 'Manual'),
    ('celerio', 'ZDI DUAL A/B', 'Diesel', 'Manual'),
    ('ciaz', 'AT VXI', 'Petrol', 'Automatic'),
    ('ciaz', 'AT ZXI', 'Petrol', 'Automatic'),
    ('ciaz', 'VXI', 'Petrol', 'Manual'),
    ('ciaz', 'ZXI', 'Petrol', 'Manual'),
    ('ciaz', 'E15A VDI+', 'Diesel', 'Manual'),
    ('ciaz', 'E15A ZDI', 'Diesel', 'Manual'),
    ('ciaz', 'E15A ZDI+', 'Diesel', 'Manual'),
    ('ciaz', 'VDI', 'Diesel', 'Manual'),
    ('ciaz', 'ZDI', 'Diesel', 'Manual'),
    ('dzire', 'LDI', 'Diesel', 'Manual'),
    ('dzire', 'LXI', 'Petrol', 'Manual'),
    ('dzire', 'VDI', 'Diesel', 'Manual'),
    ('dzire', 'VXI', 'Petrol', 'Manual'),
    ('dzire', 'ZDI', 'Diesel', 'Manual'),
    ('dzire', 'ZXI', 'Petrol', 'Manual'),
    ('dzire', 'AGS VDI(O)', 'Diesel', 'AGS / AMT'),
    ('dzire', 'AGS VXI', 'Petrol', 'AGS / AMT'),
    ('dzire', 'AGS ZDI', 'Diesel', 'AGS / AMT'),
    ('dzire', 'AGS ZXI', 'Petrol', 'AGS / AMT'),
    ('dzire', 'AGS ZXI +', 'Petrol', 'AGS / AMT'),
    ('dzire', 'ZXI +', 'Petrol', 'Manual'),
    ('dzire', 'K12N LXI 5MT', 'Petrol', 'Manual'),
    ('dzire', 'K12N VXI 5AGS', 'Petrol', 'AGS / AMT'),
    ('dzire', 'K12N VXI 5MT', 'Petrol', 'Manual'),
    ('dzire', 'K12N ZXI 5AGS', 'Petrol', 'AGS / AMT'),
    ('dzire', 'K12N ZXI 5MT', 'Petrol', 'Manual'),
    ('dzire', 'K12N ZXI+ 5AGS', 'Petrol', 'AGS / AMT'),
    ('dzire', 'K12N ZXI+ 5MT', 'Petrol', 'Manual'),
    ('dzire', '5AGS:VXI', 'Petrol', 'AGS / AMT'),
    ('dzire', '5AGS:ZXI', 'Petrol', 'AGS / AMT'),
    ('dzire', '5AGS:ZXI+', 'Petrol', 'AGS / AMT'),
    ('dzire', '5MT:LXI', 'Petrol', 'Manual'),
    ('dzire', '5MT:VXI', 'Petrol', 'Manual'),
    ('dzire', '5MT:ZXI', 'Petrol', 'Manual'),
    ('dzire', '5MT:ZXI+', 'Petrol', 'Manual'),
    ('dzire', 'AT', 'Petrol', 'Automatic'),
    ('eeco', 'WITH AC', 'Petrol', 'Manual'),
    ('eeco', 'WITHOUT AC', 'Petrol', 'Manual'),
    ('eeco', 'K12N CNG WITH AC', 'CNG', 'Manual'),
    ('eeco', 'K12N CNG WITHOUT AC', 'CNG', 'Manual'),
    ('eeco', 'K12N GASOLINE WITH AC', 'Petrol', 'Manual'),
    ('eeco', 'K12N GASOLINE WITHOUT AC', 'Petrol', 'Manual'),
    ('eeco', 'WITH AC CNG', 'CNG', 'Manual'),
    ('eeco', 'WITHOUT AC CNG', 'CNG', 'Manual'),
    ('ertiga', 'D13A LDI', 'Diesel', 'Manual'),
    ('ertiga', 'D13A VDI', 'Diesel', 'Manual'),
    ('ertiga', 'D13A ZDI', 'Diesel', 'Manual'),
    ('ertiga', 'D13A ZDI+', 'Diesel', 'Manual'),
    ('ertiga', 'K15B LXI', 'Petrol', 'Manual'),
    ('ertiga', 'K15B VXI', 'Petrol', 'Manual'),
    ('ertiga', 'K15B VXI AT', 'Petrol', 'Automatic'),
    ('ertiga', 'K15B ZXI', 'Petrol', 'Manual'),
    ('ertiga', 'K15B ZXI AT', 'Petrol', 'Automatic'),
    ('ertiga', 'K15B ZXI+', 'Petrol', 'Manual'),
    ('ertiga', 'E15 VDI', 'Diesel', 'Manual'),
    ('ertiga', 'E15 ZDI', 'Diesel', 'Manual'),
    ('ertiga', 'E15 ZDI+', 'Diesel', 'Manual'),
    ('ertiga', 'K15B CNG', 'CNG', 'Manual'),
    ('ertiga', 'K15C CNG TAXI', 'CNG', 'Manual'),
    ('ertiga', 'K15C CNG VXI', 'CNG', 'Manual'),
    ('ertiga', 'K15C CNG ZXI', 'CNG', 'Manual'),
    ('ertiga', 'MT K15C LXI', 'Petrol', 'Manual'),
    ('ertiga', 'MT K15C TAXI', 'Petrol', 'Manual'),
    ('ertiga', 'MT K15C VXI', 'Petrol', 'Manual'),
    ('ertiga', 'MT K15C ZXI', 'Petrol', 'Manual'),
    ('ertiga', 'MT K15C ZXI+', 'Petrol', 'Manual'),
    ('ertiga', '6AT K15C VXI', 'Petrol', 'Automatic'),
    ('ertiga', '6AT K15C ZXI', 'Petrol', 'Automatic'),
    ('ertiga', '6AT K15C ZXI+', 'Petrol', 'Automatic'),
    ('ertiga', 'LXI', 'Petrol', 'Manual'),
    ('ertiga', 'VXI', 'Petrol', 'Manual'),
    ('ertiga', 'ZXI', 'Petrol', 'Manual'),
    ('ertiga', 'LXI CNG', 'CNG', 'Manual'),
    ('ertiga', 'VXI CNG', 'CNG', 'Manual'),
    ('ertiga', 'LDI', 'Diesel', 'Manual'),
    ('ertiga', 'VDI', 'Diesel', 'Manual'),
    ('ertiga', 'ZDI', 'Diesel', 'Manual'),
    ('fronx', 'ALPHA K10C 5MT', 'Petrol', 'Manual'),
    ('fronx', 'ALPHA K10C 6AT', 'Petrol', 'Automatic'),
    ('fronx', 'DELTA K12N 5AGS', 'Petrol', 'AGS / AMT'),
    ('fronx', 'DELTA K12N 5MT', 'Petrol', 'Manual'),
    ('fronx', 'DELTA+ K10C 5MT', 'Petrol', 'Manual'),
    ('fronx', 'DELTA+ K12N 5AGS', 'Petrol', 'AGS / AMT'),
    ('fronx', 'DELTA+ K12N 5MT', 'Petrol', 'Manual'),
    ('fronx', 'SIGMA K12N 5MT', 'Petrol', 'Manual'),
    ('fronx', 'ZETA K10C 5MT', 'Petrol', 'Manual'),
    ('fronx', 'ZETA K10C 6AT', 'Petrol', 'Automatic'),
    ('grand-vitara', '5MT ALPHA', 'Petrol', 'Manual'),
    ('grand-vitara', '5MT ALPHA AWD', 'Petrol', 'Manual'),
    ('grand-vitara', '5MT DELTA', 'Petrol', 'Manual'),
    ('grand-vitara', '5MT DELTA CNG', 'CNG', 'Manual'),
    ('grand-vitara', '5MT SIGMA', 'Petrol', 'Manual'),
    ('grand-vitara', '5MT ZETA', 'Petrol', 'Manual'),
    ('grand-vitara', '5MT ZETA CNG', 'CNG', 'Manual'),
    ('grand-vitara', '6AT ALPHA', 'Petrol', 'Automatic'),
    ('grand-vitara', '6AT DELTA', 'Petrol', 'Automatic'),
    ('grand-vitara', '6AT ZETA', 'Petrol', 'Automatic'),
    ('grand-vitara', 'M15D ALPHA +', 'Petrol', 'Manual'),
    ('grand-vitara', 'M15D ZETA +', 'Petrol', 'Manual'),
    ('ignis', 'D13A 5AGS DELTA', 'Diesel', 'AGS / AMT'),
    ('ignis', 'D13A 5AGS ZETA', 'Diesel', 'AGS / AMT'),
    ('ignis', 'D13A 5MT ALPHA', 'Diesel', 'Manual'),
    ('ignis', 'D13A 5MT DELTA', 'Diesel', 'Manual'),
    ('ignis', 'D13A 5MT ZETA', 'Diesel', 'Manual'),
    ('ignis', 'K12M 5AGS DELTA', 'Petrol', 'AGS / AMT'),
    ('ignis', 'K12M 5AGS ZETA', 'Petrol', 'AGS / AMT'),
    ('ignis', 'K12M 5MT ALPHA', 'Petrol', 'Manual'),
    ('ignis', 'K12M 5MT DELTA', 'Petrol', 'Manual'),
    ('ignis', 'K12M 5MT SIGMA', 'Petrol', 'Manual'),
    ('ignis', 'K12M 5MT ZETA', 'Petrol', 'Manual'),
    ('ignis', 'K12M 5AGS ALPHA', 'Petrol', 'AGS / AMT'),
    ('invicto', 'ALPHA+ 7 STR', 'Strong Hybrid', 'Manual'),
    ('invicto', 'ZETA+ 7 STR', 'Strong Hybrid', 'Manual'),
    ('invicto', 'ZETA+ 8 STR', 'Strong Hybrid', 'Manual'),
    ('jimny', 'ALPHA 4AT', 'Petrol', 'Automatic'),
    ('jimny', 'ALPHA 5MT', 'Petrol', 'Manual'),
    ('jimny', 'ZETA 4AT', 'Petrol', 'Automatic'),
    ('jimny', 'ZETA 5MT', 'Petrol', 'Manual'),
    ('ritz', 'LDI', 'Diesel', 'Manual'),
    ('ritz', 'LXI', 'Petrol', 'Manual'),
    ('ritz', 'VDI', 'Diesel', 'Manual'),
    ('ritz', 'VDI ABS', 'Diesel', 'Manual'),
    ('ritz', 'VXI', 'Petrol', 'Manual'),
    ('ritz', 'VXI ABS', 'Petrol', 'Manual'),
    ('ritz', 'ZXI', 'Petrol', 'Manual'),
    ('ritz', 'AT', 'Petrol', 'Automatic'),
    ('ritz', 'ZDI', 'Diesel', 'Manual'),
    ('s-cross', 'K15B 4AT ALPHA', 'Petrol', 'Automatic'),
    ('s-cross', 'K15B 4AT DELTA', 'Petrol', 'Automatic'),
    ('s-cross', 'K15B 4AT ZETA', 'Petrol', 'Automatic'),
    ('s-cross', 'K15B 5MT ALPHA', 'Petrol', 'Manual'),
    ('s-cross', 'K15B 5MT DELTA', 'Petrol', 'Manual'),
    ('s-cross', 'K15B 5MT SIGMA', 'Petrol', 'Manual'),
    ('s-cross', 'K15B 5MT ZETA', 'Petrol', 'Manual'),
    ('s-cross', 'D16 ALPHA', 'Petrol', 'Manual'),
    ('s-cross', 'D16 DELTA', 'Petrol', 'Manual'),
    ('s-cross', 'D16 ZETA', 'Petrol', 'Manual'),
    ('s-cross', 'D13 ALPHA', 'Petrol', 'Manual'),
    ('s-cross', 'D13 DELTA', 'Petrol', 'Manual'),
    ('s-cross', 'D13 SIGMA', 'Petrol', 'Manual'),
    ('s-cross', 'D13 ZETA', 'Petrol', 'Manual'),
    ('s-presso', 'LXI CNG MT', 'CNG', 'Manual'),
    ('s-presso', 'LXI MT', 'Petrol', 'Manual'),
    ('s-presso', 'LXI(O) CNG MT', 'CNG', 'Manual'),
    ('s-presso', 'LXI(O) MT', 'Petrol', 'Manual'),
    ('s-presso', 'STD MT', 'Petrol', 'Manual'),
    ('s-presso', 'STD(O) MT', 'Petrol', 'Manual'),
    ('s-presso', 'VXI 5AGS', 'Petrol', 'AGS / AMT'),
    ('s-presso', 'VXI CNG MT', 'CNG', 'Manual'),
    ('s-presso', 'VXI MT', 'Petrol', 'Manual'),
    ('s-presso', 'VXI(O) 5AGS', 'Petrol', 'AGS / AMT'),
    ('s-presso', 'VXI(O) CNG MT', 'CNG', 'Manual'),
    ('s-presso', 'VXI(O) MT', 'Petrol', 'Manual'),
    ('s-presso', 'VXI+ 5AGS', 'Petrol', 'AGS / AMT'),
    ('s-presso', 'VXI+ MT', 'Petrol', 'Manual'),
    ('s-presso', 'K10C LXI', 'Petrol', 'Manual'),
    ('s-presso', 'K10C LXI CNG', 'CNG', 'Manual'),
    ('s-presso', 'K10C STD(O)', 'Petrol', 'Manual'),
    ('s-presso', 'K10C VXI', 'Petrol', 'Manual'),
    ('s-presso', 'K10C VXI AGS', 'Petrol', 'AGS / AMT'),
    ('s-presso', 'K10C VXI CNG', 'CNG', 'Manual'),
    ('s-presso', 'K10C VXI+', 'Petrol', 'Manual'),
    ('super-carry', 'SUPER CARRY CNG', 'CNG', 'Manual'),
    ('super-carry', 'SUPER CARRY GASOLINE', 'Petrol', 'Manual'),
    ('super-carry', 'SUPER CARRY DIESEL', 'Diesel', 'Manual'),
    ('swift', 'D13A:5AGS VDI(O)', 'Diesel', 'AGS / AMT'),
    ('swift', 'D13A:5AGS ZDI', 'Diesel', 'AGS / AMT'),
    ('swift', 'D13A:5MT LDI(O)', 'Diesel', 'Manual'),
    ('swift', 'D13A:5MT VDI(O)', 'Diesel', 'Manual'),
    ('swift', 'D13A:5MT ZDI', 'Diesel', 'Manual'),
    ('swift', 'D13A:5MT ZDI+', 'Diesel', 'Manual'),
    ('swift', 'K12M:5AGS VXI(O)', 'Petrol', 'AGS / AMT'),
    ('swift', 'K12M:5AGS ZXI', 'Petrol', 'AGS / AMT'),
    ('swift', 'K12M:5MT LXI(O)', 'Petrol', 'Manual'),
    ('swift', 'K12M:5MT VXI(O)', 'Petrol', 'Manual'),
    ('swift', 'K12M:5MT ZXI', 'Petrol', 'Manual'),
    ('swift', 'K12M:5MT ZXI+', 'Petrol', 'Manual'),
    ('swift', 'K12N:5AGS VXI', 'Petrol', 'AGS / AMT'),
    ('swift', 'K12N:5AGS ZXI', 'Petrol', 'AGS / AMT'),
    ('swift', 'K12N:5AGS ZXI+', 'Petrol', 'AGS / AMT'),
    ('swift', 'K12N:5MT LXI', 'Petrol', 'Manual'),
    ('swift', 'K12N:5MT VXI', 'Petrol', 'Manual'),
    ('swift', 'K12N:5MT ZXI', 'Petrol', 'Manual'),
    ('swift', 'K12N:5MT ZXI+', 'Petrol', 'Manual'),
    ('swift', 'K12N:5MT VXI CNG', 'CNG', 'Manual'),
    ('swift', 'K12N:5MT ZXI CNG', 'CNG', 'Manual'),
    ('swift', '5AGS:VXI', 'Petrol', 'AGS / AMT'),
    ('swift', '5AGS:VXI(O)', 'Petrol', 'AGS / AMT'),
    ('swift', '5AGS:ZXI', 'Petrol', 'AGS / AMT'),
    ('swift', '5AGS:ZXI+', 'Petrol', 'AGS / AMT'),
    ('swift', '5MT:LXI', 'Petrol', 'Manual'),
    ('swift', '5MT:VXI', 'Petrol', 'Manual'),
    ('swift', '5MT:VXI(O)', 'Petrol', 'Manual'),
    ('swift', '5MT:ZXI', 'Petrol', 'Manual'),
    ('swift', '5MT:ZXI+', 'Petrol', 'Manual'),
    ('swift', 'LXI', 'Petrol', 'Manual'),
    ('swift', 'VXI', 'Petrol', 'Manual'),
    ('swift', 'ZXI', 'Petrol', 'Manual'),
    ('swift', 'LDI', 'Diesel', 'Manual'),
    ('swift', 'VDI', 'Diesel', 'Manual'),
    ('swift', 'ZDI', 'Diesel', 'Manual'),
    ('sx4', 'VXI', 'Petrol', 'Manual'),
    ('sx4', 'ZXI', 'Petrol', 'Manual'),
    ('sx4', 'ZXI LEATHER', 'Petrol', 'Manual'),
    ('sx4', 'CNG VXI', 'CNG', 'Manual'),
    ('sx4', 'VDI', 'Diesel', 'Manual'),
    ('sx4', 'ZDI', 'Diesel', 'Manual'),
    ('sx4', 'ZDI LEATHER', 'Diesel', 'Manual'),
    ('victoris', 'K15C:5MT:LXI', 'Petrol', 'Manual'),
    ('victoris', 'K15C:5MT:VXI', 'Petrol', 'Manual'),
    ('victoris', 'K15C:5MT:ZXI', 'Petrol', 'Manual'),
    ('victoris', 'K15C:5MT:ZXI(O)', 'Petrol', 'Manual'),
    ('victoris', 'K15C:5MT:ZXI+', 'Petrol', 'Manual'),
    ('victoris', 'K15C:5MT:ZXI+(O)', 'Petrol', 'Manual'),
    ('victoris', 'K15C:6AT:2W:ZXI+', 'Petrol', 'Automatic'),
    ('victoris', 'K15C:6AT:2W:ZXI+(O)', 'Petrol', 'Automatic'),
    ('victoris', 'K15C:6AT:4W:ZXI+', 'Petrol', 'Automatic'),
    ('victoris', 'K15C:6AT:4W:ZXI+(O)', 'Petrol', 'Automatic'),
    ('victoris', 'K15C:6AT:VXI', 'Petrol', 'Automatic'),
    ('victoris', 'K15C:6AT:ZXI', 'Petrol', 'Automatic'),
    ('victoris', 'K15C:6AT:ZXI(O)', 'Petrol', 'Automatic'),
    ('victoris', 'K15C:CNG:LXI', 'CNG', 'Manual'),
    ('victoris', 'K15C:CNG:VXI', 'CNG', 'Manual'),
    ('victoris', 'K15C:CNG:ZXI', 'CNG', 'Manual'),
    ('victoris', 'M15D:VXI', 'Petrol', 'Manual'),
    ('victoris', 'M15D:ZXI', 'Petrol', 'Manual'),
    ('victoris', 'M15D:ZXI(O)', 'Petrol', 'Manual'),
    ('victoris', 'M15D:ZXI+', 'Petrol', 'Manual'),
    ('victoris', 'M15D:ZXI+(O)', 'Petrol', 'Manual'),
    ('wagon-r', 'CNG', 'CNG', 'Manual'),
    ('wagon-r', 'LX', 'Petrol', 'Manual'),
    ('wagon-r', 'LXI', 'Petrol', 'Manual'),
    ('wagon-r', 'VXI', 'Petrol', 'Manual'),
    ('wagon-r', 'VXI (ABS)', 'Petrol', 'Manual'),
    ('wagon-r', 'WAGON-R LPG', 'Petrol', 'Manual'),
    ('wagon-r', 'K10B LXI+ MT', 'Petrol', 'Manual'),
    ('wagon-r', 'K10B LXI+(O) MT', 'Petrol', 'Manual'),
    ('wagon-r', 'K10B VXI AMT', 'Petrol', 'AGS / AMT'),
    ('wagon-r', 'K10B VXI AMT(O)', 'Petrol', 'AGS / AMT'),
    ('wagon-r', 'K10B VXI MT', 'Petrol', 'Manual'),
    ('wagon-r', 'K10B VXI(O) MT', 'Petrol', 'Manual'),
    ('wagon-r', 'K12M VXI AMT', 'Petrol', 'AGS / AMT'),
    ('wagon-r', 'K12M VXI AMT(O)', 'Petrol', 'AGS / AMT'),
    ('wagon-r', 'K12M VXI MT', 'Petrol', 'Manual'),
    ('wagon-r', 'K12M ZXI AMT', 'Petrol', 'AGS / AMT'),
    ('wagon-r', 'K12M ZXI MT', 'Petrol', 'Manual'),
    ('wagon-r', 'K10B LXI+ CNG', 'CNG', 'Manual'),
    ('wagon-r', 'K10B LXI+(O) CNG', 'CNG', 'Manual'),
    ('wagon-r', 'K10C 5MT LXI+(O)', 'Petrol', 'Manual'),
    ('wagon-r', 'K10C 5MT VXI', 'Petrol', 'Manual'),
    ('wagon-r', 'K10C AMT VXI', 'Petrol', 'AGS / AMT'),
    ('wagon-r', 'K10C MT LXI CNG', 'CNG', 'Manual'),
    ('wagon-r', 'K10C MT TOUR CNG', 'CNG', 'Manual'),
    ('wagon-r', 'K10C MT VXI CNG', 'CNG', 'Manual'),
    ('wagon-r', 'K12N AMT VXI', 'Petrol', 'AGS / AMT'),
    ('wagon-r', 'K12N AMT ZXI', 'Petrol', 'AGS / AMT'),
    ('wagon-r', 'K12N MT VXI', 'Petrol', 'Manual'),
    ('wagon-r', 'K12N MT ZXI', 'Petrol', 'Manual'),
    ('wagon-r', 'LXI CNG', 'CNG', 'Manual'),
    ('wagon-r', 'LXI LPG', 'Petrol', 'Manual'),
    ('wagon-r', 'STINGRAY LXI', 'Petrol', 'Manual'),
    ('wagon-r', 'STINGRAY VXI', 'Petrol', 'Manual'),
    ('wagon-r', 'STINGRAY VXI ABS', 'Petrol', 'Manual'),
    ('wagon-r', 'VXI ABS', 'Petrol', 'Manual'),
    ('xl6', 'AT K15B ALPHA', 'Petrol', 'Automatic'),
    ('xl6', 'AT K15B ZETA', 'Petrol', 'Automatic'),
    ('xl6', 'MT K15B ALPHA', 'Petrol', 'Manual'),
    ('xl6', 'MT K15B ZETA', 'Petrol', 'Manual'),
    ('xl6', 'AT K15C ALPHA', 'Petrol', 'Automatic'),
    ('xl6', 'AT K15C ALPHA+', 'Petrol', 'Automatic'),
    ('xl6', 'AT K15C ZETA', 'Petrol', 'Automatic'),
    ('xl6', 'K15C CNG ZETA', 'CNG', 'Manual'),
    ('xl6', 'MT K15C ALPHA', 'Petrol', 'Manual'),
    ('xl6', 'MT K15C ALPHA+', 'Petrol', 'Manual'),
    ('xl6', 'MT K15C ZETA', 'Petrol', 'Manual'),
    ('zen-estilo', 'LX', 'Petrol', 'Manual'),
    ('zen-estilo', 'LXI', 'Petrol', 'Manual'),
    ('zen-estilo', 'VXI (W/O ABS)', 'Petrol', 'Manual'),
    ('zen-estilo', 'VXI (WITH ABS)', 'Petrol', 'Manual'),
    ('zen-estilo', 'CNG LX', 'CNG', 'Manual'),
    ('zen-estilo', 'CNG LXI', 'CNG', 'Manual'),
    ('zen-estilo', 'CNG VXI (W/O ABS)', 'CNG', 'Manual')
)
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT g.id FROM public.car_generations g WHERE g.car_id = c.id ORDER BY g.year_from ASC LIMIT 1), v.v_name, v.fuel_type, c.name || ' ' || v.v_name, v.transmission, TRUE
FROM v_data v
JOIN public.cars c ON c.slug = v.car_slug
WHERE NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = v.v_name);

-- 3. Sync 37 Exact Part Type Categories directly from update.txt
UPDATE public.categories SET is_active = FALSE WHERE slug NOT IN ('abs-actuator', 'air-bag', 'air-filter', 'brake-booster-assembly', 'brake-caliper', 'brake-caliper-grease', 'brake-drum', 'brake-master-cylinder', 'brake-pad-set', 'brake-shoe-set', 'braking-components', 'caliper-pin', 'clutch-cable', 'clutch-cover-assembly', 'clutch-disc', 'clutch-pressure-set', 'drain-plug-gasket', 'front-brake-disc', 'front-bumper', 'front-suspension-arms', 'fuel-filter', 'fuel-filter-assembly', 'gear-cable', 'glow-plug', 'hand-brake-cable', 'hand-brake-lever', 'head-lamps', 'oil-filter', 'rear-brake-disc', 'rear-shock-absorber', 'rear-view-mirrors', 'repair-kits-others', 'sliding-pin-set', 'spark-plug', 'tail-lamps', 'water-pump-belt', 'wheel-cylinder-assembly');
INSERT INTO public.categories (name, slug, description, image_url, icon_name, display_order, is_active)
VALUES
  ('ABS Actuator', 'abs-actuator', 'Genuine Maruti Suzuki ABS Actuator spare parts.', '/images/parts/msgp/media_107cd2e194275e83bbf33f10fe4dfb544387eea4d.jpg', 'Disc', 1, TRUE),
  ('Air Bag', 'air-bag', 'Genuine Maruti Suzuki Air Bag spare parts.', '/images/parts/msgp/media_1b3444176cdfef928ef47703f0124f5830e072e88.jpg', 'Car', 2, TRUE),
  ('Air Filter', 'air-filter', 'Genuine Maruti Suzuki Air Filter spare parts.', '/images/parts/msgp/media_17dde0aceaa20145a04c30b6076647b32960e0aad.jpg', 'Wind', 3, TRUE),
  ('Brake Booster Assembly', 'brake-booster-assembly', 'Genuine Maruti Suzuki Brake Booster Assembly spare parts.', '/images/parts/msgp/media_1436e73d89e94bffe80fd2f1358bd82baed3a717a.jpg', 'Disc', 4, TRUE),
  ('Brake Caliper', 'brake-caliper', 'Genuine Maruti Suzuki Brake Caliper spare parts.', '/images/parts/msgp/media_13c2823f86441e343c43b945082a1a0265240d375.jpg', 'Disc', 5, TRUE),
  ('Brake Caliper Grease', 'brake-caliper-grease', 'Genuine Maruti Suzuki Brake Caliper Grease spare parts.', '/images/parts/msgp/media_16915a31b5e2add4833e8c96bd2357d99500581a6.jpg', 'Sparkles', 6, TRUE),
  ('Brake Drum', 'brake-drum', 'Genuine Maruti Suzuki Brake Drum spare parts.', '/images/parts/msgp/media_10278c39643945c8c72d476f184075e44ab8399f1.jpg', 'Disc', 7, TRUE),
  ('Brake Master Cylinder', 'brake-master-cylinder', 'Genuine Maruti Suzuki Brake Master Cylinder spare parts.', '/images/parts/msgp/media_1b014d785be36a9e242a3e39fc91bf5ac916c0599.jpg', 'Disc', 8, TRUE),
  ('Brake Pad Set', 'brake-pad-set', 'Genuine Maruti Suzuki Brake Pad Set spare parts.', '/images/parts/msgp/media_1b11ab625758d6b22a896a20b8a397e2661f05095.jpg', 'Disc', 9, TRUE),
  ('Brake Shoe Set', 'brake-shoe-set', 'Genuine Maruti Suzuki Brake Shoe Set spare parts.', '/images/parts/msgp/media_1a970aa8c69795ee6c7acdc44d72b785c0a0d2151.jpg', 'Disc', 10, TRUE),
  ('Braking Components', 'braking-components', 'Genuine Maruti Suzuki Braking Components spare parts.', '/images/parts/msgp/media_17a4f855be68bb4456ab300c043a1fa6a34b5a7bc.jpg', 'Disc', 11, TRUE),
  ('Caliper Pin', 'caliper-pin', 'Genuine Maruti Suzuki Caliper Pin spare parts.', '/images/parts/msgp/media_12cbf5a9af3e86a48ccc2d9c3f22698c75f24feb2.jpg', 'Wrench', 12, TRUE),
  ('Clutch Cable', 'clutch-cable', 'Genuine Maruti Suzuki Clutch Cable spare parts.', '/images/parts/msgp/media_141face7205225b501a1c7ee0e3119c89c8b74459.jpg', 'GitBranch', 13, TRUE),
  ('Clutch Cover Assembly', 'clutch-cover-assembly', 'Genuine Maruti Suzuki Clutch Cover Assembly spare parts.', '/images/parts/msgp/media_1f37db9bdfba2c2b6481057c5b3a0c74bb76c3a2e.jpg', 'GitBranch', 14, TRUE),
  ('Clutch Disc', 'clutch-disc', 'Genuine Maruti Suzuki Clutch Disc spare parts.', '/images/parts/msgp/media_10709364de625bb9e13a7e1879252a29b108828f0.jpg', 'GitBranch', 15, TRUE),
  ('Clutch Pressure Set', 'clutch-pressure-set', 'Genuine Maruti Suzuki Clutch Pressure Set spare parts.', '/images/parts/msgp/media_1ee1809e9ed71d0fc8330552b3ae93fca21258f86.jpg', 'GitBranch', 16, TRUE),
  ('Drain plug & gasket', 'drain-plug-gasket', 'Genuine Maruti Suzuki Drain plug & gasket spare parts.', '/images/parts/msgp/media_1850c1d3cc1cd8aee107a30d073f30ee7c37d364d.jpg', 'Cog', 17, TRUE),
  ('Front Brake Disc', 'front-brake-disc', 'Genuine Maruti Suzuki Front Brake Disc spare parts.', '/images/parts/msgp/media_177680e242739e5feacecebb67db3a00e2845a7f1.jpg', 'Disc', 18, TRUE),
  ('Front Bumper', 'front-bumper', 'Genuine Maruti Suzuki Front Bumper spare parts.', '/images/parts/msgp/media_15c15db44da7059f218ad6d29791daa412107193b.jpg', 'Car', 19, TRUE),
  ('Front Suspension Arms', 'front-suspension-arms', 'Genuine Maruti Suzuki Front Suspension Arms spare parts.', '/images/parts/msgp/media_1db860d9f4f852bee06ee3eff0d3c73871988b024.jpg', 'Sliders', 20, TRUE),
  ('Fuel Filter', 'fuel-filter', 'Genuine Maruti Suzuki Fuel Filter spare parts.', '/images/parts/msgp/media_13a7d192a019de52e8e2e04905ace5291d85258f8.jpg', 'Fuel', 21, TRUE),
  ('Fuel Filter Assembly', 'fuel-filter-assembly', 'Genuine Maruti Suzuki Fuel Filter Assembly spare parts.', '/images/parts/msgp/media_1fadd8135e90a9f80f0ec6cefe6973e8213f1c20d.jpg', 'Fuel', 22, TRUE),
  ('Gear Cable', 'gear-cable', 'Genuine Maruti Suzuki Gear Cable spare parts.', '/images/parts/msgp/media_141face7205225b501a1c7ee0e3119c89c8b74459.jpg', 'GitBranch', 23, TRUE),
  ('Glow Plug', 'glow-plug', 'Genuine Maruti Suzuki Glow Plug spare parts.', '/images/parts/msgp/media_190b82fa3cebbc8b2a82ee739afb8a5bd636b98f6.jpg', 'Zap', 24, TRUE),
  ('Hand Brake Cable', 'hand-brake-cable', 'Genuine Maruti Suzuki Hand Brake Cable spare parts.', '/images/parts/msgp/media_1dbca37e5a979827cf0624b40f360f854975228e7.jpg', 'Disc', 25, TRUE),
  ('Hand Brake Lever', 'hand-brake-lever', 'Genuine Maruti Suzuki Hand Brake Lever spare parts.', '/images/parts/msgp/media_1d0dfa00dc23acf278b487f8566859b7804726803.jpg', 'Disc', 26, TRUE),
  ('Head Lamps', 'head-lamps', 'Genuine Maruti Suzuki Head Lamps spare parts.', '/images/parts/msgp/media_13061b8f28fdc69e9e3cf8a45fd4c41e5eac4394b.jpg', 'Zap', 27, TRUE),
  ('Oil Filter', 'oil-filter', 'Genuine Maruti Suzuki Oil Filter spare parts.', '/images/parts/msgp/media_1a9adc234a43aa1e7f126d081f1ed1e08f42bcd37.jpg', 'Cog', 28, TRUE),
  ('Rear Brake Disc', 'rear-brake-disc', 'Genuine Maruti Suzuki Rear Brake Disc spare parts.', '/images/parts/brake-disc.jpg', 'Disc', 29, TRUE),
  ('Rear Shock Absorber', 'rear-shock-absorber', 'Genuine Maruti Suzuki Rear Shock Absorber spare parts.', '/images/parts/msgp/media_141e075a23991215de8339915560a9a5896a3e59e.jpg', 'Sliders', 30, TRUE),
  ('Rear View Mirrors', 'rear-view-mirrors', 'Genuine Maruti Suzuki Rear View Mirrors spare parts.', '/images/parts/msgp/media_18fa5ca62615db0412cd01bdab4fae8e34d84a804.jpg', 'Car', 31, TRUE),
  ('Repair Kits - Others', 'repair-kits-others', 'Genuine Maruti Suzuki Repair Kits - Others spare parts.', '/images/parts/engine-oil-care.jpg', 'Wrench', 32, TRUE),
  ('Sliding Pin Set', 'sliding-pin-set', 'Genuine Maruti Suzuki Sliding Pin Set spare parts.', '/images/parts/msgp/media_1d1f8ffdbb583b83246f93759533ae91afc1d5234.jpg', 'Wrench', 33, TRUE),
  ('Spark Plug', 'spark-plug', 'Genuine Maruti Suzuki Spark Plug spare parts.', '/images/parts/msgp/media_1ca68d326b62394028bb5809fb17d3f36eeb94638.jpg', 'Cog', 34, TRUE),
  ('Tail Lamps', 'tail-lamps', 'Genuine Maruti Suzuki Tail Lamps spare parts.', '/images/parts/msgp/media_1008062521c17dafa73e547d84b201a0cb95574d8.jpg', 'Zap', 35, TRUE),
  ('Water Pump Belt', 'water-pump-belt', 'Genuine Maruti Suzuki Water Pump Belt spare parts.', '/images/parts/msgp/media_19781371b5905b785b64f4ebb5e40221c7028cbf1.jpg', 'Cog', 36, TRUE),
  ('Wheel Cylinder Assembly', 'wheel-cylinder-assembly', 'Genuine Maruti Suzuki Wheel Cylinder Assembly spare parts.', '/images/parts/msgp/media_1c2101c763dead3f9def96f5a6e224ee86bbf96b3.jpg', 'Disc', 37, TRUE)
ON CONFLICT (slug) DO UPDATE SET name = EXCLUDED.name, description = EXCLUDED.description, image_url = EXCLUDED.image_url, icon_name = EXCLUDED.icon_name, display_order = EXCLUDED.display_order, is_active = TRUE;

-- 4. Sync 339 Genuine Spare Parts, Images & Inventory
UPDATE public.products SET status = 'archived' WHERE is_demo = TRUE OR internal_sku NOT IN ('MSGP-56110-63JA2', 'MSGP-56110M51KA1', 'MSGP-56110M65M81', 'MSGP-56110M67P81', 'MSGP-56110M71MB0', 'MSGP-56110M74L84', 'MSGP-56110M76M81', 'MSGP-56110M79M81', 'MSGP-56130M54T01', 'MSGP-56130M55TB1', 'MSGP-56130M62SB1', 'MSGP-56130M66TA0', 'MSGP-56130M66TB0', 'MSGP-56130M69RA1', 'MSGP-48150M55T10-BJC', 'MSGP-48150M65M10-GMN', 'MSGP-48150M67P10-BDB', 'MSGP-48150M68P10-C48', 'MSGP-48150M69R00-C48', 'MSGP-48150M69R20-C48', 'MSGP-48150M74L12-C48', 'MSGP-48150M74L12-GMN', 'MSGP-48150M79M11-C48', 'MSGP-48150M82P00-C48', 'MSGP-48150M82P10-C48', 'MSGP-13780-62M00', 'MSGP-13780M50R00', 'MSGP-13780M53T50', 'MSGP-13780M55K00', 'MSGP-13780M55KD0', 'MSGP-13780M55R50', 'MSGP-13780M56RA0', 'MSGP-13780M62S00', 'MSGP-13780M65L00', 'MSGP-51300-55K00', 'MSGP-51300-63J00', 'MSGP-51300-75J20', 'MSGP-51300-80J00', 'MSGP-51300-83K00', 'MSGP-51300M50R00', 'MSGP-51300M50R10', 'MSGP-51300M50RE0', 'MSGP-51300M53M30', 'MSGP-51300M53M60', 'MSGP-51300M55TE0', 'MSGP-51300M55TR0', 'MSGP-51300M60MK0', 'MSGP-51300M62S00', 'MSGP-51300M62S20', 'MSGP-55101M50S00', 'MSGP-55101M60M00', 'MSGP-55101M62S20', 'MSGP-55101M65M00', 'MSGP-55101M66R00', 'MSGP-55101M67P00', 'MSGP-55101M68K10', 'MSGP-55101M68P00', 'MSGP-55101M69R00', 'MSGP-55101M75J30', 'MSGP-55101M75J43', 'MSGP-55101M77P01', 'MSGP-55101M78L00', 'MSGP-53702M74L00', 'MSGP-99000M25020', 'MSGP-43511A79G01', 'MSGP-43511M55K10', 'MSGP-43511M68P00', 'MSGP-43511M68P70', 'MSGP-43511M72R00', 'MSGP-43511M75J10', 'MSGP-43511M75J20', 'MSGP-43511M75J30', 'MSGP-43511M76M10', 'MSGP-43511M77P00', 'MSGP-51000M50R12', 'MSGP-51000M50R91', 'MSGP-51000M50RE1', 'MSGP-51000M50RP0', 'MSGP-51000M53M30', 'MSGP-51000M53M60', 'MSGP-51000M55T00', 'MSGP-51000M55TL0', 'MSGP-51000M55TR0', 'MSGP-51000M58Q00', 'MSGP-51000M60M20', 'MSGP-51000M60M30', 'MSGP-51000M62S02', 'MSGP-51000M62S20', 'MSGP-51000M74L01', 'MSGP-55210M79F00', 'MSGP-55800-55Q00', 'MSGP-55800-68L22', 'MSGP-55810M50S00', 'MSGP-55810M55K00', 'MSGP-55810M55R01', 'MSGP-55810M60M00', 'MSGP-53200M53T00', 'MSGP-53200M54T00', 'MSGP-53200M66T00', 'MSGP-53200M67L00', 'MSGP-53200M68K10', 'MSGP-53200M68P00', 'MSGP-53200M69R00', 'MSGP-53200M72R01', 'MSGP-53200M73T00', 'MSGP-53200M74L00', 'MSGP-03211M0408A', 'MSGP-03211M0512A', 'MSGP-08321M01063', 'MSGP-08321M0108A', 'MSGP-09100-10222', 'MSGP-51410M69R20', 'MSGP-51450M80T00', 'MSGP-51810M79F00', 'MSGP-53232M74L00', 'MSGP-T9046M70621-100', 'MSGP-55191M76G10', 'MSGP-23710M53M40', 'MSGP-23710M53T30', 'MSGP-23710M66L20', 'MSGP-23710M66L21', 'MSGP-23710M66R20', 'MSGP-23710M67KC0', 'MSGP-23710M67L00', 'MSGP-23710M67P01', 'MSGP-23710M68P21', 'MSGP-23710M68P61', 'MSGP-23710M69R20', 'MSGP-22100M50R00', 'MSGP-22100M50U00', 'MSGP-22100M53M00', 'MSGP-22100M53M20', 'MSGP-22100M55K01', 'MSGP-22100M55T00', 'MSGP-22100M60M00', 'MSGP-22100M67K40', 'MSGP-22100M67KC0', 'MSGP-22100M68K00', 'MSGP-22400M53M20', 'MSGP-22400M55K01', 'MSGP-22400M60M20', 'MSGP-22400M66R00', 'MSGP-22400M67K42', 'MSGP-22400M67KC1', 'MSGP-22400M68K80', 'MSGP-22400M72R00', 'MSGP-22000M55LA1', 'MSGP-22000M72R20', 'MSGP-22011M53M01', 'MSGP-22011M67K42', 'MSGP-22011M76MA0', 'MSGP-22011M77P00', 'MSGP-22011M78L00', 'MSGP-11518-63J20', 'MSGP-11518M63J30', 'MSGP-11518M68K00', 'MSGP-11519M60M00', 'MSGP-16590M86J00', 'MSGP-16590M86J30', 'MSGP-55311M55K01', 'MSGP-55311M55T00', 'MSGP-55311M60M00', 'MSGP-55311M62S00', 'MSGP-55311M65L10', 'MSGP-55311M65L11', 'MSGP-55311M65L21', 'MSGP-55311M65M00', 'MSGP-55311M66R00', 'MSGP-55311M68P00', 'MSGP-55311M69P10', 'MSGP-55311M69P20', 'MSGP-58714M68P00', 'MSGP-71121M74T00', 'MSGP-71711M50S00-5PK', 'MSGP-71711M53M00-5PK', 'MSGP-71711M53MA0-5PK', 'MSGP-71711M53MB0-5PK', 'MSGP-71711M76M10-5PK', 'MSGP-45121M77P00', 'MSGP-45161M77P00', 'MSGP-45200M50E21', 'MSGP-45200M50E30', 'MSGP-45200M50E41', 'MSGP-45200M77P00', 'MSGP-45200M79F21', 'MSGP-45201-54L20', 'MSGP-45201M55R00', 'MSGP-45201M60M01', 'MSGP-45201M62S01', 'MSGP-15140M62S00', 'MSGP-15140M76M00', 'MSGP-15310M75T00', 'MSGP-15410-80JA0', 'MSGP-15410M53M00', 'MSGP-15410M55KD2', 'MSGP-15410M60M00', 'MSGP-15410M65MC0', 'MSGP-15410M66R50', 'MSGP-15410M68P00', 'MSGP-15410M69P00', 'MSGP-15410M72R00', 'MSGP-15410M72R50', 'MSGP-15310-76T80', 'MSGP-15310M76T00', 'MSGP-15410M60M52', 'MSGP-15410M60MA1', 'MSGP-15410M66T00', 'MSGP-15410M67L71', 'MSGP-15410M75J01', 'MSGP-15410M79F01', 'MSGP-15410M79F10', 'MSGP-15410M82P50', 'MSGP-28300M55T00', 'MSGP-18550M79J81', 'MSGP-18550M83M00', 'MSGP-18550M86J00', 'MSGP-54401M55R01', 'MSGP-54401M55T00', 'MSGP-54401M62S00', 'MSGP-54401M66R00', 'MSGP-54401M68K00', 'MSGP-54401M68P10', 'MSGP-54402M74L50', 'MSGP-54100M55R00-C48', 'MSGP-54100M55R00-GMN', 'MSGP-54100M55R10-V6N', 'MSGP-54100M55T01-C48', 'MSGP-54100M55T11-5PK', 'MSGP-54100M60M01-C48', 'MSGP-54100M68P03-C48', 'MSGP-54100M69R00-C48', 'MSGP-35100M55R10', 'MSGP-35100M55RB0', 'MSGP-35100M55UA0', 'MSGP-35100M66RB1', 'MSGP-35100M66T00', 'MSGP-35100M66T11', 'MSGP-35100M71U00', 'MSGP-35100M71U10', 'MSGP-35100M72S04', 'MSGP-35100M75L00', 'MSGP-35100M76T03', 'MSGP-35121M68P00', 'MSGP-35321M60M00', 'MSGP-11241M68K00', 'MSGP-16510-82703', 'MSGP-16510M55K00', 'MSGP-16510M62M00', 'MSGP-16510M65L10', 'MSGP-16510M65L20', 'MSGP-16510M68K00', 'MSGP-16510M68K10', 'MSGP-16510M68K20', 'MSGP-16510M83M00', 'MSGP-16510M86J00', 'MSGP-16510M86J20', 'MSGP-55401M76T00-999', 'MSGP-55403M76T00', 'MSGP-55404M76T00', 'MSGP-55405M76T00', 'MSGP-55406M76T00', 'MSGP-55409M68P00', 'MSGP-55410M68P00', 'MSGP-55411M68P00', 'MSGP-55464M76T00', 'MSGP-55534M68P00', 'MSGP-55621M65M00', 'MSGP-41700M77P01', 'MSGP-41700M77P21', 'MSGP-41700M78L00', 'MSGP-41700M78L10', 'MSGP-41800M50U01', 'MSGP-41800M51U01', 'MSGP-T4853M08Z20-900', 'MSGP-84701M53M00-5PK', 'MSGP-84701M53M10-5PK', 'MSGP-84701M53M40-5PK', 'MSGP-84701M53T00-5PK', 'MSGP-84701M53T10-5PK', 'MSGP-84701M55K11-5PK', 'MSGP-84701M55K30-5PK', 'MSGP-84701M55T00-5PK', 'MSGP-84701M55U00-5PK', 'MSGP-84701M56R00-5PK', 'MSGP-84701M56R40-5PK', 'MSGP-84701M74L01-5PK', 'MSGP-43312M74S01', 'MSGP-55850M53M00', 'MSGP-55850M55K01', 'MSGP-55850M60M00', 'MSGP-55850M60M01', 'MSGP-55850M62S00', 'MSGP-55850M66R00', 'MSGP-55850M68P01', 'MSGP-55850M72R00', 'MSGP-55850M75J41', 'MSGP-55850M76G00', 'MSGP-55850M80T00', 'MSGP-T4781M47801', 'MSGP-T4781M57801', 'MSGP-09482-00642', 'MSGP-09482-00668', 'MSGP-09482M00448', 'MSGP-09482M00551', 'MSGP-09482M00609', 'MSGP-09482M00636', 'MSGP-09482M00640', 'MSGP-09482M00651', 'MSGP-09471M121A0', 'MSGP-35650M53M00', 'MSGP-35650M53T00', 'MSGP-35650M55RA0', 'MSGP-35650M55T12', 'MSGP-35650M55U00', 'MSGP-35650M56R00', 'MSGP-35650M60M00', 'MSGP-17521-72RB0', 'MSGP-17521-81P00', 'MSGP-17521-81PB0', 'MSGP-17521M50R00', 'MSGP-17521M52T00', 'MSGP-17521M53M00', 'MSGP-17521M56RA0', 'MSGP-17521M65L50', 'MSGP-17521M66T00', 'MSGP-17521M68K50', 'MSGP-17521M68P00', 'MSGP-17521M68PA0', 'MSGP-53401M73T00', 'MSGP-53401M77P00', 'MSGP-53401M78LA0', 'MSGP-53401M81A01', 'MSGP-53402M55K00', 'MSGP-53402M55K01', 'MSGP-53402M62S00', 'MSGP-53402M67L00', 'MSGP-53402M68K00', 'MSGP-53402M68K10', 'MSGP-53402M72R00');
WITH p_data(name, slug, description, internal_sku, oem_number, manufacturer_part_number, cat_slug, selling_price, product_type, specs, is_featured, popularity_score, primary_img, fallback_img) AS (
  VALUES
    ('ACTUATOR ASSY_ ABS', 'actuator-assy-abs-5611063ja2', 'ACTUATOR ASSY_ ABS (ABS Actuator) — Part No: 56110-63JA2. Compatible models: DZIRE.', 'MSGP-56110-63JA2', '56110-63JA2', '56110-63JA2', 'abs-actuator', 61673, 'ABS Actuator', '{"Part Number":"56110-63JA2","Part Type":"ABS Actuator","Listed Models":"DZIRE","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/actuator-assy-abs/56110-63ja2"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_107cd2e194275e83bbf33f10fe4dfb544387eea4d.jpg', '/images/parts/msgp/media_1e66c3d124744392957624eb0fd416208067d1555.jpg'),
    ('ACTUATOR ASSY_ ABS', 'actuator-assy-abs-56110m51ka1', 'ACTUATOR ASSY_ ABS (ABS Actuator) — Part No: 56110M51KA1. Compatible models: RITZ.', 'MSGP-56110M51KA1', '56110M51KA1', '56110M51KA1', 'abs-actuator', 9795, 'ABS Actuator', '{"Part Number":"56110M51KA1","Part Type":"ABS Actuator","Listed Models":"RITZ","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/actuator-assy-abs/56110m51ka1"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_1e66c3d124744392957624eb0fd416208067d1555.jpg', '/images/parts/msgp/media_1e66c3d124744392957624eb0fd416208067d1555.jpg'),
    ('ABS ACTUATOR ASSEMBLY', 'abs-actuator-assembly-56110m65m81', 'ABS ACTUATOR ASSEMBLY (ABS Actuator) — Part No: 56110M65M81. Compatible models: BREZZA, S-CROSS.', 'MSGP-56110M65M81', '56110M65M81', '56110M65M81', 'abs-actuator', 21920, 'ABS Actuator', '{"Part Number":"56110M65M81","Part Type":"ABS Actuator","Listed Models":"BREZZA, S-CROSS","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/abs-actuator-assembly/56110m65m81","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/abs-actuator-assembly/media_107cd2e194275e83bbf33f10fe4dfb544387eea4d.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_107cd2e194275e83bbf33f10fe4dfb544387eea4d.jpg', '/images/parts/msgp/media_1e66c3d124744392957624eb0fd416208067d1555.jpg'),
    ('ACTUATOR S/ASSY_ABS', 'actuator-s-assy-abs-56110m67p81', 'ACTUATOR S/ASSY_ABS (ABS Actuator) — Part No: 56110M67P81. Compatible models: ALTO 800, ALTO K10.', 'MSGP-56110M67P81', '56110M67P81', '56110M67P81', 'abs-actuator', 20747, 'ABS Actuator', '{"Part Number":"56110M67P81","Part Type":"ABS Actuator","Listed Models":"ALTO 800, ALTO K10","Models Count":"2","Image Status":"Photo linked","Source URL":"https://www.marutisuzuki.com/genuine-parts/actuator-s-assy-abs/56110m67p81","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/actuator-s-assy-abs/media_1e66c3d124744392957624eb0fd416208067d1555.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_1e66c3d124744392957624eb0fd416208067d1555.jpg', '/images/parts/msgp/media_1e66c3d124744392957624eb0fd416208067d1555.jpg'),
    ('ABS ACTUATOR ASSEMBLY', 'abs-actuator-assembly-56110m71mb0', 'ABS ACTUATOR ASSEMBLY (ABS Actuator) — Part No: 56110M71MB0. Compatible models: A-STAR.', 'MSGP-56110M71MB0', '56110M71MB0', '56110M71MB0', 'abs-actuator', 31399, 'ABS Actuator', '{"Part Number":"56110M71MB0","Part Type":"ABS Actuator","Listed Models":"A-STAR","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/abs-actuator-assembly/56110m71mb0"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_1067b470e6f55cf92cd9fe32495258ac16a4faa72.jpg', '/images/parts/msgp/media_1e66c3d124744392957624eb0fd416208067d1555.jpg'),
    ('ABS ACTUATOR ASSEMBLY', 'abs-actuator-assembly-56110m74l84', 'ABS ACTUATOR ASSEMBLY (ABS Actuator) — Part No: 56110M74L84. Compatible models: DZIRE, ERTIGA, SWIFT.', 'MSGP-56110M74L84', '56110M74L84', '56110M74L84', 'abs-actuator', 20410, 'ABS Actuator', '{"Part Number":"56110M74L84","Part Type":"ABS Actuator","Listed Models":"DZIRE, ERTIGA, SWIFT","Models Count":"3","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/abs-actuator-assembly/56110m74l84"}'::jsonb, FALSE, 75, '/images/parts/msgp/media_107cd2e194275e83bbf33f10fe4dfb544387eea4d.jpg', '/images/parts/msgp/media_1e66c3d124744392957624eb0fd416208067d1555.jpg'),
    ('ACTUATOR S/ASSY_ ABS', 'actuator-s-assy-abs-56110m76m81', 'ACTUATOR S/ASSY_ ABS (ABS Actuator) — Part No: 56110M76M81. Compatible models: CELERIO.', 'MSGP-56110M76M81', '56110M76M81', '56110M76M81', 'abs-actuator', 20539, 'ABS Actuator', '{"Part Number":"56110M76M81","Part Type":"ABS Actuator","Listed Models":"CELERIO","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/actuator-s-assy-abs/56110m76m81","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/actuator-s-assy-abs/media_1067b470e6f55cf92cd9fe32495258ac16a4faa72.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1067b470e6f55cf92cd9fe32495258ac16a4faa72.jpg', '/images/parts/msgp/media_1e66c3d124744392957624eb0fd416208067d1555.jpg'),
    ('ABS ACTUATOR ASSEMBLY', 'abs-actuator-assembly-56110m79m81', 'ABS ACTUATOR ASSEMBLY (ABS Actuator) — Part No: 56110M79M81. Compatible models: CIAZ, DZIRE.', 'MSGP-56110M79M81', '56110M79M81', '56110M79M81', 'abs-actuator', 18433, 'ABS Actuator', '{"Part Number":"56110M79M81","Part Type":"ABS Actuator","Listed Models":"CIAZ, DZIRE","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/abs-actuator-assembly/56110m79m81"}'::jsonb, FALSE, 70, '/images/parts/msgp/media_1e66c3d124744392957624eb0fd416208067d1555.jpg', '/images/parts/msgp/media_1e66c3d124744392957624eb0fd416208067d1555.jpg'),
    ('ACTUATOR ASSYABS', 'actuator-assyabs-56130m54t01', 'ACTUATOR ASSYABS (ABS Actuator) — Part No: 56130M54T01. Compatible models: DZIRE, SWIFT.', 'MSGP-56130M54T01', '56130M54T01', '56130M54T01', 'abs-actuator', 13109, 'ABS Actuator', '{"Part Number":"56130M54T01","Part Type":"ABS Actuator","Listed Models":"DZIRE, SWIFT","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/actuator-assyabs/56130m54t01"}'::jsonb, FALSE, 70, '/images/parts/msgp/media_1067b470e6f55cf92cd9fe32495258ac16a4faa72.jpg', '/images/parts/msgp/media_1e66c3d124744392957624eb0fd416208067d1555.jpg'),
    ('ACTUATOR ASSEMBLY_ESP', 'actuator-assembly-esp-56130m55tb1', 'ACTUATOR ASSEMBLY_ESP (ABS Actuator) — Part No: 56130M55TB1. Compatible models: BALENO.', 'MSGP-56130M55TB1', '56130M55TB1', '56130M55TB1', 'abs-actuator', 24990, 'ABS Actuator', '{"Part Number":"56130M55TB1","Part Type":"ABS Actuator","Listed Models":"BALENO","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/actuator-assembly-esp/56130m55tb1"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_107cd2e194275e83bbf33f10fe4dfb544387eea4d.jpg', '/images/parts/msgp/media_1e66c3d124744392957624eb0fd416208067d1555.jpg'),
    ('ACTUATOR ASSY_ESP', 'actuator-assy-esp-56130m62sb1', 'ACTUATOR ASSY_ESP (ABS Actuator) — Part No: 56130M62SB1. Compatible models: S-PRESSO.', 'MSGP-56130M62SB1', '56130M62SB1', '56130M62SB1', 'abs-actuator', 24990, 'ABS Actuator', '{"Part Number":"56130M62SB1","Part Type":"ABS Actuator","Listed Models":"S-PRESSO","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/actuator-assy-esp/56130m62sb1"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_1e66c3d124744392957624eb0fd416208067d1555.jpg', '/images/parts/msgp/media_1e66c3d124744392957624eb0fd416208067d1555.jpg'),
    ('ACTUATOR ASSEMBLY_ESP', 'actuator-assembly-esp-56130m66ta0', 'ACTUATOR ASSEMBLY_ESP (ABS Actuator) — Part No: 56130M66TA0. Compatible models: BREZZA.', 'MSGP-56130M66TA0', '56130M66TA0', '56130M66TA0', 'abs-actuator', 25495, 'ABS Actuator', '{"Part Number":"56130M66TA0","Part Type":"ABS Actuator","Listed Models":"BREZZA","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/actuator-assembly-esp/56130m66ta0"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_1067b470e6f55cf92cd9fe32495258ac16a4faa72.jpg', '/images/parts/msgp/media_1e66c3d124744392957624eb0fd416208067d1555.jpg'),
    ('ACTUATOR ASSEMBLY_ESP', 'actuator-assembly-esp-56130m66tb0', 'ACTUATOR ASSEMBLY_ESP (ABS Actuator) — Part No: 56130M66TB0. Compatible models: BREZZA.', 'MSGP-56130M66TB0', '56130M66TB0', '56130M66TB0', 'abs-actuator', 19806, 'ABS Actuator', '{"Part Number":"56130M66TB0","Part Type":"ABS Actuator","Listed Models":"BREZZA","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/actuator-assembly-esp/56130m66tb0"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_107cd2e194275e83bbf33f10fe4dfb544387eea4d.jpg', '/images/parts/msgp/media_1e66c3d124744392957624eb0fd416208067d1555.jpg'),
    ('ABS ACTUATOR ASSEMBLY', 'abs-actuator-assembly-56130m69ra1', 'ABS ACTUATOR ASSEMBLY (ABS Actuator) — Part No: 56130M69RA1. Compatible models: WagonR.', 'MSGP-56130M69RA1', '56130M69RA1', '56130M69RA1', 'abs-actuator', 24500, 'ABS Actuator', '{"Part Number":"56130M69RA1","Part Type":"ABS Actuator","Listed Models":"WagonR","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/abs-actuator-assembly/56130m69ra1"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_1e66c3d124744392957624eb0fd416208067d1555.jpg', '/images/parts/msgp/media_1e66c3d124744392957624eb0fd416208067d1555.jpg'),
    ('MODULE ASSEMBLY_AIRBAG (BLACK/CHROME)', 'module-assembly-airbag-black-chrome-48150m55t10bjc', 'MODULE ASSEMBLY_AIRBAG (BLACK/CHROME) (Air Bag) — Part No: 48150M55T10-BJC. Compatible models: BALENO, BREZZA.', 'MSGP-48150M55T10-BJC', '48150M55T10-BJC', '48150M55T10-BJC', 'air-bag', 4987, 'Air Bag', '{"Part Number":"48150M55T10-BJC","Part Type":"Air Bag","Listed Models":"BALENO, BREZZA","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/module-assembly-airbag-black-chrome/48150m55t10-bjc"}'::jsonb, FALSE, 70, '/images/parts/msgp/media_1b3444176cdfef928ef47703f0124f5830e072e88.jpg', '/images/parts/airbag.jpg'),
    ('AIRBAG MODULE ASSEMBLY', 'airbag-module-assembly-48150m65m10gmn', 'AIRBAG MODULE ASSEMBLY (Air Bag) — Part No: 48150M65M10-GMN. Compatible models: ERTIGA.', 'MSGP-48150M65M10-GMN', '48150M65M10-GMN', '48150M65M10-GMN', 'air-bag', 6520, 'Air Bag', '{"Part Number":"48150M65M10-GMN","Part Type":"Air Bag","Listed Models":"ERTIGA","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/airbag-module-assembly/48150m65m10-gmn","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/airbag-module-assembly/media_1b3444176cdfef928ef47703f0124f5830e072e88.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1b3444176cdfef928ef47703f0124f5830e072e88.jpg', '/images/parts/airbag.jpg'),
    ('AIRBAG MODULE ASSEMBLY', 'airbag-module-assembly-48150m67p10bdb', 'AIRBAG MODULE ASSEMBLY (Air Bag) — Part No: 48150M67P10-BDB. Compatible models: ALTO 800, ALTO K10.', 'MSGP-48150M67P10-BDB', '48150M67P10-BDB', '48150M67P10-BDB', 'air-bag', 5112, 'Air Bag', '{"Part Number":"48150M67P10-BDB","Part Type":"Air Bag","Listed Models":"ALTO 800, ALTO K10","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/airbag-module-assembly/48150m67p10-bdb","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/airbag-module-assembly/media_1bd30045b958e72b9160bb9ca1ccd548ab2fa4e54.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_1bd30045b958e72b9160bb9ca1ccd548ab2fa4e54.jpg', '/images/parts/airbag.jpg'),
    ('AIRBAG MODULE ASSEMBLY (CHROME)', 'airbag-module-assembly-chrome-48150m68p10c48', 'AIRBAG MODULE ASSEMBLY (CHROME) (Air Bag) — Part No: 48150M68P10-C48. Compatible models: BALENO.', 'MSGP-48150M68P10-C48', '48150M68P10-C48', '48150M68P10-C48', 'air-bag', 4870, 'Air Bag', '{"Part Number":"48150M68P10-C48","Part Type":"Air Bag","Listed Models":"BALENO","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/airbag-module-assembly-chrome/48150m68p10-c48","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/airbag-module-assembly-chrome/media_1c5023287d82299afa722264370dde78177c87b6f.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1c5023287d82299afa722264370dde78177c87b6f.jpg', '/images/parts/airbag.jpg'),
    ('MODULE ASSYAIRBAG', 'module-assyairbag-48150m69r00c48', 'MODULE ASSYAIRBAG (Air Bag) — Part No: 48150M69R00-C48. Compatible models: ALTO K10, CELERIO, S-PRESSO, WagonR.', 'MSGP-48150M69R00-C48', '48150M69R00-C48', '48150M69R00-C48', 'air-bag', 3975, 'Air Bag', '{"Part Number":"48150M69R00-C48","Part Type":"Air Bag","Listed Models":"ALTO K10, CELERIO, S-PRESSO, WagonR","Models Count":"4","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/module-assyairbag/48150m69r00-c48","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/module-assyairbag/media_17d393e78277528be3e4f61dadf272e43ada8275c.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 95, '/images/parts/msgp/media_17d393e78277528be3e4f61dadf272e43ada8275c.jpg', '/images/parts/airbag.jpg'),
    ('MODULE ASSYAIRBAG', 'module-assyairbag-48150m69r20c48', 'MODULE ASSYAIRBAG (Air Bag) — Part No: 48150M69R20-C48. Compatible models: ALTO K10, CELERIO, S-PRESSO, WagonR.', 'MSGP-48150M69R20-C48', '48150M69R20-C48', '48150M69R20-C48', 'air-bag', 4400, 'Air Bag', '{"Part Number":"48150M69R20-C48","Part Type":"Air Bag","Listed Models":"ALTO K10, CELERIO, S-PRESSO, WagonR","Models Count":"4","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/module-assyairbag/48150m69r20-c48","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/module-assyairbag/media_140e1ffe8f248e942de5e2a0a837db048c189bbb5.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 95, '/images/parts/msgp/media_140e1ffe8f248e942de5e2a0a837db048c189bbb5.jpg', '/images/parts/airbag.jpg'),
    ('AIRBAG MODULE ASSEMBLY', 'airbag-module-assembly-48150m74l12c48', 'AIRBAG MODULE ASSEMBLY (Air Bag) — Part No: 48150M74L12-C48. Compatible models: DZIRE, SWIFT.', 'MSGP-48150M74L12-C48', '48150M74L12-C48', '48150M74L12-C48', 'air-bag', 9094, 'Air Bag', '{"Part Number":"48150M74L12-C48","Part Type":"Air Bag","Listed Models":"DZIRE, SWIFT","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/airbag-module-assembly/48150m74l12-c48","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/airbag-module-assembly/media_1fc4c50cc8098a29ebac09787f01b66db02905bf8.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_1fc4c50cc8098a29ebac09787f01b66db02905bf8.jpg', '/images/parts/airbag.jpg'),
    ('AIRBAG MODULE ASSEMBLY', 'airbag-module-assembly-48150m74l12gmn', 'AIRBAG MODULE ASSEMBLY (Air Bag) — Part No: 48150M74L12-GMN. Compatible models: ERTIGA.', 'MSGP-48150M74L12-GMN', '48150M74L12-GMN', '48150M74L12-GMN', 'air-bag', 7380, 'Air Bag', '{"Part Number":"48150M74L12-GMN","Part Type":"Air Bag","Listed Models":"ERTIGA","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/airbag-module-assembly/48150m74l12-gmn","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/airbag-module-assembly/media_147f88186f695f26db7575b24755b0d5c218982fe.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_147f88186f695f26db7575b24755b0d5c218982fe.jpg', '/images/parts/airbag.jpg'),
    ('AIRBAG MODULE ASSEMBLY', 'airbag-module-assembly-48150m79m11c48', 'AIRBAG MODULE ASSEMBLY (Air Bag) — Part No: 48150M79M11-C48. Compatible models: CIAZ.', 'MSGP-48150M79M11-C48', '48150M79M11-C48', '48150M79M11-C48', 'air-bag', 4090, 'Air Bag', '{"Part Number":"48150M79M11-C48","Part Type":"Air Bag","Listed Models":"CIAZ","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/airbag-module-assembly/48150m79m11-c48","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/airbag-module-assembly/media_1f1188f1d7a06e5e9ce6d0f7fd0109750045f4f0e.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1f1188f1d7a06e5e9ce6d0f7fd0109750045f4f0e.jpg', '/images/parts/airbag.jpg'),
    ('AIRBAG MODULE ASSEMBLY', 'airbag-module-assembly-48150m82p00c48', 'AIRBAG MODULE ASSEMBLY (Air Bag) — Part No: 48150M82P00-C48. Compatible models: BREZZA.', 'MSGP-48150M82P00-C48', '48150M82P00-C48', '48150M82P00-C48', 'air-bag', 4820, 'Air Bag', '{"Part Number":"48150M82P00-C48","Part Type":"Air Bag","Listed Models":"BREZZA","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/airbag-module-assembly/48150m82p00-c48","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/airbag-module-assembly/media_1f8280c8a7543ddfdfa735114753d3110a8e10db4.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1f8280c8a7543ddfdfa735114753d3110a8e10db4.jpg', '/images/parts/airbag.jpg'),
    ('AIRBAG MODULE ASSEMBLY', 'airbag-module-assembly-48150m82p10c48', 'AIRBAG MODULE ASSEMBLY (Air Bag) — Part No: 48150M82P10-C48. Compatible models: BREZZA.', 'MSGP-48150M82P10-C48', '48150M82P10-C48', '48150M82P10-C48', 'air-bag', 4800, 'Air Bag', '{"Part Number":"48150M82P10-C48","Part Type":"Air Bag","Listed Models":"BREZZA","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/airbag-module-assembly/48150m82p10-c48","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/airbag-module-assembly/media_12c7d8ec6c67d0c621854a57dd3741ccb6d5c9953.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_12c7d8ec6c67d0c621854a57dd3741ccb6d5c9953.jpg', '/images/parts/airbag.jpg'),
    ('AIR FILTER', 'air-filter-1378062m00', 'AIR FILTER (Air Filter) — Part No: 13780-62M00. Compatible models: S-CROSS.', 'MSGP-13780-62M00', '13780-62M00', '13780-62M00', 'air-filter', 980, 'Air Filter', '{"Part Number":"13780-62M00","Part Type":"Air Filter","Listed Models":"S-CROSS","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/air-filter/13780-62m00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/air-filter/media_17dde0aceaa20145a04c30b6076647b32960e0aad.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_17dde0aceaa20145a04c30b6076647b32960e0aad.jpg', '/images/parts/air-filter.jpg'),
    ('AIR FILTER', 'air-filter-13780m50r00', 'AIR FILTER (Air Filter) — Part No: 13780M50R00. Compatible models: BALENO, BREZZA, FRONX.', 'MSGP-13780M50R00', '13780M50R00', '13780M50R00', 'air-filter', 480, 'Air Filter', '{"Part Number":"13780M50R00","Part Type":"Air Filter","Listed Models":"BALENO, BREZZA, FRONX","Models Count":"3","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/air-filter/13780m50r00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/air-filter/media_190e045686a4d2c279c45827822220d667d65b315.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 90, '/images/parts/msgp/media_190e045686a4d2c279c45827822220d667d65b315.jpg', '/images/parts/air-filter.jpg'),
    ('ELEMENT_AIR CLEANER', 'element-air-cleaner-13780m53t50', 'ELEMENT_AIR CLEANER (Air Filter) — Part No: 13780M53T50. Compatible models: ALTO K10, S-PRESSO.', 'MSGP-13780M53T50', '13780M53T50', '13780M53T50', 'air-filter', 285, 'Air Filter', '{"Part Number":"13780M53T50","Part Type":"Air Filter","Listed Models":"ALTO K10, S-PRESSO","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/element-air-cleaner/13780m53t50","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/element-air-cleaner/media_1afa3927d474a96ce72f3a6c9737b70c8b5419410.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_1afa3927d474a96ce72f3a6c9737b70c8b5419410.jpg', '/images/parts/air-filter.jpg'),
    ('AIR FILTER', 'air-filter-13780m55k00', 'AIR FILTER (Air Filter) — Part No: 13780M55K00. Compatible models: SX4.', 'MSGP-13780M55K00', '13780M55K00', '13780M55K00', 'air-filter', 585, 'Air Filter', '{"Part Number":"13780M55K00","Part Type":"Air Filter","Listed Models":"SX4","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/air-filter/13780m55k00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/air-filter/media_1715db30b53fb26fef5c0478c20fa55f67cc497c1.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1715db30b53fb26fef5c0478c20fa55f67cc497c1.jpg', '/images/parts/air-filter.jpg'),
    ('AIR FILTER', 'air-filter-13780m55kd0', 'AIR FILTER (Air Filter) — Part No: 13780M55KD0. Compatible models: SX4.', 'MSGP-13780M55KD0', '13780M55KD0', '13780M55KD0', 'air-filter', 344, 'Air Filter', '{"Part Number":"13780M55KD0","Part Type":"Air Filter","Listed Models":"SX4","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/air-filter/13780m55kd0","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/air-filter/media_138ac471aa43baa2b2baa90099d4dc19c2ac5b133.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_138ac471aa43baa2b2baa90099d4dc19c2ac5b133.jpg', '/images/parts/air-filter.jpg'),
    ('AIR FILTER', 'air-filter-13780m55r50', 'AIR FILTER (Air Filter) — Part No: 13780M55R50. Compatible models: DZIRE, SWIFT.', 'MSGP-13780M55R50', '13780M55R50', '13780M55R50', 'air-filter', 299, 'Air Filter', '{"Part Number":"13780M55R50","Part Type":"Air Filter","Listed Models":"DZIRE, SWIFT","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/air-filter/13780m55r50","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/air-filter/media_1ec2ae90be5c8131ce4d6efcd0248ac45985576cc.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_1ec2ae90be5c8131ce4d6efcd0248ac45985576cc.jpg', '/images/parts/air-filter.jpg'),
    ('AIR FILTER', 'air-filter-13780m56ra0', 'AIR FILTER (Air Filter) — Part No: 13780M56RA0. Compatible models: ERTIGA.', 'MSGP-13780M56RA0', '13780M56RA0', '13780M56RA0', 'air-filter', 340, 'Air Filter', '{"Part Number":"13780M56RA0","Part Type":"Air Filter","Listed Models":"ERTIGA","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/air-filter/13780m56ra0","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/air-filter/media_1d3ce2602df0c40b4742757853d3eddb3c0013aad.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1d3ce2602df0c40b4742757853d3eddb3c0013aad.jpg', '/images/parts/air-filter.jpg'),
    ('AIR FILTER', 'air-filter-13780m62s00', 'AIR FILTER (Air Filter) — Part No: 13780M62S00. Compatible models: S-PRESSO.', 'MSGP-13780M62S00', '13780M62S00', '13780M62S00', 'air-filter', 285, 'Air Filter', '{"Part Number":"13780M62S00","Part Type":"Air Filter","Listed Models":"S-PRESSO","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/air-filter/13780m62s00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/air-filter/media_1e16f9f139503fbeb8a9b13fd2414f7205f11ff40.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1e16f9f139503fbeb8a9b13fd2414f7205f11ff40.jpg', '/images/parts/air-filter.jpg'),
    ('AIR FILTER', 'air-filter-13780m65l00', 'AIR FILTER (Air Filter) — Part No: 13780M65L00. Compatible models: ALTO K10, ZEN ESTILO.', 'MSGP-13780M65L00', '13780M65L00', '13780M65L00', 'air-filter', 310, 'Air Filter', '{"Part Number":"13780M65L00","Part Type":"Air Filter","Listed Models":"ALTO K10, ZEN ESTILO","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/air-filter/13780m65l00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/air-filter/media_138ac471aa43baa2b2baa90099d4dc19c2ac5b133.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_138ac471aa43baa2b2baa90099d4dc19c2ac5b133.jpg', '/images/parts/air-filter.jpg'),
    ('BOOSTER ASSY_BRAKE MASTER', 'booster-assy-brake-master-5130055k00', 'BOOSTER ASSY_BRAKE MASTER (Brake Booster Assembly) — Part No: 51300-55K00. Compatible models: SX4.', 'MSGP-51300-55K00', '51300-55K00', '51300-55K00', 'brake-booster-assembly', 18655, 'Brake Booster Assembly', '{"Part Number":"51300-55K00","Part Type":"Brake Booster Assembly","Listed Models":"SX4","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/booster-assy-brake-master/51300-55k00"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_1436e73d89e94bffe80fd2f1358bd82baed3a717a.jpg', '/images/parts/brake-booster.jpg'),
    ('BOOSTER ASSY_BRAKE MASTER', 'booster-assy-brake-master-5130063j00', 'BOOSTER ASSY_BRAKE MASTER (Brake Booster Assembly) — Part No: 51300-63J00. Compatible models: DZIRE, RITZ.', 'MSGP-51300-63J00', '51300-63J00', '51300-63J00', 'brake-booster-assembly', 17423, 'Brake Booster Assembly', '{"Part Number":"51300-63J00","Part Type":"Brake Booster Assembly","Listed Models":"DZIRE, RITZ","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/booster-assy-brake-master/51300-63j00"}'::jsonb, FALSE, 70, '/images/parts/brake-booster.jpg', '/images/parts/brake-booster.jpg'),
    ('BOOSTER ASSY_BRAKE MASTER', 'booster-assy-brake-master-5130075j20', 'BOOSTER ASSY_BRAKE MASTER (Brake Booster Assembly) — Part No: 51300-75J20. Compatible models: DZIRE, RITZ.', 'MSGP-51300-75J20', '51300-75J20', '51300-75J20', 'brake-booster-assembly', 16555, 'Brake Booster Assembly', '{"Part Number":"51300-75J20","Part Type":"Brake Booster Assembly","Listed Models":"DZIRE, RITZ","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/booster-assy-brake-master/51300-75j20"}'::jsonb, FALSE, 70, '/images/parts/msgp/media_1436e73d89e94bffe80fd2f1358bd82baed3a717a.jpg', '/images/parts/brake-booster.jpg'),
    ('BOOSTER ASSY_BRAKE MASTER', 'booster-assy-brake-master-5130080j00', 'BOOSTER ASSY_BRAKE MASTER (Brake Booster Assembly) — Part No: 51300-80J00. Compatible models: SX4.', 'MSGP-51300-80J00', '51300-80J00', '51300-80J00', 'brake-booster-assembly', 18550, 'Brake Booster Assembly', '{"Part Number":"51300-80J00","Part Type":"Brake Booster Assembly","Listed Models":"SX4","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/booster-assy-brake-master/51300-80j00"}'::jsonb, FALSE, 65, '/images/parts/brake-booster.jpg', '/images/parts/brake-booster.jpg'),
    ('BOOSTER ASSY_ BRAKE MASTER', 'booster-assy-brake-master-5130083k00', 'BOOSTER ASSY_ BRAKE MASTER (Brake Booster Assembly) — Part No: 51300-83K00. Compatible models: RITZ.', 'MSGP-51300-83K00', '51300-83K00', '51300-83K00', 'brake-booster-assembly', 15368, 'Brake Booster Assembly', '{"Part Number":"51300-83K00","Part Type":"Brake Booster Assembly","Listed Models":"RITZ","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/booster-assy-brake-master/51300-83k00"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_1436e73d89e94bffe80fd2f1358bd82baed3a717a.jpg', '/images/parts/brake-booster.jpg'),
    ('BOOSTER ASSY_ BRAKE MASTER', 'booster-assy-brake-master-51300m50r00', 'BOOSTER ASSY_ BRAKE MASTER (Brake Booster Assembly) — Part No: 51300M50R00. Compatible models: DZIRE, ERTIGA, XL6.', 'MSGP-51300M50R00', '51300M50R00', '51300M50R00', 'brake-booster-assembly', 3009, 'Brake Booster Assembly', '{"Part Number":"51300M50R00","Part Type":"Brake Booster Assembly","Listed Models":"DZIRE, ERTIGA, XL6","Models Count":"3","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/booster-assy-brake-master/51300m50r00"}'::jsonb, FALSE, 75, '/images/parts/brake-booster.jpg', '/images/parts/brake-booster.jpg'),
    ('BOOSTER ASSY_BRAKE MASTER', 'booster-assy-brake-master-51300m50r10', 'BOOSTER ASSY_BRAKE MASTER (Brake Booster Assembly) — Part No: 51300M50R10. Compatible models: BALENO, DZIRE, SWIFT.', 'MSGP-51300M50R10', '51300M50R10', '51300M50R10', 'brake-booster-assembly', 2950, 'Brake Booster Assembly', '{"Part Number":"51300M50R10","Part Type":"Brake Booster Assembly","Listed Models":"BALENO, DZIRE, SWIFT","Models Count":"3","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/booster-assy-brake-master/51300m50r10"}'::jsonb, FALSE, 75, '/images/parts/msgp/media_1436e73d89e94bffe80fd2f1358bd82baed3a717a.jpg', '/images/parts/brake-booster.jpg'),
    ('BOOSTER ASSY_ BRAKE MASTER', 'booster-assy-brake-master-51300m50re0', 'BOOSTER ASSY_ BRAKE MASTER (Brake Booster Assembly) — Part No: 51300M50RE0. Compatible models: BALENO, DZIRE, SWIFT.', 'MSGP-51300M50RE0', '51300M50RE0', '51300M50RE0', 'brake-booster-assembly', 2950, 'Brake Booster Assembly', '{"Part Number":"51300M50RE0","Part Type":"Brake Booster Assembly","Listed Models":"BALENO, DZIRE, SWIFT","Models Count":"3","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/booster-assy-brake-master/51300m50re0"}'::jsonb, FALSE, 75, '/images/parts/brake-booster.jpg', '/images/parts/brake-booster.jpg'),
    ('VACUUM BOOSTER ASSY', 'vacuum-booster-assy-51300m53m30', 'VACUUM BOOSTER ASSY (Brake Booster Assembly) — Part No: 51300M53M30. Compatible models: ALTO 800.', 'MSGP-51300M53M30', '51300M53M30', '51300M53M30', 'brake-booster-assembly', 2789, 'Brake Booster Assembly', '{"Part Number":"51300M53M30","Part Type":"Brake Booster Assembly","Listed Models":"ALTO 800","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/vacuum-booster-assy/51300m53m30"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_1436e73d89e94bffe80fd2f1358bd82baed3a717a.jpg', '/images/parts/brake-booster.jpg'),
    ('VACUUM BOOSTER ASSY', 'vacuum-booster-assy-51300m53m60', 'VACUUM BOOSTER ASSY (Brake Booster Assembly) — Part No: 51300M53M60. Compatible models: ALTO 800.', 'MSGP-51300M53M60', '51300M53M60', '51300M53M60', 'brake-booster-assembly', 2323, 'Brake Booster Assembly', '{"Part Number":"51300M53M60","Part Type":"Brake Booster Assembly","Listed Models":"ALTO 800","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/vacuum-booster-assy/51300m53m60"}'::jsonb, FALSE, 65, '/images/parts/brake-booster.jpg', '/images/parts/brake-booster.jpg'),
    ('BOOSTER ASSEMBLY_BRAKE MASTER', 'booster-assembly-brake-master-51300m55te0', 'BOOSTER ASSEMBLY_BRAKE MASTER (Brake Booster Assembly) — Part No: 51300M55TE0. Compatible models: BALENO.', 'MSGP-51300M55TE0', '51300M55TE0', '51300M55TE0', 'brake-booster-assembly', 5020, 'Brake Booster Assembly', '{"Part Number":"51300M55TE0","Part Type":"Brake Booster Assembly","Listed Models":"BALENO","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/booster-assembly-brake-master/51300m55te0"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_1436e73d89e94bffe80fd2f1358bd82baed3a717a.jpg', '/images/parts/brake-booster.jpg'),
    ('BOOSTER ASSEMBLY_BRAKE MASTER', 'booster-assembly-brake-master-51300m55tr0', 'BOOSTER ASSEMBLY_BRAKE MASTER (Brake Booster Assembly) — Part No: 51300M55TR0. Compatible models: BALENO, DZIRE, FRONX, SWIFT.', 'MSGP-51300M55TR0', '51300M55TR0', '51300M55TR0', 'brake-booster-assembly', 6319, 'Brake Booster Assembly', '{"Part Number":"51300M55TR0","Part Type":"Brake Booster Assembly","Listed Models":"BALENO, DZIRE, FRONX, SWIFT","Models Count":"4","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/booster-assembly-brake-master/51300m55tr0","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/booster-assembly-brake-master/media_1436e73d89e94bffe80fd2f1358bd82baed3a717a.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 95, '/images/parts/msgp/media_1436e73d89e94bffe80fd2f1358bd82baed3a717a.jpg', '/images/parts/brake-booster.jpg'),
    ('BOOSTER ASSY_ BRAKE MASTER', 'booster-assy-brake-master-51300m60mk0', 'BOOSTER ASSY_ BRAKE MASTER (Brake Booster Assembly) — Part No: 51300M60MK0. Compatible models: ERTIGA.', 'MSGP-51300M60MK0', '51300M60MK0', '51300M60MK0', 'brake-booster-assembly', 2897, 'Brake Booster Assembly', '{"Part Number":"51300M60MK0","Part Type":"Brake Booster Assembly","Listed Models":"ERTIGA","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/booster-assy-brake-master/51300m60mk0"}'::jsonb, FALSE, 65, '/images/parts/brake-booster.jpg', '/images/parts/brake-booster.jpg'),
    ('BOOSTER ASSY_ BRAKE MASTER', 'booster-assy-brake-master-51300m62s00', 'BOOSTER ASSY_ BRAKE MASTER (Brake Booster Assembly) — Part No: 51300M62S00. Compatible models: S-PRESSO.', 'MSGP-51300M62S00', '51300M62S00', '51300M62S00', 'brake-booster-assembly', 2134, 'Brake Booster Assembly', '{"Part Number":"51300M62S00","Part Type":"Brake Booster Assembly","Listed Models":"S-PRESSO","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/booster-assy-brake-master/51300m62s00"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_1436e73d89e94bffe80fd2f1358bd82baed3a717a.jpg', '/images/parts/brake-booster.jpg'),
    ('BOOSTER ASSEMBLY_BRAKE MASTER', 'booster-assembly-brake-master-51300m62s20', 'BOOSTER ASSEMBLY_BRAKE MASTER (Brake Booster Assembly) — Part No: 51300M62S20. Compatible models: S-PRESSO.', 'MSGP-51300M62S20', '51300M62S20', '51300M62S20', 'brake-booster-assembly', 2213, 'Brake Booster Assembly', '{"Part Number":"51300M62S20","Part Type":"Brake Booster Assembly","Listed Models":"S-PRESSO","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/booster-assembly-brake-master/51300m62s20"}'::jsonb, FALSE, 65, '/images/parts/brake-booster.jpg', '/images/parts/brake-booster.jpg'),
    ('CALIPER ASSY_ FRONT BRAKE RH', 'caliper-assy-front-brake-rh-55101m50s00', 'CALIPER ASSY_ FRONT BRAKE RH (Brake Caliper) — Part No: 55101M50S00. Compatible models: BALENO, DZIRE, FRONX, SWIFT.', 'MSGP-55101M50S00', '55101M50S00', '55101M50S00', 'brake-caliper', 3510, 'Brake Caliper', '{"Part Number":"55101M50S00","Part Type":"Brake Caliper","Listed Models":"BALENO, DZIRE, FRONX, SWIFT","Models Count":"4","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/caliper-assy-front-brake-rh/55101m50s00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/caliper-assy-front-brake-rh/media_13c2823f86441e343c43b945082a1a0265240d375.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 95, '/images/parts/msgp/media_13c2823f86441e343c43b945082a1a0265240d375.jpg', '/images/parts/brake-caliper.jpg'),
    ('FRONT BRAKE CALIPER ASSY-RIGHT', 'front-brake-caliper-assy-right-55101m60m00', 'FRONT BRAKE CALIPER ASSY-RIGHT (Brake Caliper) — Part No: 55101M60M00. Compatible models: ERTIGA.', 'MSGP-55101M60M00', '55101M60M00', '55101M60M00', 'brake-caliper', 6218, 'Brake Caliper', '{"Part Number":"55101M60M00","Part Type":"Brake Caliper","Listed Models":"ERTIGA","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/front-brake-caliper-assy-right/55101m60m00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/front-brake-caliper-assy-right/media_19f609cf9fea456f0c9b26a3a7dca938115fdce14.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_19f609cf9fea456f0c9b26a3a7dca938115fdce14.jpg', '/images/parts/brake-caliper.jpg'),
    ('CALIPER ASSY_FRONT BRAKE_R', 'caliper-assy-front-brake-r-55101m62s20', 'CALIPER ASSY_FRONT BRAKE_R (Brake Caliper) — Part No: 55101M62S20. Compatible models: ALTO K10, S-PRESSO.', 'MSGP-55101M62S20', '55101M62S20', '55101M62S20', 'brake-caliper', 2600, 'Brake Caliper', '{"Part Number":"55101M62S20","Part Type":"Brake Caliper","Listed Models":"ALTO K10, S-PRESSO","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/caliper-assy-front-brake-r/55101m62s20"}'::jsonb, FALSE, 70, '/images/parts/msgp/media_13c2823f86441e343c43b945082a1a0265240d375.jpg', '/images/parts/brake-caliper.jpg'),
    ('FRONT BRAKE CALIPER ASSY-RIGHT', 'front-brake-caliper-assy-right-55101m65m00', 'FRONT BRAKE CALIPER ASSY-RIGHT (Brake Caliper) — Part No: 55101M65M00. Compatible models: BREZZA, S-CROSS.', 'MSGP-55101M65M00', '55101M65M00', '55101M65M00', 'brake-caliper', 4407, 'Brake Caliper', '{"Part Number":"55101M65M00","Part Type":"Brake Caliper","Listed Models":"BREZZA, S-CROSS","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/front-brake-caliper-assy-right/55101m65m00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/front-brake-caliper-assy-right/media_1e9be8419927f1439696c80bd298b556839a9b098.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_1e9be8419927f1439696c80bd298b556839a9b098.jpg', '/images/parts/brake-caliper.jpg'),
    ('FRONT BRAKE CALIPER ASSY-RIGHT', 'front-brake-caliper-assy-right-55101m66r00', 'FRONT BRAKE CALIPER ASSY-RIGHT (Brake Caliper) — Part No: 55101M66R00. Compatible models: IGNIS.', 'MSGP-55101M66R00', '55101M66R00', '55101M66R00', 'brake-caliper', 3526, 'Brake Caliper', '{"Part Number":"55101M66R00","Part Type":"Brake Caliper","Listed Models":"IGNIS","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/front-brake-caliper-assy-right/55101m66r00"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_19f609cf9fea456f0c9b26a3a7dca938115fdce14.jpg', '/images/parts/brake-caliper.jpg'),
    ('FRONT BRAKE CALIPER ASSY-RIGHT', 'front-brake-caliper-assy-right-55101m67p00', 'FRONT BRAKE CALIPER ASSY-RIGHT (Brake Caliper) — Part No: 55101M67P00. Compatible models: ALTO K10.', 'MSGP-55101M67P00', '55101M67P00', '55101M67P00', 'brake-caliper', 2724, 'Brake Caliper', '{"Part Number":"55101M67P00","Part Type":"Brake Caliper","Listed Models":"ALTO K10","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/front-brake-caliper-assy-right/55101m67p00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/front-brake-caliper-assy-right/media_1262767e171dbec642389fd13155740e8606c0efe.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1262767e171dbec642389fd13155740e8606c0efe.jpg', '/images/parts/brake-caliper.jpg'),
    ('FRONT BRAKE CALIPER ASSY-RIGHT', 'front-brake-caliper-assy-right-55101m68k10', 'FRONT BRAKE CALIPER ASSY-RIGHT (Brake Caliper) — Part No: 55101M68K10. Compatible models: A-STAR.', 'MSGP-55101M68K10', '55101M68K10', '55101M68K10', 'brake-caliper', 2853, 'Brake Caliper', '{"Part Number":"55101M68K10","Part Type":"Brake Caliper","Listed Models":"A-STAR","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/front-brake-caliper-assy-right/55101m68k10","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/front-brake-caliper-assy-right/media_158a5362dacf4e84c392df59450d2725fd26128cd.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_158a5362dacf4e84c392df59450d2725fd26128cd.jpg', '/images/parts/brake-caliper.jpg'),
    ('FRONT BRAKE CALIPER ASSY-RIGHT', 'front-brake-caliper-assy-right-55101m68p00', 'FRONT BRAKE CALIPER ASSY-RIGHT (Brake Caliper) — Part No: 55101M68P00. Compatible models: BALENO.', 'MSGP-55101M68P00', '55101M68P00', '55101M68P00', 'brake-caliper', 3512, 'Brake Caliper', '{"Part Number":"55101M68P00","Part Type":"Brake Caliper","Listed Models":"BALENO","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/front-brake-caliper-assy-right/55101m68p00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/front-brake-caliper-assy-right/media_146febd7173f3078b381cc4dab0462e735cad99d4.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_146febd7173f3078b381cc4dab0462e735cad99d4.jpg', '/images/parts/brake-caliper.jpg'),
    ('CALIPER ASSY_FRONT BRAKE_R', 'caliper-assy-front-brake-r-55101m69r00', 'CALIPER ASSY_FRONT BRAKE_R (Brake Caliper) — Part No: 55101M69R00. Compatible models: WagonR.', 'MSGP-55101M69R00', '55101M69R00', '55101M69R00', 'brake-caliper', 3165, 'Brake Caliper', '{"Part Number":"55101M69R00","Part Type":"Brake Caliper","Listed Models":"WagonR","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/caliper-assy-front-brake-r/55101m69r00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/caliper-assy-front-brake-r/media_1fe2a0762e21d403c598643c3ea7323a9dd88596e.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1fe2a0762e21d403c598643c3ea7323a9dd88596e.jpg', '/images/parts/brake-caliper.jpg'),
    ('FRONT BRAKE CALIPER ASSY-RIGHT', 'front-brake-caliper-assy-right-55101m75j30', 'FRONT BRAKE CALIPER ASSY-RIGHT (Brake Caliper) — Part No: 55101M75J30. Compatible models: DZIRE, RITZ, SWIFT.', 'MSGP-55101M75J30', '55101M75J30', '55101M75J30', 'brake-caliper', 3550, 'Brake Caliper', '{"Part Number":"55101M75J30","Part Type":"Brake Caliper","Listed Models":"DZIRE, RITZ, SWIFT","Models Count":"3","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/front-brake-caliper-assy-right/55101m75j30","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/front-brake-caliper-assy-right/media_12bf72acf9ca8d0ac8d2eb5811a0c9c68a934cc85.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 90, '/images/parts/msgp/media_12bf72acf9ca8d0ac8d2eb5811a0c9c68a934cc85.jpg', '/images/parts/brake-caliper.jpg'),
    ('FRONT BRAKE CALIPER ASSY-RIGHT', 'front-brake-caliper-assy-right-55101m75j43', 'FRONT BRAKE CALIPER ASSY-RIGHT (Brake Caliper) — Part No: 55101M75J43. Compatible models: CIAZ.', 'MSGP-55101M75J43', '55101M75J43', '55101M75J43', 'brake-caliper', 3005, 'Brake Caliper', '{"Part Number":"55101M75J43","Part Type":"Brake Caliper","Listed Models":"CIAZ","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/front-brake-caliper-assy-right/55101m75j43","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/front-brake-caliper-assy-right/media_1adce05143529eddea6a15d37ba702f8a19922e15.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1adce05143529eddea6a15d37ba702f8a19922e15.jpg', '/images/parts/brake-caliper.jpg'),
    ('CALIPER ASSY_FRONT BRAKE_R', 'caliper-assy-front-brake-r-55101m77p01', 'CALIPER ASSY_FRONT BRAKE_R (Brake Caliper) — Part No: 55101M77P01. Compatible models: SUPER CARRY.', 'MSGP-55101M77P01', '55101M77P01', '55101M77P01', 'brake-caliper', 2162, 'Brake Caliper', '{"Part Number":"55101M77P01","Part Type":"Brake Caliper","Listed Models":"SUPER CARRY","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/caliper-assy-front-brake-r/55101m77p01"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_1e9be8419927f1439696c80bd298b556839a9b098.jpg', '/images/parts/brake-caliper.jpg'),
    ('FRONT BRAKE CALIPER ASSY-RIGHT', 'front-brake-caliper-assy-right-55101m78l00', 'FRONT BRAKE CALIPER ASSY-RIGHT (Brake Caliper) — Part No: 55101M78L00. Compatible models: EECO.', 'MSGP-55101M78L00', '55101M78L00', '55101M78L00', 'brake-caliper', 2239, 'Brake Caliper', '{"Part Number":"55101M78L00","Part Type":"Brake Caliper","Listed Models":"EECO","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/front-brake-caliper-assy-right/55101m78l00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/front-brake-caliper-assy-right/media_114ad42a7c3c3a5b986552a120cfb716458a2b628.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_114ad42a7c3c3a5b986552a120cfb716458a2b628.jpg', '/images/parts/brake-caliper.jpg'),
    ('BRAKE STRUT ASSEMBLY (LEFT)', 'brake-strut-assembly-left-53702m74l00', 'BRAKE STRUT ASSEMBLY (LEFT) (Brake Caliper Grease) — Part No: 53702M74L00. Compatible models: CIAZ, DZIRE, SWIFT.', 'MSGP-53702M74L00', '53702M74L00', '53702M74L00', 'brake-caliper-grease', 350, 'Brake Caliper Grease', '{"Part Number":"53702M74L00","Part Type":"Brake Caliper Grease","Listed Models":"CIAZ, DZIRE, SWIFT","Models Count":"3","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/brake-strut-assembly-left/53702m74l00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/brake-strut-assembly-left/media_16915a31b5e2add4833e8c96bd2357d99500581a6.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 90, '/images/parts/msgp/media_16915a31b5e2add4833e8c96bd2357d99500581a6.jpg', '/images/parts/msgp/media_16a369c25f4687bb5b1668e9cd8a890d2c6347434.jpg'),
    ('BRAKE CALIPER GREASE', 'brake-caliper-grease-99000m25020', 'BRAKE CALIPER GREASE (Brake Caliper Grease) — Part No: 99000M25020. Compatible models: A-STAR, ALTO 800, ALTO K10, BALENO, BREZZA, CELERIO, CIAZ, DZIRE, FRONX, JIMNY, S-CROSS, S-PRESSO, SUPER CARRY, SWIFT, SX4, VICTORIS, WagonR, XL6.', 'MSGP-99000M25020', '99000M25020', '99000M25020', 'brake-caliper-grease', 39, 'Brake Caliper Grease', '{"Part Number":"99000M25020","Part Type":"Brake Caliper Grease","Listed Models":"A-STAR, ALTO 800, ALTO K10, BALENO, BREZZA, CELERIO, CIAZ, DZIRE, FRONX, JIMNY, S-CROSS, S-PRESSO, SUPER CARRY, SWIFT, SX4, VICTORIS, WagonR, XL6","Models Count":"18","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/brake-caliper-grease/99000m25020","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/brake-caliper-grease/media_16a369c25f4687bb5b1668e9cd8a890d2c6347434.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 100, '/images/parts/msgp/media_16a369c25f4687bb5b1668e9cd8a890d2c6347434.jpg', '/images/parts/msgp/media_16a369c25f4687bb5b1668e9cd8a890d2c6347434.jpg'),
    ('DRUM_ BRAKE - NON ABS', 'drum-brake-non-abs-43511a79g01', 'DRUM_ BRAKE - NON ABS (Brake Drum) — Part No: 43511A79G01. Compatible models: A-STAR.', 'MSGP-43511A79G01', '43511A79G01', '43511A79G01', 'brake-drum', 1243, 'Brake Drum', '{"Part Number":"43511A79G01","Part Type":"Brake Drum","Listed Models":"A-STAR","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/drum-brake-non-abs/43511a79g01"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_10278c39643945c8c72d476f184075e44ab8399f1.jpg', '/images/parts/brake-drum.jpg'),
    ('BRAKE DRUM', 'brake-drum-43511m55k10', 'BRAKE DRUM (Brake Drum) — Part No: 43511M55K10. Compatible models: BREZZA, ERTIGA, S-CROSS, SX4.', 'MSGP-43511M55K10', '43511M55K10', '43511M55K10', 'brake-drum', 2055, 'Brake Drum', '{"Part Number":"43511M55K10","Part Type":"Brake Drum","Listed Models":"BREZZA, ERTIGA, S-CROSS, SX4","Models Count":"4","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/brake-drum/43511m55k10","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/brake-drum/media_10278c39643945c8c72d476f184075e44ab8399f1.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 95, '/images/parts/msgp/media_10278c39643945c8c72d476f184075e44ab8399f1.jpg', '/images/parts/brake-drum.jpg'),
    ('DRUMBRAKE REAR', 'drumbrake-rear-43511m68p00', 'DRUMBRAKE REAR (Brake Drum) — Part No: 43511M68P00. Compatible models: BALENO, CELERIO, DZIRE, IGNIS, SWIFT, WagonR.', 'MSGP-43511M68P00', '43511M68P00', '43511M68P00', 'brake-drum', 1330, 'Brake Drum', '{"Part Number":"43511M68P00","Part Type":"Brake Drum","Listed Models":"BALENO, CELERIO, DZIRE, IGNIS, SWIFT, WagonR","Models Count":"6","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/drumbrake-rear/43511m68p00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/drumbrake-rear/media_181233596c9636fec2241108d689f9c995957a1d4.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 100, '/images/parts/msgp/media_181233596c9636fec2241108d689f9c995957a1d4.jpg', '/images/parts/brake-drum.jpg'),
    ('DRUM_BRAKE REAR', 'drum-brake-rear-43511m68p70', 'DRUM_BRAKE REAR (Brake Drum) — Part No: 43511M68P70. Compatible models: DZIRE, SWIFT.', 'MSGP-43511M68P70', '43511M68P70', '43511M68P70', 'brake-drum', 1590, 'Brake Drum', '{"Part Number":"43511M68P70","Part Type":"Brake Drum","Listed Models":"DZIRE, SWIFT","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/drum-brake-rear/43511m68p70","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/drum-brake-rear/media_1e26188f31b838baac5bcd92e41297385a8171139.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_1e26188f31b838baac5bcd92e41297385a8171139.jpg', '/images/parts/brake-drum.jpg'),
    ('DRUM_REAR BRAKE', 'drum-rear-brake-43511m72r00', 'DRUM_REAR BRAKE (Brake Drum) — Part No: 43511M72R00. Compatible models: ERTIGA, XL6.', 'MSGP-43511M72R00', '43511M72R00', '43511M72R00', 'brake-drum', 1630, 'Brake Drum', '{"Part Number":"43511M72R00","Part Type":"Brake Drum","Listed Models":"ERTIGA, XL6","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/drum-rear-brake/43511m72r00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/drum-rear-brake/media_15ee1a9db8283c617fdb18a1b2b46a9305a6486de.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_15ee1a9db8283c617fdb18a1b2b46a9305a6486de.jpg', '/images/parts/brake-drum.jpg'),
    ('BRAKE DRUM', 'brake-drum-43511m75j10', 'BRAKE DRUM (Brake Drum) — Part No: 43511M75J10. Compatible models: DZIRE, RITZ.', 'MSGP-43511M75J10', '43511M75J10', '43511M75J10', 'brake-drum', 1793, 'Brake Drum', '{"Part Number":"43511M75J10","Part Type":"Brake Drum","Listed Models":"DZIRE, RITZ","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/brake-drum/43511m75j10","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/brake-drum/media_14a49114d8d0f6446d75e04c2dcc360e1f9569ea7.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_14a49114d8d0f6446d75e04c2dcc360e1f9569ea7.jpg', '/images/parts/brake-drum.jpg'),
    ('BRAKE DRUM', 'brake-drum-43511m75j20', 'BRAKE DRUM (Brake Drum) — Part No: 43511M75J20. Compatible models: DZIRE, RITZ.', 'MSGP-43511M75J20', '43511M75J20', '43511M75J20', 'brake-drum', 1793, 'Brake Drum', '{"Part Number":"43511M75J20","Part Type":"Brake Drum","Listed Models":"DZIRE, RITZ","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/brake-drum/43511m75j20","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/brake-drum/media_10f1b8e7e3f1be1fe48f6b99ef3b26b081275285a.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_10f1b8e7e3f1be1fe48f6b99ef3b26b081275285a.jpg', '/images/parts/brake-drum.jpg'),
    ('BRAKE DRUM', 'brake-drum-43511m75j30', 'BRAKE DRUM (Brake Drum) — Part No: 43511M75J30. Compatible models: DZIRE, RITZ.', 'MSGP-43511M75J30', '43511M75J30', '43511M75J30', 'brake-drum', 1950, 'Brake Drum', '{"Part Number":"43511M75J30","Part Type":"Brake Drum","Listed Models":"DZIRE, RITZ","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/brake-drum/43511m75j30","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/brake-drum/media_1aedc4ea1674bba8427a2bf0c8a7e8b56423194f8.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_1aedc4ea1674bba8427a2bf0c8a7e8b56423194f8.jpg', '/images/parts/brake-drum.jpg'),
    ('DRUM_BRAKE REAR', 'drum-brake-rear-43511m76m10', 'DRUM_BRAKE REAR (Brake Drum) — Part No: 43511M76M10. Compatible models: CELERIO.', 'MSGP-43511M76M10', '43511M76M10', '43511M76M10', 'brake-drum', 1166, 'Brake Drum', '{"Part Number":"43511M76M10","Part Type":"Brake Drum","Listed Models":"CELERIO","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/drum-brake-rear/43511m76m10","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/drum-brake-rear/media_1b917531457b644dd399bc8528b6a8968f5ff7f28.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1b917531457b644dd399bc8528b6a8968f5ff7f28.jpg', '/images/parts/brake-drum.jpg'),
    ('DRUM_ BRAKE REAR', 'drum-brake-rear-43511m77p00', 'DRUM_ BRAKE REAR (Brake Drum) — Part No: 43511M77P00. Compatible models: SUPER CARRY.', 'MSGP-43511M77P00', '43511M77P00', '43511M77P00', 'brake-drum', 1015, 'Brake Drum', '{"Part Number":"43511M77P00","Part Type":"Brake Drum","Listed Models":"SUPER CARRY","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/drum-brake-rear/43511m77p00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/drum-brake-rear/media_124e6b65f9bcdc37461cf167b829abe30125f84d3.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_124e6b65f9bcdc37461cf167b829abe30125f84d3.jpg', '/images/parts/brake-drum.jpg'),
    ('BRAKE MASTER CYLINDER ASSEMBLY', 'brake-master-cylinder-assembly-51000m50r12', 'BRAKE MASTER CYLINDER ASSEMBLY (Brake Master Cylinder) — Part No: 51000M50R12. Compatible models: DZIRE, SWIFT.', 'MSGP-51000M50R12', '51000M50R12', '51000M50R12', 'brake-master-cylinder', 5040, 'Brake Master Cylinder', '{"Part Number":"51000M50R12","Part Type":"Brake Master Cylinder","Listed Models":"DZIRE, SWIFT","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/brake-master-cylinder-assembly/51000m50r12","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/brake-master-cylinder-assembly/media_1b014d785be36a9e242a3e39fc91bf5ac916c0599.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_1b014d785be36a9e242a3e39fc91bf5ac916c0599.jpg', '/images/parts/msgp/media_1b014d785be36a9e242a3e39fc91bf5ac916c0599.jpg'),
    ('BRAKE MASTER CYLINDER ASSEMBLY', 'brake-master-cylinder-assembly-51000m50r91', 'BRAKE MASTER CYLINDER ASSEMBLY (Brake Master Cylinder) — Part No: 51000M50R91. Compatible models: DZIRE, SWIFT.', 'MSGP-51000M50R91', '51000M50R91', '51000M50R91', 'brake-master-cylinder', 5650, 'Brake Master Cylinder', '{"Part Number":"51000M50R91","Part Type":"Brake Master Cylinder","Listed Models":"DZIRE, SWIFT","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/brake-master-cylinder-assembly/51000m50r91","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/brake-master-cylinder-assembly/media_1fb91d362dde5aeb705906949c5ffd8da6bcd6619.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_1fb91d362dde5aeb705906949c5ffd8da6bcd6619.jpg', '/images/parts/msgp/media_1b014d785be36a9e242a3e39fc91bf5ac916c0599.jpg'),
    ('CYLINDER ASSY_BRAKE MASTER', 'cylinder-assy-brake-master-51000m50re1', 'CYLINDER ASSY_BRAKE MASTER (Brake Master Cylinder) — Part No: 51000M50RE1. Compatible models: DZIRE, SWIFT.', 'MSGP-51000M50RE1', '51000M50RE1', '51000M50RE1', 'brake-master-cylinder', 6110, 'Brake Master Cylinder', '{"Part Number":"51000M50RE1","Part Type":"Brake Master Cylinder","Listed Models":"DZIRE, SWIFT","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/cylinder-assy-brake-master/51000m50re1","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/cylinder-assy-brake-master/media_142edd4cf52b47a7eb6c3816c87f0024f81bf71ed.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_142edd4cf52b47a7eb6c3816c87f0024f81bf71ed.jpg', '/images/parts/msgp/media_1b014d785be36a9e242a3e39fc91bf5ac916c0599.jpg'),
    ('CYLINDER ASSY_BRAKE MASTER', 'cylinder-assy-brake-master-51000m50rp0', 'CYLINDER ASSY_BRAKE MASTER (Brake Master Cylinder) — Part No: 51000M50RP0. Compatible models: DZIRE, SWIFT.', 'MSGP-51000M50RP0', '51000M50RP0', '51000M50RP0', 'brake-master-cylinder', 10325, 'Brake Master Cylinder', '{"Part Number":"51000M50RP0","Part Type":"Brake Master Cylinder","Listed Models":"DZIRE, SWIFT","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/cylinder-assy-brake-master/51000m50rp0"}'::jsonb, FALSE, 70, '/images/parts/msgp/media_1b014d785be36a9e242a3e39fc91bf5ac916c0599.jpg', '/images/parts/msgp/media_1b014d785be36a9e242a3e39fc91bf5ac916c0599.jpg'),
    ('BRAKE MASTER CYLINDER ASSEMBLY', 'brake-master-cylinder-assembly-51000m53m30', 'BRAKE MASTER CYLINDER ASSEMBLY (Brake Master Cylinder) — Part No: 51000M53M30. Compatible models: ALTO 800.', 'MSGP-51000M53M30', '51000M53M30', '51000M53M30', 'brake-master-cylinder', 4290, 'Brake Master Cylinder', '{"Part Number":"51000M53M30","Part Type":"Brake Master Cylinder","Listed Models":"ALTO 800","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/brake-master-cylinder-assembly/51000m53m30","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/brake-master-cylinder-assembly/media_16f66aa35b2cb7382c3b81604390204b932909560.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_16f66aa35b2cb7382c3b81604390204b932909560.jpg', '/images/parts/msgp/media_1b014d785be36a9e242a3e39fc91bf5ac916c0599.jpg'),
    ('BRAKE MASTER CYLINDER ASSEMBLY', 'brake-master-cylinder-assembly-51000m53m60', 'BRAKE MASTER CYLINDER ASSEMBLY (Brake Master Cylinder) — Part No: 51000M53M60. Compatible models: ALTO 800.', 'MSGP-51000M53M60', '51000M53M60', '51000M53M60', 'brake-master-cylinder', 4858, 'Brake Master Cylinder', '{"Part Number":"51000M53M60","Part Type":"Brake Master Cylinder","Listed Models":"ALTO 800","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/brake-master-cylinder-assembly/51000m53m60","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/brake-master-cylinder-assembly/media_1c664ebb1105bfa09c2cc9b076c603dfef5fb987a.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1c664ebb1105bfa09c2cc9b076c603dfef5fb987a.jpg', '/images/parts/msgp/media_1b014d785be36a9e242a3e39fc91bf5ac916c0599.jpg'),
    ('CYLINDER ASSEMBLY_BRAKE MASTER', 'cylinder-assembly-brake-master-51000m55t00', 'CYLINDER ASSEMBLY_BRAKE MASTER (Brake Master Cylinder) — Part No: 51000M55T00. Compatible models: BALENO.', 'MSGP-51000M55T00', '51000M55T00', '51000M55T00', 'brake-master-cylinder', 4831, 'Brake Master Cylinder', '{"Part Number":"51000M55T00","Part Type":"Brake Master Cylinder","Listed Models":"BALENO","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/cylinder-assembly-brake-master/51000m55t00"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_1fb91d362dde5aeb705906949c5ffd8da6bcd6619.jpg', '/images/parts/msgp/media_1b014d785be36a9e242a3e39fc91bf5ac916c0599.jpg'),
    ('CYLINDER ASSEMBLY_BRAKE MASTER', 'cylinder-assembly-brake-master-51000m55tl0', 'CYLINDER ASSEMBLY_BRAKE MASTER (Brake Master Cylinder) — Part No: 51000M55TL0. Compatible models: BALENO, DZIRE, FRONX, SWIFT.', 'MSGP-51000M55TL0', '51000M55TL0', '51000M55TL0', 'brake-master-cylinder', 5458, 'Brake Master Cylinder', '{"Part Number":"51000M55TL0","Part Type":"Brake Master Cylinder","Listed Models":"BALENO, DZIRE, FRONX, SWIFT","Models Count":"4","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/cylinder-assembly-brake-master/51000m55tl0","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/cylinder-assembly-brake-master/media_1cf322c73c5bcb593a52dc01acf29c8d33e81e578.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 95, '/images/parts/msgp/media_1cf322c73c5bcb593a52dc01acf29c8d33e81e578.jpg', '/images/parts/msgp/media_1b014d785be36a9e242a3e39fc91bf5ac916c0599.jpg'),
    ('CYLINDER ASSEMBLY_BRAKE MASTER', 'cylinder-assembly-brake-master-51000m55tr0', 'CYLINDER ASSEMBLY_BRAKE MASTER (Brake Master Cylinder) — Part No: 51000M55TR0. Compatible models: BALENO, DZIRE, FRONX, SWIFT.', 'MSGP-51000M55TR0', '51000M55TR0', '51000M55TR0', 'brake-master-cylinder', 5595, 'Brake Master Cylinder', '{"Part Number":"51000M55TR0","Part Type":"Brake Master Cylinder","Listed Models":"BALENO, DZIRE, FRONX, SWIFT","Models Count":"4","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/cylinder-assembly-brake-master/51000m55tr0","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/cylinder-assembly-brake-master/media_16e44c46eecbf0cd9500ca9fc07cb7074590755a9.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 95, '/images/parts/msgp/media_16e44c46eecbf0cd9500ca9fc07cb7074590755a9.jpg', '/images/parts/msgp/media_1b014d785be36a9e242a3e39fc91bf5ac916c0599.jpg'),
    ('CYLINDER ASSY,BRAKE MASTER', 'cylinder-assy-brake-master-51000m58q00', 'CYLINDER ASSY,BRAKE MASTER (Brake Master Cylinder) — Part No: 51000M58Q00. Compatible models: BREZZA.', 'MSGP-51000M58Q00', '51000M58Q00', '51000M58Q00', 'brake-master-cylinder', 5699, 'Brake Master Cylinder', '{"Part Number":"51000M58Q00","Part Type":"Brake Master Cylinder","Listed Models":"BREZZA","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/cylinder-assy-brake-master/51000m58q00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/cylinder-assy-brake-master/media_1cb7449d8c9c6874aa9de142e9d263b47635655e0.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1cb7449d8c9c6874aa9de142e9d263b47635655e0.jpg', '/images/parts/msgp/media_1b014d785be36a9e242a3e39fc91bf5ac916c0599.jpg'),
    ('BRAKE MASTER CYLINDER ASSEMBLY', 'brake-master-cylinder-assembly-51000m60m20', 'BRAKE MASTER CYLINDER ASSEMBLY (Brake Master Cylinder) — Part No: 51000M60M20. Compatible models: ERTIGA.', 'MSGP-51000M60M20', '51000M60M20', '51000M60M20', 'brake-master-cylinder', 5946, 'Brake Master Cylinder', '{"Part Number":"51000M60M20","Part Type":"Brake Master Cylinder","Listed Models":"ERTIGA","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/brake-master-cylinder-assembly/51000m60m20","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/brake-master-cylinder-assembly/media_122fd9a73d5f9d9a111d004f65a56116497b7939e.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_122fd9a73d5f9d9a111d004f65a56116497b7939e.jpg', '/images/parts/msgp/media_1b014d785be36a9e242a3e39fc91bf5ac916c0599.jpg'),
    ('BRAKE MASTER CYLINDER ASSEMBLY', 'brake-master-cylinder-assembly-51000m60m30', 'BRAKE MASTER CYLINDER ASSEMBLY (Brake Master Cylinder) — Part No: 51000M60M30. Compatible models: ERTIGA.', 'MSGP-51000M60M30', '51000M60M30', '51000M60M30', 'brake-master-cylinder', 5882, 'Brake Master Cylinder', '{"Part Number":"51000M60M30","Part Type":"Brake Master Cylinder","Listed Models":"ERTIGA","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/brake-master-cylinder-assembly/51000m60m30","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/brake-master-cylinder-assembly/media_1fdc7b915c84398def02683b5c2477e354f8d0834.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1fdc7b915c84398def02683b5c2477e354f8d0834.jpg', '/images/parts/msgp/media_1b014d785be36a9e242a3e39fc91bf5ac916c0599.jpg'),
    ('BRAKE MASTER CYLINDER ASSEMBLY', 'brake-master-cylinder-assembly-51000m62s02', 'BRAKE MASTER CYLINDER ASSEMBLY (Brake Master Cylinder) — Part No: 51000M62S02. Compatible models: S-PRESSO.', 'MSGP-51000M62S02', '51000M62S02', '51000M62S02', 'brake-master-cylinder', 4116, 'Brake Master Cylinder', '{"Part Number":"51000M62S02","Part Type":"Brake Master Cylinder","Listed Models":"S-PRESSO","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/brake-master-cylinder-assembly/51000m62s02","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/brake-master-cylinder-assembly/media_1b5cf9742c65ab8014a0d9039d2a4974bedb4f1d0.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1b5cf9742c65ab8014a0d9039d2a4974bedb4f1d0.jpg', '/images/parts/msgp/media_1b014d785be36a9e242a3e39fc91bf5ac916c0599.jpg'),
    ('BRAKE MASTER CYLINDER ASSEMBLY', 'brake-master-cylinder-assembly-51000m62s20', 'BRAKE MASTER CYLINDER ASSEMBLY (Brake Master Cylinder) — Part No: 51000M62S20. Compatible models: S-PRESSO.', 'MSGP-51000M62S20', '51000M62S20', '51000M62S20', 'brake-master-cylinder', 4204, 'Brake Master Cylinder', '{"Part Number":"51000M62S20","Part Type":"Brake Master Cylinder","Listed Models":"S-PRESSO","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/brake-master-cylinder-assembly/51000m62s20"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_142edd4cf52b47a7eb6c3816c87f0024f81bf71ed.jpg', '/images/parts/msgp/media_1b014d785be36a9e242a3e39fc91bf5ac916c0599.jpg'),
    ('BRAKE MASTER CYLINDER ASSEMBLY', 'brake-master-cylinder-assembly-51000m74l01', 'BRAKE MASTER CYLINDER ASSEMBLY (Brake Master Cylinder) — Part No: 51000M74L01. Compatible models: SWIFT.', 'MSGP-51000M74L01', '51000M74L01', '51000M74L01', 'brake-master-cylinder', 5325, 'Brake Master Cylinder', '{"Part Number":"51000M74L01","Part Type":"Brake Master Cylinder","Listed Models":"SWIFT","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/brake-master-cylinder-assembly/51000m74l01","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/brake-master-cylinder-assembly/media_12ba3369196f421b66e85999e795fc88d718ae472.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_12ba3369196f421b66e85999e795fc88d718ae472.jpg', '/images/parts/msgp/media_1b014d785be36a9e242a3e39fc91bf5ac916c0599.jpg'),
    ('BRAKE PAD SET', 'brake-pad-set-55210m79f00', 'BRAKE PAD SET (Brake Pad Set) — Part No: 55210M79F00. Compatible models: ALTO K10, WagonR, ZEN ESTILO.', 'MSGP-55210M79F00', '55210M79F00', '55210M79F00', 'brake-pad-set', 325, 'Brake Pad Set', '{"Part Number":"55210M79F00","Part Type":"Brake Pad Set","Listed Models":"ALTO K10, WagonR, ZEN ESTILO","Models Count":"3","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/brake-pad-set/55210m79f00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/brake-pad-set/media_1b11ab625758d6b22a896a20b8a397e2661f05095.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 90, '/images/parts/msgp/media_1b11ab625758d6b22a896a20b8a397e2661f05095.jpg', '/images/parts/brake-pads.jpg'),
    ('PAD SET', 'pad-set-5580055q00', 'PAD SET (Brake Pad Set) — Part No: 55800-55Q00. Compatible models: GRAND VITARA, VICTORIS.', 'MSGP-55800-55Q00', '55800-55Q00', '55800-55Q00', 'brake-pad-set', 6625, 'Brake Pad Set', '{"Part Number":"55800-55Q00","Part Type":"Brake Pad Set","Listed Models":"GRAND VITARA, VICTORIS","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/pad-set/55800-55q00"}'::jsonb, FALSE, 70, '/images/parts/msgp/media_1b11ab625758d6b22a896a20b8a397e2661f05095.jpg', '/images/parts/brake-pads.jpg'),
    ('BRAKE PAD SET', 'brake-pad-set-5580068l22', 'BRAKE PAD SET (Brake Pad Set) — Part No: 55800-68L22. Compatible models: S-CROSS.', 'MSGP-55800-68L22', '55800-68L22', '55800-68L22', 'brake-pad-set', 6500, 'Brake Pad Set', '{"Part Number":"55800-68L22","Part Type":"Brake Pad Set","Listed Models":"S-CROSS","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/brake-pad-set/55800-68l22"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_1d195b30e7ba54159a8e71e2ce3518ce721a6c774.jpg', '/images/parts/brake-pads.jpg'),
    ('BRAKE PAD SET', 'brake-pad-set-55810m50s00', 'BRAKE PAD SET (Brake Pad Set) — Part No: 55810M50S00. Compatible models: BALENO, DZIRE, FRONX, SWIFT.', 'MSGP-55810M50S00', '55810M50S00', '55810M50S00', 'brake-pad-set', 2199, 'Brake Pad Set', '{"Part Number":"55810M50S00","Part Type":"Brake Pad Set","Listed Models":"BALENO, DZIRE, FRONX, SWIFT","Models Count":"4","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/brake-pad-set/55810m50s00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/brake-pad-set/media_1d195b30e7ba54159a8e71e2ce3518ce721a6c774.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 95, '/images/parts/msgp/media_1d195b30e7ba54159a8e71e2ce3518ce721a6c774.jpg', '/images/parts/brake-pads.jpg'),
    ('BRAKE PAD SET', 'brake-pad-set-55810m55k00', 'BRAKE PAD SET (Brake Pad Set) — Part No: 55810M55K00. Compatible models: SX4.', 'MSGP-55810M55K00', '55810M55K00', '55810M55K00', 'brake-pad-set', 2230, 'Brake Pad Set', '{"Part Number":"55810M55K00","Part Type":"Brake Pad Set","Listed Models":"SX4","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/brake-pad-set/55810m55k00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/brake-pad-set/media_1268e19acf07f700f2271d8bb8209f775d4706ac5.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1268e19acf07f700f2271d8bb8209f775d4706ac5.jpg', '/images/parts/brake-pads.jpg'),
    ('BRAKE PAD SET', 'brake-pad-set-55810m55r01', 'BRAKE PAD SET (Brake Pad Set) — Part No: 55810M55R01. Compatible models: BALENO, DZIRE, SWIFT.', 'MSGP-55810M55R01', '55810M55R01', '55810M55R01', 'brake-pad-set', 2100, 'Brake Pad Set', '{"Part Number":"55810M55R01","Part Type":"Brake Pad Set","Listed Models":"BALENO, DZIRE, SWIFT","Models Count":"3","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/brake-pad-set/55810m55r01","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/brake-pad-set/media_1268e19acf07f700f2271d8bb8209f775d4706ac5.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 90, '/images/parts/msgp/media_1268e19acf07f700f2271d8bb8209f775d4706ac5.jpg', '/images/parts/brake-pads.jpg'),
    ('BRAKE PAD SET', 'brake-pad-set-55810m60m00', 'BRAKE PAD SET (Brake Pad Set) — Part No: 55810M60M00. Compatible models: ERTIGA.', 'MSGP-55810M60M00', '55810M60M00', '55810M60M00', 'brake-pad-set', 3580, 'Brake Pad Set', '{"Part Number":"55810M60M00","Part Type":"Brake Pad Set","Listed Models":"ERTIGA","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/brake-pad-set/55810m60m00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/brake-pad-set/media_1268e19acf07f700f2271d8bb8209f775d4706ac5.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1268e19acf07f700f2271d8bb8209f775d4706ac5.jpg', '/images/parts/brake-pads.jpg'),
    ('SHOE KIT', 'shoe-kit-53200m53t00', 'SHOE KIT (Brake Shoe Set) — Part No: 53200M53T00. Compatible models: ALTO K10, S-PRESSO.', 'MSGP-53200M53T00', '53200M53T00', '53200M53T00', 'brake-shoe-set', 1550, 'Brake Shoe Set', '{"Part Number":"53200M53T00","Part Type":"Brake Shoe Set","Listed Models":"ALTO K10, S-PRESSO","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/shoe-kit/53200m53t00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/shoe-kit/media_1a970aa8c69795ee6c7acdc44d72b785c0a0d2151.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_1a970aa8c69795ee6c7acdc44d72b785c0a0d2151.jpg', '/images/parts/brake-drum.jpg'),
    ('SHOE SET', 'shoe-set-53200m54t00', 'SHOE SET (Brake Shoe Set) — Part No: 53200M54T00. Compatible models: BALENO, DZIRE, FRONX, SWIFT.', 'MSGP-53200M54T00', '53200M54T00', '53200M54T00', 'brake-shoe-set', 1750, 'Brake Shoe Set', '{"Part Number":"53200M54T00","Part Type":"Brake Shoe Set","Listed Models":"BALENO, DZIRE, FRONX, SWIFT","Models Count":"4","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/shoe-set/53200m54t00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/shoe-set/media_1e0312b7834679b5da5f6b49ef98db85b7b7efe70.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 95, '/images/parts/msgp/media_1e0312b7834679b5da5f6b49ef98db85b7b7efe70.jpg', '/images/parts/brake-drum.jpg'),
    ('SHOE SET_ BRAKE', 'shoe-set-brake-53200m66t00', 'SHOE SET_ BRAKE (Brake Shoe Set) — Part No: 53200M66T00. Compatible models: BREZZA.', 'MSGP-53200M66T00', '53200M66T00', '53200M66T00', 'brake-shoe-set', 1512, 'Brake Shoe Set', '{"Part Number":"53200M66T00","Part Type":"Brake Shoe Set","Listed Models":"BREZZA","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/shoe-set-brake/53200m66t00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/shoe-set-brake/media_1ecde140b78545cda1a78a08bbb40388743fc1460.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1ecde140b78545cda1a78a08bbb40388743fc1460.jpg', '/images/parts/brake-drum.jpg'),
    ('BRAKE SHOE SET', 'brake-shoe-set-53200m67l00', 'BRAKE SHOE SET (Brake Shoe Set) — Part No: 53200M67L00. Compatible models: WagonR.', 'MSGP-53200M67L00', '53200M67L00', '53200M67L00', 'brake-shoe-set', 2090, 'Brake Shoe Set', '{"Part Number":"53200M67L00","Part Type":"Brake Shoe Set","Listed Models":"WagonR","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/brake-shoe-set/53200m67l00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/brake-shoe-set/media_10f2f05d6f4402da5532562c30763d70ba95a1fc0.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_10f2f05d6f4402da5532562c30763d70ba95a1fc0.jpg', '/images/parts/brake-drum.jpg'),
    ('BRAKE SHOE SET', 'brake-shoe-set-53200m68k10', 'BRAKE SHOE SET (Brake Shoe Set) — Part No: 53200M68K10. Compatible models: A-STAR, CELERIO, WagonR.', 'MSGP-53200M68K10', '53200M68K10', '53200M68K10', 'brake-shoe-set', 1600, 'Brake Shoe Set', '{"Part Number":"53200M68K10","Part Type":"Brake Shoe Set","Listed Models":"A-STAR, CELERIO, WagonR","Models Count":"3","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/brake-shoe-set/53200m68k10","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/brake-shoe-set/media_1f10a01884500d66836acc31fecda70df0f11703d.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 90, '/images/parts/msgp/media_1f10a01884500d66836acc31fecda70df0f11703d.jpg', '/images/parts/brake-drum.jpg'),
    ('BRAKE SHOE SET', 'brake-shoe-set-53200m68p00', 'BRAKE SHOE SET (Brake Shoe Set) — Part No: 53200M68P00. Compatible models: BALENO, DZIRE, IGNIS, SWIFT.', 'MSGP-53200M68P00', '53200M68P00', '53200M68P00', 'brake-shoe-set', 1899, 'Brake Shoe Set', '{"Part Number":"53200M68P00","Part Type":"Brake Shoe Set","Listed Models":"BALENO, DZIRE, IGNIS, SWIFT","Models Count":"4","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/brake-shoe-set/53200m68p00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/brake-shoe-set/media_14875271174b5c394e25eb0d096f22577184f09e3.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 95, '/images/parts/msgp/media_14875271174b5c394e25eb0d096f22577184f09e3.jpg', '/images/parts/brake-drum.jpg'),
    ('SHOE SET BRAKE', 'shoe-set-brake-53200m69r00', 'SHOE SET BRAKE (Brake Shoe Set) — Part No: 53200M69R00. Compatible models: BALENO, CELERIO, WagonR.', 'MSGP-53200M69R00', '53200M69R00', '53200M69R00', 'brake-shoe-set', 1840, 'Brake Shoe Set', '{"Part Number":"53200M69R00","Part Type":"Brake Shoe Set","Listed Models":"BALENO, CELERIO, WagonR","Models Count":"3","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/shoe-set-brake/53200m69r00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/shoe-set-brake/media_1d1c2751a897ca02a9ecfbc1b322329bb8c337050.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 90, '/images/parts/msgp/media_1d1c2751a897ca02a9ecfbc1b322329bb8c337050.jpg', '/images/parts/brake-drum.jpg'),
    ('SHOE SET_ BRAKE', 'shoe-set-brake-53200m72r01', 'SHOE SET_ BRAKE (Brake Shoe Set) — Part No: 53200M72R01. Compatible models: XL6.', 'MSGP-53200M72R01', '53200M72R01', '53200M72R01', 'brake-shoe-set', 1799, 'Brake Shoe Set', '{"Part Number":"53200M72R01","Part Type":"Brake Shoe Set","Listed Models":"XL6","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/shoe-set-brake/53200m72r01","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/shoe-set-brake/media_1eb3d4af3642d987781cc8b950c076400b5443cb8.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1eb3d4af3642d987781cc8b950c076400b5443cb8.jpg', '/images/parts/brake-drum.jpg'),
    ('SHOE SET', 'shoe-set-53200m73t00', 'SHOE SET (Brake Shoe Set) — Part No: 53200M73T00. Compatible models: JIMNY.', 'MSGP-53200M73T00', '53200M73T00', '53200M73T00', 'brake-shoe-set', 1701, 'Brake Shoe Set', '{"Part Number":"53200M73T00","Part Type":"Brake Shoe Set","Listed Models":"JIMNY","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/shoe-set/53200m73t00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/shoe-set/media_163c02745baa2adbe4bd5c10551b59909558a66f5.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_163c02745baa2adbe4bd5c10551b59909558a66f5.jpg', '/images/parts/brake-drum.jpg'),
    ('BRAKE SHOE SET', 'brake-shoe-set-53200m74l00', 'BRAKE SHOE SET (Brake Shoe Set) — Part No: 53200M74L00. Compatible models: CIAZ, DZIRE, SWIFT.', 'MSGP-53200M74L00', '53200M74L00', '53200M74L00', 'brake-shoe-set', 1750, 'Brake Shoe Set', '{"Part Number":"53200M74L00","Part Type":"Brake Shoe Set","Listed Models":"CIAZ, DZIRE, SWIFT","Models Count":"3","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/brake-shoe-set/53200m74l00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/brake-shoe-set/media_136948ce929df7ac9070fadfb6087839efe5013a5.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 90, '/images/parts/msgp/media_136948ce929df7ac9070fadfb6087839efe5013a5.jpg', '/images/parts/brake-drum.jpg'),
    ('SCREW', 'screw-03211m0408a', 'SCREW (Braking Components) — Part No: 03211M0408A. Compatible models: ALTO 800, ALTO K10, EECO, S-PRESSO.', 'MSGP-03211M0408A', '03211M0408A', '03211M0408A', 'braking-components', 1, 'Braking Components', '{"Part Number":"03211M0408A","Part Type":"Braking Components","Listed Models":"ALTO 800, ALTO K10, EECO, S-PRESSO","Models Count":"4","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/screw/03211m0408a"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_17a4f855be68bb4456ab300c043a1fa6a34b5a7bc.jpg', '/images/parts/msgp/media_17a4f855be68bb4456ab300c043a1fa6a34b5a7bc.jpg'),
    ('SCREW', 'screw-03211m0512a', 'SCREW (Braking Components) — Part No: 03211M0512A. Compatible models: ALTO 800, ALTO K10, CELERIO, DZIRE, EECO, IGNIS, JIMNY, RITZ, S-PRESSO, SUPER CARRY, SX4, WagonR, ZEN ESTILO.', 'MSGP-03211M0512A', '03211M0512A', '03211M0512A', 'braking-components', 2, 'Braking Components', '{"Part Number":"03211M0512A","Part Type":"Braking Components","Listed Models":"ALTO 800, ALTO K10, CELERIO, DZIRE, EECO, IGNIS, JIMNY, RITZ, S-PRESSO, SUPER CARRY, SX4, WagonR, ZEN ESTILO","Models Count":"13","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/screw/03211m0512a","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/screw/media_17a4f855be68bb4456ab300c043a1fa6a34b5a7bc.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 100, '/images/parts/msgp/media_17a4f855be68bb4456ab300c043a1fa6a34b5a7bc.jpg', '/images/parts/msgp/media_17a4f855be68bb4456ab300c043a1fa6a34b5a7bc.jpg'),
    ('LOCK WASHER', 'lock-washer-08321m01063', 'LOCK WASHER (Braking Components) — Part No: 08321M01063. Compatible models: ALTO 800, BALENO, CELERIO, DZIRE, EECO, FRONX, JIMNY, RITZ, SUPER CARRY, SWIFT, WagonR.', 'MSGP-08321M01063', '08321M01063', '08321M01063', 'braking-components', 24, 'Braking Components', '{"Part Number":"08321M01063","Part Type":"Braking Components","Listed Models":"ALTO 800, BALENO, CELERIO, DZIRE, EECO, FRONX, JIMNY, RITZ, SUPER CARRY, SWIFT, WagonR","Models Count":"11","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/lock-washer/08321m01063","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/lock-washer/media_1101d66826cb56b408a9814ebc4906c8d82f054e9.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 100, '/images/parts/msgp/media_1101d66826cb56b408a9814ebc4906c8d82f054e9.jpg', '/images/parts/msgp/media_17a4f855be68bb4456ab300c043a1fa6a34b5a7bc.jpg'),
    ('LOCK WASHER', 'lock-washer-08321m0108a', 'LOCK WASHER (Braking Components) — Part No: 08321M0108A. Compatible models: ALTO 800, DZIRE, EECO, ERTIGA, GRAND VITARA, IGNIS, RITZ, S-CROSS, S-PRESSO, SUPER CARRY, SWIFT, SX4, XL6.', 'MSGP-08321M0108A', '08321M0108A', '08321M0108A', 'braking-components', 6, 'Braking Components', '{"Part Number":"08321M0108A","Part Type":"Braking Components","Listed Models":"ALTO 800, DZIRE, EECO, ERTIGA, GRAND VITARA, IGNIS, RITZ, S-CROSS, S-PRESSO, SUPER CARRY, SWIFT, SX4, XL6","Models Count":"13","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/lock-washer/08321m0108a","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/lock-washer/media_1b3b0ed75c632d614043470ef00489fa7a649daa3.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 100, '/images/parts/msgp/media_1b3b0ed75c632d614043470ef00489fa7a649daa3.jpg', '/images/parts/msgp/media_17a4f855be68bb4456ab300c043a1fa6a34b5a7bc.jpg'),
    ('BOLT', 'bolt-0910010222', 'BOLT (Braking Components) — Part No: 09100-10222. Compatible models: DZIRE, RITZ, SX4.', 'MSGP-09100-10222', '09100-10222', '09100-10222', 'braking-components', 99, 'Braking Components', '{"Part Number":"09100-10222","Part Type":"Braking Components","Listed Models":"DZIRE, RITZ, SX4","Models Count":"3","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/bolt/09100-10222","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/bolt/media_1bc2f846bf67eee802372fdfbf732b77d677d86cc.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 90, '/images/parts/msgp/media_1bc2f846bf67eee802372fdfbf732b77d677d86cc.jpg', '/images/parts/msgp/media_17a4f855be68bb4456ab300c043a1fa6a34b5a7bc.jpg'),
    ('BRAKE PIPE', 'brake-pipe-51410m69r20', 'BRAKE PIPE (Braking Components) — Part No: 51410M69R20. Compatible models: WagonR.', 'MSGP-51410M69R20', '51410M69R20', '51410M69R20', 'braking-components', 92, 'Braking Components', '{"Part Number":"51410M69R20","Part Type":"Braking Components","Listed Models":"WagonR","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/brake-pipe/51410m69r20"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_1101d66826cb56b408a9814ebc4906c8d82f054e9.jpg', '/images/parts/msgp/media_17a4f855be68bb4456ab300c043a1fa6a34b5a7bc.jpg'),
    ('PIPE_HU TO HOSE RR_R', 'pipe-hu-to-hose-rr-r-51450m80t00', 'PIPE_HU TO HOSE RR_R (Braking Components) — Part No: 51450M80T00. Compatible models: JIMNY.', 'MSGP-51450M80T00', '51450M80T00', '51450M80T00', 'braking-components', 277, 'Braking Components', '{"Part Number":"51450M80T00","Part Type":"Braking Components","Listed Models":"JIMNY","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/pipe-hu-to-hose-rr-r/51450m80t00"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_1b3b0ed75c632d614043470ef00489fa7a649daa3.jpg', '/images/parts/msgp/media_17a4f855be68bb4456ab300c043a1fa6a34b5a7bc.jpg'),
    ('PISTON SET_MASTER CYLINDER', 'piston-set-master-cylinder-51810m79f00', 'PISTON SET_MASTER CYLINDER (Braking Components) — Part No: 51810M79F00. Compatible models: ZEN ESTILO.', 'MSGP-51810M79F00', '51810M79F00', '51810M79F00', 'braking-components', 668, 'Braking Components', '{"Part Number":"51810M79F00","Part Type":"Braking Components","Listed Models":"ZEN ESTILO","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/piston-set-master-cylinder/51810m79f00"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_1bc2f846bf67eee802372fdfbf732b77d677d86cc.jpg', '/images/parts/msgp/media_17a4f855be68bb4456ab300c043a1fa6a34b5a7bc.jpg'),
    ('SPRING_ SHOE RETURN LOWER', 'spring-shoe-return-lower-53232m74l00', 'SPRING_ SHOE RETURN LOWER (Braking Components) — Part No: 53232M74L00. Compatible models: CIAZ, DZIRE, SWIFT.', 'MSGP-53232M74L00', '53232M74L00', '53232M74L00', 'braking-components', 17, 'Braking Components', '{"Part Number":"53232M74L00","Part Type":"Braking Components","Listed Models":"CIAZ, DZIRE, SWIFT","Models Count":"3","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/spring-shoe-return-lower/53232m74l00"}'::jsonb, FALSE, 75, '/images/parts/msgp/media_10d340a389ce70f843d594df7bb97d23ea4790040.jpg', '/images/parts/msgp/media_17a4f855be68bb4456ab300c043a1fa6a34b5a7bc.jpg'),
    ('CLIP', 'clip-t9046m70621100', 'CLIP (Braking Components) — Part No: T9046M70621-100. Compatible models: INVICTO.', 'MSGP-T9046M70621-100', 'T9046M70621-100', 'T9046M70621-100', 'braking-components', 74, 'Braking Components', '{"Part Number":"T9046M70621-100","Part Type":"Braking Components","Listed Models":"INVICTO","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/clip/t9046m70621-100","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/clip/media_10d340a389ce70f843d594df7bb97d23ea4790040.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_10d340a389ce70f843d594df7bb97d23ea4790040.jpg', '/images/parts/msgp/media_17a4f855be68bb4456ab300c043a1fa6a34b5a7bc.jpg'),
    ('CALIPER PIN', 'caliper-pin-55191m76g10', 'CALIPER PIN (Caliper Pin) — Part No: 55191M76G10. Compatible models: ALTO 800, ALTO K10, WagonR, ZEN ESTILO.', 'MSGP-55191M76G10', '55191M76G10', '55191M76G10', 'caliper-pin', 125, 'Caliper Pin', '{"Part Number":"55191M76G10","Part Type":"Caliper Pin","Listed Models":"ALTO 800, ALTO K10, WagonR, ZEN ESTILO","Models Count":"4","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/caliper-pin/55191m76g10","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/caliper-pin/media_12cbf5a9af3e86a48ccc2d9c3f22698c75f24feb2.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 95, '/images/parts/msgp/media_12cbf5a9af3e86a48ccc2d9c3f22698c75f24feb2.jpg', '/images/parts/brake-caliper.jpg'),
    ('CABLE ASSYCLUTCH RH', 'cable-assyclutch-rh-23710m53m40', 'CABLE ASSYCLUTCH RH (Clutch Cable) — Part No: 23710M53M40. Compatible models: ALTO 800.', 'MSGP-23710M53M40', '23710M53M40', '23710M53M40', 'clutch-cable', 350, 'Clutch Cable', '{"Part Number":"23710M53M40","Part Type":"Clutch Cable","Listed Models":"ALTO 800","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/cable-assyclutch-rh/23710m53m40","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/cable-assyclutch-rh/media_141face7205225b501a1c7ee0e3119c89c8b74459.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_141face7205225b501a1c7ee0e3119c89c8b74459.jpg', '/images/parts/msgp/media_141face7205225b501a1c7ee0e3119c89c8b74459.jpg'),
    ('CABLE ASSY_CLUTCH RH', 'cable-assy-clutch-rh-23710m53t30', 'CABLE ASSY_CLUTCH RH (Clutch Cable) — Part No: 23710M53T30. Compatible models: ALTO K10, S-PRESSO.', 'MSGP-23710M53T30', '23710M53T30', '23710M53T30', 'clutch-cable', 336, 'Clutch Cable', '{"Part Number":"23710M53T30","Part Type":"Clutch Cable","Listed Models":"ALTO K10, S-PRESSO","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/cable-assy-clutch-rh/23710m53t30","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/cable-assy-clutch-rh/media_1389c63f81201526a8523ef3e286f336dfb5bab40.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_1389c63f81201526a8523ef3e286f336dfb5bab40.jpg', '/images/parts/msgp/media_141face7205225b501a1c7ee0e3119c89c8b74459.jpg'),
    ('CABLE ASSY_ CLUTCH RH', 'cable-assy-clutch-rh-23710m66l20', 'CABLE ASSY_ CLUTCH RH (Clutch Cable) — Part No: 23710M66L20. Compatible models: ALTO K10.', 'MSGP-23710M66L20', '23710M66L20', '23710M66L20', 'clutch-cable', 341, 'Clutch Cable', '{"Part Number":"23710M66L20","Part Type":"Clutch Cable","Listed Models":"ALTO K10","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/cable-assy-clutch-rh/23710m66l20"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_141face7205225b501a1c7ee0e3119c89c8b74459.jpg', '/images/parts/msgp/media_141face7205225b501a1c7ee0e3119c89c8b74459.jpg'),
    ('CABLE ASSY_ CLUTCH RH', 'cable-assy-clutch-rh-23710m66l21', 'CABLE ASSY_ CLUTCH RH (Clutch Cable) — Part No: 23710M66L21. Compatible models: ALTO K10.', 'MSGP-23710M66L21', '23710M66L21', '23710M66L21', 'clutch-cable', 355, 'Clutch Cable', '{"Part Number":"23710M66L21","Part Type":"Clutch Cable","Listed Models":"ALTO K10","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/cable-assy-clutch-rh/23710m66l21","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/cable-assy-clutch-rh/media_18aff15acc43d63b3d7e64651e95c256a196fabf1.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_18aff15acc43d63b3d7e64651e95c256a196fabf1.jpg', '/images/parts/msgp/media_141face7205225b501a1c7ee0e3119c89c8b74459.jpg'),
    ('CABLE ASSY_CLUTCH RH', 'cable-assy-clutch-rh-23710m66r20', 'CABLE ASSY_CLUTCH RH (Clutch Cable) — Part No: 23710M66R20. Compatible models: IGNIS.', 'MSGP-23710M66R20', '23710M66R20', '23710M66R20', 'clutch-cable', 425, 'Clutch Cable', '{"Part Number":"23710M66R20","Part Type":"Clutch Cable","Listed Models":"IGNIS","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/cable-assy-clutch-rh/23710m66r20","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/cable-assy-clutch-rh/media_17941cb15abb5331921406e5b9e3fc6da11bee7f0.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_17941cb15abb5331921406e5b9e3fc6da11bee7f0.jpg', '/images/parts/msgp/media_141face7205225b501a1c7ee0e3119c89c8b74459.jpg'),
    ('CABLE ASSY_CLUTCH RH', 'cable-assy-clutch-rh-23710m67kc0', 'CABLE ASSY_CLUTCH RH (Clutch Cable) — Part No: 23710M67KC0. Compatible models: ZEN ESTILO.', 'MSGP-23710M67KC0', '23710M67KC0', '23710M67KC0', 'clutch-cable', 212, 'Clutch Cable', '{"Part Number":"23710M67KC0","Part Type":"Clutch Cable","Listed Models":"ZEN ESTILO","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/cable-assy-clutch-rh/23710m67kc0","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/cable-assy-clutch-rh/media_1e9903839e56f63cd5e023cb1380dd16c61c152f9.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1e9903839e56f63cd5e023cb1380dd16c61c152f9.jpg', '/images/parts/msgp/media_141face7205225b501a1c7ee0e3119c89c8b74459.jpg'),
    ('CABLE ASSY_CLUTCH RH', 'cable-assy-clutch-rh-23710m67l00', 'CABLE ASSY_CLUTCH RH (Clutch Cable) — Part No: 23710M67L00. Compatible models: WagonR.', 'MSGP-23710M67L00', '23710M67L00', '23710M67L00', 'clutch-cable', 258, 'Clutch Cable', '{"Part Number":"23710M67L00","Part Type":"Clutch Cable","Listed Models":"WagonR","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/cable-assy-clutch-rh/23710m67l00"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_1389c63f81201526a8523ef3e286f336dfb5bab40.jpg', '/images/parts/msgp/media_141face7205225b501a1c7ee0e3119c89c8b74459.jpg'),
    ('CABLE ASSY_ CLUTCH RH', 'cable-assy-clutch-rh-23710m67p01', 'CABLE ASSY_ CLUTCH RH (Clutch Cable) — Part No: 23710M67P01. Compatible models: ALTO K10.', 'MSGP-23710M67P01', '23710M67P01', '23710M67P01', 'clutch-cable', 370, 'Clutch Cable', '{"Part Number":"23710M67P01","Part Type":"Clutch Cable","Listed Models":"ALTO K10","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/cable-assy-clutch-rh/23710m67p01","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/cable-assy-clutch-rh/media_1e3548dcfd2f1b55ae923c8d8d17d88baa8236d70.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1e3548dcfd2f1b55ae923c8d8d17d88baa8236d70.jpg', '/images/parts/msgp/media_141face7205225b501a1c7ee0e3119c89c8b74459.jpg'),
    ('CABLE ASSY CLUTCH RH', 'cable-assy-clutch-rh-23710m68p21', 'CABLE ASSY CLUTCH RH (Clutch Cable) — Part No: 23710M68P21. Compatible models: BALENO, SWIFT.', 'MSGP-23710M68P21', '23710M68P21', '23710M68P21', 'clutch-cable', 410, 'Clutch Cable', '{"Part Number":"23710M68P21","Part Type":"Clutch Cable","Listed Models":"BALENO, SWIFT","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/cable-assy-clutch-rh/23710m68p21","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/cable-assy-clutch-rh/media_14d10570d4834b8a463de6e70da877d97d93584d1.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_14d10570d4834b8a463de6e70da877d97d93584d1.jpg', '/images/parts/msgp/media_141face7205225b501a1c7ee0e3119c89c8b74459.jpg'),
    ('CABLE ASSY_CLUTCH RH', 'cable-assy-clutch-rh-23710m68p61', 'CABLE ASSY_CLUTCH RH (Clutch Cable) — Part No: 23710M68P61. Compatible models: DZIRE, SWIFT.', 'MSGP-23710M68P61', '23710M68P61', '23710M68P61', 'clutch-cable', 429, 'Clutch Cable', '{"Part Number":"23710M68P61","Part Type":"Clutch Cable","Listed Models":"DZIRE, SWIFT","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/cable-assy-clutch-rh/23710m68p61","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/cable-assy-clutch-rh/media_1f8394af7b92dccbf88f430646a4ae1c1dc3192be.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_1f8394af7b92dccbf88f430646a4ae1c1dc3192be.jpg', '/images/parts/msgp/media_141face7205225b501a1c7ee0e3119c89c8b74459.jpg'),
    ('CABLE ASSY_CLUTCH RH', 'cable-assy-clutch-rh-23710m69r20', 'CABLE ASSY_CLUTCH RH (Clutch Cable) — Part No: 23710M69R20. Compatible models: IGNIS, WagonR.', 'MSGP-23710M69R20', '23710M69R20', '23710M69R20', 'clutch-cable', 280, 'Clutch Cable', '{"Part Number":"23710M69R20","Part Type":"Clutch Cable","Listed Models":"IGNIS, WagonR","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/cable-assy-clutch-rh/23710m69r20","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/cable-assy-clutch-rh/media_1831e3740260d3a965a58ee777c871ffc2ddacb0d.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_1831e3740260d3a965a58ee777c871ffc2ddacb0d.jpg', '/images/parts/msgp/media_141face7205225b501a1c7ee0e3119c89c8b74459.jpg'),
    ('CLUTCH - COVER ASSY', 'clutch-cover-assy-22100m50r00', 'CLUTCH - COVER ASSY (Clutch Cover Assembly) — Part No: 22100M50R00. Compatible models: BALENO.', 'MSGP-22100M50R00', '22100M50R00', '22100M50R00', 'clutch-cover-assembly', 4370, 'Clutch Cover Assembly', '{"Part Number":"22100M50R00","Part Type":"Clutch Cover Assembly","Listed Models":"BALENO","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/clutch-cover-assy/22100m50r00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/clutch-cover-assy/media_1f37db9bdfba2c2b6481057c5b3a0c74bb76c3a2e.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1f37db9bdfba2c2b6481057c5b3a0c74bb76c3a2e.jpg', '/images/parts/clutch-kit.jpg'),
    ('COVER ASSEMBLY CLUTCH', 'cover-assembly-clutch-22100m50u00', 'COVER ASSEMBLY CLUTCH (Clutch Cover Assembly) — Part No: 22100M50U00. Compatible models: BREZZA, ERTIGA, VICTORIS, XL6.', 'MSGP-22100M50U00', '22100M50U00', '22100M50U00', 'clutch-cover-assembly', 1899, 'Clutch Cover Assembly', '{"Part Number":"22100M50U00","Part Type":"Clutch Cover Assembly","Listed Models":"BREZZA, ERTIGA, VICTORIS, XL6","Models Count":"4","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/cover-assembly-clutch/22100m50u00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/cover-assembly-clutch/media_1ec0297b98844455721221589611feb7e1c1c5fdb.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 95, '/images/parts/msgp/media_1ec0297b98844455721221589611feb7e1c1c5fdb.jpg', '/images/parts/clutch-kit.jpg'),
    ('CLUTCH - COVER ASSY', 'clutch-cover-assy-22100m53m00', 'CLUTCH - COVER ASSY (Clutch Cover Assembly) — Part No: 22100M53M00. Compatible models: ALTO 800.', 'MSGP-22100M53M00', '22100M53M00', '22100M53M00', 'clutch-cover-assembly', 900, 'Clutch Cover Assembly', '{"Part Number":"22100M53M00","Part Type":"Clutch Cover Assembly","Listed Models":"ALTO 800","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/clutch-cover-assy/22100m53m00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/clutch-cover-assy/media_116f4ed1015ba876d74f668f4dfe07c90fe67d886.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_116f4ed1015ba876d74f668f4dfe07c90fe67d886.jpg', '/images/parts/clutch-kit.jpg'),
    ('CLUTCH - COVER ASSY', 'clutch-cover-assy-22100m53m20', 'CLUTCH - COVER ASSY (Clutch Cover Assembly) — Part No: 22100M53M20. Compatible models: ALTO 800.', 'MSGP-22100M53M20', '22100M53M20', '22100M53M20', 'clutch-cover-assembly', 1100, 'Clutch Cover Assembly', '{"Part Number":"22100M53M20","Part Type":"Clutch Cover Assembly","Listed Models":"ALTO 800","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/clutch-cover-assy/22100m53m20","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/clutch-cover-assy/media_18b10eb56318fad593555eb745569a6c4c79425e8.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_18b10eb56318fad593555eb745569a6c4c79425e8.jpg', '/images/parts/clutch-kit.jpg'),
    ('CLUTCH - COVER ASSY', 'clutch-cover-assy-22100m55k01', 'CLUTCH - COVER ASSY (Clutch Cover Assembly) — Part No: 22100M55K01. Compatible models: SX4.', 'MSGP-22100M55K01', '22100M55K01', '22100M55K01', 'clutch-cover-assembly', 1700, 'Clutch Cover Assembly', '{"Part Number":"22100M55K01","Part Type":"Clutch Cover Assembly","Listed Models":"SX4","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/clutch-cover-assy/22100m55k01","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/clutch-cover-assy/media_15fa2086ab35f19f6897e494f916a66193805f165.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_15fa2086ab35f19f6897e494f916a66193805f165.jpg', '/images/parts/clutch-kit.jpg'),
    ('COVER ASSEMBLY_CLUTCH', 'cover-assembly-clutch-22100m55t00', 'COVER ASSEMBLY_CLUTCH (Clutch Cover Assembly) — Part No: 22100M55T00. Compatible models: BALENO, FRONX.', 'MSGP-22100M55T00', '22100M55T00', '22100M55T00', 'clutch-cover-assembly', 1690, 'Clutch Cover Assembly', '{"Part Number":"22100M55T00","Part Type":"Clutch Cover Assembly","Listed Models":"BALENO, FRONX","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/cover-assembly-clutch/22100m55t00"}'::jsonb, FALSE, 70, '/images/parts/msgp/media_1f37db9bdfba2c2b6481057c5b3a0c74bb76c3a2e.jpg', '/images/parts/clutch-kit.jpg'),
    ('CLUTCH - COVER ASSY', 'clutch-cover-assy-22100m60m00', 'CLUTCH - COVER ASSY (Clutch Cover Assembly) — Part No: 22100M60M00. Compatible models: CIAZ, ERTIGA.', 'MSGP-22100M60M00', '22100M60M00', '22100M60M00', 'clutch-cover-assembly', 1460, 'Clutch Cover Assembly', '{"Part Number":"22100M60M00","Part Type":"Clutch Cover Assembly","Listed Models":"CIAZ, ERTIGA","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/clutch-cover-assy/22100m60m00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/clutch-cover-assy/media_16e6fab45d863f7ed640caee1f945e700a16f6031.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_16e6fab45d863f7ed640caee1f945e700a16f6031.jpg', '/images/parts/clutch-kit.jpg'),
    ('COVER ASY CLUTCH', 'cover-asy-clutch-22100m67k40', 'COVER ASY CLUTCH (Clutch Cover Assembly) — Part No: 22100M67K40. Compatible models: ALTO K10, CELERIO, S-PRESSO, WagonR.', 'MSGP-22100M67K40', '22100M67K40', '22100M67K40', 'clutch-cover-assembly', 940, 'Clutch Cover Assembly', '{"Part Number":"22100M67K40","Part Type":"Clutch Cover Assembly","Listed Models":"ALTO K10, CELERIO, S-PRESSO, WagonR","Models Count":"4","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/cover-asy-clutch/22100m67k40","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/cover-asy-clutch/media_1d928180e8d0c34900e6a4110fc62821448bc162e.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 95, '/images/parts/msgp/media_1d928180e8d0c34900e6a4110fc62821448bc162e.jpg', '/images/parts/clutch-kit.jpg'),
    ('CLUTCH - COVER ASSY', 'clutch-cover-assy-22100m67kc0', 'CLUTCH - COVER ASSY (Clutch Cover Assembly) — Part No: 22100M67KC0. Compatible models: WagonR, ZEN ESTILO.', 'MSGP-22100M67KC0', '22100M67KC0', '22100M67KC0', 'clutch-cover-assembly', 975, 'Clutch Cover Assembly', '{"Part Number":"22100M67KC0","Part Type":"Clutch Cover Assembly","Listed Models":"WagonR, ZEN ESTILO","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/clutch-cover-assy/22100m67kc0","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/clutch-cover-assy/media_16b6d5adcaed5feb790c2f3340d70f1c7636367bd.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_16b6d5adcaed5feb790c2f3340d70f1c7636367bd.jpg', '/images/parts/clutch-kit.jpg'),
    ('CLUTCH - COVER ASSY', 'clutch-cover-assy-22100m68k00', 'CLUTCH - COVER ASSY (Clutch Cover Assembly) — Part No: 22100M68K00. Compatible models: A-STAR, ALTO K10, RITZ.', 'MSGP-22100M68K00', '22100M68K00', '22100M68K00', 'clutch-cover-assembly', 1330, 'Clutch Cover Assembly', '{"Part Number":"22100M68K00","Part Type":"Clutch Cover Assembly","Listed Models":"A-STAR, ALTO K10, RITZ","Models Count":"3","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/clutch-cover-assy/22100m68k00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/clutch-cover-assy/media_1388ea9ef83a9635574dccabb201eb53aa7b2d841.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 90, '/images/parts/msgp/media_1388ea9ef83a9635574dccabb201eb53aa7b2d841.jpg', '/images/parts/clutch-kit.jpg'),
    ('CLUTCH - DISC', 'clutch-disc-22400m53m20', 'CLUTCH - DISC (Clutch Disc) — Part No: 22400M53M20. Compatible models: ALTO 800.', 'MSGP-22400M53M20', '22400M53M20', '22400M53M20', 'clutch-disc', 1120, 'Clutch Disc', '{"Part Number":"22400M53M20","Part Type":"Clutch Disc","Listed Models":"ALTO 800","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/clutch-disc/22400m53m20","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/clutch-disc/media_10709364de625bb9e13a7e1879252a29b108828f0.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_10709364de625bb9e13a7e1879252a29b108828f0.jpg', '/images/parts/clutch-kit.jpg'),
    ('CLUTCH - DISC', 'clutch-disc-22400m55k01', 'CLUTCH - DISC (Clutch Disc) — Part No: 22400M55K01. Compatible models: SX4.', 'MSGP-22400M55K01', '22400M55K01', '22400M55K01', 'clutch-disc', 1760, 'Clutch Disc', '{"Part Number":"22400M55K01","Part Type":"Clutch Disc","Listed Models":"SX4","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/clutch-disc/22400m55k01","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/clutch-disc/media_14b885214226461b1cc5c08b666c822d68b236fdd.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_14b885214226461b1cc5c08b666c822d68b236fdd.jpg', '/images/parts/clutch-kit.jpg'),
    ('CLUTCH - DISC', 'clutch-disc-22400m60m20', 'CLUTCH - DISC (Clutch Disc) — Part No: 22400M60M20. Compatible models: CIAZ, ERTIGA.', 'MSGP-22400M60M20', '22400M60M20', '22400M60M20', 'clutch-disc', 2199, 'Clutch Disc', '{"Part Number":"22400M60M20","Part Type":"Clutch Disc","Listed Models":"CIAZ, ERTIGA","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/clutch-disc/22400m60m20","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/clutch-disc/media_123e3f4197af787aca64bf7d58acf85e64e5e7159.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_123e3f4197af787aca64bf7d58acf85e64e5e7159.jpg', '/images/parts/clutch-kit.jpg'),
    ('CLUTCH - DISC', 'clutch-disc-22400m66r00', 'CLUTCH - DISC (Clutch Disc) — Part No: 22400M66R00. Compatible models: BALENO, DZIRE, FRONX, IGNIS, SWIFT, WagonR.', 'MSGP-22400M66R00', '22400M66R00', '22400M66R00', 'clutch-disc', 1360, 'Clutch Disc', '{"Part Number":"22400M66R00","Part Type":"Clutch Disc","Listed Models":"BALENO, DZIRE, FRONX, IGNIS, SWIFT, WagonR","Models Count":"6","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/clutch-disc/22400m66r00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/clutch-disc/media_1d4a4a5067bc6126bea4ab94f0a0eab3419b8482b.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 100, '/images/parts/msgp/media_1d4a4a5067bc6126bea4ab94f0a0eab3419b8482b.jpg', '/images/parts/clutch-kit.jpg'),
    ('CLUTCH - DISC', 'clutch-disc-22400m67k42', 'CLUTCH - DISC (Clutch Disc) — Part No: 22400M67K42. Compatible models: ALTO K10, WagonR.', 'MSGP-22400M67K42', '22400M67K42', '22400M67K42', 'clutch-disc', 1140, 'Clutch Disc', '{"Part Number":"22400M67K42","Part Type":"Clutch Disc","Listed Models":"ALTO K10, WagonR","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/clutch-disc/22400m67k42","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/clutch-disc/media_16f4f4f75c932046d139b352d9ecbf353a8ecf7ff.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_16f4f4f75c932046d139b352d9ecbf353a8ecf7ff.jpg', '/images/parts/clutch-kit.jpg'),
    ('CLUTCH - DISC', 'clutch-disc-22400m67kc1', 'CLUTCH - DISC (Clutch Disc) — Part No: 22400M67KC1. Compatible models: WagonR, ZEN ESTILO.', 'MSGP-22400M67KC1', '22400M67KC1', '22400M67KC1', 'clutch-disc', 1260, 'Clutch Disc', '{"Part Number":"22400M67KC1","Part Type":"Clutch Disc","Listed Models":"WagonR, ZEN ESTILO","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/clutch-disc/22400m67kc1","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/clutch-disc/media_18a6cf30926751c739b320e6bb365fead850795f5.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_18a6cf30926751c739b320e6bb365fead850795f5.jpg', '/images/parts/clutch-kit.jpg'),
    ('CLUTCH - DISC', 'clutch-disc-22400m68k80', 'CLUTCH - DISC (Clutch Disc) — Part No: 22400M68K80. Compatible models: A-STAR.', 'MSGP-22400M68K80', '22400M68K80', '22400M68K80', 'clutch-disc', 1690, 'Clutch Disc', '{"Part Number":"22400M68K80","Part Type":"Clutch Disc","Listed Models":"A-STAR","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/clutch-disc/22400m68k80","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/clutch-disc/media_17fa7dbcc09f75e39c85029b2335a4e83b9b66327.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_17fa7dbcc09f75e39c85029b2335a4e83b9b66327.jpg', '/images/parts/clutch-kit.jpg'),
    ('CLUTCH - DISC', 'clutch-disc-22400m72r00', 'CLUTCH - DISC (Clutch Disc) — Part No: 22400M72R00. Compatible models: CIAZ, ERTIGA, S-CROSS, XL6.', 'MSGP-22400M72R00', '22400M72R00', '22400M72R00', 'clutch-disc', 1490, 'Clutch Disc', '{"Part Number":"22400M72R00","Part Type":"Clutch Disc","Listed Models":"CIAZ, ERTIGA, S-CROSS, XL6","Models Count":"4","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/clutch-disc/22400m72r00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/clutch-disc/media_17b008e294054ad6a4b3b5aff23f28a10880b5a05.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 95, '/images/parts/msgp/media_17b008e294054ad6a4b3b5aff23f28a10880b5a05.jpg', '/images/parts/clutch-kit.jpg'),
    ('CLUTCH ASSY', 'clutch-assy-22000m55la1', 'CLUTCH ASSY (Clutch Pressure Set) — Part No: 22000M55LA1. Compatible models: S-CROSS.', 'MSGP-22000M55LA1', '22000M55LA1', '22000M55LA1', 'clutch-pressure-set', 18650, 'Clutch Pressure Set', '{"Part Number":"22000M55LA1","Part Type":"Clutch Pressure Set","Listed Models":"S-CROSS","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/clutch-assy/22000m55la1","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/clutch-assy/media_1ee1809e9ed71d0fc8330552b3ae93fca21258f86.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1ee1809e9ed71d0fc8330552b3ae93fca21258f86.jpg', '/images/parts/clutch-kit.jpg'),
    ('CLUTCH SET', 'clutch-set-22000m72r20', 'CLUTCH SET (Clutch Pressure Set) — Part No: 22000M72R20. Compatible models: CIAZ, ERTIGA.', 'MSGP-22000M72R20', '22000M72R20', '22000M72R20', 'clutch-pressure-set', 6450, 'Clutch Pressure Set', '{"Part Number":"22000M72R20","Part Type":"Clutch Pressure Set","Listed Models":"CIAZ, ERTIGA","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/clutch-set/22000m72r20","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/clutch-set/media_1b907a85f005a1e631c0c58b1fbc4ec69031d6631.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_1b907a85f005a1e631c0c58b1fbc4ec69031d6631.jpg', '/images/parts/clutch-kit.jpg'),
    ('CLUTCH SET', 'clutch-set-22011m53m01', 'CLUTCH SET (Clutch Pressure Set) — Part No: 22011M53M01. Compatible models: ALTO 800.', 'MSGP-22011M53M01', '22011M53M01', '22011M53M01', 'clutch-pressure-set', 1900, 'Clutch Pressure Set', '{"Part Number":"22011M53M01","Part Type":"Clutch Pressure Set","Listed Models":"ALTO 800","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/clutch-set/22011m53m01","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/clutch-set/media_17a3258f4b44eb67661aca9b180933cb546010d83.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_17a3258f4b44eb67661aca9b180933cb546010d83.jpg', '/images/parts/clutch-kit.jpg'),
    ('CLUTCH SET(NEW WAGON-R)', 'clutch-set-new-wagon-r-22011m67k42', 'CLUTCH SET(NEW WAGON-R) (Clutch Pressure Set) — Part No: 22011M67K42. Compatible models: ALTO K10.', 'MSGP-22011M67K42', '22011M67K42', '22011M67K42', 'clutch-pressure-set', 2150, 'Clutch Pressure Set', '{"Part Number":"22011M67K42","Part Type":"Clutch Pressure Set","Listed Models":"ALTO K10","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/clutch-set-new-wagon-r/22011m67k42","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/clutch-set-new-wagon-r/media_1d93c3224ca217a386af714b5b439773242a24120.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1d93c3224ca217a386af714b5b439773242a24120.jpg', '/images/parts/clutch-kit.jpg'),
    ('CLUTCH SET', 'clutch-set-22011m76ma0', 'CLUTCH SET (Clutch Pressure Set) — Part No: 22011M76MA0. Compatible models: CELERIO.', 'MSGP-22011M76MA0', '22011M76MA0', '22011M76MA0', 'clutch-pressure-set', 2088, 'Clutch Pressure Set', '{"Part Number":"22011M76MA0","Part Type":"Clutch Pressure Set","Listed Models":"CELERIO","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/clutch-set/22011m76ma0"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_1ee1809e9ed71d0fc8330552b3ae93fca21258f86.jpg', '/images/parts/clutch-kit.jpg'),
    ('CLUTCH SET', 'clutch-set-22011m77p00', 'CLUTCH SET (Clutch Pressure Set) — Part No: 22011M77P00. Compatible models: SUPER CARRY.', 'MSGP-22011M77P00', '22011M77P00', '22011M77P00', 'clutch-pressure-set', 2750, 'Clutch Pressure Set', '{"Part Number":"22011M77P00","Part Type":"Clutch Pressure Set","Listed Models":"SUPER CARRY","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/clutch-set/22011m77p00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/clutch-set/media_1a003ceed705099c949835b997fbd891240b0b748.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1a003ceed705099c949835b997fbd891240b0b748.jpg', '/images/parts/clutch-kit.jpg'),
    ('CLUTCH SET', 'clutch-set-22011m78l00', 'CLUTCH SET (Clutch Pressure Set) — Part No: 22011M78L00. Compatible models: SUPER CARRY.', 'MSGP-22011M78L00', '22011M78L00', '22011M78L00', 'clutch-pressure-set', 2650, 'Clutch Pressure Set', '{"Part Number":"22011M78L00","Part Type":"Clutch Pressure Set","Listed Models":"SUPER CARRY","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/clutch-set/22011m78l00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/clutch-set/media_19bbc9c9aaab37f2e46eee10f429236598e53baff.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_19bbc9c9aaab37f2e46eee10f429236598e53baff.jpg', '/images/parts/clutch-kit.jpg'),
    ('PLUG OIL DRAIN', 'plug-oil-drain-1151863j20', 'PLUG OIL DRAIN (Drain plug & gasket) — Part No: 11518-63J20. Compatible models: BALENO, BREZZA, CELERIO, DZIRE, ERTIGA, GRAND VITARA, IGNIS, RITZ, S-PRESSO, SWIFT, SX4, WagonR, XL6.', 'MSGP-11518-63J20', '11518-63J20', '11518-63J20', 'drain-plug-gasket', 120, 'Drain plug & gasket', '{"Part Number":"11518-63J20","Part Type":"Drain plug & gasket","Listed Models":"BALENO, BREZZA, CELERIO, DZIRE, ERTIGA, GRAND VITARA, IGNIS, RITZ, S-PRESSO, SWIFT, SX4, WagonR, XL6","Models Count":"13","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/plug-oil-drain/11518-63j20","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/plug-oil-drain/media_1850c1d3cc1cd8aee107a30d073f30ee7c37d364d.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 100, '/images/parts/msgp/media_1850c1d3cc1cd8aee107a30d073f30ee7c37d364d.jpg', '/images/parts/msgp/media_1850c1d3cc1cd8aee107a30d073f30ee7c37d364d.jpg'),
    ('PLUG OIL DRAIN', 'plug-oil-drain-11518m63j30', 'PLUG OIL DRAIN (Drain plug & gasket) — Part No: 11518M63J30. Compatible models: ALTO K10, BALENO, BREZZA, CELERIO, CIAZ, DZIRE, ERTIGA, FRONX, IGNIS, JIMNY, RITZ, S-CROSS, S-PRESSO, SWIFT, VICTORIS, WagonR.', 'MSGP-11518M63J30', '11518M63J30', '11518M63J30', 'drain-plug-gasket', 49, 'Drain plug & gasket', '{"Part Number":"11518M63J30","Part Type":"Drain plug & gasket","Listed Models":"ALTO K10, BALENO, BREZZA, CELERIO, CIAZ, DZIRE, ERTIGA, FRONX, IGNIS, JIMNY, RITZ, S-CROSS, S-PRESSO, SWIFT, VICTORIS, WagonR","Models Count":"16","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/plug-oil-drain/11518m63j30"}'::jsonb, TRUE, 100, '/images/parts/msgp/media_1850c1d3cc1cd8aee107a30d073f30ee7c37d364d.jpg', '/images/parts/msgp/media_1850c1d3cc1cd8aee107a30d073f30ee7c37d364d.jpg'),
    ('O RING', 'o-ring-11518m68k00', 'O RING (Drain plug & gasket) — Part No: 11518M68K00. Compatible models: A-STAR, ALTO K10, BALENO, BREZZA, CELERIO, CIAZ, DZIRE, EECO, ERTIGA, GRAND VITARA, IGNIS, RITZ, S-CROSS, S-PRESSO, SUPER CARRY, SWIFT, VICTORIS, WagonR, XL6, ZEN ESTILO.', 'MSGP-11518M68K00', '11518M68K00', '11518M68K00', 'drain-plug-gasket', 6, 'Drain plug & gasket', '{"Part Number":"11518M68K00","Part Type":"Drain plug & gasket","Listed Models":"A-STAR, ALTO K10, BALENO, BREZZA, CELERIO, CIAZ, DZIRE, EECO, ERTIGA, GRAND VITARA, IGNIS, RITZ, S-CROSS, S-PRESSO, SUPER CARRY, SWIFT, VICTORIS, WagonR, XL6, ZEN ESTILO","Models Count":"20","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/o-ring/11518m68k00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/o-ring/media_10033ae348f409fc3bf8b06047e467d905483d6d2.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 100, '/images/parts/msgp/media_10033ae348f409fc3bf8b06047e467d905483d6d2.jpg', '/images/parts/msgp/media_1850c1d3cc1cd8aee107a30d073f30ee7c37d364d.jpg'),
    ('GASKET-DRAIN PLUG', 'gasket-drain-plug-11519m60m00', 'GASKET-DRAIN PLUG (Drain plug & gasket) — Part No: 11519M60M00. Compatible models: A-STAR, ALTO K10, CIAZ, DZIRE, EECO, ERTIGA, JIMNY, RITZ, SWIFT, SX4, WagonR, ZEN ESTILO.', 'MSGP-11519M60M00', '11519M60M00', '11519M60M00', 'drain-plug-gasket', 10, 'Drain plug & gasket', '{"Part Number":"11519M60M00","Part Type":"Drain plug & gasket","Listed Models":"A-STAR, ALTO K10, CIAZ, DZIRE, EECO, ERTIGA, JIMNY, RITZ, SWIFT, SX4, WagonR, ZEN ESTILO","Models Count":"12","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/gasket-drain-plug/11519m60m00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/gasket-drain-plug/media_1b2da001fa17f3ac24bb6259794690ded61f3bb3f.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 100, '/images/parts/msgp/media_1b2da001fa17f3ac24bb6259794690ded61f3bb3f.jpg', '/images/parts/msgp/media_1850c1d3cc1cd8aee107a30d073f30ee7c37d364d.jpg'),
    ('PLUG ASSEMBLY OIL DRAIN', 'plug-assembly-oil-drain-16590m86j00', 'PLUG ASSEMBLY OIL DRAIN (Drain plug & gasket) — Part No: 16590M86J00. Compatible models: BALENO, DZIRE, ERTIGA, IGNIS, RITZ, SWIFT.', 'MSGP-16590M86J00', '16590M86J00', '16590M86J00', 'drain-plug-gasket', 73, 'Drain plug & gasket', '{"Part Number":"16590M86J00","Part Type":"Drain plug & gasket","Listed Models":"BALENO, DZIRE, ERTIGA, IGNIS, RITZ, SWIFT","Models Count":"6","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/plug-assembly-oil-drain/16590m86j00"}'::jsonb, TRUE, 90, '/images/parts/msgp/media_10033ae348f409fc3bf8b06047e467d905483d6d2.jpg', '/images/parts/msgp/media_1850c1d3cc1cd8aee107a30d073f30ee7c37d364d.jpg'),
    ('DRAIN PLUG', 'drain-plug-16590m86j30', 'DRAIN PLUG (Drain plug & gasket) — Part No: 16590M86J30. Compatible models: BREZZA, CIAZ, DZIRE, ERTIGA, RITZ, S-CROSS, SWIFT, SX4.', 'MSGP-16590M86J30', '16590M86J30', '16590M86J30', 'drain-plug-gasket', 110, 'Drain plug & gasket', '{"Part Number":"16590M86J30","Part Type":"Drain plug & gasket","Listed Models":"BREZZA, CIAZ, DZIRE, ERTIGA, RITZ, S-CROSS, SWIFT, SX4","Models Count":"8","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/drain-plug/16590m86j30","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/drain-plug/media_16d8c2b1146001a941e81626d25765470d21605a1.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 100, '/images/parts/msgp/media_16d8c2b1146001a941e81626d25765470d21605a1.jpg', '/images/parts/msgp/media_1850c1d3cc1cd8aee107a30d073f30ee7c37d364d.jpg'),
    ('DISC FRONT BRAKE', 'disc-front-brake-55311m55k01', 'DISC FRONT BRAKE (Front Brake Disc) — Part No: 55311M55K01. Compatible models: BREZZA, GRAND VITARA, S-CROSS.', 'MSGP-55311M55K01', '55311M55K01', '55311M55K01', 'front-brake-disc', 1670, 'Front Brake Disc', '{"Part Number":"55311M55K01","Part Type":"Front Brake Disc","Listed Models":"BREZZA, GRAND VITARA, S-CROSS","Models Count":"3","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/disc-front-brake/55311m55k01","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/disc-front-brake/media_177680e242739e5feacecebb67db3a00e2845a7f1.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 90, '/images/parts/msgp/media_177680e242739e5feacecebb67db3a00e2845a7f1.jpg', '/images/parts/brake-disc.jpg'),
    ('DISC_FRONT BRAKE', 'disc-front-brake-55311m55t00', 'DISC_FRONT BRAKE (Front Brake Disc) — Part No: 55311M55T00. Compatible models: BALENO, DZIRE, FRONX, SWIFT.', 'MSGP-55311M55T00', '55311M55T00', '55311M55T00', 'front-brake-disc', 1680, 'Front Brake Disc', '{"Part Number":"55311M55T00","Part Type":"Front Brake Disc","Listed Models":"BALENO, DZIRE, FRONX, SWIFT","Models Count":"4","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/disc-front-brake/55311m55t00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/disc-front-brake/media_18dc8be4b1fd3ac786ae4ed7a3fd8bd0ccc86320a.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 95, '/images/parts/msgp/media_18dc8be4b1fd3ac786ae4ed7a3fd8bd0ccc86320a.jpg', '/images/parts/brake-disc.jpg'),
    ('FRONT BRAKE DISC', 'front-brake-disc-55311m60m00', 'FRONT BRAKE DISC (Front Brake Disc) — Part No: 55311M60M00. Compatible models: ERTIGA.', 'MSGP-55311M60M00', '55311M60M00', '55311M60M00', 'front-brake-disc', 1999, 'Front Brake Disc', '{"Part Number":"55311M60M00","Part Type":"Front Brake Disc","Listed Models":"ERTIGA","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/front-brake-disc/55311m60m00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/front-brake-disc/media_180d946b9b45a17636c8dfae37ba308b00b428514.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_180d946b9b45a17636c8dfae37ba308b00b428514.jpg', '/images/parts/brake-disc.jpg'),
    ('DISCFRONT BRAKE', 'discfront-brake-55311m62s00', 'DISCFRONT BRAKE (Front Brake Disc) — Part No: 55311M62S00. Compatible models: CELERIO, S-PRESSO.', 'MSGP-55311M62S00', '55311M62S00', '55311M62S00', 'front-brake-disc', 1100, 'Front Brake Disc', '{"Part Number":"55311M62S00","Part Type":"Front Brake Disc","Listed Models":"CELERIO, S-PRESSO","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/discfront-brake/55311m62s00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/discfront-brake/media_1c5c1540e2bff39683fa9af2c86b7f5ec69d8e3f4.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_1c5c1540e2bff39683fa9af2c86b7f5ec69d8e3f4.jpg', '/images/parts/brake-disc.jpg'),
    ('FRONT BRAKE DISC', 'front-brake-disc-55311m65l10', 'FRONT BRAKE DISC (Front Brake Disc) — Part No: 55311M65L10. Compatible models: ALTO K10, WagonR, ZEN ESTILO.', 'MSGP-55311M65L10', '55311M65L10', '55311M65L10', 'front-brake-disc', 1280, 'Front Brake Disc', '{"Part Number":"55311M65L10","Part Type":"Front Brake Disc","Listed Models":"ALTO K10, WagonR, ZEN ESTILO","Models Count":"3","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/front-brake-disc/55311m65l10","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/front-brake-disc/media_1c7dd9b43d67908c33b7cad6d1bb6e1641c01c1d3.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 90, '/images/parts/msgp/media_1c7dd9b43d67908c33b7cad6d1bb6e1641c01c1d3.jpg', '/images/parts/brake-disc.jpg'),
    ('DISC_ FRONT BRAKE', 'disc-front-brake-55311m65l11', 'DISC_ FRONT BRAKE (Front Brake Disc) — Part No: 55311M65L11. Compatible models: ALTO K10, WagonR.', 'MSGP-55311M65L11', '55311M65L11', '55311M65L11', 'front-brake-disc', 1370, 'Front Brake Disc', '{"Part Number":"55311M65L11","Part Type":"Front Brake Disc","Listed Models":"ALTO K10, WagonR","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/disc-front-brake/55311m65l11","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/disc-front-brake/media_1e317e476a85b7513cba6b0f900ebb390fcc2fbec.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_1e317e476a85b7513cba6b0f900ebb390fcc2fbec.jpg', '/images/parts/brake-disc.jpg'),
    ('FRONT BRAKE DISC', 'front-brake-disc-55311m65l21', 'FRONT BRAKE DISC (Front Brake Disc) — Part No: 55311M65L21. Compatible models: CELERIO, WagonR.', 'MSGP-55311M65L21', '55311M65L21', '55311M65L21', 'front-brake-disc', 1100, 'Front Brake Disc', '{"Part Number":"55311M65L21","Part Type":"Front Brake Disc","Listed Models":"CELERIO, WagonR","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/front-brake-disc/55311m65l21"}'::jsonb, FALSE, 70, '/images/parts/msgp/media_177680e242739e5feacecebb67db3a00e2845a7f1.jpg', '/images/parts/brake-disc.jpg'),
    ('DISCFRONT BRAKE', 'discfront-brake-55311m65m00', 'DISCFRONT BRAKE (Front Brake Disc) — Part No: 55311M65M00. Compatible models: BREZZA, VICTORIS.', 'MSGP-55311M65M00', '55311M65M00', '55311M65M00', 'front-brake-disc', 1499, 'Front Brake Disc', '{"Part Number":"55311M65M00","Part Type":"Front Brake Disc","Listed Models":"BREZZA, VICTORIS","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/discfront-brake/55311m65m00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/discfront-brake/media_11b50670b0292cf5a300859f9295e831dcee3b5f3.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_11b50670b0292cf5a300859f9295e831dcee3b5f3.jpg', '/images/parts/brake-disc.jpg'),
    ('FRONT BRAKE DISC', 'front-brake-disc-55311m66r00', 'FRONT BRAKE DISC (Front Brake Disc) — Part No: 55311M66R00. Compatible models: ALTO K10, IGNIS, S-PRESSO, WagonR.', 'MSGP-55311M66R00', '55311M66R00', '55311M66R00', 'front-brake-disc', 860, 'Front Brake Disc', '{"Part Number":"55311M66R00","Part Type":"Front Brake Disc","Listed Models":"ALTO K10, IGNIS, S-PRESSO, WagonR","Models Count":"4","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/front-brake-disc/55311m66r00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/front-brake-disc/media_1aa60ca6604c8d2d31ed75694248d65b16cd7db35.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 95, '/images/parts/msgp/media_1aa60ca6604c8d2d31ed75694248d65b16cd7db35.jpg', '/images/parts/brake-disc.jpg'),
    ('FRONT BRAKE DISC', 'front-brake-disc-55311m68p00', 'FRONT BRAKE DISC (Front Brake Disc) — Part No: 55311M68P00. Compatible models: BALENO, DZIRE, SWIFT.', 'MSGP-55311M68P00', '55311M68P00', '55311M68P00', 'front-brake-disc', 1150, 'Front Brake Disc', '{"Part Number":"55311M68P00","Part Type":"Front Brake Disc","Listed Models":"BALENO, DZIRE, SWIFT","Models Count":"3","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/front-brake-disc/55311m68p00"}'::jsonb, FALSE, 75, '/images/parts/msgp/media_18dc8be4b1fd3ac786ae4ed7a3fd8bd0ccc86320a.jpg', '/images/parts/brake-disc.jpg'),
    ('FRONT BRAKE DISC', 'front-brake-disc-55311m69p10', 'FRONT BRAKE DISC (Front Brake Disc) — Part No: 55311M69P10. Compatible models: BALENO.', 'MSGP-55311M69P10', '55311M69P10', '55311M69P10', 'front-brake-disc', 2230, 'Front Brake Disc', '{"Part Number":"55311M69P10","Part Type":"Front Brake Disc","Listed Models":"BALENO","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/front-brake-disc/55311m69p10","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/front-brake-disc/media_13b7a0025781bffd83e026a7cba46135b0c2358a2.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_13b7a0025781bffd83e026a7cba46135b0c2358a2.jpg', '/images/parts/brake-disc.jpg'),
    ('DISC_ FR BRAKE', 'disc-fr-brake-55311m69p20', 'DISC_ FR BRAKE (Front Brake Disc) — Part No: 55311M69P20. Compatible models: DZIRE, SWIFT.', 'MSGP-55311M69P20', '55311M69P20', '55311M69P20', 'front-brake-disc', 1899, 'Front Brake Disc', '{"Part Number":"55311M69P20","Part Type":"Front Brake Disc","Listed Models":"DZIRE, SWIFT","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/disc-fr-brake/55311m69p20"}'::jsonb, FALSE, 70, '/images/parts/msgp/media_180d946b9b45a17636c8dfae37ba308b00b428514.jpg', '/images/parts/brake-disc.jpg'),
    ('..BRACE_ LAMP SUPPORT LH', 'brace-lamp-support-lh-58714m68p00', '..BRACE_ LAMP SUPPORT LH (Front Bumper) — Part No: 58714M68P00. Compatible models: BALENO.', 'MSGP-58714M68P00', '58714M68P00', '58714M68P00', 'front-bumper', 189, 'Front Bumper', '{"Part Number":"58714M68P00","Part Type":"Front Bumper","Listed Models":"BALENO","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/brace-lamp-support-lh/58714m68p00"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_15c15db44da7059f218ad6d29791daa412107193b.jpg', '/images/parts/front-bumper.jpg'),
    ('ABSORBER_FR BUMPER LOWER_R', 'absorber-fr-bumper-lower-r-71121m74t00', 'ABSORBER_FR BUMPER LOWER_R (Front Bumper) — Part No: 71121M74T00. Compatible models: FRONX.', 'MSGP-71121M74T00', '71121M74T00', '71121M74T00', 'front-bumper', 64, 'Front Bumper', '{"Part Number":"71121M74T00","Part Type":"Front Bumper","Listed Models":"FRONX","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/absorber-fr-bumper-lower-r/71121m74t00"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_1420597ccf6a18bb7bc7b43efc9f8b5b0417573d7.jpg', '/images/parts/front-bumper.jpg'),
    ('BUMPER_FRONT', 'bumper-front-71711m50s005pk', 'BUMPER_FRONT (Front Bumper) — Part No: 71711M50S00-5PK. Compatible models: BALENO.', 'MSGP-71711M50S00-5PK', '71711M50S00-5PK', '71711M50S00-5PK', 'front-bumper', 2670, 'Front Bumper', '{"Part Number":"71711M50S00-5PK","Part Type":"Front Bumper","Listed Models":"BALENO","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/bumper-front/71711m50s00-5pk","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/bumper-front/media_15c15db44da7059f218ad6d29791daa412107193b.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_15c15db44da7059f218ad6d29791daa412107193b.jpg', '/images/parts/front-bumper.jpg'),
    ('FRONT BUMPER', 'front-bumper-71711m53m005pk', 'FRONT BUMPER (Front Bumper) — Part No: 71711M53M00-5PK. Compatible models: ALTO 800.', 'MSGP-71711M53M00-5PK', '71711M53M00-5PK', '71711M53M00-5PK', 'front-bumper', 1430, 'Front Bumper', '{"Part Number":"71711M53M00-5PK","Part Type":"Front Bumper","Listed Models":"ALTO 800","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/front-bumper/71711m53m00-5pk","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/front-bumper/media_1420597ccf6a18bb7bc7b43efc9f8b5b0417573d7.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1420597ccf6a18bb7bc7b43efc9f8b5b0417573d7.jpg', '/images/parts/front-bumper.jpg'),
    ('FRONT BUMPER', 'front-bumper-71711m53ma05pk', 'FRONT BUMPER (Front Bumper) — Part No: 71711M53MA0-5PK. Compatible models: ALTO 800.', 'MSGP-71711M53MA0-5PK', '71711M53MA0-5PK', '71711M53MA0-5PK', 'front-bumper', 1450, 'Front Bumper', '{"Part Number":"71711M53MA0-5PK","Part Type":"Front Bumper","Listed Models":"ALTO 800","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/front-bumper/71711m53ma0-5pk","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/front-bumper/media_113bc28f9ad3687c904338120a8f67e49ba1de57c.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_113bc28f9ad3687c904338120a8f67e49ba1de57c.jpg', '/images/parts/front-bumper.jpg'),
    ('BUMPER_FRONT', 'bumper-front-71711m53mb05pk', 'BUMPER_FRONT (Front Bumper) — Part No: 71711M53MB0-5PK. Compatible models: ALTO 800.', 'MSGP-71711M53MB0-5PK', '71711M53MB0-5PK', '71711M53MB0-5PK', 'front-bumper', 1299, 'Front Bumper', '{"Part Number":"71711M53MB0-5PK","Part Type":"Front Bumper","Listed Models":"ALTO 800","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/bumper-front/71711m53mb0-5pk","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/bumper-front/media_1b3f11ac6f489ac1d414b378e749daaac749c2721.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1b3f11ac6f489ac1d414b378e749daaac749c2721.jpg', '/images/parts/front-bumper.jpg'),
    ('FRONT BUMPER', 'front-bumper-71711m76m105pk', 'FRONT BUMPER (Front Bumper) — Part No: 71711M76M10-5PK. Compatible models: CELERIO.', 'MSGP-71711M76M10-5PK', '71711M76M10-5PK', '71711M76M10-5PK', 'front-bumper', 2030, 'Front Bumper', '{"Part Number":"71711M76M10-5PK","Part Type":"Front Bumper","Listed Models":"CELERIO","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/front-bumper/71711m76m10-5pk","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/front-bumper/media_1b6846982c8c49ec9177f1badbbbba2cb6cb348c4.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1b6846982c8c49ec9177f1badbbbba2cb6cb348c4.jpg', '/images/parts/front-bumper.jpg'),
    ('ARM_STEERING KNUCKLE_R', 'arm-steering-knuckle-r-45121m77p00', 'ARM_STEERING KNUCKLE_R (Front Suspension Arms) — Part No: 45121M77P00. Compatible models: SUPER CARRY.', 'MSGP-45121M77P00', '45121M77P00', '45121M77P00', 'front-suspension-arms', 318, 'Front Suspension Arms', '{"Part Number":"45121M77P00","Part Type":"Front Suspension Arms","Listed Models":"SUPER CARRY","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/arm-steering-knuckle-r/45121m77p00"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_1db860d9f4f852bee06ee3eff0d3c73871988b024.jpg', '/images/parts/msgp/media_1db860d9f4f852bee06ee3eff0d3c73871988b024.jpg'),
    ('ARM_STEERING KNUCKLE_L', 'arm-steering-knuckle-l-45161m77p00', 'ARM_STEERING KNUCKLE_L (Front Suspension Arms) — Part No: 45161M77P00. Compatible models: SUPER CARRY.', 'MSGP-45161M77P00', '45161M77P00', '45161M77P00', 'front-suspension-arms', 318, 'Front Suspension Arms', '{"Part Number":"45161M77P00","Part Type":"Front Suspension Arms","Listed Models":"SUPER CARRY","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/arm-steering-knuckle-l/45161m77p00"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_13f0c73fa0e511835a2fa630fe409d27626272926.jpg', '/images/parts/msgp/media_1db860d9f4f852bee06ee3eff0d3c73871988b024.jpg'),
    ('FRONT SUSPENSION ARM ASSEMBLY - RIGHT/LEFT', 'front-suspension-arm-assembly-right-left-45200m50e21', 'FRONT SUSPENSION ARM ASSEMBLY - RIGHT/LEFT (Front Suspension Arms) — Part No: 45200M50E21. Compatible models: ALTO 800.', 'MSGP-45200M50E21', '45200M50E21', '45200M50E21', 'front-suspension-arms', 730, 'Front Suspension Arms', '{"Part Number":"45200M50E21","Part Type":"Front Suspension Arms","Listed Models":"ALTO 800","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/front-suspension-arm-assembly-right-left/45200m50e21","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/front-suspension-arm-assembly-right-left/media_1db860d9f4f852bee06ee3eff0d3c73871988b024.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1db860d9f4f852bee06ee3eff0d3c73871988b024.jpg', '/images/parts/msgp/media_1db860d9f4f852bee06ee3eff0d3c73871988b024.jpg'),
    ('ARM ASSEMBLY_FRONT SUSPENSION CONTROL', 'arm-assembly-front-suspension-control-45200m50e30', 'ARM ASSEMBLY_FRONT SUSPENSION CONTROL (Front Suspension Arms) — Part No: 45200M50E30. Compatible models: ALTO 800.', 'MSGP-45200M50E30', '45200M50E30', '45200M50E30', 'front-suspension-arms', 625, 'Front Suspension Arms', '{"Part Number":"45200M50E30","Part Type":"Front Suspension Arms","Listed Models":"ALTO 800","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/arm-assembly-front-suspension-control/45200m50e30"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_1b7ad1c78a2b1d595072c2163d18477c6e40e2a47.jpg', '/images/parts/msgp/media_1db860d9f4f852bee06ee3eff0d3c73871988b024.jpg'),
    ('FRONT SUSPENSION ARM ASSEMBLY - RIGHT/LEFT', 'front-suspension-arm-assembly-right-left-45200m50e41', 'FRONT SUSPENSION ARM ASSEMBLY - RIGHT/LEFT (Front Suspension Arms) — Part No: 45200M50E41. Compatible models: ALTO 800, ALTO K10.', 'MSGP-45200M50E41', '45200M50E41', '45200M50E41', 'front-suspension-arms', 730, 'Front Suspension Arms', '{"Part Number":"45200M50E41","Part Type":"Front Suspension Arms","Listed Models":"ALTO 800, ALTO K10","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/front-suspension-arm-assembly-right-left/45200m50e41","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/front-suspension-arm-assembly-right-left/media_13f0c73fa0e511835a2fa630fe409d27626272926.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_13f0c73fa0e511835a2fa630fe409d27626272926.jpg', '/images/parts/msgp/media_1db860d9f4f852bee06ee3eff0d3c73871988b024.jpg'),
    ('FRONT SUSPENSION ARM ASSEMBLY - RIGHT/LEFT', 'front-suspension-arm-assembly-right-left-45200m77p00', 'FRONT SUSPENSION ARM ASSEMBLY - RIGHT/LEFT (Front Suspension Arms) — Part No: 45200M77P00. Compatible models: SUPER CARRY.', 'MSGP-45200M77P00', '45200M77P00', '45200M77P00', 'front-suspension-arms', 740, 'Front Suspension Arms', '{"Part Number":"45200M77P00","Part Type":"Front Suspension Arms","Listed Models":"SUPER CARRY","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/front-suspension-arm-assembly-right-left/45200m77p00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/front-suspension-arm-assembly-right-left/media_1b7ad1c78a2b1d595072c2163d18477c6e40e2a47.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1b7ad1c78a2b1d595072c2163d18477c6e40e2a47.jpg', '/images/parts/msgp/media_1db860d9f4f852bee06ee3eff0d3c73871988b024.jpg'),
    ('FRONT SUSPENSION ARM ASSEMBLY - RIGHT/LEFT', 'front-suspension-arm-assembly-right-left-45200m79f21', 'FRONT SUSPENSION ARM ASSEMBLY - RIGHT/LEFT (Front Suspension Arms) — Part No: 45200M79F21. Compatible models: ZEN ESTILO.', 'MSGP-45200M79F21', '45200M79F21', '45200M79F21', 'front-suspension-arms', 620, 'Front Suspension Arms', '{"Part Number":"45200M79F21","Part Type":"Front Suspension Arms","Listed Models":"ZEN ESTILO","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/front-suspension-arm-assembly-right-left/45200m79f21","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/front-suspension-arm-assembly-right-left/media_1ad2606cb4dedcbb1c963a22af8e26611be07b0f9.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1ad2606cb4dedcbb1c963a22af8e26611be07b0f9.jpg', '/images/parts/msgp/media_1db860d9f4f852bee06ee3eff0d3c73871988b024.jpg'),
    ('FRONT SUSPENSION ARM ASSEMBLY - RIGHT', 'front-suspension-arm-assembly-right-4520154l20', 'FRONT SUSPENSION ARM ASSEMBLY - RIGHT (Front Suspension Arms) — Part No: 45201-54L20. Compatible models: SX4.', 'MSGP-45201-54L20', '45201-54L20', '45201-54L20', 'front-suspension-arms', 8390, 'Front Suspension Arms', '{"Part Number":"45201-54L20","Part Type":"Front Suspension Arms","Listed Models":"SX4","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/front-suspension-arm-assembly-right/45201-54l20","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/front-suspension-arm-assembly-right/media_1e4e406fbe6487e2a83a011883225515d0d8e1b86.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1e4e406fbe6487e2a83a011883225515d0d8e1b86.jpg', '/images/parts/msgp/media_1db860d9f4f852bee06ee3eff0d3c73871988b024.jpg'),
    ('FRONT SUSPENSION ARM ASSEMBLY - RIGHT', 'front-suspension-arm-assembly-right-45201m55r00', 'FRONT SUSPENSION ARM ASSEMBLY - RIGHT (Front Suspension Arms) — Part No: 45201M55R00. Compatible models: DZIRE, SWIFT.', 'MSGP-45201M55R00', '45201M55R00', '45201M55R00', 'front-suspension-arms', 1460, 'Front Suspension Arms', '{"Part Number":"45201M55R00","Part Type":"Front Suspension Arms","Listed Models":"DZIRE, SWIFT","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/front-suspension-arm-assembly-right/45201m55r00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/front-suspension-arm-assembly-right/media_16c3cff1742b0c1cc46140bc6ea1e411e3b52354d.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_16c3cff1742b0c1cc46140bc6ea1e411e3b52354d.jpg', '/images/parts/msgp/media_1db860d9f4f852bee06ee3eff0d3c73871988b024.jpg'),
    ('FRONT SUSPENSION ARM ASSEMBLY - RIGHT', 'front-suspension-arm-assembly-right-45201m60m01', 'FRONT SUSPENSION ARM ASSEMBLY - RIGHT (Front Suspension Arms) — Part No: 45201M60M01. Compatible models: ERTIGA.', 'MSGP-45201M60M01', '45201M60M01', '45201M60M01', 'front-suspension-arms', 2680, 'Front Suspension Arms', '{"Part Number":"45201M60M01","Part Type":"Front Suspension Arms","Listed Models":"ERTIGA","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/front-suspension-arm-assembly-right/45201m60m01","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/front-suspension-arm-assembly-right/media_176a25523a28260cb7fbdf8374c33b191ba648f62.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_176a25523a28260cb7fbdf8374c33b191ba648f62.jpg', '/images/parts/msgp/media_1db860d9f4f852bee06ee3eff0d3c73871988b024.jpg'),
    ('ARM ASSY_FRONT SUSPENSION_R', 'arm-assy-front-suspension-r-45201m62s01', 'ARM ASSY_FRONT SUSPENSION_R (Front Suspension Arms) — Part No: 45201M62S01. Compatible models: ALTO K10, S-PRESSO.', 'MSGP-45201M62S01', '45201M62S01', '45201M62S01', 'front-suspension-arms', 1199, 'Front Suspension Arms', '{"Part Number":"45201M62S01","Part Type":"Front Suspension Arms","Listed Models":"ALTO K10, S-PRESSO","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/arm-assy-front-suspension-r/45201m62s01","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/arm-assy-front-suspension-r/media_1ec28faa1b76f8869899b0ddb88193776b6eb3add.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_1ec28faa1b76f8869899b0ddb88193776b6eb3add.jpg', '/images/parts/msgp/media_1db860d9f4f852bee06ee3eff0d3c73871988b024.jpg'),
    ('FUEL FILTER ASSEMBLY', 'fuel-filter-assembly-15140m62s00', 'FUEL FILTER ASSEMBLY (Fuel Filter) — Part No: 15140M62S00. Compatible models: S-PRESSO.', 'MSGP-15140M62S00', '15140M62S00', '15140M62S00', 'fuel-filter', 270, 'Fuel Filter', '{"Part Number":"15140M62S00","Part Type":"Fuel Filter","Listed Models":"S-PRESSO","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/fuel-filter-assembly/15140m62s00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/fuel-filter-assembly/media_13a7d192a019de52e8e2e04905ace5291d85258f8.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_13a7d192a019de52e8e2e04905ace5291d85258f8.jpg', '/images/parts/fuel-filter.jpg'),
    ('FUEL FILTER ASSEMBLY', 'fuel-filter-assembly-15140m76m00', 'FUEL FILTER ASSEMBLY (Fuel Filter) — Part No: 15140M76M00. Compatible models: CELERIO.', 'MSGP-15140M76M00', '15140M76M00', '15140M76M00', 'fuel-filter', 765, 'Fuel Filter', '{"Part Number":"15140M76M00","Part Type":"Fuel Filter","Listed Models":"CELERIO","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/fuel-filter-assembly/15140m76m00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/fuel-filter-assembly/media_1392ea672a25832672356fcc4a7b23f1dc222c8a5.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1392ea672a25832672356fcc4a7b23f1dc222c8a5.jpg', '/images/parts/fuel-filter.jpg'),
    ('FLANGE SUB ASSEMBLY_WITH FUEL FILTER', 'flange-sub-assembly-with-fuel-filter-15310m75t00', 'FLANGE SUB ASSEMBLY_WITH FUEL FILTER (Fuel Filter) — Part No: 15310M75T00. Compatible models: DZIRE, SWIFT.', 'MSGP-15310M75T00', '15310M75T00', '15310M75T00', 'fuel-filter', 1240, 'Fuel Filter', '{"Part Number":"15310M75T00","Part Type":"Fuel Filter","Listed Models":"DZIRE, SWIFT","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/flange-sub-assembly-with-fuel-filter/15310m75t00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/flange-sub-assembly-with-fuel-filter/media_124f73c40baf3f0b6c43aaf124ea914e3f0ac02b0.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_124f73c40baf3f0b6c43aaf124ea914e3f0ac02b0.jpg', '/images/parts/fuel-filter.jpg'),
    ('FUEL FILTER ASSEMBLY', 'fuel-filter-assembly-1541080ja0', 'FUEL FILTER ASSEMBLY (Fuel Filter) — Part No: 15410-80JA0. Compatible models: SX4.', 'MSGP-15410-80JA0', '15410-80JA0', '15410-80JA0', 'fuel-filter', 1595, 'Fuel Filter', '{"Part Number":"15410-80JA0","Part Type":"Fuel Filter","Listed Models":"SX4","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/fuel-filter-assembly/15410-80ja0"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_13a7d192a019de52e8e2e04905ace5291d85258f8.jpg', '/images/parts/fuel-filter.jpg'),
    ('FUEL FILTER ASSEMBLY', 'fuel-filter-assembly-15410m53m00', 'FUEL FILTER ASSEMBLY (Fuel Filter) — Part No: 15410M53M00. Compatible models: ALTO 800, ALTO K10.', 'MSGP-15410M53M00', '15410M53M00', '15410M53M00', 'fuel-filter', 340, 'Fuel Filter', '{"Part Number":"15410M53M00","Part Type":"Fuel Filter","Listed Models":"ALTO 800, ALTO K10","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/fuel-filter-assembly/15410m53m00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/fuel-filter-assembly/media_108f1abde1d4af4565fd7cf92761343f648dc45f2.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_108f1abde1d4af4565fd7cf92761343f648dc45f2.jpg', '/images/parts/fuel-filter.jpg'),
    ('FUEL FILTER ASSEMBLY', 'fuel-filter-assembly-15410m55kd2', 'FUEL FILTER ASSEMBLY (Fuel Filter) — Part No: 15410M55KD2. Compatible models: S-CROSS, SX4.', 'MSGP-15410M55KD2', '15410M55KD2', '15410M55KD2', 'fuel-filter', 3710, 'Fuel Filter', '{"Part Number":"15410M55KD2","Part Type":"Fuel Filter","Listed Models":"S-CROSS, SX4","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/fuel-filter-assembly/15410m55kd2","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/fuel-filter-assembly/media_1f28233873712950bc8f4a2fd6c8aaab9fb4ec56e.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_1f28233873712950bc8f4a2fd6c8aaab9fb4ec56e.jpg', '/images/parts/fuel-filter.jpg'),
    ('FUEL FILTER ASSEMBLY', 'fuel-filter-assembly-15410m60m00', 'FUEL FILTER ASSEMBLY (Fuel Filter) — Part No: 15410M60M00. Compatible models: ERTIGA.', 'MSGP-15410M60M00', '15410M60M00', '15410M60M00', 'fuel-filter', 515, 'Fuel Filter', '{"Part Number":"15410M60M00","Part Type":"Fuel Filter","Listed Models":"ERTIGA","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/fuel-filter-assembly/15410m60m00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/fuel-filter-assembly/media_1cf5977a6789540fa049ce7297793ad20877868f1.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1cf5977a6789540fa049ce7297793ad20877868f1.jpg', '/images/parts/fuel-filter.jpg'),
    ('FUEL FILTER ASSEMBLY', 'fuel-filter-assembly-15410m65mc0', 'FUEL FILTER ASSEMBLY (Fuel Filter) — Part No: 15410M65MC0. Compatible models: BREZZA, S-CROSS.', 'MSGP-15410M65MC0', '15410M65MC0', '15410M65MC0', 'fuel-filter', 550, 'Fuel Filter', '{"Part Number":"15410M65MC0","Part Type":"Fuel Filter","Listed Models":"BREZZA, S-CROSS","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/fuel-filter-assembly/15410m65mc0","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/fuel-filter-assembly/media_1c76ed395b5458b1452d7009de1674cc1b729bb05.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_1c76ed395b5458b1452d7009de1674cc1b729bb05.jpg', '/images/parts/fuel-filter.jpg'),
    ('FUEL FILTER ASSEMBLY', 'fuel-filter-assembly-15410m66r50', 'FUEL FILTER ASSEMBLY (Fuel Filter) — Part No: 15410M66R50. Compatible models: IGNIS.', 'MSGP-15410M66R50', '15410M66R50', '15410M66R50', 'fuel-filter', 1865, 'Fuel Filter', '{"Part Number":"15410M66R50","Part Type":"Fuel Filter","Listed Models":"IGNIS","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/fuel-filter-assembly/15410m66r50","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/fuel-filter-assembly/media_1c9e9861d9fa6511cb5d239c4cea67c1a5433b888.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1c9e9861d9fa6511cb5d239c4cea67c1a5433b888.jpg', '/images/parts/fuel-filter.jpg'),
    ('FUEL FILTER ASSEMBLY', 'fuel-filter-assembly-15410m68p00', 'FUEL FILTER ASSEMBLY (Fuel Filter) — Part No: 15410M68P00. Compatible models: BALENO, CELERIO, DZIRE, IGNIS, SWIFT, WagonR.', 'MSGP-15410M68P00', '15410M68P00', '15410M68P00', 'fuel-filter', 299, 'Fuel Filter', '{"Part Number":"15410M68P00","Part Type":"Fuel Filter","Listed Models":"BALENO, CELERIO, DZIRE, IGNIS, SWIFT, WagonR","Models Count":"6","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/fuel-filter-assembly/15410m68p00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/fuel-filter-assembly/media_13775379a75ec5e625b54d4ff2b967542cba5338b.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 100, '/images/parts/msgp/media_13775379a75ec5e625b54d4ff2b967542cba5338b.jpg', '/images/parts/fuel-filter.jpg'),
    ('FUEL FILTER ASSEMBLY', 'fuel-filter-assembly-15410m69p00', 'FUEL FILTER ASSEMBLY (Fuel Filter) — Part No: 15410M69P00. Compatible models: BALENO, DZIRE, SWIFT.', 'MSGP-15410M69P00', '15410M69P00', '15410M69P00', 'fuel-filter', 3300, 'Fuel Filter', '{"Part Number":"15410M69P00","Part Type":"Fuel Filter","Listed Models":"BALENO, DZIRE, SWIFT","Models Count":"3","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/fuel-filter-assembly/15410m69p00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/fuel-filter-assembly/media_13a10b56f688fb5ffe6cc95cacd6ca9bbf59cb088.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 90, '/images/parts/msgp/media_13a10b56f688fb5ffe6cc95cacd6ca9bbf59cb088.jpg', '/images/parts/fuel-filter.jpg'),
    ('FUEL FILTER ASSEMBLY', 'fuel-filter-assembly-15410m72r00', 'FUEL FILTER ASSEMBLY (Fuel Filter) — Part No: 15410M72R00. Compatible models: ERTIGA, XL6.', 'MSGP-15410M72R00', '15410M72R00', '15410M72R00', 'fuel-filter', 565, 'Fuel Filter', '{"Part Number":"15410M72R00","Part Type":"Fuel Filter","Listed Models":"ERTIGA, XL6","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/fuel-filter-assembly/15410m72r00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/fuel-filter-assembly/media_171f1a91b26612fce98fe55c3bef0a3bd6bb33ee7.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_171f1a91b26612fce98fe55c3bef0a3bd6bb33ee7.jpg', '/images/parts/fuel-filter.jpg'),
    ('FUEL FILTER ASSEMBLY', 'fuel-filter-assembly-15410m72r50', 'FUEL FILTER ASSEMBLY (Fuel Filter) — Part No: 15410M72R50. Compatible models: ERTIGA.', 'MSGP-15410M72R50', '15410M72R50', '15410M72R50', 'fuel-filter', 585, 'Fuel Filter', '{"Part Number":"15410M72R50","Part Type":"Fuel Filter","Listed Models":"ERTIGA","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/fuel-filter-assembly/15410m72r50","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/fuel-filter-assembly/media_1b3007ee9bacb03f9cb3bd265592469458e815ed9.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1b3007ee9bacb03f9cb3bd265592469458e815ed9.jpg', '/images/parts/fuel-filter.jpg'),
    ('FLANGE SUB ASSEMBLY FUEL FILTER', 'flange-sub-assembly-fuel-filter-1531076t80', 'FLANGE SUB ASSEMBLY FUEL FILTER (Fuel Filter Assembly) — Part No: 15310-76T80. Compatible models: GRAND VITARA, VICTORIS.', 'MSGP-15310-76T80', '15310-76T80', '15310-76T80', 'fuel-filter-assembly', 6475, 'Fuel Filter Assembly', '{"Part Number":"15310-76T80","Part Type":"Fuel Filter Assembly","Listed Models":"GRAND VITARA, VICTORIS","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/flange-sub-assembly-fuel-filter/15310-76t80"}'::jsonb, FALSE, 70, '/images/parts/msgp/media_1fadd8135e90a9f80f0ec6cefe6973e8213f1c20d.jpg', '/images/parts/fuel-filter.jpg'),
    ('FILTER FUEL', 'filter-fuel-15310m76t00', 'FILTER FUEL (Fuel Filter Assembly) — Part No: 15310M76T00. Compatible models: GRAND VITARA, VICTORIS.', 'MSGP-15310M76T00', '15310M76T00', '15310M76T00', 'fuel-filter-assembly', 5450, 'Fuel Filter Assembly', '{"Part Number":"15310M76T00","Part Type":"Fuel Filter Assembly","Listed Models":"GRAND VITARA, VICTORIS","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/filter-fuel/15310m76t00"}'::jsonb, FALSE, 70, '/images/parts/msgp/media_1bf049d84b7ddd833a4058d7642577dd2c5c5f0f1.jpg', '/images/parts/fuel-filter.jpg'),
    ('FUEL FILTER ASSEMBLY', 'fuel-filter-assembly-15410m60m52', 'FUEL FILTER ASSEMBLY (Fuel Filter Assembly) — Part No: 15410M60M52. Compatible models: CIAZ, DZIRE, ERTIGA, SWIFT.', 'MSGP-15410M60M52', '15410M60M52', '15410M60M52', 'fuel-filter-assembly', 3465, 'Fuel Filter Assembly', '{"Part Number":"15410M60M52","Part Type":"Fuel Filter Assembly","Listed Models":"CIAZ, DZIRE, ERTIGA, SWIFT","Models Count":"4","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/fuel-filter-assembly/15410m60m52","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/fuel-filter-assembly/media_1fadd8135e90a9f80f0ec6cefe6973e8213f1c20d.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 95, '/images/parts/msgp/media_1fadd8135e90a9f80f0ec6cefe6973e8213f1c20d.jpg', '/images/parts/fuel-filter.jpg'),
    ('FILTER CNG', 'filter-cng-15410m60ma1', 'FILTER CNG (Fuel Filter Assembly) — Part No: 15410M60MA1. Compatible models: ALTO 800, ALTO K10, CELERIO, DZIRE, ERTIGA, GRAND VITARA, S-PRESSO, SUPER CARRY, VICTORIS, WagonR.', 'MSGP-15410M60MA1', '15410M60MA1', '15410M60MA1', 'fuel-filter-assembly', 1250, 'Fuel Filter Assembly', '{"Part Number":"15410M60MA1","Part Type":"Fuel Filter Assembly","Listed Models":"ALTO 800, ALTO K10, CELERIO, DZIRE, ERTIGA, GRAND VITARA, S-PRESSO, SUPER CARRY, VICTORIS, WagonR","Models Count":"10","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/filter-cng/15410m60ma1"}'::jsonb, TRUE, 100, '/images/parts/msgp/media_11f3a70cac6c039950c8de357a9ac0e8746b0eee2.jpg', '/images/parts/fuel-filter.jpg'),
    ('FUEL FILTER', 'fuel-filter-15410m66t00', 'FUEL FILTER (Fuel Filter Assembly) — Part No: 15410M66T00. Compatible models: BREZZA.', 'MSGP-15410M66T00', '15410M66T00', '15410M66T00', 'fuel-filter-assembly', 410, 'Fuel Filter Assembly', '{"Part Number":"15410M66T00","Part Type":"Fuel Filter Assembly","Listed Models":"BREZZA","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/fuel-filter/15410m66t00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/fuel-filter/media_1bf049d84b7ddd833a4058d7642577dd2c5c5f0f1.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1bf049d84b7ddd833a4058d7642577dd2c5c5f0f1.jpg', '/images/parts/fuel-filter.jpg'),
    ('FUEL FILTER AASSEMBLY (CNG)', 'fuel-filter-aassembly-cng-15410m67l71', 'FUEL FILTER AASSEMBLY (CNG) (Fuel Filter Assembly) — Part No: 15410M67L71. Compatible models: EECO, ERTIGA.', 'MSGP-15410M67L71', '15410M67L71', '15410M67L71', 'fuel-filter-assembly', 999, 'Fuel Filter Assembly', '{"Part Number":"15410M67L71","Part Type":"Fuel Filter Assembly","Listed Models":"EECO, ERTIGA","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/fuel-filter-aassembly-cng/15410m67l71","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/fuel-filter-aassembly-cng/media_11f3a70cac6c039950c8de357a9ac0e8746b0eee2.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_11f3a70cac6c039950c8de357a9ac0e8746b0eee2.jpg', '/images/parts/fuel-filter.jpg'),
    ('FUEL FILTER ASSEMBLY', 'fuel-filter-assembly-15410m75j01', 'FUEL FILTER ASSEMBLY (Fuel Filter Assembly) — Part No: 15410M75J01. Compatible models: DZIRE, RITZ.', 'MSGP-15410M75J01', '15410M75J01', '15410M75J01', 'fuel-filter-assembly', 375, 'Fuel Filter Assembly', '{"Part Number":"15410M75J01","Part Type":"Fuel Filter Assembly","Listed Models":"DZIRE, RITZ","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/fuel-filter-assembly/15410m75j01","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/fuel-filter-assembly/media_12ca685f5e753d52e3d31012a9b6a3528b4763a7d.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_12ca685f5e753d52e3d31012a9b6a3528b4763a7d.jpg', '/images/parts/fuel-filter.jpg'),
    ('FUEL FILTER ASSEMBLY', 'fuel-filter-assembly-15410m79f01', 'FUEL FILTER ASSEMBLY (Fuel Filter Assembly) — Part No: 15410M79F01. Compatible models: A-STAR, ALTO 800, ALTO K10, WagonR, ZEN ESTILO.', 'MSGP-15410M79F01', '15410M79F01', '15410M79F01', 'fuel-filter-assembly', 345, 'Fuel Filter Assembly', '{"Part Number":"15410M79F01","Part Type":"Fuel Filter Assembly","Listed Models":"A-STAR, ALTO 800, ALTO K10, WagonR, ZEN ESTILO","Models Count":"5","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/fuel-filter-assembly/15410m79f01","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/fuel-filter-assembly/media_178a110c3ea9e627d637938248f989e90c3700c5b.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 100, '/images/parts/msgp/media_178a110c3ea9e627d637938248f989e90c3700c5b.jpg', '/images/parts/fuel-filter.jpg'),
    ('FUEL FILTER ASSEMBLY', 'fuel-filter-assembly-15410m79f10', 'FUEL FILTER ASSEMBLY (Fuel Filter Assembly) — Part No: 15410M79F10. Compatible models: ALTO 800, ALTO K10.', 'MSGP-15410M79F10', '15410M79F10', '15410M79F10', 'fuel-filter-assembly', 340, 'Fuel Filter Assembly', '{"Part Number":"15410M79F10","Part Type":"Fuel Filter Assembly","Listed Models":"ALTO 800, ALTO K10","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/fuel-filter-assembly/15410m79f10","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/fuel-filter-assembly/media_194b252368153dbb5e67c088bcfd9279b8842ad50.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_194b252368153dbb5e67c088bcfd9279b8842ad50.jpg', '/images/parts/fuel-filter.jpg'),
    ('FUEL FILTER ASSEMBLY', 'fuel-filter-assembly-15410m82p50', 'FUEL FILTER ASSEMBLY (Fuel Filter Assembly) — Part No: 15410M82P50. Compatible models: BREZZA.', 'MSGP-15410M82P50', '15410M82P50', '15410M82P50', 'fuel-filter-assembly', 3195, 'Fuel Filter Assembly', '{"Part Number":"15410M82P50","Part Type":"Fuel Filter Assembly","Listed Models":"BREZZA","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/fuel-filter-assembly/15410m82p50","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/fuel-filter-assembly/media_1ec4a4607e33300eb35194ccdcd5945371c196f48.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1ec4a4607e33300eb35194ccdcd5945371c196f48.jpg', '/images/parts/fuel-filter.jpg'),
    ('CABLE_GEAR SHIFT', 'cable-gear-shift-28300m55t00', 'CABLE_GEAR SHIFT (Gear Cable) — Part No: 28300M55T00. Compatible models: BALENO.', 'MSGP-28300M55T00', '28300M55T00', '28300M55T00', 'gear-cable', 1839, 'Gear Cable', '{"Part Number":"28300M55T00","Part Type":"Gear Cable","Listed Models":"BALENO","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/cable-gear-shift/28300m55t00"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_141face7205225b501a1c7ee0e3119c89c8b74459.jpg', '/images/parts/msgp/media_141face7205225b501a1c7ee0e3119c89c8b74459.jpg'),
    ('PLUG_ GLOW', 'plug-glow-18550m79j81', 'PLUG_ GLOW (Glow Plug) — Part No: 18550M79J81. Compatible models: S-CROSS.', 'MSGP-18550M79J81', '18550M79J81', '18550M79J81', 'glow-plug', 1350, 'Glow Plug', '{"Part Number":"18550M79J81","Part Type":"Glow Plug","Listed Models":"S-CROSS","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/plug-glow/18550m79j81","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/plug-glow/media_190b82fa3cebbc8b2a82ee739afb8a5bd636b98f6.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_190b82fa3cebbc8b2a82ee739afb8a5bd636b98f6.jpg', '/images/parts/spark-plug.jpg'),
    ('PLUG_GLOW', 'plug-glow-18550m83m00', 'PLUG_GLOW (Glow Plug) — Part No: 18550M83M00. Compatible models: CELERIO, CIAZ, ERTIGA, SUPER CARRY.', 'MSGP-18550M83M00', '18550M83M00', '18550M83M00', 'glow-plug', 599, 'Glow Plug', '{"Part Number":"18550M83M00","Part Type":"Glow Plug","Listed Models":"CELERIO, CIAZ, ERTIGA, SUPER CARRY","Models Count":"4","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/plug-glow/18550m83m00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/plug-glow/media_1ce0e69815135ec82390257347ae012c4c0b1e57e.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 95, '/images/parts/msgp/media_1ce0e69815135ec82390257347ae012c4c0b1e57e.jpg', '/images/parts/spark-plug.jpg'),
    ('GLOW PLUG', 'glow-plug-18550m86j00', 'GLOW PLUG (Glow Plug) — Part No: 18550M86J00. Compatible models: BALENO, BREZZA, CIAZ, DZIRE, ERTIGA, IGNIS, RITZ, S-CROSS, SWIFT, SX4.', 'MSGP-18550M86J00', '18550M86J00', '18550M86J00', 'glow-plug', 699, 'Glow Plug', '{"Part Number":"18550M86J00","Part Type":"Glow Plug","Listed Models":"BALENO, BREZZA, CIAZ, DZIRE, ERTIGA, IGNIS, RITZ, S-CROSS, SWIFT, SX4","Models Count":"10","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/glow-plug/18550m86j00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/glow-plug/media_1e41511cfd7f7501ba9743b0a506acb984352383c.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 100, '/images/parts/msgp/media_1e41511cfd7f7501ba9743b0a506acb984352383c.jpg', '/images/parts/spark-plug.jpg'),
    ('CABLE COMP_PARKING BRAKE_R', 'cable-comp-parking-brake-r-54401m55r01', 'CABLE COMP_PARKING BRAKE_R (Hand Brake Cable) — Part No: 54401M55R01. Compatible models: SWIFT.', 'MSGP-54401M55R01', '54401M55R01', '54401M55R01', 'hand-brake-cable', 456, 'Hand Brake Cable', '{"Part Number":"54401M55R01","Part Type":"Hand Brake Cable","Listed Models":"SWIFT","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/cable-comp-parking-brake-r/54401m55r01","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/cable-comp-parking-brake-r/media_1dbca37e5a979827cf0624b40f360f854975228e7.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1dbca37e5a979827cf0624b40f360f854975228e7.jpg', '/images/parts/msgp/media_1dbca37e5a979827cf0624b40f360f854975228e7.jpg'),
    ('CABLE_PARKING BRAKE (RIGHT)', 'cable-parking-brake-right-54401m55t00', 'CABLE_PARKING BRAKE (RIGHT) (Hand Brake Cable) — Part No: 54401M55T00. Compatible models: BALENO, FRONX.', 'MSGP-54401M55T00', '54401M55T00', '54401M55T00', 'hand-brake-cable', 585, 'Hand Brake Cable', '{"Part Number":"54401M55T00","Part Type":"Hand Brake Cable","Listed Models":"BALENO, FRONX","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/cable-parking-brake-right/54401m55t00"}'::jsonb, FALSE, 70, '/images/parts/msgp/media_1dbca37e5a979827cf0624b40f360f854975228e7.jpg', '/images/parts/msgp/media_1dbca37e5a979827cf0624b40f360f854975228e7.jpg'),
    ('CABLE COMP_PARKING BRAKE_R', 'cable-comp-parking-brake-r-54401m62s00', 'CABLE COMP_PARKING BRAKE_R (Hand Brake Cable) — Part No: 54401M62S00. Compatible models: ALTO K10, S-PRESSO.', 'MSGP-54401M62S00', '54401M62S00', '54401M62S00', 'hand-brake-cable', 383, 'Hand Brake Cable', '{"Part Number":"54401M62S00","Part Type":"Hand Brake Cable","Listed Models":"ALTO K10, S-PRESSO","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/cable-comp-parking-brake-r/54401m62s00"}'::jsonb, FALSE, 70, '/images/parts/msgp/media_1317982c84ebe4575373eaef8dc0151c66b83d575.jpg', '/images/parts/msgp/media_1dbca37e5a979827cf0624b40f360f854975228e7.jpg'),
    ('CABLE COMP_PARKING BRAKE_R', 'cable-comp-parking-brake-r-54401m66r00', 'CABLE COMP_PARKING BRAKE_R (Hand Brake Cable) — Part No: 54401M66R00. Compatible models: IGNIS.', 'MSGP-54401M66R00', '54401M66R00', '54401M66R00', 'hand-brake-cable', 410, 'Hand Brake Cable', '{"Part Number":"54401M66R00","Part Type":"Hand Brake Cable","Listed Models":"IGNIS","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/cable-comp-parking-brake-r/54401m66r00"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_1dbca37e5a979827cf0624b40f360f854975228e7.jpg', '/images/parts/msgp/media_1dbca37e5a979827cf0624b40f360f854975228e7.jpg'),
    ('CABLE_PARKING BRAKE_R', 'cable-parking-brake-r-54401m68k00', 'CABLE_PARKING BRAKE_R (Hand Brake Cable) — Part No: 54401M68K00. Compatible models: A-STAR.', 'MSGP-54401M68K00', '54401M68K00', '54401M68K00', 'hand-brake-cable', 281, 'Hand Brake Cable', '{"Part Number":"54401M68K00","Part Type":"Hand Brake Cable","Listed Models":"A-STAR","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/cable-parking-brake-r/54401m68k00"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_1317982c84ebe4575373eaef8dc0151c66b83d575.jpg', '/images/parts/msgp/media_1dbca37e5a979827cf0624b40f360f854975228e7.jpg'),
    ('CABLE_ PARKING BRAKE RH', 'cable-parking-brake-rh-54401m68p10', 'CABLE_ PARKING BRAKE RH (Hand Brake Cable) — Part No: 54401M68P10. Compatible models: BALENO.', 'MSGP-54401M68P10', '54401M68P10', '54401M68P10', 'hand-brake-cable', 567, 'Hand Brake Cable', '{"Part Number":"54401M68P10","Part Type":"Hand Brake Cable","Listed Models":"BALENO","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/cable-parking-brake-rh/54401m68p10"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_1dbca37e5a979827cf0624b40f360f854975228e7.jpg', '/images/parts/msgp/media_1dbca37e5a979827cf0624b40f360f854975228e7.jpg'),
    ('CABLE_ PARKING BRAKE LH', 'cable-parking-brake-lh-54402m74l50', 'CABLE_ PARKING BRAKE LH (Hand Brake Cable) — Part No: 54402M74L50. Compatible models: DZIRE, SWIFT.', 'MSGP-54402M74L50', '54402M74L50', '54402M74L50', 'hand-brake-cable', 327, 'Hand Brake Cable', '{"Part Number":"54402M74L50","Part Type":"Hand Brake Cable","Listed Models":"DZIRE, SWIFT","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/cable-parking-brake-lh/54402m74l50","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/cable-parking-brake-lh/media_1317982c84ebe4575373eaef8dc0151c66b83d575.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_1317982c84ebe4575373eaef8dc0151c66b83d575.jpg', '/images/parts/msgp/media_1dbca37e5a979827cf0624b40f360f854975228e7.jpg'),
    ('LEVER ASSY_ PARKING BRAKE', 'lever-assy-parking-brake-54100m55r00c48', 'LEVER ASSY_ PARKING BRAKE (Hand Brake Lever) — Part No: 54100M55R00-C48. Compatible models: DZIRE, SWIFT.', 'MSGP-54100M55R00-C48', '54100M55R00-C48', '54100M55R00-C48', 'hand-brake-lever', 839, 'Hand Brake Lever', '{"Part Number":"54100M55R00-C48","Part Type":"Hand Brake Lever","Listed Models":"DZIRE, SWIFT","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/lever-assy-parking-brake/54100m55r00-c48","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/lever-assy-parking-brake/media_1d0dfa00dc23acf278b487f8566859b7804726803.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_1d0dfa00dc23acf278b487f8566859b7804726803.jpg', '/images/parts/msgp/media_1d0dfa00dc23acf278b487f8566859b7804726803.jpg'),
    ('LEVER ASSY_ PARKING BRAKE', 'lever-assy-parking-brake-54100m55r00gmn', 'LEVER ASSY_ PARKING BRAKE (Hand Brake Lever) — Part No: 54100M55R00-GMN. Compatible models: DZIRE.', 'MSGP-54100M55R00-GMN', '54100M55R00-GMN', '54100M55R00-GMN', 'hand-brake-lever', 830, 'Hand Brake Lever', '{"Part Number":"54100M55R00-GMN","Part Type":"Hand Brake Lever","Listed Models":"DZIRE","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/lever-assy-parking-brake/54100m55r00-gmn"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_1d0dfa00dc23acf278b487f8566859b7804726803.jpg', '/images/parts/msgp/media_1d0dfa00dc23acf278b487f8566859b7804726803.jpg'),
    ('LEVER ASSY_ PARKING BRAKE', 'lever-assy-parking-brake-54100m55r10v6n', 'LEVER ASSY_ PARKING BRAKE (Hand Brake Lever) — Part No: 54100M55R10-V6N. Compatible models: DZIRE.', 'MSGP-54100M55R10-V6N', '54100M55R10-V6N', '54100M55R10-V6N', 'hand-brake-lever', 802, 'Hand Brake Lever', '{"Part Number":"54100M55R10-V6N","Part Type":"Hand Brake Lever","Listed Models":"DZIRE","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/lever-assy-parking-brake/54100m55r10-v6n"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_1d0dfa00dc23acf278b487f8566859b7804726803.jpg', '/images/parts/msgp/media_1d0dfa00dc23acf278b487f8566859b7804726803.jpg'),
    ('LEVER ASSEMBLY_PARKING BRAKE (CHROME/BLACK)', 'lever-assembly-parking-brake-chrome-black-54100m55t01c48', 'LEVER ASSEMBLY_PARKING BRAKE (CHROME/BLACK) (Hand Brake Lever) — Part No: 54100M55T01-C48. Compatible models: BALENO, FRONX.', 'MSGP-54100M55T01-C48', '54100M55T01-C48', '54100M55T01-C48', 'hand-brake-lever', 1360, 'Hand Brake Lever', '{"Part Number":"54100M55T01-C48","Part Type":"Hand Brake Lever","Listed Models":"BALENO, FRONX","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/lever-assembly-parking-brake-chrome-black/54100m55t01-c48"}'::jsonb, FALSE, 70, '/images/parts/msgp/media_1d0dfa00dc23acf278b487f8566859b7804726803.jpg', '/images/parts/msgp/media_1d0dfa00dc23acf278b487f8566859b7804726803.jpg'),
    ('LEVER ASSEMBLY_PARKING BRAKE (BLACK)', 'lever-assembly-parking-brake-black-54100m55t115pk', 'LEVER ASSEMBLY_PARKING BRAKE (BLACK) (Hand Brake Lever) — Part No: 54100M55T11-5PK. Compatible models: BALENO, FRONX.', 'MSGP-54100M55T11-5PK', '54100M55T11-5PK', '54100M55T11-5PK', 'hand-brake-lever', 1291, 'Hand Brake Lever', '{"Part Number":"54100M55T11-5PK","Part Type":"Hand Brake Lever","Listed Models":"BALENO, FRONX","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/lever-assembly-parking-brake-black/54100m55t11-5pk"}'::jsonb, FALSE, 70, '/images/parts/msgp/media_1d0dfa00dc23acf278b487f8566859b7804726803.jpg', '/images/parts/msgp/media_1d0dfa00dc23acf278b487f8566859b7804726803.jpg'),
    ('LEVER ASSY_ PARKING BRAKE', 'lever-assy-parking-brake-54100m60m01c48', 'LEVER ASSY_ PARKING BRAKE (Hand Brake Lever) — Part No: 54100M60M01-C48. Compatible models: ERTIGA.', 'MSGP-54100M60M01-C48', '54100M60M01-C48', '54100M60M01-C48', 'hand-brake-lever', 738, 'Hand Brake Lever', '{"Part Number":"54100M60M01-C48","Part Type":"Hand Brake Lever","Listed Models":"ERTIGA","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/lever-assy-parking-brake/54100m60m01-c48"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_1d0dfa00dc23acf278b487f8566859b7804726803.jpg', '/images/parts/msgp/media_1d0dfa00dc23acf278b487f8566859b7804726803.jpg'),
    ('LEVER ASSY_ PARKING BRAKE', 'lever-assy-parking-brake-54100m68p03c48', 'LEVER ASSY_ PARKING BRAKE (Hand Brake Lever) — Part No: 54100M68P03-C48. Compatible models: BALENO, XL6.', 'MSGP-54100M68P03-C48', '54100M68P03-C48', '54100M68P03-C48', 'hand-brake-lever', 1005, 'Hand Brake Lever', '{"Part Number":"54100M68P03-C48","Part Type":"Hand Brake Lever","Listed Models":"BALENO, XL6","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/lever-assy-parking-brake/54100m68p03-c48"}'::jsonb, FALSE, 70, '/images/parts/msgp/media_1d0dfa00dc23acf278b487f8566859b7804726803.jpg', '/images/parts/msgp/media_1d0dfa00dc23acf278b487f8566859b7804726803.jpg'),
    ('LEVER ASSY_PARKING BRAKE', 'lever-assy-parking-brake-54100m69r00c48', 'LEVER ASSY_PARKING BRAKE (Hand Brake Lever) — Part No: 54100M69R00-C48. Compatible models: WagonR.', 'MSGP-54100M69R00-C48', '54100M69R00-C48', '54100M69R00-C48', 'hand-brake-lever', 894, 'Hand Brake Lever', '{"Part Number":"54100M69R00-C48","Part Type":"Hand Brake Lever","Listed Models":"WagonR","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/lever-assy-parking-brake/54100m69r00-c48"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_1d0dfa00dc23acf278b487f8566859b7804726803.jpg', '/images/parts/msgp/media_1d0dfa00dc23acf278b487f8566859b7804726803.jpg'),
    ('HEAD LAMP ASSEMBLY (RIGHT)', 'head-lamp-assembly-right-35100m55r10', 'HEAD LAMP ASSEMBLY (RIGHT) (Head Lamps) — Part No: 35100M55R10. Compatible models: DZIRE, SWIFT.', 'MSGP-35100M55R10', '35100M55R10', '35100M55R10', 'head-lamps', 2999, 'Head Lamps', '{"Part Number":"35100M55R10","Part Type":"Head Lamps","Listed Models":"DZIRE, SWIFT","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/head-lamp-assembly-right/35100m55r10","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/head-lamp-assembly-right/media_13061b8f28fdc69e9e3cf8a45fd4c41e5eac4394b.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_13061b8f28fdc69e9e3cf8a45fd4c41e5eac4394b.jpg', '/images/parts/headlight-assembly.jpg'),
    ('HEAD LAMP ASSEMBLY (RIGHT)', 'head-lamp-assembly-right-35100m55rb0', 'HEAD LAMP ASSEMBLY (RIGHT) (Head Lamps) — Part No: 35100M55RB0. Compatible models: DZIRE.', 'MSGP-35100M55RB0', '35100M55RB0', '35100M55RB0', 'head-lamps', 27250, 'Head Lamps', '{"Part Number":"35100M55RB0","Part Type":"Head Lamps","Listed Models":"DZIRE","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/head-lamp-assembly-right/35100m55rb0"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_13061b8f28fdc69e9e3cf8a45fd4c41e5eac4394b.jpg', '/images/parts/headlight-assembly.jpg'),
    ('HEADLAMP ASSEMBLY_RIGHT HAND', 'headlamp-assembly-right-hand-35100m55ua0', 'HEADLAMP ASSEMBLY_RIGHT HAND (Head Lamps) — Part No: 35100M55UA0. Compatible models: DZIRE.', 'MSGP-35100M55UA0', '35100M55UA0', '35100M55UA0', 'head-lamps', 13850, 'Head Lamps', '{"Part Number":"35100M55UA0","Part Type":"Head Lamps","Listed Models":"DZIRE","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/headlamp-assembly-right-hand/35100m55ua0","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/headlamp-assembly-right-hand/media_11578f3db36890813b7f7abc8f1eeff0c6bf4cfcb.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_11578f3db36890813b7f7abc8f1eeff0c6bf4cfcb.jpg', '/images/parts/headlight-assembly.jpg'),
    ('HEADLAMP ASSEMBLY (RIGHT)', 'headlamp-assembly-right-35100m66rb1', 'HEADLAMP ASSEMBLY (RIGHT) (Head Lamps) — Part No: 35100M66RB1. Compatible models: IGNIS.', 'MSGP-35100M66RB1', '35100M66RB1', '35100M66RB1', 'head-lamps', 19900, 'Head Lamps', '{"Part Number":"35100M66RB1","Part Type":"Head Lamps","Listed Models":"IGNIS","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/headlamp-assembly-right/35100m66rb1"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_11578f3db36890813b7f7abc8f1eeff0c6bf4cfcb.jpg', '/images/parts/headlight-assembly.jpg'),
    ('HEAD LAMP ASSEMBLY (RIGHT)', 'head-lamp-assembly-right-35100m66t00', 'HEAD LAMP ASSEMBLY (RIGHT) (Head Lamps) — Part No: 35100M66T00. Compatible models: BREZZA.', 'MSGP-35100M66T00', '35100M66T00', '35100M66T00', 'head-lamps', 7799, 'Head Lamps', '{"Part Number":"35100M66T00","Part Type":"Head Lamps","Listed Models":"BREZZA","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/head-lamp-assembly-right/35100m66t00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/head-lamp-assembly-right/media_18e93c336eff33cd120c07a22cd5528104c31b785.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_18e93c336eff33cd120c07a22cd5528104c31b785.jpg', '/images/parts/headlight-assembly.jpg'),
    ('HEAD LAMP ASSEMBLY (RIGHT)', 'head-lamp-assembly-right-35100m66t11', 'HEAD LAMP ASSEMBLY (RIGHT) (Head Lamps) — Part No: 35100M66T11. Compatible models: BREZZA.', 'MSGP-35100M66T11', '35100M66T11', '35100M66T11', 'head-lamps', 24999, 'Head Lamps', '{"Part Number":"35100M66T11","Part Type":"Head Lamps","Listed Models":"BREZZA","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/head-lamp-assembly-right/35100m66t11","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/head-lamp-assembly-right/media_1b033d71f1caf64804be6a3aad0fc52c8dbd15915.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1b033d71f1caf64804be6a3aad0fc52c8dbd15915.jpg', '/images/parts/headlight-assembly.jpg'),
    ('HEADLAMP ASSEMBLYRIGHT HAND SIDE', 'headlamp-assemblyright-hand-side-35100m71u00', 'HEADLAMP ASSEMBLYRIGHT HAND SIDE (Head Lamps) — Part No: 35100M71U00. Compatible models: VICTORIS.', 'MSGP-35100M71U00', '35100M71U00', '35100M71U00', 'head-lamps', 14300, 'Head Lamps', '{"Part Number":"35100M71U00","Part Type":"Head Lamps","Listed Models":"VICTORIS","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/headlamp-assemblyright-hand-side/35100m71u00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/headlamp-assemblyright-hand-side/media_1de6047e5d653248ac69ca1ae375e757975ad2353.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1de6047e5d653248ac69ca1ae375e757975ad2353.jpg', '/images/parts/headlight-assembly.jpg'),
    ('HEADLAMP ASSEMBLYRIGHT HAND SIDE', 'headlamp-assemblyright-hand-side-35100m71u10', 'HEADLAMP ASSEMBLYRIGHT HAND SIDE (Head Lamps) — Part No: 35100M71U10. Compatible models: VICTORIS.', 'MSGP-35100M71U10', '35100M71U10', '35100M71U10', 'head-lamps', 16500, 'Head Lamps', '{"Part Number":"35100M71U10","Part Type":"Head Lamps","Listed Models":"VICTORIS","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/headlamp-assemblyright-hand-side/35100m71u10","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/headlamp-assemblyright-hand-side/media_1122c35797914081b541e4ab09786650267733b13.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1122c35797914081b541e4ab09786650267733b13.jpg', '/images/parts/headlight-assembly.jpg'),
    ('HEAD LAMP ASSEMBLY (RIGHT)', 'head-lamp-assembly-right-35100m72s04', 'HEAD LAMP ASSEMBLY (RIGHT) (Head Lamps) — Part No: 35100M72S04. Compatible models: XL6.', 'MSGP-35100M72S04', '35100M72S04', '35100M72S04', 'head-lamps', 22500, 'Head Lamps', '{"Part Number":"35100M72S04","Part Type":"Head Lamps","Listed Models":"XL6","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/head-lamp-assembly-right/35100m72s04"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_18e93c336eff33cd120c07a22cd5528104c31b785.jpg', '/images/parts/headlight-assembly.jpg'),
    ('HEAD LAMP ASSEMBLY (RIGHT)', 'head-lamp-assembly-right-35100m75l00', 'HEAD LAMP ASSEMBLY (RIGHT) (Head Lamps) — Part No: 35100M75L00. Compatible models: DZIRE.', 'MSGP-35100M75L00', '35100M75L00', '35100M75L00', 'head-lamps', 3550, 'Head Lamps', '{"Part Number":"35100M75L00","Part Type":"Head Lamps","Listed Models":"DZIRE","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/head-lamp-assembly-right/35100m75l00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/head-lamp-assembly-right/media_1e722589b5414f04cbc9de71e256b12a6b713ee12.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1e722589b5414f04cbc9de71e256b12a6b713ee12.jpg', '/images/parts/headlight-assembly.jpg'),
    ('HEAD LAMP ASSEMBLY (RIGHT)', 'head-lamp-assembly-right-35100m76t03', 'HEAD LAMP ASSEMBLY (RIGHT) (Head Lamps) — Part No: 35100M76T03. Compatible models: GRAND VITARA.', 'MSGP-35100M76T03', '35100M76T03', '35100M76T03', 'head-lamps', 11650, 'Head Lamps', '{"Part Number":"35100M76T03","Part Type":"Head Lamps","Listed Models":"GRAND VITARA","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/head-lamp-assembly-right/35100m76t03"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_1b033d71f1caf64804be6a3aad0fc52c8dbd15915.jpg', '/images/parts/headlight-assembly.jpg'),
    ('UNIT HEAD LAMP (RIGHT)', 'unit-head-lamp-right-35121m68p00', 'UNIT HEAD LAMP (RIGHT) (Head Lamps) — Part No: 35121M68P00. Compatible models: BALENO.', 'MSGP-35121M68P00', '35121M68P00', '35121M68P00', 'head-lamps', 3790, 'Head Lamps', '{"Part Number":"35121M68P00","Part Type":"Head Lamps","Listed Models":"BALENO","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/unit-head-lamp-right/35121m68p00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/unit-head-lamp-right/media_1bd0fb12ad5cebb7ae1f4799e01c0b6f9435f6f0f.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1bd0fb12ad5cebb7ae1f4799e01c0b6f9435f6f0f.jpg', '/images/parts/headlight-assembly.jpg'),
    ('UNIT HEAD LAMP (LEFT)', 'unit-head-lamp-left-35321m60m00', 'UNIT HEAD LAMP (LEFT) (Head Lamps) — Part No: 35321M60M00. Compatible models: ERTIGA.', 'MSGP-35321M60M00', '35321M60M00', '35321M60M00', 'head-lamps', 2950, 'Head Lamps', '{"Part Number":"35321M60M00","Part Type":"Head Lamps","Listed Models":"ERTIGA","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/unit-head-lamp-left/35321m60m00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/unit-head-lamp-left/media_1d0388f71cdd4e3dd16bb619c68dc07831a748c15.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1d0388f71cdd4e3dd16bb619c68dc07831a748c15.jpg', '/images/parts/headlight-assembly.jpg'),
    ('STAND OIL FILTER', 'stand-oil-filter-11241m68k00', 'STAND OIL FILTER (Oil Filter) — Part No: 11241M68K00. Compatible models: A-STAR, ALTO K10, BREZZA, CELERIO, CIAZ, DZIRE, EECO, ERTIGA, RITZ, S-CROSS, S-PRESSO, SUPER CARRY, SWIFT, VICTORIS, WagonR, ZEN ESTILO.', 'MSGP-11241M68K00', '11241M68K00', '11241M68K00', 'oil-filter', 26, 'Oil Filter', '{"Part Number":"11241M68K00","Part Type":"Oil Filter","Listed Models":"A-STAR, ALTO K10, BREZZA, CELERIO, CIAZ, DZIRE, EECO, ERTIGA, RITZ, S-CROSS, S-PRESSO, SUPER CARRY, SWIFT, VICTORIS, WagonR, ZEN ESTILO","Models Count":"16","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/stand-oil-filter/11241m68k00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/stand-oil-filter/media_1a9adc234a43aa1e7f126d081f1ed1e08f42bcd37.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 100, '/images/parts/msgp/media_1a9adc234a43aa1e7f126d081f1ed1e08f42bcd37.jpg', '/images/parts/oil-filter.jpg'),
    ('OIL FILTER', 'oil-filter-1651082703', 'OIL FILTER (Oil Filter) — Part No: 16510-82703. Compatible models: BALENO.', 'MSGP-16510-82703', '16510-82703', '16510-82703', 'oil-filter', 810, 'Oil Filter', '{"Part Number":"16510-82703","Part Type":"Oil Filter","Listed Models":"BALENO","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/oil-filter/16510-82703","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/oil-filter/media_10e63ad9c308494c60d64a54a703889d6a482606a.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_10e63ad9c308494c60d64a54a703889d6a482606a.jpg', '/images/parts/oil-filter.jpg'),
    ('OIL FILTER', 'oil-filter-16510m55k00', 'OIL FILTER (Oil Filter) — Part No: 16510M55K00. Compatible models: SX4.', 'MSGP-16510M55K00', '16510M55K00', '16510M55K00', 'oil-filter', 165, 'Oil Filter', '{"Part Number":"16510M55K00","Part Type":"Oil Filter","Listed Models":"SX4","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/oil-filter/16510m55k00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/oil-filter/media_1aa381a8983e03c2669239db08285850fdf716b40.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1aa381a8983e03c2669239db08285850fdf716b40.jpg', '/images/parts/oil-filter.jpg'),
    ('OIL FILTER', 'oil-filter-16510m62m00', 'OIL FILTER (Oil Filter) — Part No: 16510M62M00. Compatible models: S-CROSS.', 'MSGP-16510M62M00', '16510M62M00', '16510M62M00', 'oil-filter', 915, 'Oil Filter', '{"Part Number":"16510M62M00","Part Type":"Oil Filter","Listed Models":"S-CROSS","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/oil-filter/16510m62m00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/oil-filter/media_1d80d26c7966a5ffb0dc92250b4bf852fdb39e5b9.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1d80d26c7966a5ffb0dc92250b4bf852fdb39e5b9.jpg', '/images/parts/oil-filter.jpg'),
    ('OIL FILTER', 'oil-filter-16510m65l10', 'OIL FILTER (Oil Filter) — Part No: 16510M65L10. Compatible models: ALTO K10, BALENO, CELERIO, DZIRE, FRONX, S-PRESSO, SWIFT, WagonR, ZEN ESTILO.', 'MSGP-16510M65L10', '16510M65L10', '16510M65L10', 'oil-filter', 105, 'Oil Filter', '{"Part Number":"16510M65L10","Part Type":"Oil Filter","Listed Models":"ALTO K10, BALENO, CELERIO, DZIRE, FRONX, S-PRESSO, SWIFT, WagonR, ZEN ESTILO","Models Count":"9","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/oil-filter/16510m65l10","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/oil-filter/media_113021ff397bb1ab5274c12eabea05c8e0ca506e2.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 100, '/images/parts/msgp/media_113021ff397bb1ab5274c12eabea05c8e0ca506e2.jpg', '/images/parts/oil-filter.jpg'),
    ('FILTER ASSEMBLY_OIL', 'filter-assembly-oil-16510m65l20', 'FILTER ASSEMBLY_OIL (Oil Filter) — Part No: 16510M65L20. Compatible models: ALTO K10, BALENO, CELERIO, DZIRE, S-PRESSO, SWIFT, WagonR.', 'MSGP-16510M65L20', '16510M65L20', '16510M65L20', 'oil-filter', 105, 'Oil Filter', '{"Part Number":"16510M65L20","Part Type":"Oil Filter","Listed Models":"ALTO K10, BALENO, CELERIO, DZIRE, S-PRESSO, SWIFT, WagonR","Models Count":"7","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/filter-assembly-oil/16510m65l20","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/filter-assembly-oil/media_14798ce0f4f7a21847d0edf738af56bb07e93d2fd.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 100, '/images/parts/msgp/media_14798ce0f4f7a21847d0edf738af56bb07e93d2fd.jpg', '/images/parts/oil-filter.jpg'),
    ('FILTER ASSEMBLY OIL', 'filter-assembly-oil-16510m68k00', 'FILTER ASSEMBLY OIL (Oil Filter) — Part No: 16510M68K00. Compatible models: A-STAR, ALTO 800, BALENO, BREZZA, CELERIO, CIAZ, DZIRE, EECO, ERTIGA, GRAND VITARA, IGNIS, JIMNY, RITZ, S-CROSS, SUPER CARRY, SWIFT, VICTORIS, XL6.', 'MSGP-16510M68K00', '16510M68K00', '16510M68K00', 'oil-filter', 110, 'Oil Filter', '{"Part Number":"16510M68K00","Part Type":"Oil Filter","Listed Models":"A-STAR, ALTO 800, BALENO, BREZZA, CELERIO, CIAZ, DZIRE, EECO, ERTIGA, GRAND VITARA, IGNIS, JIMNY, RITZ, S-CROSS, SUPER CARRY, SWIFT, VICTORIS, XL6","Models Count":"18","Image Status":"Photo linked","Source URL":"https://www.marutisuzuki.com/genuine-parts/filter-assembly-oil/16510m68k00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/filter-assembly-oil/media_113021ff397bb1ab5274c12eabea05c8e0ca506e2.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 100, '/images/parts/msgp/media_113021ff397bb1ab5274c12eabea05c8e0ca506e2.jpg', '/images/parts/oil-filter.jpg'),
    ('OIL FILTER', 'oil-filter-16510m68k10', 'OIL FILTER (Oil Filter) — Part No: 16510M68K10. Compatible models: ALTO 800.', 'MSGP-16510M68K10', '16510M68K10', '16510M68K10', 'oil-filter', 110, 'Oil Filter', '{"Part Number":"16510M68K10","Part Type":"Oil Filter","Listed Models":"ALTO 800","Models Count":"1","Image Status":"Photo linked","Source URL":"https://www.marutisuzuki.com/genuine-parts/oil-filter/16510m68k10","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/oil-filter/media_113021ff397bb1ab5274c12eabea05c8e0ca506e2.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_113021ff397bb1ab5274c12eabea05c8e0ca506e2.jpg', '/images/parts/oil-filter.jpg'),
    ('OIL FILTER', 'oil-filter-16510m68k20', 'OIL FILTER (Oil Filter) — Part No: 16510M68K20. Compatible models: ALTO 800, BALENO, BREZZA, DZIRE, EECO, ERTIGA, FRONX, SUPER CARRY, SWIFT, XL6.', 'MSGP-16510M68K20', '16510M68K20', '16510M68K20', 'oil-filter', 105, 'Oil Filter', '{"Part Number":"16510M68K20","Part Type":"Oil Filter","Listed Models":"ALTO 800, BALENO, BREZZA, DZIRE, EECO, ERTIGA, FRONX, SUPER CARRY, SWIFT, XL6","Models Count":"10","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/oil-filter/16510m68k20","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/oil-filter/media_1f83c413ae5b8883ad833359742e17350ff50c483.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 100, '/images/parts/msgp/media_1f83c413ae5b8883ad833359742e17350ff50c483.jpg', '/images/parts/oil-filter.jpg'),
    ('OIL FILTER', 'oil-filter-16510m83m00', 'OIL FILTER (Oil Filter) — Part No: 16510M83M00. Compatible models: CELERIO, CIAZ, ERTIGA.', 'MSGP-16510M83M00', '16510M83M00', '16510M83M00', 'oil-filter', 190, 'Oil Filter', '{"Part Number":"16510M83M00","Part Type":"Oil Filter","Listed Models":"CELERIO, CIAZ, ERTIGA","Models Count":"3","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/oil-filter/16510m83m00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/oil-filter/media_156d883417b5cb55a100dec90305cbfcf00f0a2d0.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 90, '/images/parts/msgp/media_156d883417b5cb55a100dec90305cbfcf00f0a2d0.jpg', '/images/parts/oil-filter.jpg'),
    ('OIL FILTER', 'oil-filter-16510m86j00', 'OIL FILTER (Oil Filter) — Part No: 16510M86J00. Compatible models: RITZ.', 'MSGP-16510M86J00', '16510M86J00', '16510M86J00', 'oil-filter', 399, 'Oil Filter', '{"Part Number":"16510M86J00","Part Type":"Oil Filter","Listed Models":"RITZ","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/oil-filter/16510m86j00"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_1a9adc234a43aa1e7f126d081f1ed1e08f42bcd37.jpg', '/images/parts/oil-filter.jpg'),
    ('OIL FILTER', 'oil-filter-16510m86j20', 'OIL FILTER (Oil Filter) — Part No: 16510M86J20. Compatible models: BALENO, BREZZA, CIAZ, DZIRE, ERTIGA, IGNIS, RITZ, S-CROSS, SWIFT, SX4.', 'MSGP-16510M86J20', '16510M86J20', '16510M86J20', 'oil-filter', 399, 'Oil Filter', '{"Part Number":"16510M86J20","Part Type":"Oil Filter","Listed Models":"BALENO, BREZZA, CIAZ, DZIRE, ERTIGA, IGNIS, RITZ, S-CROSS, SWIFT, SX4","Models Count":"10","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/oil-filter/16510m86j20","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/oil-filter/media_1272232dc9e5bd2af6883e9cdc5a3702193219682.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 100, '/images/parts/msgp/media_1272232dc9e5bd2af6883e9cdc5a3702193219682.jpg', '/images/parts/oil-filter.jpg'),
    ('CALIPER ASSEMBLY_REAR BRAKE (RIGHT)', 'caliper-assembly-rear-brake-right-55401m76t00999', 'CALIPER ASSEMBLY_REAR BRAKE (RIGHT) (Rear Brake Disc) — Part No: 55401M76T00-999. Compatible models: GRAND VITARA.', 'MSGP-55401M76T00-999', '55401M76T00-999', '55401M76T00-999', 'rear-brake-disc', 8689, 'Rear Brake Disc', '{"Part Number":"55401M76T00-999","Part Type":"Rear Brake Disc","Listed Models":"GRAND VITARA","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/caliper-assembly-rear-brake-right/55401m76t00-999"}'::jsonb, FALSE, 65, '/images/parts/brake-disc.jpg', '/images/parts/brake-disc.jpg'),
    ('HOUSING ASSEMBLY (RIGHT)', 'housing-assembly-right-55403m76t00', 'HOUSING ASSEMBLY (RIGHT) (Rear Brake Disc) — Part No: 55403M76T00. Compatible models: GRAND VITARA.', 'MSGP-55403M76T00', '55403M76T00', '55403M76T00', 'rear-brake-disc', 4651, 'Rear Brake Disc', '{"Part Number":"55403M76T00","Part Type":"Rear Brake Disc","Listed Models":"GRAND VITARA","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/housing-assembly-right/55403m76t00"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_177680e242739e5feacecebb67db3a00e2845a7f1.jpg', '/images/parts/brake-disc.jpg'),
    ('HOUSING ASSEMBLY (LEFT)', 'housing-assembly-left-55404m76t00', 'HOUSING ASSEMBLY (LEFT) (Rear Brake Disc) — Part No: 55404M76T00. Compatible models: GRAND VITARA.', 'MSGP-55404M76T00', '55404M76T00', '55404M76T00', 'rear-brake-disc', 4766, 'Rear Brake Disc', '{"Part Number":"55404M76T00","Part Type":"Rear Brake Disc","Listed Models":"GRAND VITARA","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/housing-assembly-left/55404m76t00"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_18dc8be4b1fd3ac786ae4ed7a3fd8bd0ccc86320a.jpg', '/images/parts/brake-disc.jpg'),
    ('.LEVER', 'lever-55405m76t00', '.LEVER (Rear Brake Disc) — Part No: 55405M76T00. Compatible models: GRAND VITARA, VICTORIS.', 'MSGP-55405M76T00', '55405M76T00', '55405M76T00', 'rear-brake-disc', 88, 'Rear Brake Disc', '{"Part Number":"55405M76T00","Part Type":"Rear Brake Disc","Listed Models":"GRAND VITARA, VICTORIS","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/lever/55405m76t00"}'::jsonb, FALSE, 70, '/images/parts/msgp/media_180d946b9b45a17636c8dfae37ba308b00b428514.jpg', '/images/parts/brake-disc.jpg'),
    ('.LEVER', 'lever-55406m76t00', '.LEVER (Rear Brake Disc) — Part No: 55406M76T00. Compatible models: GRAND VITARA, VICTORIS.', 'MSGP-55406M76T00', '55406M76T00', '55406M76T00', 'rear-brake-disc', 88, 'Rear Brake Disc', '{"Part Number":"55406M76T00","Part Type":"Rear Brake Disc","Listed Models":"GRAND VITARA, VICTORIS","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/lever/55406m76t00"}'::jsonb, FALSE, 70, '/images/parts/msgp/media_1c5c1540e2bff39683fa9af2c86b7f5ec69d8e3f4.jpg', '/images/parts/brake-disc.jpg'),
    ('.SPRING RETURN', 'spring-return-55409m68p00', '.SPRING RETURN (Rear Brake Disc) — Part No: 55409M68P00. Compatible models: BALENO, GRAND VITARA, VICTORIS.', 'MSGP-55409M68P00', '55409M68P00', '55409M68P00', 'rear-brake-disc', 68, 'Rear Brake Disc', '{"Part Number":"55409M68P00","Part Type":"Rear Brake Disc","Listed Models":"BALENO, GRAND VITARA, VICTORIS","Models Count":"3","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/spring-return/55409m68p00"}'::jsonb, FALSE, 75, '/images/parts/msgp/media_1c7dd9b43d67908c33b7cad6d1bb6e1641c01c1d3.jpg', '/images/parts/brake-disc.jpg'),
    ('.SPRING RETURN', 'spring-return-55410m68p00', '.SPRING RETURN (Rear Brake Disc) — Part No: 55410M68P00. Compatible models: BALENO, GRAND VITARA, VICTORIS.', 'MSGP-55410M68P00', '55410M68P00', '55410M68P00', 'rear-brake-disc', 68, 'Rear Brake Disc', '{"Part Number":"55410M68P00","Part Type":"Rear Brake Disc","Listed Models":"BALENO, GRAND VITARA, VICTORIS","Models Count":"3","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/spring-return/55410m68p00"}'::jsonb, FALSE, 75, '/images/parts/msgp/media_1e317e476a85b7513cba6b0f900ebb390fcc2fbec.jpg', '/images/parts/brake-disc.jpg'),
    ('BOLT GUIDE', 'bolt-guide-55411m68p00', 'BOLT GUIDE (Rear Brake Disc) — Part No: 55411M68P00. Compatible models: BALENO, GRAND VITARA.', 'MSGP-55411M68P00', '55411M68P00', '55411M68P00', 'rear-brake-disc', 56, 'Rear Brake Disc', '{"Part Number":"55411M68P00","Part Type":"Rear Brake Disc","Listed Models":"BALENO, GRAND VITARA","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/bolt-guide/55411m68p00"}'::jsonb, FALSE, 70, '/images/parts/msgp/media_11b50670b0292cf5a300859f9295e831dcee3b5f3.jpg', '/images/parts/brake-disc.jpg'),
    ('BOLT BRAKE CALIPER', 'bolt-brake-caliper-55464m76t00', 'BOLT BRAKE CALIPER (Rear Brake Disc) — Part No: 55464M76T00. Compatible models: GRAND VITARA, VICTORIS.', 'MSGP-55464M76T00', '55464M76T00', '55464M76T00', 'rear-brake-disc', 82, 'Rear Brake Disc', '{"Part Number":"55464M76T00","Part Type":"Rear Brake Disc","Listed Models":"GRAND VITARA, VICTORIS","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/bolt-brake-caliper/55464m76t00"}'::jsonb, FALSE, 70, '/images/parts/msgp/media_1aa60ca6604c8d2d31ed75694248d65b16cd7db35.jpg', '/images/parts/brake-disc.jpg'),
    ('.CLIP', 'clip-55534m68p00', '.CLIP (Rear Brake Disc) — Part No: 55534M68P00. Compatible models: BALENO, GRAND VITARA, VICTORIS.', 'MSGP-55534M68P00', '55534M68P00', '55534M68P00', 'rear-brake-disc', 86, 'Rear Brake Disc', '{"Part Number":"55534M68P00","Part Type":"Rear Brake Disc","Listed Models":"BALENO, GRAND VITARA, VICTORIS","Models Count":"3","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/clip/55534m68p00"}'::jsonb, FALSE, 75, '/images/parts/msgp/media_13b7a0025781bffd83e026a7cba46135b0c2358a2.jpg', '/images/parts/brake-disc.jpg'),
    ('COVERREAR BRAKE DISC DUST', 'coverrear-brake-disc-dust-55621m65m00', 'COVERREAR BRAKE DISC DUST (Rear Brake Disc) — Part No: 55621M65M00. Compatible models: GRAND VITARA, S-CROSS, VICTORIS.', 'MSGP-55621M65M00', '55621M65M00', '55621M65M00', 'rear-brake-disc', 111, 'Rear Brake Disc', '{"Part Number":"55621M65M00","Part Type":"Rear Brake Disc","Listed Models":"GRAND VITARA, S-CROSS, VICTORIS","Models Count":"3","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/coverrear-brake-disc-dust/55621m65m00"}'::jsonb, FALSE, 75, '/images/parts/brake-disc.jpg', '/images/parts/brake-disc.jpg'),
    ('ABSORBER ASSEMBLY_REAR SHOCK', 'absorber-assembly-rear-shock-41700m77p01', 'ABSORBER ASSEMBLY_REAR SHOCK (Rear Shock Absorber) — Part No: 41700M77P01. Compatible models: SUPER CARRY.', 'MSGP-41700M77P01', '41700M77P01', '41700M77P01', 'rear-shock-absorber', 1304, 'Rear Shock Absorber', '{"Part Number":"41700M77P01","Part Type":"Rear Shock Absorber","Listed Models":"SUPER CARRY","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/absorber-assembly-rear-shock/41700m77p01","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/absorber-assembly-rear-shock/media_141e075a23991215de8339915560a9a5896a3e59e.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_141e075a23991215de8339915560a9a5896a3e59e.jpg', '/images/parts/shock-absorber.jpg'),
    ('ABSORBER ASSEMBLY REAR SHOCK', 'absorber-assembly-rear-shock-41700m77p21', 'ABSORBER ASSEMBLY REAR SHOCK (Rear Shock Absorber) — Part No: 41700M77P21. Compatible models: SUPER CARRY.', 'MSGP-41700M77P21', '41700M77P21', '41700M77P21', 'rear-shock-absorber', 1304, 'Rear Shock Absorber', '{"Part Number":"41700M77P21","Part Type":"Rear Shock Absorber","Listed Models":"SUPER CARRY","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/absorber-assembly-rear-shock/41700m77p21"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_141e075a23991215de8339915560a9a5896a3e59e.jpg', '/images/parts/shock-absorber.jpg'),
    ('ABSORBER ASSY_ REAR SHOCK', 'absorber-assy-rear-shock-41700m78l00', 'ABSORBER ASSY_ REAR SHOCK (Rear Shock Absorber) — Part No: 41700M78L00. Compatible models: EECO.', 'MSGP-41700M78L00', '41700M78L00', '41700M78L00', 'rear-shock-absorber', 1235, 'Rear Shock Absorber', '{"Part Number":"41700M78L00","Part Type":"Rear Shock Absorber","Listed Models":"EECO","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/absorber-assy-rear-shock/41700m78l00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/absorber-assy-rear-shock/media_19367243b233f3369a4b22d7182e5a593bc8fcc97.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_19367243b233f3369a4b22d7182e5a593bc8fcc97.jpg', '/images/parts/shock-absorber.jpg'),
    ('ABSORBER ASSY_REAR SHOCK', 'absorber-assy-rear-shock-41700m78l10', 'ABSORBER ASSY_REAR SHOCK (Rear Shock Absorber) — Part No: 41700M78L10. Compatible models: EECO.', 'MSGP-41700M78L10', '41700M78L10', '41700M78L10', 'rear-shock-absorber', 1235, 'Rear Shock Absorber', '{"Part Number":"41700M78L10","Part Type":"Rear Shock Absorber","Listed Models":"EECO","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/absorber-assy-rear-shock/41700m78l10","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/absorber-assy-rear-shock/media_1cb25439449ab3d87d56cc00ae6da664809da999a.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1cb25439449ab3d87d56cc00ae6da664809da999a.jpg', '/images/parts/shock-absorber.jpg'),
    ('ABSORBER ASSY_REAR SHOCK', 'absorber-assy-rear-shock-41800m50u01', 'ABSORBER ASSY_REAR SHOCK (Rear Shock Absorber) — Part No: 41800M50U01. Compatible models: ERTIGA.', 'MSGP-41800M50U01', '41800M50U01', '41800M50U01', 'rear-shock-absorber', 2680, 'Rear Shock Absorber', '{"Part Number":"41800M50U01","Part Type":"Rear Shock Absorber","Listed Models":"ERTIGA","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/absorber-assy-rear-shock/41800m50u01"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_19367243b233f3369a4b22d7182e5a593bc8fcc97.jpg', '/images/parts/shock-absorber.jpg'),
    ('ABSORBER ASSY_REAR SHOCK', 'absorber-assy-rear-shock-41800m51u01', 'ABSORBER ASSY_REAR SHOCK (Rear Shock Absorber) — Part No: 41800M51U01. Compatible models: XL6.', 'MSGP-41800M51U01', '41800M51U01', '41800M51U01', 'rear-shock-absorber', 2618, 'Rear Shock Absorber', '{"Part Number":"41800M51U01","Part Type":"Rear Shock Absorber","Listed Models":"XL6","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/absorber-assy-rear-shock/41800m51u01"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_1cb25439449ab3d87d56cc00ae6da664809da999a.jpg', '/images/parts/shock-absorber.jpg'),
    ('ABSORBER ASSY REAR SHOCK', 'absorber-assy-rear-shock-t4853m08z20900', 'ABSORBER ASSY REAR SHOCK (Rear Shock Absorber) — Part No: T4853M08Z20-900. Compatible models: INVICTO.', 'MSGP-T4853M08Z20-900', 'T4853M08Z20-900', 'T4853M08Z20-900', 'rear-shock-absorber', 4100, 'Rear Shock Absorber', '{"Part Number":"T4853M08Z20-900","Part Type":"Rear Shock Absorber","Listed Models":"INVICTO","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/absorber-assy-rear-shock/t4853m08z20-900","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/absorber-assy-rear-shock/media_156fe56de230a0816c26efc8599c504da1046c6d5.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_156fe56de230a0816c26efc8599c504da1046c6d5.jpg', '/images/parts/shock-absorber.jpg'),
    ('OUTSIDE REAR VIEW MIRROR (RIGHT)', 'outside-rear-view-mirror-right-84701m53m005pk', 'OUTSIDE REAR VIEW MIRROR (RIGHT) (Rear View Mirrors) — Part No: 84701M53M00-5PK. Compatible models: ALTO 800.', 'MSGP-84701M53M00-5PK', '84701M53M00-5PK', '84701M53M00-5PK', 'rear-view-mirrors', 480, 'Rear View Mirrors', '{"Part Number":"84701M53M00-5PK","Part Type":"Rear View Mirrors","Listed Models":"ALTO 800","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/outside-rear-view-mirror-right/84701m53m00-5pk","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/outside-rear-view-mirror-right/media_18fa5ca62615db0412cd01bdab4fae8e34d84a804.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_18fa5ca62615db0412cd01bdab4fae8e34d84a804.jpg', '/images/parts/side-mirror.jpg'),
    ('OUTSIDE REAR VIEW MIRROR (RIGHT)', 'outside-rear-view-mirror-right-84701m53m105pk', 'OUTSIDE REAR VIEW MIRROR (RIGHT) (Rear View Mirrors) — Part No: 84701M53M10-5PK. Compatible models: ALTO 800.', 'MSGP-84701M53M10-5PK', '84701M53M10-5PK', '84701M53M10-5PK', 'rear-view-mirrors', 1350, 'Rear View Mirrors', '{"Part Number":"84701M53M10-5PK","Part Type":"Rear View Mirrors","Listed Models":"ALTO 800","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/outside-rear-view-mirror-right/84701m53m10-5pk","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/outside-rear-view-mirror-right/media_148d6ac1179e1f252bd40d680e1ffcbe59d6decbf.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_148d6ac1179e1f252bd40d680e1ffcbe59d6decbf.jpg', '/images/parts/side-mirror.jpg'),
    ('OUTSIDE REAR VIEW MIRROR (RIGHT)', 'outside-rear-view-mirror-right-84701m53m405pk', 'OUTSIDE REAR VIEW MIRROR (RIGHT) (Rear View Mirrors) — Part No: 84701M53M40-5PK. Compatible models: ALTO 800, ALTO K10.', 'MSGP-84701M53M40-5PK', '84701M53M40-5PK', '84701M53M40-5PK', 'rear-view-mirrors', 555, 'Rear View Mirrors', '{"Part Number":"84701M53M40-5PK","Part Type":"Rear View Mirrors","Listed Models":"ALTO 800, ALTO K10","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/outside-rear-view-mirror-right/84701m53m40-5pk","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/outside-rear-view-mirror-right/media_154a802c0a08e3a4c9bf8248be5580926f6a17111.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_154a802c0a08e3a4c9bf8248be5580926f6a17111.jpg', '/images/parts/side-mirror.jpg'),
    ('MIRROR ASSY_ OUT REAR VIEW RH (BLACK)', 'mirror-assy-out-rear-view-rh-black-84701m53t005pk', 'MIRROR ASSY_ OUT REAR VIEW RH (BLACK) (Rear View Mirrors) — Part No: 84701M53T00-5PK. Compatible models: ALTO K10.', 'MSGP-84701M53T00-5PK', '84701M53T00-5PK', '84701M53T00-5PK', 'rear-view-mirrors', 850, 'Rear View Mirrors', '{"Part Number":"84701M53T00-5PK","Part Type":"Rear View Mirrors","Listed Models":"ALTO K10","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/mirror-assy-out-rear-view-rh-black/84701m53t00-5pk","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/mirror-assy-out-rear-view-rh-black/media_1d92a045c48880a8e89d5f645d88efc2251131d5d.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1d92a045c48880a8e89d5f645d88efc2251131d5d.jpg', '/images/parts/side-mirror.jpg'),
    ('MIRROR ASSY_ OUT REAR VIEW RH (BLACK)', 'mirror-assy-out-rear-view-rh-black-84701m53t105pk', 'MIRROR ASSY_ OUT REAR VIEW RH (BLACK) (Rear View Mirrors) — Part No: 84701M53T10-5PK. Compatible models: ALTO K10.', 'MSGP-84701M53T10-5PK', '84701M53T10-5PK', '84701M53T10-5PK', 'rear-view-mirrors', 1850, 'Rear View Mirrors', '{"Part Number":"84701M53T10-5PK","Part Type":"Rear View Mirrors","Listed Models":"ALTO K10","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/mirror-assy-out-rear-view-rh-black/84701m53t10-5pk","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/mirror-assy-out-rear-view-rh-black/media_1b8269821a083e2d0cac7a935624986f61a217e70.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1b8269821a083e2d0cac7a935624986f61a217e70.jpg', '/images/parts/side-mirror.jpg'),
    ('OUTSIDE REAR VIEW MIRROR (RIGHT)', 'outside-rear-view-mirror-right-84701m55k115pk', 'OUTSIDE REAR VIEW MIRROR (RIGHT) (Rear View Mirrors) — Part No: 84701M55K11-5PK. Compatible models: SX4.', 'MSGP-84701M55K11-5PK', '84701M55K11-5PK', '84701M55K11-5PK', 'rear-view-mirrors', 2110, 'Rear View Mirrors', '{"Part Number":"84701M55K11-5PK","Part Type":"Rear View Mirrors","Listed Models":"SX4","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/outside-rear-view-mirror-right/84701m55k11-5pk","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/outside-rear-view-mirror-right/media_1699ad811d9ee6bf9250026ca64ca22e7850b79a1.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1699ad811d9ee6bf9250026ca64ca22e7850b79a1.jpg', '/images/parts/side-mirror.jpg'),
    ('OUTSIDE REAR VIEW MIRROR (RIGHT)', 'outside-rear-view-mirror-right-84701m55k305pk', 'OUTSIDE REAR VIEW MIRROR (RIGHT) (Rear View Mirrors) — Part No: 84701M55K30-5PK. Compatible models: SX4.', 'MSGP-84701M55K30-5PK', '84701M55K30-5PK', '84701M55K30-5PK', 'rear-view-mirrors', 14900, 'Rear View Mirrors', '{"Part Number":"84701M55K30-5PK","Part Type":"Rear View Mirrors","Listed Models":"SX4","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/outside-rear-view-mirror-right/84701m55k30-5pk","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/outside-rear-view-mirror-right/media_1320d68c06cbe62d98361ffd8079d4a50abafe13e.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1320d68c06cbe62d98361ffd8079d4a50abafe13e.jpg', '/images/parts/side-mirror.jpg'),
    ('MIRROR ASSEMBLY_OUT REAR VIEW (RIGHT)', 'mirror-assembly-out-rear-view-right-84701m55t005pk', 'MIRROR ASSEMBLY_OUT REAR VIEW (RIGHT) (Rear View Mirrors) — Part No: 84701M55T00-5PK. Compatible models: BALENO.', 'MSGP-84701M55T00-5PK', '84701M55T00-5PK', '84701M55T00-5PK', 'rear-view-mirrors', 1650, 'Rear View Mirrors', '{"Part Number":"84701M55T00-5PK","Part Type":"Rear View Mirrors","Listed Models":"BALENO","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/mirror-assembly-out-rear-view-right/84701m55t00-5pk","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/mirror-assembly-out-rear-view-right/media_105f56a06a752f548b2b32a8eb07d0298311b13a5.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_105f56a06a752f548b2b32a8eb07d0298311b13a5.jpg', '/images/parts/side-mirror.jpg'),
    ('MIRROR ASSEMBLY_ OUT REAR VIEW RIGHT HAND (BLACK)', 'mirror-assembly-out-rear-view-right-hand-black-84701m55u005pk', 'MIRROR ASSEMBLY_ OUT REAR VIEW RIGHT HAND (BLACK) (Rear View Mirrors) — Part No: 84701M55U00-5PK. Compatible models: DZIRE.', 'MSGP-84701M55U00-5PK', '84701M55U00-5PK', '84701M55U00-5PK', 'rear-view-mirrors', 1530, 'Rear View Mirrors', '{"Part Number":"84701M55U00-5PK","Part Type":"Rear View Mirrors","Listed Models":"DZIRE","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/mirror-assembly-out-rear-view-right-hand-black/84701m55u00-5pk","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/mirror-assembly-out-rear-view-right-hand-black/media_15cbf1b09386169e712ae9b1e3f7537037c429910.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_15cbf1b09386169e712ae9b1e3f7537037c429910.jpg', '/images/parts/side-mirror.jpg'),
    ('OUTSIDE REAR VIEW MIRROR (RIGHT)', 'outside-rear-view-mirror-right-84701m56r005pk', 'OUTSIDE REAR VIEW MIRROR (RIGHT) (Rear View Mirrors) — Part No: 84701M56R00-5PK. Compatible models: DZIRE.', 'MSGP-84701M56R00-5PK', '84701M56R00-5PK', '84701M56R00-5PK', 'rear-view-mirrors', 1220, 'Rear View Mirrors', '{"Part Number":"84701M56R00-5PK","Part Type":"Rear View Mirrors","Listed Models":"DZIRE","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/outside-rear-view-mirror-right/84701m56r00-5pk","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/outside-rear-view-mirror-right/media_14ed6925f8c9893e37ec70a8ee6bb637a9d045de0.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_14ed6925f8c9893e37ec70a8ee6bb637a9d045de0.jpg', '/images/parts/side-mirror.jpg'),
    ('OUTSIDE REAR VIEW MIRROR (RIGHT)', 'outside-rear-view-mirror-right-84701m56r405pk', 'OUTSIDE REAR VIEW MIRROR (RIGHT) (Rear View Mirrors) — Part No: 84701M56R40-5PK. Compatible models: DZIRE.', 'MSGP-84701M56R40-5PK', '84701M56R40-5PK', '84701M56R40-5PK', 'rear-view-mirrors', 3525, 'Rear View Mirrors', '{"Part Number":"84701M56R40-5PK","Part Type":"Rear View Mirrors","Listed Models":"DZIRE","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/outside-rear-view-mirror-right/84701m56r40-5pk","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/outside-rear-view-mirror-right/media_132efd7aa45d2675448050e62fa838b63c21eb713.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_132efd7aa45d2675448050e62fa838b63c21eb713.jpg', '/images/parts/side-mirror.jpg'),
    ('OUTSIDE REAR VIEW MIRROR (RIGHT)', 'outside-rear-view-mirror-right-84701m74l015pk', 'OUTSIDE REAR VIEW MIRROR (RIGHT) (Rear View Mirrors) — Part No: 84701M74L01-5PK. Compatible models: DZIRE, SWIFT.', 'MSGP-84701M74L01-5PK', '84701M74L01-5PK', '84701M74L01-5PK', 'rear-view-mirrors', 1375, 'Rear View Mirrors', '{"Part Number":"84701M74L01-5PK","Part Type":"Rear View Mirrors","Listed Models":"DZIRE, SWIFT","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/outside-rear-view-mirror-right/84701m74l01-5pk","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/outside-rear-view-mirror-right/media_157354e408eabe02bf0b217b87945786fb93ace00.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_157354e408eabe02bf0b217b87945786fb93ace00.jpg', '/images/parts/side-mirror.jpg'),
    ('SEALANT', 'sealant-43312m74s01', 'SEALANT (Repair Kits - Others) — Part No: 43312M74S01. Compatible models: BREZZA.', 'MSGP-43312M74S01', '43312M74S01', '43312M74S01', 'repair-kits-others', 999, 'Repair Kits - Others', '{"Part Number":"43312M74S01","Part Type":"Repair Kits - Others","Listed Models":"BREZZA","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/sealant/43312m74s01"}'::jsonb, FALSE, 65, '/images/parts/engine-oil-care.jpg', '/images/parts/engine-oil-care.jpg'),
    ('KIT_SLIDING PIN', 'kit-sliding-pin-55850m53m00', 'KIT_SLIDING PIN (Sliding Pin Set) — Part No: 55850M53M00. Compatible models: ALTO 800.', 'MSGP-55850M53M00', '55850M53M00', '55850M53M00', 'sliding-pin-set', 255, 'Sliding Pin Set', '{"Part Number":"55850M53M00","Part Type":"Sliding Pin Set","Listed Models":"ALTO 800","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/kit-sliding-pin/55850m53m00"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_1d1f8ffdbb583b83246f93759533ae91afc1d5234.jpg', '/images/parts/msgp/media_1d1f8ffdbb583b83246f93759533ae91afc1d5234.jpg'),
    ('CALIPER SLIDING PIN SET', 'caliper-sliding-pin-set-55850m55k01', 'CALIPER SLIDING PIN SET (Sliding Pin Set) — Part No: 55850M55K01. Compatible models: BREZZA, S-CROSS, SX4.', 'MSGP-55850M55K01', '55850M55K01', '55850M55K01', 'sliding-pin-set', 245, 'Sliding Pin Set', '{"Part Number":"55850M55K01","Part Type":"Sliding Pin Set","Listed Models":"BREZZA, S-CROSS, SX4","Models Count":"3","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/caliper-sliding-pin-set/55850m55k01","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/caliper-sliding-pin-set/media_1d1f8ffdbb583b83246f93759533ae91afc1d5234.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 90, '/images/parts/msgp/media_1d1f8ffdbb583b83246f93759533ae91afc1d5234.jpg', '/images/parts/msgp/media_1d1f8ffdbb583b83246f93759533ae91afc1d5234.jpg'),
    ('CALIPER SLIDING PIN SET', 'caliper-sliding-pin-set-55850m60m00', 'CALIPER SLIDING PIN SET (Sliding Pin Set) — Part No: 55850M60M00. Compatible models: BALENO, DZIRE, ERTIGA, SWIFT.', 'MSGP-55850M60M00', '55850M60M00', '55850M60M00', 'sliding-pin-set', 470, 'Sliding Pin Set', '{"Part Number":"55850M60M00","Part Type":"Sliding Pin Set","Listed Models":"BALENO, DZIRE, ERTIGA, SWIFT","Models Count":"4","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/caliper-sliding-pin-set/55850m60m00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/caliper-sliding-pin-set/media_141b879b137608f63e09615b760ad72f88be95b11.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 95, '/images/parts/msgp/media_141b879b137608f63e09615b760ad72f88be95b11.jpg', '/images/parts/msgp/media_1d1f8ffdbb583b83246f93759533ae91afc1d5234.jpg'),
    ('PIN SET_ SLIDING', 'pin-set-sliding-55850m60m01', 'PIN SET_ SLIDING (Sliding Pin Set) — Part No: 55850M60M01. Compatible models: ERTIGA.', 'MSGP-55850M60M01', '55850M60M01', '55850M60M01', 'sliding-pin-set', 315, 'Sliding Pin Set', '{"Part Number":"55850M60M01","Part Type":"Sliding Pin Set","Listed Models":"ERTIGA","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/pin-set-sliding/55850m60m01","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/pin-set-sliding/media_17e559e9f5466da8a5d0f28c3d1926ecd0132dd92.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_17e559e9f5466da8a5d0f28c3d1926ecd0132dd92.jpg', '/images/parts/msgp/media_1d1f8ffdbb583b83246f93759533ae91afc1d5234.jpg'),
    ('SLIDING PIN SET', 'sliding-pin-set-55850m62s00', 'SLIDING PIN SET (Sliding Pin Set) — Part No: 55850M62S00. Compatible models: ALTO K10, S-PRESSO.', 'MSGP-55850M62S00', '55850M62S00', '55850M62S00', 'sliding-pin-set', 235, 'Sliding Pin Set', '{"Part Number":"55850M62S00","Part Type":"Sliding Pin Set","Listed Models":"ALTO K10, S-PRESSO","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/sliding-pin-set/55850m62s00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/sliding-pin-set/media_14276f13182a3df1a99f6108094518a2d7a25fd5b.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_14276f13182a3df1a99f6108094518a2d7a25fd5b.jpg', '/images/parts/msgp/media_1d1f8ffdbb583b83246f93759533ae91afc1d5234.jpg'),
    ('KIT SLIDING PIN', 'kit-sliding-pin-55850m66r00', 'KIT SLIDING PIN (Sliding Pin Set) — Part No: 55850M66R00. Compatible models: IGNIS.', 'MSGP-55850M66R00', '55850M66R00', '55850M66R00', 'sliding-pin-set', 365, 'Sliding Pin Set', '{"Part Number":"55850M66R00","Part Type":"Sliding Pin Set","Listed Models":"IGNIS","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/kit-sliding-pin/55850m66r00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/kit-sliding-pin/media_14b277e4165ceb0e979eda4b783e14558f3f54254.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_14b277e4165ceb0e979eda4b783e14558f3f54254.jpg', '/images/parts/msgp/media_1d1f8ffdbb583b83246f93759533ae91afc1d5234.jpg'),
    ('CALIPER SLIDING PIN SET', 'caliper-sliding-pin-set-55850m68p01', 'CALIPER SLIDING PIN SET (Sliding Pin Set) — Part No: 55850M68P01. Compatible models: BALENO, DZIRE, S-PRESSO, SUPER CARRY, SWIFT.', 'MSGP-55850M68P01', '55850M68P01', '55850M68P01', 'sliding-pin-set', 270, 'Sliding Pin Set', '{"Part Number":"55850M68P01","Part Type":"Sliding Pin Set","Listed Models":"BALENO, DZIRE, S-PRESSO, SUPER CARRY, SWIFT","Models Count":"5","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/caliper-sliding-pin-set/55850m68p01","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/caliper-sliding-pin-set/media_184dfc06b381dd66e38818e30e5980b715f436374.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 100, '/images/parts/msgp/media_184dfc06b381dd66e38818e30e5980b715f436374.jpg', '/images/parts/msgp/media_1d1f8ffdbb583b83246f93759533ae91afc1d5234.jpg'),
    ('PIN/BOOT SLIDING', 'pin-boot-sliding-55850m72r00', 'PIN/BOOT SLIDING (Sliding Pin Set) — Part No: 55850M72R00. Compatible models: BALENO, DZIRE, ERTIGA, FRONX, GRAND VITARA, SWIFT, VICTORIS, XL6.', 'MSGP-55850M72R00', '55850M72R00', '55850M72R00', 'sliding-pin-set', 420, 'Sliding Pin Set', '{"Part Number":"55850M72R00","Part Type":"Sliding Pin Set","Listed Models":"BALENO, DZIRE, ERTIGA, FRONX, GRAND VITARA, SWIFT, VICTORIS, XL6","Models Count":"8","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/pin-boot-sliding/55850m72r00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/pin-boot-sliding/media_1abd15218693bef0f8eda81bbed2cf03c91a88ece.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 100, '/images/parts/msgp/media_1abd15218693bef0f8eda81bbed2cf03c91a88ece.jpg', '/images/parts/msgp/media_1d1f8ffdbb583b83246f93759533ae91afc1d5234.jpg'),
    ('CALIPER SLIDING PIN SET', 'caliper-sliding-pin-set-55850m75j41', 'CALIPER SLIDING PIN SET (Sliding Pin Set) — Part No: 55850M75J41. Compatible models: CIAZ.', 'MSGP-55850M75J41', '55850M75J41', '55850M75J41', 'sliding-pin-set', 270, 'Sliding Pin Set', '{"Part Number":"55850M75J41","Part Type":"Sliding Pin Set","Listed Models":"CIAZ","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/caliper-sliding-pin-set/55850m75j41","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/caliper-sliding-pin-set/media_17f7d1a0ee7d588c225d62e09d0d02c1f61a848a5.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_17f7d1a0ee7d588c225d62e09d0d02c1f61a848a5.jpg', '/images/parts/msgp/media_1d1f8ffdbb583b83246f93759533ae91afc1d5234.jpg'),
    ('PIN/BOOT SET', 'pin-boot-set-55850m76g00', 'PIN/BOOT SET (Sliding Pin Set) — Part No: 55850M76G00. Compatible models: ALTO K10, CELERIO, EECO, WagonR, ZEN ESTILO.', 'MSGP-55850M76G00', '55850M76G00', '55850M76G00', 'sliding-pin-set', 25, 'Sliding Pin Set', '{"Part Number":"55850M76G00","Part Type":"Sliding Pin Set","Listed Models":"ALTO K10, CELERIO, EECO, WagonR, ZEN ESTILO","Models Count":"5","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/pin-boot-set/55850m76g00"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_141b879b137608f63e09615b760ad72f88be95b11.jpg', '/images/parts/msgp/media_1d1f8ffdbb583b83246f93759533ae91afc1d5234.jpg'),
    ('PIN/BOOT_ SLIDING', 'pin-boot-sliding-55850m80t00', 'PIN/BOOT_ SLIDING (Sliding Pin Set) — Part No: 55850M80T00. Compatible models: JIMNY.', 'MSGP-55850M80T00', '55850M80T00', '55850M80T00', 'sliding-pin-set', 281, 'Sliding Pin Set', '{"Part Number":"55850M80T00","Part Type":"Sliding Pin Set","Listed Models":"JIMNY","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/pin-boot-sliding/55850m80t00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/pin-boot-sliding/media_1052bac44daaf3ab7c8b61f7ccea92e8c510dc6a6.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1052bac44daaf3ab7c8b61f7ccea92e8c510dc6a6.jpg', '/images/parts/msgp/media_1d1f8ffdbb583b83246f93759533ae91afc1d5234.jpg'),
    ('PIN_RR CYLINDER SLIDE_NO.1', 'pin-rr-cylinder-slide-no-1-t4781m47801', 'PIN_RR CYLINDER SLIDE_NO.1 (Sliding Pin Set) — Part No: T4781M47801. Compatible models: INVICTO.', 'MSGP-T4781M47801', 'T4781M47801', 'T4781M47801', 'sliding-pin-set', 857, 'Sliding Pin Set', '{"Part Number":"T4781M47801","Part Type":"Sliding Pin Set","Listed Models":"INVICTO","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/pin-rr-cylinder-slide-no-1/t4781m47801","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/pin-rr-cylinder-slide-no-1/media_11147de77983e89a62d746568751469b42f1990d2.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_11147de77983e89a62d746568751469b42f1990d2.jpg', '/images/parts/msgp/media_1d1f8ffdbb583b83246f93759533ae91afc1d5234.jpg'),
    ('PIN_RR CYLINDER SLIDE', 'pin-rr-cylinder-slide-t4781m57801', 'PIN_RR CYLINDER SLIDE (Sliding Pin Set) — Part No: T4781M57801. Compatible models: INVICTO.', 'MSGP-T4781M57801', 'T4781M57801', 'T4781M57801', 'sliding-pin-set', 857, 'Sliding Pin Set', '{"Part Number":"T4781M57801","Part Type":"Sliding Pin Set","Listed Models":"INVICTO","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/pin-rr-cylinder-slide/t4781m57801","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/pin-rr-cylinder-slide/media_184ee40793d5e2c4796d65a7f56a6b12badfabdc2.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_184ee40793d5e2c4796d65a7f56a6b12badfabdc2.jpg', '/images/parts/msgp/media_1d1f8ffdbb583b83246f93759533ae91afc1d5234.jpg'),
    ('SPARK PLUG (NGK_ILZKR7D8)(PLATINUM-', 'spark-plug-ngk-ilzkr7d8-platinum-0948200642', 'SPARK PLUG (NGK_ILZKR7D8)(PLATINUM- (Spark Plug) — Part No: 09482-00642. Compatible models: BALENO.', 'MSGP-09482-00642', '09482-00642', '09482-00642', 'spark-plug', 2005, 'Spark Plug', '{"Part Number":"09482-00642","Part Type":"Spark Plug","Listed Models":"BALENO","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/spark-plug-ngk-ilzkr7d8-platinum/09482-00642","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/spark-plug-ngk-ilzkr7d8-platinum/media_1ca68d326b62394028bb5809fb17d3f36eeb94638.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1ca68d326b62394028bb5809fb17d3f36eeb94638.jpg', '/images/parts/spark-plug.jpg'),
    ('CLIP', 'clip-0948200668', 'CLIP (Spark Plug) — Part No: 09482-00668. Compatible models: BREZZA, ERTIGA, GRAND VITARA, VICTORIS, XL6.', 'MSGP-09482-00668', '09482-00668', '09482-00668', 'spark-plug', 1480, 'Spark Plug', '{"Part Number":"09482-00668","Part Type":"Spark Plug","Listed Models":"BREZZA, ERTIGA, GRAND VITARA, VICTORIS, XL6","Models Count":"5","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/clip/09482-00668","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/clip/media_19c170fe903dd73e038da75c825959efb596515be.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 100, '/images/parts/msgp/media_19c170fe903dd73e038da75c825959efb596515be.jpg', '/images/parts/spark-plug.jpg'),
    ('Spark Plug', 'spark-plug-09482m00448', 'Spark Plug (Spark Plug) — Part No: 09482M00448. Compatible models: ALTO 800, ZEN ESTILO.', 'MSGP-09482M00448', '09482M00448', '09482M00448', 'spark-plug', 140, 'Spark Plug', '{"Part Number":"09482M00448","Part Type":"Spark Plug","Listed Models":"ALTO 800, ZEN ESTILO","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/spark-plug/09482m00448","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/spark-plug/media_1c316da17fbf9c7ecdf2c0ca23b49798411971ac4.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_1c316da17fbf9c7ecdf2c0ca23b49798411971ac4.jpg', '/images/parts/spark-plug.jpg'),
    ('Spark Plug', 'spark-plug-09482m00551', 'Spark Plug (Spark Plug) — Part No: 09482M00551. Compatible models: DZIRE.', 'MSGP-09482M00551', '09482M00551', '09482M00551', 'spark-plug', 80, 'Spark Plug', '{"Part Number":"09482M00551","Part Type":"Spark Plug","Listed Models":"DZIRE","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/spark-plug/09482m00551","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/spark-plug/media_1c316da17fbf9c7ecdf2c0ca23b49798411971ac4.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1c316da17fbf9c7ecdf2c0ca23b49798411971ac4.jpg', '/images/parts/spark-plug.jpg'),
    ('Spark Plug', 'spark-plug-09482m00609', 'Spark Plug (Spark Plug) — Part No: 09482M00609. Compatible models: A-STAR, ALTO K10, BREZZA, CELERIO, CIAZ, DZIRE, ERTIGA, JIMNY, RITZ, S-CROSS, S-PRESSO, SWIFT, WagonR, XL6, ZEN ESTILO.', 'MSGP-09482M00609', '09482M00609', '09482M00609', 'spark-plug', 119, 'Spark Plug', '{"Part Number":"09482M00609","Part Type":"Spark Plug","Listed Models":"A-STAR, ALTO K10, BREZZA, CELERIO, CIAZ, DZIRE, ERTIGA, JIMNY, RITZ, S-CROSS, S-PRESSO, SWIFT, WagonR, XL6, ZEN ESTILO","Models Count":"15","Image Status":"Photo linked","Source URL":"https://www.marutisuzuki.com/genuine-parts/spark-plug/09482m00609","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/spark-plug/media_13720fbc89e8f117656d577a8be72167e68e2f301.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 100, '/images/parts/msgp/media_13720fbc89e8f117656d577a8be72167e68e2f301.jpg', '/images/parts/spark-plug.jpg'),
    ('Spark Plug', 'spark-plug-09482m00636', 'Spark Plug (Spark Plug) — Part No: 09482M00636. Compatible models: BALENO, CIAZ, DZIRE, ERTIGA, IGNIS, SWIFT, WagonR.', 'MSGP-09482M00636', '09482M00636', '09482M00636', 'spark-plug', 205, 'Spark Plug', '{"Part Number":"09482M00636","Part Type":"Spark Plug","Listed Models":"BALENO, CIAZ, DZIRE, ERTIGA, IGNIS, SWIFT, WagonR","Models Count":"7","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/spark-plug/09482m00636","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/spark-plug/media_13720fbc89e8f117656d577a8be72167e68e2f301.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 100, '/images/parts/msgp/media_13720fbc89e8f117656d577a8be72167e68e2f301.jpg', '/images/parts/spark-plug.jpg'),
    ('PLUG_SPARK', 'plug-spark-09482m00640', 'PLUG_SPARK (Spark Plug) — Part No: 09482M00640. Compatible models: ALTO 800.', 'MSGP-09482M00640', '09482M00640', '09482M00640', 'spark-plug', 137, 'Spark Plug', '{"Part Number":"09482M00640","Part Type":"Spark Plug","Listed Models":"ALTO 800","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/plug-spark/09482m00640"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_1ca68d326b62394028bb5809fb17d3f36eeb94638.jpg', '/images/parts/spark-plug.jpg'),
    ('PLUG_SPARK', 'plug-spark-09482m00651', 'PLUG_SPARK (Spark Plug) — Part No: 09482M00651. Compatible models: ALTO K10, BALENO, CELERIO, DZIRE, EECO, FRONX, S-PRESSO, SUPER CARRY, SWIFT, WagonR.', 'MSGP-09482M00651', '09482M00651', '09482M00651', 'spark-plug', 585, 'Spark Plug', '{"Part Number":"09482M00651","Part Type":"Spark Plug","Listed Models":"ALTO K10, BALENO, CELERIO, DZIRE, EECO, FRONX, S-PRESSO, SUPER CARRY, SWIFT, WagonR","Models Count":"10","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/plug-spark/09482m00651","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/plug-spark/media_1ab6681f712b4af05245315f6993102a6f2044957.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 100, '/images/parts/msgp/media_1ab6681f712b4af05245315f6993102a6f2044957.jpg', '/images/parts/spark-plug.jpg'),
    ('BULB_TAIL LAMP', 'bulb-tail-lamp-09471m121a0', 'BULB_TAIL LAMP (Tail Lamps) — Part No: 09471M121A0. Compatible models: ZEN ESTILO.', 'MSGP-09471M121A0', '09471M121A0', '09471M121A0', 'tail-lamps', 145, 'Tail Lamps', '{"Part Number":"09471M121A0","Part Type":"Tail Lamps","Listed Models":"ZEN ESTILO","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/bulb-tail-lamp/09471m121a0","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/bulb-tail-lamp/media_1008062521c17dafa73e547d84b201a0cb95574d8.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1008062521c17dafa73e547d84b201a0cb95574d8.jpg', '/images/parts/tail-light.jpg'),
    ('TAIL LAMP (RIGHT)', 'tail-lamp-right-35650m53m00', 'TAIL LAMP (RIGHT) (Tail Lamps) — Part No: 35650M53M00. Compatible models: ALTO 800.', 'MSGP-35650M53M00', '35650M53M00', '35650M53M00', 'tail-lamps', 870, 'Tail Lamps', '{"Part Number":"35650M53M00","Part Type":"Tail Lamps","Listed Models":"ALTO 800","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/tail-lamp-right/35650m53m00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/tail-lamp-right/media_1d8fa9ea67642efdcf9158760ddbdba958efe1c46.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1d8fa9ea67642efdcf9158760ddbdba958efe1c46.jpg', '/images/parts/tail-light.jpg'),
    ('TAIL LAMP (RIGHT)', 'tail-lamp-right-35650m53t00', 'TAIL LAMP (RIGHT) (Tail Lamps) — Part No: 35650M53T00. Compatible models: ALTO K10.', 'MSGP-35650M53T00', '35650M53T00', '35650M53T00', 'tail-lamps', 745, 'Tail Lamps', '{"Part Number":"35650M53T00","Part Type":"Tail Lamps","Listed Models":"ALTO K10","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/tail-lamp-right/35650m53t00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/tail-lamp-right/media_111505b1bea96363d4727cbe0b826e1c2cb078b14.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_111505b1bea96363d4727cbe0b826e1c2cb078b14.jpg', '/images/parts/tail-light.jpg'),
    ('TAIL LAMP (RIGHT)', 'tail-lamp-right-35650m55ra0', 'TAIL LAMP (RIGHT) (Tail Lamps) — Part No: 35650M55RA0. Compatible models: SWIFT.', 'MSGP-35650M55RA0', '35650M55RA0', '35650M55RA0', 'tail-lamps', 5495, 'Tail Lamps', '{"Part Number":"35650M55RA0","Part Type":"Tail Lamps","Listed Models":"SWIFT","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/tail-lamp-right/35650m55ra0","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/tail-lamp-right/media_1cf38a7c2c45b98c41472a8f8d72c6ae954a423e5.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1cf38a7c2c45b98c41472a8f8d72c6ae954a423e5.jpg', '/images/parts/tail-light.jpg'),
    ('TAIL LAMP (RIGHT)', 'tail-lamp-right-35650m55t12', 'TAIL LAMP (RIGHT) (Tail Lamps) — Part No: 35650M55T12. Compatible models: BALENO.', 'MSGP-35650M55T12', '35650M55T12', '35650M55T12', 'tail-lamps', 4699, 'Tail Lamps', '{"Part Number":"35650M55T12","Part Type":"Tail Lamps","Listed Models":"BALENO","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/tail-lamp-right/35650m55t12"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_1008062521c17dafa73e547d84b201a0cb95574d8.jpg', '/images/parts/tail-light.jpg'),
    ('LAMP UNIT_ REAR COMBINATION RIGHT HAND', 'lamp-unit-rear-combination-right-hand-35650m55u00', 'LAMP UNIT_ REAR COMBINATION RIGHT HAND (Tail Lamps) — Part No: 35650M55U00. Compatible models: DZIRE.', 'MSGP-35650M55U00', '35650M55U00', '35650M55U00', 'tail-lamps', 3520, 'Tail Lamps', '{"Part Number":"35650M55U00","Part Type":"Tail Lamps","Listed Models":"DZIRE","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/lamp-unit-rear-combination-right-hand/35650m55u00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/lamp-unit-rear-combination-right-hand/media_1aeb9e6cc440017bb657ab7876f107c025a0c4bed.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1aeb9e6cc440017bb657ab7876f107c025a0c4bed.jpg', '/images/parts/tail-light.jpg'),
    ('TAIL LAMP (RIGHT)', 'tail-lamp-right-35650m56r00', 'TAIL LAMP (RIGHT) (Tail Lamps) — Part No: 35650M56R00. Compatible models: DZIRE.', 'MSGP-35650M56R00', '35650M56R00', '35650M56R00', 'tail-lamps', 2599, 'Tail Lamps', '{"Part Number":"35650M56R00","Part Type":"Tail Lamps","Listed Models":"DZIRE","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/tail-lamp-right/35650m56r00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/tail-lamp-right/media_1da87380d5ec3a3f9f3a9a35f15dbf934b9aa280d.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1da87380d5ec3a3f9f3a9a35f15dbf934b9aa280d.jpg', '/images/parts/tail-light.jpg'),
    ('TAIL LAMP (RIGHT)', 'tail-lamp-right-35650m60m00', 'TAIL LAMP (RIGHT) (Tail Lamps) — Part No: 35650M60M00. Compatible models: ERTIGA.', 'MSGP-35650M60M00', '35650M60M00', '35650M60M00', 'tail-lamps', 1265, 'Tail Lamps', '{"Part Number":"35650M60M00","Part Type":"Tail Lamps","Listed Models":"ERTIGA","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/tail-lamp-right/35650m60m00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/tail-lamp-right/media_1e5a0972583c08b6e8cee14e1e39fc92bb946b781.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1e5a0972583c08b6e8cee14e1e39fc92bb946b781.jpg', '/images/parts/tail-light.jpg'),
    ('BELT_ WATER PUMP', 'belt-water-pump-1752172rb0', 'BELT_ WATER PUMP (Water Pump Belt) — Part No: 17521-72RB0. Compatible models: BREZZA, CIAZ, ERTIGA, S-CROSS, XL6.', 'MSGP-17521-72RB0', '17521-72RB0', '17521-72RB0', 'water-pump-belt', 1530, 'Water Pump Belt', '{"Part Number":"17521-72RB0","Part Type":"Water Pump Belt","Listed Models":"BREZZA, CIAZ, ERTIGA, S-CROSS, XL6","Models Count":"5","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/belt-water-pump/17521-72rb0","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/belt-water-pump/media_19781371b5905b785b64f4ebb5e40221c7028cbf1.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 100, '/images/parts/msgp/media_19781371b5905b785b64f4ebb5e40221c7028cbf1.jpg', '/images/parts/timing-belt.jpg'),
    ('BELTWATER PUMP', 'beltwater-pump-1752181p00', 'BELTWATER PUMP (Water Pump Belt) — Part No: 17521-81P00. Compatible models: ALTO K10, CELERIO, S-PRESSO, WagonR.', 'MSGP-17521-81P00', '17521-81P00', '17521-81P00', 'water-pump-belt', 710, 'Water Pump Belt', '{"Part Number":"17521-81P00","Part Type":"Water Pump Belt","Listed Models":"ALTO K10, CELERIO, S-PRESSO, WagonR","Models Count":"4","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/beltwater-pump/17521-81p00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/beltwater-pump/media_163a9f5ac117eecef18b93490b05b6af8bcdbbb1f.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 95, '/images/parts/msgp/media_163a9f5ac117eecef18b93490b05b6af8bcdbbb1f.jpg', '/images/parts/timing-belt.jpg'),
    ('BELT_WATER PUMP', 'belt-water-pump-1752181pb0', 'BELT_WATER PUMP (Water Pump Belt) — Part No: 17521-81PB0. Compatible models: BALENO.', 'MSGP-17521-81PB0', '17521-81PB0', '17521-81PB0', 'water-pump-belt', 1650, 'Water Pump Belt', '{"Part Number":"17521-81PB0","Part Type":"Water Pump Belt","Listed Models":"BALENO","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/belt-water-pump/17521-81pb0"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_19781371b5905b785b64f4ebb5e40221c7028cbf1.jpg', '/images/parts/timing-belt.jpg'),
    ('BELT_WATER PUMP', 'belt-water-pump-17521m50r00', 'BELT_WATER PUMP (Water Pump Belt) — Part No: 17521M50R00. Compatible models: BALENO.', 'MSGP-17521M50R00', '17521M50R00', '17521M50R00', 'water-pump-belt', 225, 'Water Pump Belt', '{"Part Number":"17521M50R00","Part Type":"Water Pump Belt","Listed Models":"BALENO","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/belt-water-pump/17521m50r00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/belt-water-pump/media_152e1729ebca9ba0b9205f6b78e4905256cd4046f.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_152e1729ebca9ba0b9205f6b78e4905256cd4046f.jpg', '/images/parts/timing-belt.jpg'),
    ('BELT_WATER PUMP', 'belt-water-pump-17521m52t00', 'BELT_WATER PUMP (Water Pump Belt) — Part No: 17521M52T00. Compatible models: ERTIGA, XL6.', 'MSGP-17521M52T00', '17521M52T00', '17521M52T00', 'water-pump-belt', 370, 'Water Pump Belt', '{"Part Number":"17521M52T00","Part Type":"Water Pump Belt","Listed Models":"ERTIGA, XL6","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/belt-water-pump/17521m52t00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/belt-water-pump/media_18620e9de30526407b166a88dbec324de2304b664.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_18620e9de30526407b166a88dbec324de2304b664.jpg', '/images/parts/timing-belt.jpg'),
    ('BELT-WATER PUMP', 'belt-water-pump-17521m53m00', 'BELT-WATER PUMP (Water Pump Belt) — Part No: 17521M53M00. Compatible models: ALTO 800.', 'MSGP-17521M53M00', '17521M53M00', '17521M53M00', 'water-pump-belt', 170, 'Water Pump Belt', '{"Part Number":"17521M53M00","Part Type":"Water Pump Belt","Listed Models":"ALTO 800","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/belt-water-pump/17521m53m00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/belt-water-pump/media_181c50e82cbc8aef47b7383b2a0a5bc407e8c4786.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_181c50e82cbc8aef47b7383b2a0a5bc407e8c4786.jpg', '/images/parts/timing-belt.jpg'),
    ('BELT_WATER PUMP', 'belt-water-pump-17521m56ra0', 'BELT_WATER PUMP (Water Pump Belt) — Part No: 17521M56RA0. Compatible models: CIAZ, ERTIGA.', 'MSGP-17521M56RA0', '17521M56RA0', '17521M56RA0', 'water-pump-belt', 440, 'Water Pump Belt', '{"Part Number":"17521M56RA0","Part Type":"Water Pump Belt","Listed Models":"CIAZ, ERTIGA","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/belt-water-pump/17521m56ra0","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/belt-water-pump/media_174386b68541155a2506c4ee90b60812157bf4bfa.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_174386b68541155a2506c4ee90b60812157bf4bfa.jpg', '/images/parts/timing-belt.jpg'),
    ('BELT-WATER PUMP', 'belt-water-pump-17521m65l50', 'BELT-WATER PUMP (Water Pump Belt) — Part No: 17521M65L50. Compatible models: WagonR, ZEN ESTILO.', 'MSGP-17521M65L50', '17521M65L50', '17521M65L50', 'water-pump-belt', 265, 'Water Pump Belt', '{"Part Number":"17521M65L50","Part Type":"Water Pump Belt","Listed Models":"WagonR, ZEN ESTILO","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/belt-water-pump/17521m65l50","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/belt-water-pump/media_181c50e82cbc8aef47b7383b2a0a5bc407e8c4786.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_181c50e82cbc8aef47b7383b2a0a5bc407e8c4786.jpg', '/images/parts/timing-belt.jpg'),
    ('BELT_WATER PUMP', 'belt-water-pump-17521m66t00', 'BELT_WATER PUMP (Water Pump Belt) — Part No: 17521M66T00. Compatible models: BREZZA, GRAND VITARA, VICTORIS.', 'MSGP-17521M66T00', '17521M66T00', '17521M66T00', 'water-pump-belt', 350, 'Water Pump Belt', '{"Part Number":"17521M66T00","Part Type":"Water Pump Belt","Listed Models":"BREZZA, GRAND VITARA, VICTORIS","Models Count":"3","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/belt-water-pump/17521m66t00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/belt-water-pump/media_1787a9c70274c701e36bb5fee12d18956ee001c65.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 90, '/images/parts/msgp/media_1787a9c70274c701e36bb5fee12d18956ee001c65.jpg', '/images/parts/timing-belt.jpg'),
    ('BELT-WATER PUMP', 'belt-water-pump-17521m68k50', 'BELT-WATER PUMP (Water Pump Belt) — Part No: 17521M68K50. Compatible models: A-STAR, CELERIO, CIAZ, ERTIGA, RITZ, SWIFT.', 'MSGP-17521M68K50', '17521M68K50', '17521M68K50', 'water-pump-belt', 265, 'Water Pump Belt', '{"Part Number":"17521M68K50","Part Type":"Water Pump Belt","Listed Models":"A-STAR, CELERIO, CIAZ, ERTIGA, RITZ, SWIFT","Models Count":"6","Image Status":"Photo linked","Source URL":"https://www.marutisuzuki.com/genuine-parts/belt-water-pump/17521m68k50","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/belt-water-pump/media_1e151f87bff094685998d081bc4873d579f38ea69.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 100, '/images/parts/msgp/media_1e151f87bff094685998d081bc4873d579f38ea69.jpg', '/images/parts/timing-belt.jpg'),
    ('BELT_ WATER PUMP', 'belt-water-pump-17521m68p00', 'BELT_ WATER PUMP (Water Pump Belt) — Part No: 17521M68P00. Compatible models: BALENO, DZIRE, SWIFT.', 'MSGP-17521M68P00', '17521M68P00', '17521M68P00', 'water-pump-belt', 320, 'Water Pump Belt', '{"Part Number":"17521M68P00","Part Type":"Water Pump Belt","Listed Models":"BALENO, DZIRE, SWIFT","Models Count":"3","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/belt-water-pump/17521m68p00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/belt-water-pump/media_14a402ff14090f8038591b393ba526eae3689f984.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 90, '/images/parts/msgp/media_14a402ff14090f8038591b393ba526eae3689f984.jpg', '/images/parts/timing-belt.jpg'),
    ('BELT_WATER PUMP', 'belt-water-pump-17521m68pa0', 'BELT_WATER PUMP (Water Pump Belt) — Part No: 17521M68PA0. Compatible models: BALENO, BREZZA, DZIRE, ERTIGA, FRONX, IGNIS, S-PRESSO, SWIFT, WagonR.', 'MSGP-17521M68PA0', '17521M68PA0', '17521M68PA0', 'water-pump-belt', 200, 'Water Pump Belt', '{"Part Number":"17521M68PA0","Part Type":"Water Pump Belt","Listed Models":"BALENO, BREZZA, DZIRE, ERTIGA, FRONX, IGNIS, S-PRESSO, SWIFT, WagonR","Models Count":"9","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/belt-water-pump/17521m68pa0","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/belt-water-pump/media_172ea4d538482a5a636abc301a76a4785d1359ade.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 100, '/images/parts/msgp/media_172ea4d538482a5a636abc301a76a4785d1359ade.jpg', '/images/parts/timing-belt.jpg'),
    ('CYLINDER ASSEMBLY_ REAR WHEEL RH', 'cylinder-assembly-rear-wheel-rh-53401m73t00', 'CYLINDER ASSEMBLY_ REAR WHEEL RH (Wheel Cylinder Assembly) — Part No: 53401M73T00. Compatible models: JIMNY.', 'MSGP-53401M73T00', '53401M73T00', '53401M73T00', 'wheel-cylinder-assembly', 747, 'Wheel Cylinder Assembly', '{"Part Number":"53401M73T00","Part Type":"Wheel Cylinder Assembly","Listed Models":"JIMNY","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/cylinder-assembly-rear-wheel-rh/53401m73t00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/cylinder-assembly-rear-wheel-rh/media_1c2101c763dead3f9def96f5a6e224ee86bbf96b3.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1c2101c763dead3f9def96f5a6e224ee86bbf96b3.jpg', '/images/parts/msgp/media_1c2101c763dead3f9def96f5a6e224ee86bbf96b3.jpg'),
    ('.CYLINDER ASSY_REAR WHEEL', 'cylinder-assy-rear-wheel-53401m77p00', '.CYLINDER ASSY_REAR WHEEL (Wheel Cylinder Assembly) — Part No: 53401M77P00. Compatible models: SUPER CARRY.', 'MSGP-53401M77P00', '53401M77P00', '53401M77P00', 'wheel-cylinder-assembly', 438, 'Wheel Cylinder Assembly', '{"Part Number":"53401M77P00","Part Type":"Wheel Cylinder Assembly","Listed Models":"SUPER CARRY","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/cylinder-assy-rear-wheel/53401m77p00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/cylinder-assy-rear-wheel/media_1a05fc7c98bca64bf44116e34b4b7b5d943850091.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1a05fc7c98bca64bf44116e34b4b7b5d943850091.jpg', '/images/parts/msgp/media_1c2101c763dead3f9def96f5a6e224ee86bbf96b3.jpg'),
    ('CYLINDER ASSY_RR BRAKE_R', 'cylinder-assy-rr-brake-r-53401m78la0', 'CYLINDER ASSY_RR BRAKE_R (Wheel Cylinder Assembly) — Part No: 53401M78LA0. Compatible models: EECO.', 'MSGP-53401M78LA0', '53401M78LA0', '53401M78LA0', 'wheel-cylinder-assembly', 664, 'Wheel Cylinder Assembly', '{"Part Number":"53401M78LA0","Part Type":"Wheel Cylinder Assembly","Listed Models":"EECO","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/cylinder-assy-rr-brake-r/53401m78la0","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/cylinder-assy-rr-brake-r/media_15a17142ea9b0c88e6d3506ce30a3b93271ca5f8f.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_15a17142ea9b0c88e6d3506ce30a3b93271ca5f8f.jpg', '/images/parts/msgp/media_1c2101c763dead3f9def96f5a6e224ee86bbf96b3.jpg'),
    ('CYLINDER ASSY_ RR BRAKE_RH', 'cylinder-assy-rr-brake-rh-53401m81a01', 'CYLINDER ASSY_ RR BRAKE_RH (Wheel Cylinder Assembly) — Part No: 53401M81A01. Compatible models: EECO.', 'MSGP-53401M81A01', '53401M81A01', '53401M81A01', 'wheel-cylinder-assembly', 581, 'Wheel Cylinder Assembly', '{"Part Number":"53401M81A01","Part Type":"Wheel Cylinder Assembly","Listed Models":"EECO","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/cylinder-assy-rr-brake-rh/53401m81a01","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/cylinder-assy-rr-brake-rh/media_1aa4fecff53948d1e527c0021ccf3f4f4970b8b9c.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 80, '/images/parts/msgp/media_1aa4fecff53948d1e527c0021ccf3f4f4970b8b9c.jpg', '/images/parts/msgp/media_1c2101c763dead3f9def96f5a6e224ee86bbf96b3.jpg'),
    ('CYLINDER ASSY_ REAR WHEEL', 'cylinder-assy-rear-wheel-53402m55k00', 'CYLINDER ASSY_ REAR WHEEL (Wheel Cylinder Assembly) — Part No: 53402M55K00. Compatible models: BREZZA, ERTIGA, S-CROSS, SX4.', 'MSGP-53402M55K00', '53402M55K00', '53402M55K00', 'wheel-cylinder-assembly', 605, 'Wheel Cylinder Assembly', '{"Part Number":"53402M55K00","Part Type":"Wheel Cylinder Assembly","Listed Models":"BREZZA, ERTIGA, S-CROSS, SX4","Models Count":"4","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/cylinder-assy-rear-wheel/53402m55k00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/cylinder-assy-rear-wheel/media_180daaa21541b5a4d43dae20f7ab18d377c2c7b19.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 95, '/images/parts/msgp/media_180daaa21541b5a4d43dae20f7ab18d377c2c7b19.jpg', '/images/parts/msgp/media_1c2101c763dead3f9def96f5a6e224ee86bbf96b3.jpg'),
    ('CYLINDER ASSY_ REAR WHEEL', 'cylinder-assy-rear-wheel-53402m55k01', 'CYLINDER ASSY_ REAR WHEEL (Wheel Cylinder Assembly) — Part No: 53402M55K01. Compatible models: ERTIGA.', 'MSGP-53402M55K01', '53402M55K01', '53402M55K01', 'wheel-cylinder-assembly', 443, 'Wheel Cylinder Assembly', '{"Part Number":"53402M55K01","Part Type":"Wheel Cylinder Assembly","Listed Models":"ERTIGA","Models Count":"1","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/cylinder-assy-rear-wheel/53402m55k01"}'::jsonb, FALSE, 65, '/images/parts/msgp/media_1c2101c763dead3f9def96f5a6e224ee86bbf96b3.jpg', '/images/parts/msgp/media_1c2101c763dead3f9def96f5a6e224ee86bbf96b3.jpg'),
    ('CYLINDER ASSY_ RR WHEEL', 'cylinder-assy-rr-wheel-53402m62s00', 'CYLINDER ASSY_ RR WHEEL (Wheel Cylinder Assembly) — Part No: 53402M62S00. Compatible models: ALTO K10, S-PRESSO.', 'MSGP-53402M62S00', '53402M62S00', '53402M62S00', 'wheel-cylinder-assembly', 493, 'Wheel Cylinder Assembly', '{"Part Number":"53402M62S00","Part Type":"Wheel Cylinder Assembly","Listed Models":"ALTO K10, S-PRESSO","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/cylinder-assy-rr-wheel/53402m62s00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/cylinder-assy-rr-wheel/media_10c2b1fb17b3a7a45dce9a6eee1f36326b556d7f7.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_10c2b1fb17b3a7a45dce9a6eee1f36326b556d7f7.jpg', '/images/parts/msgp/media_1c2101c763dead3f9def96f5a6e224ee86bbf96b3.jpg'),
    ('CYLINDER ASSY_ REAR WHEEL', 'cylinder-assy-rear-wheel-53402m67l00', 'CYLINDER ASSY_ REAR WHEEL (Wheel Cylinder Assembly) — Part No: 53402M67L00. Compatible models: ALTO 800, ALTO K10, CELERIO, IGNIS, WagonR.', 'MSGP-53402M67L00', '53402M67L00', '53402M67L00', 'wheel-cylinder-assembly', 595, 'Wheel Cylinder Assembly', '{"Part Number":"53402M67L00","Part Type":"Wheel Cylinder Assembly","Listed Models":"ALTO 800, ALTO K10, CELERIO, IGNIS, WagonR","Models Count":"5","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/cylinder-assy-rear-wheel/53402m67l00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/cylinder-assy-rear-wheel/media_181cd44147bf7f80703ce4ca4b616b35df176518b.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 100, '/images/parts/msgp/media_181cd44147bf7f80703ce4ca4b616b35df176518b.jpg', '/images/parts/msgp/media_1c2101c763dead3f9def96f5a6e224ee86bbf96b3.jpg'),
    ('CYLINDER ASSY_REAR WHEEL', 'cylinder-assy-rear-wheel-53402m68k00', 'CYLINDER ASSY_REAR WHEEL (Wheel Cylinder Assembly) — Part No: 53402M68K00. Compatible models: BALENO, CELERIO, DZIRE, SWIFT, WagonR.', 'MSGP-53402M68K00', '53402M68K00', '53402M68K00', 'wheel-cylinder-assembly', 600, 'Wheel Cylinder Assembly', '{"Part Number":"53402M68K00","Part Type":"Wheel Cylinder Assembly","Listed Models":"BALENO, CELERIO, DZIRE, SWIFT, WagonR","Models Count":"5","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/cylinder-assy-rear-wheel/53402m68k00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/cylinder-assy-rear-wheel/media_1b5cc3d473a1376e7ffe7daff529904eedcc6f3db.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 100, '/images/parts/msgp/media_1b5cc3d473a1376e7ffe7daff529904eedcc6f3db.jpg', '/images/parts/msgp/media_1c2101c763dead3f9def96f5a6e224ee86bbf96b3.jpg'),
    ('CYLINDER ASSY_REAR WHEEL', 'cylinder-assy-rear-wheel-53402m68k10', 'CYLINDER ASSY_REAR WHEEL (Wheel Cylinder Assembly) — Part No: 53402M68K10. Compatible models: A-STAR, CELERIO.', 'MSGP-53402M68K10', '53402M68K10', '53402M68K10', 'wheel-cylinder-assembly', 553, 'Wheel Cylinder Assembly', '{"Part Number":"53402M68K10","Part Type":"Wheel Cylinder Assembly","Listed Models":"A-STAR, CELERIO","Models Count":"2","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/cylinder-assy-rear-wheel/53402m68k10","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/cylinder-assy-rear-wheel/media_17b2d414592d3c2c9a507d4cd74a7c1e7cfe8460e.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 85, '/images/parts/msgp/media_17b2d414592d3c2c9a507d4cd74a7c1e7cfe8460e.jpg', '/images/parts/msgp/media_1c2101c763dead3f9def96f5a6e224ee86bbf96b3.jpg'),
    ('CYLINDER ASSY_ REAR WHEEL', 'cylinder-assy-rear-wheel-53402m72r00', 'CYLINDER ASSY_ REAR WHEEL (Wheel Cylinder Assembly) — Part No: 53402M72R00. Compatible models: BREZZA, ERTIGA, XL6.', 'MSGP-53402M72R00', '53402M72R00', '53402M72R00', 'wheel-cylinder-assembly', 560, 'Wheel Cylinder Assembly', '{"Part Number":"53402M72R00","Part Type":"Wheel Cylinder Assembly","Listed Models":"BREZZA, ERTIGA, XL6","Models Count":"3","Image Status":"Check source","Source URL":"https://www.marutisuzuki.com/genuine-parts/cylinder-assy-rear-wheel/53402m72r00","Linked Photo URL":"https://www.marutisuzuki.com/genuine-parts/cylinder-assy-rear-wheel/media_1ab5ee5dfd076573f0c605cd8dee1ed487b28ebb1.avif?width=1200&format=pjpg&optimize=medium"}'::jsonb, TRUE, 90, '/images/parts/msgp/media_1ab5ee5dfd076573f0c605cd8dee1ed487b28ebb1.jpg', '/images/parts/msgp/media_1c2101c763dead3f9def96f5a6e224ee86bbf96b3.jpg')
)
INSERT INTO public.products (
  name, slug, description, internal_sku, oem_number, manufacturer_part_number,
  category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
  return_eligible, return_window_days, product_type, specifications, status, is_featured, is_demo, popularity_score
)
SELECT
  pd.name, pd.slug, pd.description, pd.internal_sku, pd.oem_number, pd.manufacturer_part_number,
  c.id, NULL, 'Maruti Suzuki Genuine Parts', ROUND(pd.selling_price * 0.72), pd.selling_price, 0, 18,
  TRUE, 7, pd.product_type, pd.specs, 'active', pd.is_featured, FALSE, pd.popularity_score
FROM p_data pd
JOIN public.categories c ON c.slug = pd.cat_slug
ON CONFLICT (internal_sku) DO UPDATE SET
  name = EXCLUDED.name, slug = EXCLUDED.slug, description = EXCLUDED.description,
  oem_number = EXCLUDED.oem_number, manufacturer_part_number = EXCLUDED.manufacturer_part_number,
  category_id = EXCLUDED.category_id, subcategory_id = NULL,
  selling_price = EXCLUDED.selling_price, product_type = EXCLUDED.product_type,
  specifications = EXCLUDED.specifications, status = 'active', is_featured = EXCLUDED.is_featured, is_demo = FALSE;

DELETE FROM public.product_images WHERE product_id IN (SELECT id FROM public.products WHERE internal_sku LIKE 'MSGP-%');
WITH p_imgs(internal_sku, image_url, alt_text, is_primary, sort_order) AS (
  VALUES
    ('MSGP-56110-63JA2', '/images/parts/msgp/media_107cd2e194275e83bbf33f10fe4dfb544387eea4d.jpg', 'ACTUATOR ASSY_ ABS (56110-63JA2)', TRUE, 1),
    ('MSGP-56110-63JA2', '/images/parts/msgp/media_1e66c3d124744392957624eb0fd416208067d1555.jpg', 'ACTUATOR ASSY_ ABS Studio Fallback', FALSE, 2),
    ('MSGP-56110M51KA1', '/images/parts/msgp/media_1e66c3d124744392957624eb0fd416208067d1555.jpg', 'ACTUATOR ASSY_ ABS (56110M51KA1)', TRUE, 1),
    ('MSGP-56110M65M81', '/images/parts/msgp/media_107cd2e194275e83bbf33f10fe4dfb544387eea4d.jpg', 'ABS ACTUATOR ASSEMBLY (56110M65M81)', TRUE, 1),
    ('MSGP-56110M65M81', '/images/parts/msgp/media_1e66c3d124744392957624eb0fd416208067d1555.jpg', 'ABS ACTUATOR ASSEMBLY Studio Fallback', FALSE, 2),
    ('MSGP-56110M67P81', '/images/parts/msgp/media_1e66c3d124744392957624eb0fd416208067d1555.jpg', 'ACTUATOR S/ASSY_ABS (56110M67P81)', TRUE, 1),
    ('MSGP-56110M71MB0', '/images/parts/msgp/media_1067b470e6f55cf92cd9fe32495258ac16a4faa72.jpg', 'ABS ACTUATOR ASSEMBLY (56110M71MB0)', TRUE, 1),
    ('MSGP-56110M71MB0', '/images/parts/msgp/media_1e66c3d124744392957624eb0fd416208067d1555.jpg', 'ABS ACTUATOR ASSEMBLY Studio Fallback', FALSE, 2),
    ('MSGP-56110M74L84', '/images/parts/msgp/media_107cd2e194275e83bbf33f10fe4dfb544387eea4d.jpg', 'ABS ACTUATOR ASSEMBLY (56110M74L84)', TRUE, 1),
    ('MSGP-56110M74L84', '/images/parts/msgp/media_1e66c3d124744392957624eb0fd416208067d1555.jpg', 'ABS ACTUATOR ASSEMBLY Studio Fallback', FALSE, 2),
    ('MSGP-56110M76M81', '/images/parts/msgp/media_1067b470e6f55cf92cd9fe32495258ac16a4faa72.jpg', 'ACTUATOR S/ASSY_ ABS (56110M76M81)', TRUE, 1),
    ('MSGP-56110M76M81', '/images/parts/msgp/media_1e66c3d124744392957624eb0fd416208067d1555.jpg', 'ACTUATOR S/ASSY_ ABS Studio Fallback', FALSE, 2),
    ('MSGP-56110M79M81', '/images/parts/msgp/media_1e66c3d124744392957624eb0fd416208067d1555.jpg', 'ABS ACTUATOR ASSEMBLY (56110M79M81)', TRUE, 1),
    ('MSGP-56130M54T01', '/images/parts/msgp/media_1067b470e6f55cf92cd9fe32495258ac16a4faa72.jpg', 'ACTUATOR ASSYABS (56130M54T01)', TRUE, 1),
    ('MSGP-56130M54T01', '/images/parts/msgp/media_1e66c3d124744392957624eb0fd416208067d1555.jpg', 'ACTUATOR ASSYABS Studio Fallback', FALSE, 2),
    ('MSGP-56130M55TB1', '/images/parts/msgp/media_107cd2e194275e83bbf33f10fe4dfb544387eea4d.jpg', 'ACTUATOR ASSEMBLY_ESP (56130M55TB1)', TRUE, 1),
    ('MSGP-56130M55TB1', '/images/parts/msgp/media_1e66c3d124744392957624eb0fd416208067d1555.jpg', 'ACTUATOR ASSEMBLY_ESP Studio Fallback', FALSE, 2),
    ('MSGP-56130M62SB1', '/images/parts/msgp/media_1e66c3d124744392957624eb0fd416208067d1555.jpg', 'ACTUATOR ASSY_ESP (56130M62SB1)', TRUE, 1),
    ('MSGP-56130M66TA0', '/images/parts/msgp/media_1067b470e6f55cf92cd9fe32495258ac16a4faa72.jpg', 'ACTUATOR ASSEMBLY_ESP (56130M66TA0)', TRUE, 1),
    ('MSGP-56130M66TA0', '/images/parts/msgp/media_1e66c3d124744392957624eb0fd416208067d1555.jpg', 'ACTUATOR ASSEMBLY_ESP Studio Fallback', FALSE, 2),
    ('MSGP-56130M66TB0', '/images/parts/msgp/media_107cd2e194275e83bbf33f10fe4dfb544387eea4d.jpg', 'ACTUATOR ASSEMBLY_ESP (56130M66TB0)', TRUE, 1),
    ('MSGP-56130M66TB0', '/images/parts/msgp/media_1e66c3d124744392957624eb0fd416208067d1555.jpg', 'ACTUATOR ASSEMBLY_ESP Studio Fallback', FALSE, 2),
    ('MSGP-56130M69RA1', '/images/parts/msgp/media_1e66c3d124744392957624eb0fd416208067d1555.jpg', 'ABS ACTUATOR ASSEMBLY (56130M69RA1)', TRUE, 1),
    ('MSGP-48150M55T10-BJC', '/images/parts/msgp/media_1b3444176cdfef928ef47703f0124f5830e072e88.jpg', 'MODULE ASSEMBLY_AIRBAG (BLACK/CHROME) (48150M55T10-BJC)', TRUE, 1),
    ('MSGP-48150M55T10-BJC', '/images/parts/airbag.jpg', 'MODULE ASSEMBLY_AIRBAG (BLACK/CHROME) Studio Fallback', FALSE, 2),
    ('MSGP-48150M65M10-GMN', '/images/parts/msgp/media_1b3444176cdfef928ef47703f0124f5830e072e88.jpg', 'AIRBAG MODULE ASSEMBLY (48150M65M10-GMN)', TRUE, 1),
    ('MSGP-48150M65M10-GMN', '/images/parts/airbag.jpg', 'AIRBAG MODULE ASSEMBLY Studio Fallback', FALSE, 2),
    ('MSGP-48150M67P10-BDB', '/images/parts/msgp/media_1bd30045b958e72b9160bb9ca1ccd548ab2fa4e54.jpg', 'AIRBAG MODULE ASSEMBLY (48150M67P10-BDB)', TRUE, 1),
    ('MSGP-48150M67P10-BDB', '/images/parts/airbag.jpg', 'AIRBAG MODULE ASSEMBLY Studio Fallback', FALSE, 2),
    ('MSGP-48150M68P10-C48', '/images/parts/msgp/media_1c5023287d82299afa722264370dde78177c87b6f.jpg', 'AIRBAG MODULE ASSEMBLY (CHROME) (48150M68P10-C48)', TRUE, 1),
    ('MSGP-48150M68P10-C48', '/images/parts/airbag.jpg', 'AIRBAG MODULE ASSEMBLY (CHROME) Studio Fallback', FALSE, 2),
    ('MSGP-48150M69R00-C48', '/images/parts/msgp/media_17d393e78277528be3e4f61dadf272e43ada8275c.jpg', 'MODULE ASSYAIRBAG (48150M69R00-C48)', TRUE, 1),
    ('MSGP-48150M69R00-C48', '/images/parts/airbag.jpg', 'MODULE ASSYAIRBAG Studio Fallback', FALSE, 2),
    ('MSGP-48150M69R20-C48', '/images/parts/msgp/media_140e1ffe8f248e942de5e2a0a837db048c189bbb5.jpg', 'MODULE ASSYAIRBAG (48150M69R20-C48)', TRUE, 1),
    ('MSGP-48150M69R20-C48', '/images/parts/airbag.jpg', 'MODULE ASSYAIRBAG Studio Fallback', FALSE, 2),
    ('MSGP-48150M74L12-C48', '/images/parts/msgp/media_1fc4c50cc8098a29ebac09787f01b66db02905bf8.jpg', 'AIRBAG MODULE ASSEMBLY (48150M74L12-C48)', TRUE, 1),
    ('MSGP-48150M74L12-C48', '/images/parts/airbag.jpg', 'AIRBAG MODULE ASSEMBLY Studio Fallback', FALSE, 2),
    ('MSGP-48150M74L12-GMN', '/images/parts/msgp/media_147f88186f695f26db7575b24755b0d5c218982fe.jpg', 'AIRBAG MODULE ASSEMBLY (48150M74L12-GMN)', TRUE, 1),
    ('MSGP-48150M74L12-GMN', '/images/parts/airbag.jpg', 'AIRBAG MODULE ASSEMBLY Studio Fallback', FALSE, 2),
    ('MSGP-48150M79M11-C48', '/images/parts/msgp/media_1f1188f1d7a06e5e9ce6d0f7fd0109750045f4f0e.jpg', 'AIRBAG MODULE ASSEMBLY (48150M79M11-C48)', TRUE, 1),
    ('MSGP-48150M79M11-C48', '/images/parts/airbag.jpg', 'AIRBAG MODULE ASSEMBLY Studio Fallback', FALSE, 2),
    ('MSGP-48150M82P00-C48', '/images/parts/msgp/media_1f8280c8a7543ddfdfa735114753d3110a8e10db4.jpg', 'AIRBAG MODULE ASSEMBLY (48150M82P00-C48)', TRUE, 1),
    ('MSGP-48150M82P00-C48', '/images/parts/airbag.jpg', 'AIRBAG MODULE ASSEMBLY Studio Fallback', FALSE, 2),
    ('MSGP-48150M82P10-C48', '/images/parts/msgp/media_12c7d8ec6c67d0c621854a57dd3741ccb6d5c9953.jpg', 'AIRBAG MODULE ASSEMBLY (48150M82P10-C48)', TRUE, 1),
    ('MSGP-48150M82P10-C48', '/images/parts/airbag.jpg', 'AIRBAG MODULE ASSEMBLY Studio Fallback', FALSE, 2),
    ('MSGP-13780-62M00', '/images/parts/msgp/media_17dde0aceaa20145a04c30b6076647b32960e0aad.jpg', 'AIR FILTER (13780-62M00)', TRUE, 1),
    ('MSGP-13780-62M00', '/images/parts/air-filter.jpg', 'AIR FILTER Studio Fallback', FALSE, 2),
    ('MSGP-13780M50R00', '/images/parts/msgp/media_190e045686a4d2c279c45827822220d667d65b315.jpg', 'AIR FILTER (13780M50R00)', TRUE, 1),
    ('MSGP-13780M50R00', '/images/parts/air-filter.jpg', 'AIR FILTER Studio Fallback', FALSE, 2),
    ('MSGP-13780M53T50', '/images/parts/msgp/media_1afa3927d474a96ce72f3a6c9737b70c8b5419410.jpg', 'ELEMENT_AIR CLEANER (13780M53T50)', TRUE, 1),
    ('MSGP-13780M53T50', '/images/parts/air-filter.jpg', 'ELEMENT_AIR CLEANER Studio Fallback', FALSE, 2),
    ('MSGP-13780M55K00', '/images/parts/msgp/media_1715db30b53fb26fef5c0478c20fa55f67cc497c1.jpg', 'AIR FILTER (13780M55K00)', TRUE, 1),
    ('MSGP-13780M55K00', '/images/parts/air-filter.jpg', 'AIR FILTER Studio Fallback', FALSE, 2),
    ('MSGP-13780M55KD0', '/images/parts/msgp/media_138ac471aa43baa2b2baa90099d4dc19c2ac5b133.jpg', 'AIR FILTER (13780M55KD0)', TRUE, 1),
    ('MSGP-13780M55KD0', '/images/parts/air-filter.jpg', 'AIR FILTER Studio Fallback', FALSE, 2),
    ('MSGP-13780M55R50', '/images/parts/msgp/media_1ec2ae90be5c8131ce4d6efcd0248ac45985576cc.jpg', 'AIR FILTER (13780M55R50)', TRUE, 1),
    ('MSGP-13780M55R50', '/images/parts/air-filter.jpg', 'AIR FILTER Studio Fallback', FALSE, 2),
    ('MSGP-13780M56RA0', '/images/parts/msgp/media_1d3ce2602df0c40b4742757853d3eddb3c0013aad.jpg', 'AIR FILTER (13780M56RA0)', TRUE, 1),
    ('MSGP-13780M56RA0', '/images/parts/air-filter.jpg', 'AIR FILTER Studio Fallback', FALSE, 2),
    ('MSGP-13780M62S00', '/images/parts/msgp/media_1e16f9f139503fbeb8a9b13fd2414f7205f11ff40.jpg', 'AIR FILTER (13780M62S00)', TRUE, 1),
    ('MSGP-13780M62S00', '/images/parts/air-filter.jpg', 'AIR FILTER Studio Fallback', FALSE, 2),
    ('MSGP-13780M65L00', '/images/parts/msgp/media_138ac471aa43baa2b2baa90099d4dc19c2ac5b133.jpg', 'AIR FILTER (13780M65L00)', TRUE, 1),
    ('MSGP-13780M65L00', '/images/parts/air-filter.jpg', 'AIR FILTER Studio Fallback', FALSE, 2),
    ('MSGP-51300-55K00', '/images/parts/msgp/media_1436e73d89e94bffe80fd2f1358bd82baed3a717a.jpg', 'BOOSTER ASSY_BRAKE MASTER (51300-55K00)', TRUE, 1),
    ('MSGP-51300-55K00', '/images/parts/brake-booster.jpg', 'BOOSTER ASSY_BRAKE MASTER Studio Fallback', FALSE, 2),
    ('MSGP-51300-63J00', '/images/parts/brake-booster.jpg', 'BOOSTER ASSY_BRAKE MASTER (51300-63J00)', TRUE, 1),
    ('MSGP-51300-75J20', '/images/parts/msgp/media_1436e73d89e94bffe80fd2f1358bd82baed3a717a.jpg', 'BOOSTER ASSY_BRAKE MASTER (51300-75J20)', TRUE, 1),
    ('MSGP-51300-75J20', '/images/parts/brake-booster.jpg', 'BOOSTER ASSY_BRAKE MASTER Studio Fallback', FALSE, 2),
    ('MSGP-51300-80J00', '/images/parts/brake-booster.jpg', 'BOOSTER ASSY_BRAKE MASTER (51300-80J00)', TRUE, 1),
    ('MSGP-51300-83K00', '/images/parts/msgp/media_1436e73d89e94bffe80fd2f1358bd82baed3a717a.jpg', 'BOOSTER ASSY_ BRAKE MASTER (51300-83K00)', TRUE, 1),
    ('MSGP-51300-83K00', '/images/parts/brake-booster.jpg', 'BOOSTER ASSY_ BRAKE MASTER Studio Fallback', FALSE, 2),
    ('MSGP-51300M50R00', '/images/parts/brake-booster.jpg', 'BOOSTER ASSY_ BRAKE MASTER (51300M50R00)', TRUE, 1),
    ('MSGP-51300M50R10', '/images/parts/msgp/media_1436e73d89e94bffe80fd2f1358bd82baed3a717a.jpg', 'BOOSTER ASSY_BRAKE MASTER (51300M50R10)', TRUE, 1),
    ('MSGP-51300M50R10', '/images/parts/brake-booster.jpg', 'BOOSTER ASSY_BRAKE MASTER Studio Fallback', FALSE, 2),
    ('MSGP-51300M50RE0', '/images/parts/brake-booster.jpg', 'BOOSTER ASSY_ BRAKE MASTER (51300M50RE0)', TRUE, 1),
    ('MSGP-51300M53M30', '/images/parts/msgp/media_1436e73d89e94bffe80fd2f1358bd82baed3a717a.jpg', 'VACUUM BOOSTER ASSY (51300M53M30)', TRUE, 1),
    ('MSGP-51300M53M30', '/images/parts/brake-booster.jpg', 'VACUUM BOOSTER ASSY Studio Fallback', FALSE, 2),
    ('MSGP-51300M53M60', '/images/parts/brake-booster.jpg', 'VACUUM BOOSTER ASSY (51300M53M60)', TRUE, 1),
    ('MSGP-51300M55TE0', '/images/parts/msgp/media_1436e73d89e94bffe80fd2f1358bd82baed3a717a.jpg', 'BOOSTER ASSEMBLY_BRAKE MASTER (51300M55TE0)', TRUE, 1),
    ('MSGP-51300M55TE0', '/images/parts/brake-booster.jpg', 'BOOSTER ASSEMBLY_BRAKE MASTER Studio Fallback', FALSE, 2),
    ('MSGP-51300M55TR0', '/images/parts/msgp/media_1436e73d89e94bffe80fd2f1358bd82baed3a717a.jpg', 'BOOSTER ASSEMBLY_BRAKE MASTER (51300M55TR0)', TRUE, 1),
    ('MSGP-51300M55TR0', '/images/parts/brake-booster.jpg', 'BOOSTER ASSEMBLY_BRAKE MASTER Studio Fallback', FALSE, 2),
    ('MSGP-51300M60MK0', '/images/parts/brake-booster.jpg', 'BOOSTER ASSY_ BRAKE MASTER (51300M60MK0)', TRUE, 1),
    ('MSGP-51300M62S00', '/images/parts/msgp/media_1436e73d89e94bffe80fd2f1358bd82baed3a717a.jpg', 'BOOSTER ASSY_ BRAKE MASTER (51300M62S00)', TRUE, 1),
    ('MSGP-51300M62S00', '/images/parts/brake-booster.jpg', 'BOOSTER ASSY_ BRAKE MASTER Studio Fallback', FALSE, 2),
    ('MSGP-51300M62S20', '/images/parts/brake-booster.jpg', 'BOOSTER ASSEMBLY_BRAKE MASTER (51300M62S20)', TRUE, 1),
    ('MSGP-55101M50S00', '/images/parts/msgp/media_13c2823f86441e343c43b945082a1a0265240d375.jpg', 'CALIPER ASSY_ FRONT BRAKE RH (55101M50S00)', TRUE, 1),
    ('MSGP-55101M50S00', '/images/parts/brake-caliper.jpg', 'CALIPER ASSY_ FRONT BRAKE RH Studio Fallback', FALSE, 2),
    ('MSGP-55101M60M00', '/images/parts/msgp/media_19f609cf9fea456f0c9b26a3a7dca938115fdce14.jpg', 'FRONT BRAKE CALIPER ASSY-RIGHT (55101M60M00)', TRUE, 1),
    ('MSGP-55101M60M00', '/images/parts/brake-caliper.jpg', 'FRONT BRAKE CALIPER ASSY-RIGHT Studio Fallback', FALSE, 2),
    ('MSGP-55101M62S20', '/images/parts/msgp/media_13c2823f86441e343c43b945082a1a0265240d375.jpg', 'CALIPER ASSY_FRONT BRAKE_R (55101M62S20)', TRUE, 1),
    ('MSGP-55101M62S20', '/images/parts/brake-caliper.jpg', 'CALIPER ASSY_FRONT BRAKE_R Studio Fallback', FALSE, 2),
    ('MSGP-55101M65M00', '/images/parts/msgp/media_1e9be8419927f1439696c80bd298b556839a9b098.jpg', 'FRONT BRAKE CALIPER ASSY-RIGHT (55101M65M00)', TRUE, 1),
    ('MSGP-55101M65M00', '/images/parts/brake-caliper.jpg', 'FRONT BRAKE CALIPER ASSY-RIGHT Studio Fallback', FALSE, 2),
    ('MSGP-55101M66R00', '/images/parts/msgp/media_19f609cf9fea456f0c9b26a3a7dca938115fdce14.jpg', 'FRONT BRAKE CALIPER ASSY-RIGHT (55101M66R00)', TRUE, 1),
    ('MSGP-55101M66R00', '/images/parts/brake-caliper.jpg', 'FRONT BRAKE CALIPER ASSY-RIGHT Studio Fallback', FALSE, 2),
    ('MSGP-55101M67P00', '/images/parts/msgp/media_1262767e171dbec642389fd13155740e8606c0efe.jpg', 'FRONT BRAKE CALIPER ASSY-RIGHT (55101M67P00)', TRUE, 1),
    ('MSGP-55101M67P00', '/images/parts/brake-caliper.jpg', 'FRONT BRAKE CALIPER ASSY-RIGHT Studio Fallback', FALSE, 2),
    ('MSGP-55101M68K10', '/images/parts/msgp/media_158a5362dacf4e84c392df59450d2725fd26128cd.jpg', 'FRONT BRAKE CALIPER ASSY-RIGHT (55101M68K10)', TRUE, 1),
    ('MSGP-55101M68K10', '/images/parts/brake-caliper.jpg', 'FRONT BRAKE CALIPER ASSY-RIGHT Studio Fallback', FALSE, 2),
    ('MSGP-55101M68P00', '/images/parts/msgp/media_146febd7173f3078b381cc4dab0462e735cad99d4.jpg', 'FRONT BRAKE CALIPER ASSY-RIGHT (55101M68P00)', TRUE, 1),
    ('MSGP-55101M68P00', '/images/parts/brake-caliper.jpg', 'FRONT BRAKE CALIPER ASSY-RIGHT Studio Fallback', FALSE, 2),
    ('MSGP-55101M69R00', '/images/parts/msgp/media_1fe2a0762e21d403c598643c3ea7323a9dd88596e.jpg', 'CALIPER ASSY_FRONT BRAKE_R (55101M69R00)', TRUE, 1),
    ('MSGP-55101M69R00', '/images/parts/brake-caliper.jpg', 'CALIPER ASSY_FRONT BRAKE_R Studio Fallback', FALSE, 2),
    ('MSGP-55101M75J30', '/images/parts/msgp/media_12bf72acf9ca8d0ac8d2eb5811a0c9c68a934cc85.jpg', 'FRONT BRAKE CALIPER ASSY-RIGHT (55101M75J30)', TRUE, 1),
    ('MSGP-55101M75J30', '/images/parts/brake-caliper.jpg', 'FRONT BRAKE CALIPER ASSY-RIGHT Studio Fallback', FALSE, 2),
    ('MSGP-55101M75J43', '/images/parts/msgp/media_1adce05143529eddea6a15d37ba702f8a19922e15.jpg', 'FRONT BRAKE CALIPER ASSY-RIGHT (55101M75J43)', TRUE, 1),
    ('MSGP-55101M75J43', '/images/parts/brake-caliper.jpg', 'FRONT BRAKE CALIPER ASSY-RIGHT Studio Fallback', FALSE, 2),
    ('MSGP-55101M77P01', '/images/parts/msgp/media_1e9be8419927f1439696c80bd298b556839a9b098.jpg', 'CALIPER ASSY_FRONT BRAKE_R (55101M77P01)', TRUE, 1),
    ('MSGP-55101M77P01', '/images/parts/brake-caliper.jpg', 'CALIPER ASSY_FRONT BRAKE_R Studio Fallback', FALSE, 2),
    ('MSGP-55101M78L00', '/images/parts/msgp/media_114ad42a7c3c3a5b986552a120cfb716458a2b628.jpg', 'FRONT BRAKE CALIPER ASSY-RIGHT (55101M78L00)', TRUE, 1),
    ('MSGP-55101M78L00', '/images/parts/brake-caliper.jpg', 'FRONT BRAKE CALIPER ASSY-RIGHT Studio Fallback', FALSE, 2),
    ('MSGP-53702M74L00', '/images/parts/msgp/media_16915a31b5e2add4833e8c96bd2357d99500581a6.jpg', 'BRAKE STRUT ASSEMBLY (LEFT) (53702M74L00)', TRUE, 1),
    ('MSGP-53702M74L00', '/images/parts/msgp/media_16a369c25f4687bb5b1668e9cd8a890d2c6347434.jpg', 'BRAKE STRUT ASSEMBLY (LEFT) Studio Fallback', FALSE, 2),
    ('MSGP-99000M25020', '/images/parts/msgp/media_16a369c25f4687bb5b1668e9cd8a890d2c6347434.jpg', 'BRAKE CALIPER GREASE (99000M25020)', TRUE, 1),
    ('MSGP-43511A79G01', '/images/parts/msgp/media_10278c39643945c8c72d476f184075e44ab8399f1.jpg', 'DRUM_ BRAKE - NON ABS (43511A79G01)', TRUE, 1),
    ('MSGP-43511A79G01', '/images/parts/brake-drum.jpg', 'DRUM_ BRAKE - NON ABS Studio Fallback', FALSE, 2),
    ('MSGP-43511M55K10', '/images/parts/msgp/media_10278c39643945c8c72d476f184075e44ab8399f1.jpg', 'BRAKE DRUM (43511M55K10)', TRUE, 1),
    ('MSGP-43511M55K10', '/images/parts/brake-drum.jpg', 'BRAKE DRUM Studio Fallback', FALSE, 2),
    ('MSGP-43511M68P00', '/images/parts/msgp/media_181233596c9636fec2241108d689f9c995957a1d4.jpg', 'DRUMBRAKE REAR (43511M68P00)', TRUE, 1),
    ('MSGP-43511M68P00', '/images/parts/brake-drum.jpg', 'DRUMBRAKE REAR Studio Fallback', FALSE, 2),
    ('MSGP-43511M68P70', '/images/parts/msgp/media_1e26188f31b838baac5bcd92e41297385a8171139.jpg', 'DRUM_BRAKE REAR (43511M68P70)', TRUE, 1),
    ('MSGP-43511M68P70', '/images/parts/brake-drum.jpg', 'DRUM_BRAKE REAR Studio Fallback', FALSE, 2),
    ('MSGP-43511M72R00', '/images/parts/msgp/media_15ee1a9db8283c617fdb18a1b2b46a9305a6486de.jpg', 'DRUM_REAR BRAKE (43511M72R00)', TRUE, 1),
    ('MSGP-43511M72R00', '/images/parts/brake-drum.jpg', 'DRUM_REAR BRAKE Studio Fallback', FALSE, 2),
    ('MSGP-43511M75J10', '/images/parts/msgp/media_14a49114d8d0f6446d75e04c2dcc360e1f9569ea7.jpg', 'BRAKE DRUM (43511M75J10)', TRUE, 1),
    ('MSGP-43511M75J10', '/images/parts/brake-drum.jpg', 'BRAKE DRUM Studio Fallback', FALSE, 2),
    ('MSGP-43511M75J20', '/images/parts/msgp/media_10f1b8e7e3f1be1fe48f6b99ef3b26b081275285a.jpg', 'BRAKE DRUM (43511M75J20)', TRUE, 1),
    ('MSGP-43511M75J20', '/images/parts/brake-drum.jpg', 'BRAKE DRUM Studio Fallback', FALSE, 2),
    ('MSGP-43511M75J30', '/images/parts/msgp/media_1aedc4ea1674bba8427a2bf0c8a7e8b56423194f8.jpg', 'BRAKE DRUM (43511M75J30)', TRUE, 1),
    ('MSGP-43511M75J30', '/images/parts/brake-drum.jpg', 'BRAKE DRUM Studio Fallback', FALSE, 2),
    ('MSGP-43511M76M10', '/images/parts/msgp/media_1b917531457b644dd399bc8528b6a8968f5ff7f28.jpg', 'DRUM_BRAKE REAR (43511M76M10)', TRUE, 1),
    ('MSGP-43511M76M10', '/images/parts/brake-drum.jpg', 'DRUM_BRAKE REAR Studio Fallback', FALSE, 2),
    ('MSGP-43511M77P00', '/images/parts/msgp/media_124e6b65f9bcdc37461cf167b829abe30125f84d3.jpg', 'DRUM_ BRAKE REAR (43511M77P00)', TRUE, 1),
    ('MSGP-43511M77P00', '/images/parts/brake-drum.jpg', 'DRUM_ BRAKE REAR Studio Fallback', FALSE, 2),
    ('MSGP-51000M50R12', '/images/parts/msgp/media_1b014d785be36a9e242a3e39fc91bf5ac916c0599.jpg', 'BRAKE MASTER CYLINDER ASSEMBLY (51000M50R12)', TRUE, 1),
    ('MSGP-51000M50R91', '/images/parts/msgp/media_1fb91d362dde5aeb705906949c5ffd8da6bcd6619.jpg', 'BRAKE MASTER CYLINDER ASSEMBLY (51000M50R91)', TRUE, 1),
    ('MSGP-51000M50R91', '/images/parts/msgp/media_1b014d785be36a9e242a3e39fc91bf5ac916c0599.jpg', 'BRAKE MASTER CYLINDER ASSEMBLY Studio Fallback', FALSE, 2),
    ('MSGP-51000M50RE1', '/images/parts/msgp/media_142edd4cf52b47a7eb6c3816c87f0024f81bf71ed.jpg', 'CYLINDER ASSY_BRAKE MASTER (51000M50RE1)', TRUE, 1),
    ('MSGP-51000M50RE1', '/images/parts/msgp/media_1b014d785be36a9e242a3e39fc91bf5ac916c0599.jpg', 'CYLINDER ASSY_BRAKE MASTER Studio Fallback', FALSE, 2),
    ('MSGP-51000M50RP0', '/images/parts/msgp/media_1b014d785be36a9e242a3e39fc91bf5ac916c0599.jpg', 'CYLINDER ASSY_BRAKE MASTER (51000M50RP0)', TRUE, 1),
    ('MSGP-51000M53M30', '/images/parts/msgp/media_16f66aa35b2cb7382c3b81604390204b932909560.jpg', 'BRAKE MASTER CYLINDER ASSEMBLY (51000M53M30)', TRUE, 1),
    ('MSGP-51000M53M30', '/images/parts/msgp/media_1b014d785be36a9e242a3e39fc91bf5ac916c0599.jpg', 'BRAKE MASTER CYLINDER ASSEMBLY Studio Fallback', FALSE, 2),
    ('MSGP-51000M53M60', '/images/parts/msgp/media_1c664ebb1105bfa09c2cc9b076c603dfef5fb987a.jpg', 'BRAKE MASTER CYLINDER ASSEMBLY (51000M53M60)', TRUE, 1),
    ('MSGP-51000M53M60', '/images/parts/msgp/media_1b014d785be36a9e242a3e39fc91bf5ac916c0599.jpg', 'BRAKE MASTER CYLINDER ASSEMBLY Studio Fallback', FALSE, 2),
    ('MSGP-51000M55T00', '/images/parts/msgp/media_1fb91d362dde5aeb705906949c5ffd8da6bcd6619.jpg', 'CYLINDER ASSEMBLY_BRAKE MASTER (51000M55T00)', TRUE, 1),
    ('MSGP-51000M55T00', '/images/parts/msgp/media_1b014d785be36a9e242a3e39fc91bf5ac916c0599.jpg', 'CYLINDER ASSEMBLY_BRAKE MASTER Studio Fallback', FALSE, 2),
    ('MSGP-51000M55TL0', '/images/parts/msgp/media_1cf322c73c5bcb593a52dc01acf29c8d33e81e578.jpg', 'CYLINDER ASSEMBLY_BRAKE MASTER (51000M55TL0)', TRUE, 1),
    ('MSGP-51000M55TL0', '/images/parts/msgp/media_1b014d785be36a9e242a3e39fc91bf5ac916c0599.jpg', 'CYLINDER ASSEMBLY_BRAKE MASTER Studio Fallback', FALSE, 2),
    ('MSGP-51000M55TR0', '/images/parts/msgp/media_16e44c46eecbf0cd9500ca9fc07cb7074590755a9.jpg', 'CYLINDER ASSEMBLY_BRAKE MASTER (51000M55TR0)', TRUE, 1),
    ('MSGP-51000M55TR0', '/images/parts/msgp/media_1b014d785be36a9e242a3e39fc91bf5ac916c0599.jpg', 'CYLINDER ASSEMBLY_BRAKE MASTER Studio Fallback', FALSE, 2),
    ('MSGP-51000M58Q00', '/images/parts/msgp/media_1cb7449d8c9c6874aa9de142e9d263b47635655e0.jpg', 'CYLINDER ASSY,BRAKE MASTER (51000M58Q00)', TRUE, 1),
    ('MSGP-51000M58Q00', '/images/parts/msgp/media_1b014d785be36a9e242a3e39fc91bf5ac916c0599.jpg', 'CYLINDER ASSY,BRAKE MASTER Studio Fallback', FALSE, 2),
    ('MSGP-51000M60M20', '/images/parts/msgp/media_122fd9a73d5f9d9a111d004f65a56116497b7939e.jpg', 'BRAKE MASTER CYLINDER ASSEMBLY (51000M60M20)', TRUE, 1),
    ('MSGP-51000M60M20', '/images/parts/msgp/media_1b014d785be36a9e242a3e39fc91bf5ac916c0599.jpg', 'BRAKE MASTER CYLINDER ASSEMBLY Studio Fallback', FALSE, 2),
    ('MSGP-51000M60M30', '/images/parts/msgp/media_1fdc7b915c84398def02683b5c2477e354f8d0834.jpg', 'BRAKE MASTER CYLINDER ASSEMBLY (51000M60M30)', TRUE, 1),
    ('MSGP-51000M60M30', '/images/parts/msgp/media_1b014d785be36a9e242a3e39fc91bf5ac916c0599.jpg', 'BRAKE MASTER CYLINDER ASSEMBLY Studio Fallback', FALSE, 2),
    ('MSGP-51000M62S02', '/images/parts/msgp/media_1b5cf9742c65ab8014a0d9039d2a4974bedb4f1d0.jpg', 'BRAKE MASTER CYLINDER ASSEMBLY (51000M62S02)', TRUE, 1),
    ('MSGP-51000M62S02', '/images/parts/msgp/media_1b014d785be36a9e242a3e39fc91bf5ac916c0599.jpg', 'BRAKE MASTER CYLINDER ASSEMBLY Studio Fallback', FALSE, 2),
    ('MSGP-51000M62S20', '/images/parts/msgp/media_142edd4cf52b47a7eb6c3816c87f0024f81bf71ed.jpg', 'BRAKE MASTER CYLINDER ASSEMBLY (51000M62S20)', TRUE, 1),
    ('MSGP-51000M62S20', '/images/parts/msgp/media_1b014d785be36a9e242a3e39fc91bf5ac916c0599.jpg', 'BRAKE MASTER CYLINDER ASSEMBLY Studio Fallback', FALSE, 2),
    ('MSGP-51000M74L01', '/images/parts/msgp/media_12ba3369196f421b66e85999e795fc88d718ae472.jpg', 'BRAKE MASTER CYLINDER ASSEMBLY (51000M74L01)', TRUE, 1),
    ('MSGP-51000M74L01', '/images/parts/msgp/media_1b014d785be36a9e242a3e39fc91bf5ac916c0599.jpg', 'BRAKE MASTER CYLINDER ASSEMBLY Studio Fallback', FALSE, 2),
    ('MSGP-55210M79F00', '/images/parts/msgp/media_1b11ab625758d6b22a896a20b8a397e2661f05095.jpg', 'BRAKE PAD SET (55210M79F00)', TRUE, 1),
    ('MSGP-55210M79F00', '/images/parts/brake-pads.jpg', 'BRAKE PAD SET Studio Fallback', FALSE, 2),
    ('MSGP-55800-55Q00', '/images/parts/msgp/media_1b11ab625758d6b22a896a20b8a397e2661f05095.jpg', 'PAD SET (55800-55Q00)', TRUE, 1),
    ('MSGP-55800-55Q00', '/images/parts/brake-pads.jpg', 'PAD SET Studio Fallback', FALSE, 2),
    ('MSGP-55800-68L22', '/images/parts/msgp/media_1d195b30e7ba54159a8e71e2ce3518ce721a6c774.jpg', 'BRAKE PAD SET (55800-68L22)', TRUE, 1),
    ('MSGP-55800-68L22', '/images/parts/brake-pads.jpg', 'BRAKE PAD SET Studio Fallback', FALSE, 2),
    ('MSGP-55810M50S00', '/images/parts/msgp/media_1d195b30e7ba54159a8e71e2ce3518ce721a6c774.jpg', 'BRAKE PAD SET (55810M50S00)', TRUE, 1),
    ('MSGP-55810M50S00', '/images/parts/brake-pads.jpg', 'BRAKE PAD SET Studio Fallback', FALSE, 2),
    ('MSGP-55810M55K00', '/images/parts/msgp/media_1268e19acf07f700f2271d8bb8209f775d4706ac5.jpg', 'BRAKE PAD SET (55810M55K00)', TRUE, 1),
    ('MSGP-55810M55K00', '/images/parts/brake-pads.jpg', 'BRAKE PAD SET Studio Fallback', FALSE, 2),
    ('MSGP-55810M55R01', '/images/parts/msgp/media_1268e19acf07f700f2271d8bb8209f775d4706ac5.jpg', 'BRAKE PAD SET (55810M55R01)', TRUE, 1),
    ('MSGP-55810M55R01', '/images/parts/brake-pads.jpg', 'BRAKE PAD SET Studio Fallback', FALSE, 2),
    ('MSGP-55810M60M00', '/images/parts/msgp/media_1268e19acf07f700f2271d8bb8209f775d4706ac5.jpg', 'BRAKE PAD SET (55810M60M00)', TRUE, 1),
    ('MSGP-55810M60M00', '/images/parts/brake-pads.jpg', 'BRAKE PAD SET Studio Fallback', FALSE, 2),
    ('MSGP-53200M53T00', '/images/parts/msgp/media_1a970aa8c69795ee6c7acdc44d72b785c0a0d2151.jpg', 'SHOE KIT (53200M53T00)', TRUE, 1),
    ('MSGP-53200M53T00', '/images/parts/brake-drum.jpg', 'SHOE KIT Studio Fallback', FALSE, 2),
    ('MSGP-53200M54T00', '/images/parts/msgp/media_1e0312b7834679b5da5f6b49ef98db85b7b7efe70.jpg', 'SHOE SET (53200M54T00)', TRUE, 1),
    ('MSGP-53200M54T00', '/images/parts/brake-drum.jpg', 'SHOE SET Studio Fallback', FALSE, 2),
    ('MSGP-53200M66T00', '/images/parts/msgp/media_1ecde140b78545cda1a78a08bbb40388743fc1460.jpg', 'SHOE SET_ BRAKE (53200M66T00)', TRUE, 1),
    ('MSGP-53200M66T00', '/images/parts/brake-drum.jpg', 'SHOE SET_ BRAKE Studio Fallback', FALSE, 2),
    ('MSGP-53200M67L00', '/images/parts/msgp/media_10f2f05d6f4402da5532562c30763d70ba95a1fc0.jpg', 'BRAKE SHOE SET (53200M67L00)', TRUE, 1),
    ('MSGP-53200M67L00', '/images/parts/brake-drum.jpg', 'BRAKE SHOE SET Studio Fallback', FALSE, 2),
    ('MSGP-53200M68K10', '/images/parts/msgp/media_1f10a01884500d66836acc31fecda70df0f11703d.jpg', 'BRAKE SHOE SET (53200M68K10)', TRUE, 1),
    ('MSGP-53200M68K10', '/images/parts/brake-drum.jpg', 'BRAKE SHOE SET Studio Fallback', FALSE, 2),
    ('MSGP-53200M68P00', '/images/parts/msgp/media_14875271174b5c394e25eb0d096f22577184f09e3.jpg', 'BRAKE SHOE SET (53200M68P00)', TRUE, 1),
    ('MSGP-53200M68P00', '/images/parts/brake-drum.jpg', 'BRAKE SHOE SET Studio Fallback', FALSE, 2),
    ('MSGP-53200M69R00', '/images/parts/msgp/media_1d1c2751a897ca02a9ecfbc1b322329bb8c337050.jpg', 'SHOE SET BRAKE (53200M69R00)', TRUE, 1),
    ('MSGP-53200M69R00', '/images/parts/brake-drum.jpg', 'SHOE SET BRAKE Studio Fallback', FALSE, 2),
    ('MSGP-53200M72R01', '/images/parts/msgp/media_1eb3d4af3642d987781cc8b950c076400b5443cb8.jpg', 'SHOE SET_ BRAKE (53200M72R01)', TRUE, 1),
    ('MSGP-53200M72R01', '/images/parts/brake-drum.jpg', 'SHOE SET_ BRAKE Studio Fallback', FALSE, 2),
    ('MSGP-53200M73T00', '/images/parts/msgp/media_163c02745baa2adbe4bd5c10551b59909558a66f5.jpg', 'SHOE SET (53200M73T00)', TRUE, 1),
    ('MSGP-53200M73T00', '/images/parts/brake-drum.jpg', 'SHOE SET Studio Fallback', FALSE, 2),
    ('MSGP-53200M74L00', '/images/parts/msgp/media_136948ce929df7ac9070fadfb6087839efe5013a5.jpg', 'BRAKE SHOE SET (53200M74L00)', TRUE, 1),
    ('MSGP-53200M74L00', '/images/parts/brake-drum.jpg', 'BRAKE SHOE SET Studio Fallback', FALSE, 2),
    ('MSGP-03211M0408A', '/images/parts/msgp/media_17a4f855be68bb4456ab300c043a1fa6a34b5a7bc.jpg', 'SCREW (03211M0408A)', TRUE, 1),
    ('MSGP-03211M0512A', '/images/parts/msgp/media_17a4f855be68bb4456ab300c043a1fa6a34b5a7bc.jpg', 'SCREW (03211M0512A)', TRUE, 1),
    ('MSGP-08321M01063', '/images/parts/msgp/media_1101d66826cb56b408a9814ebc4906c8d82f054e9.jpg', 'LOCK WASHER (08321M01063)', TRUE, 1),
    ('MSGP-08321M01063', '/images/parts/msgp/media_17a4f855be68bb4456ab300c043a1fa6a34b5a7bc.jpg', 'LOCK WASHER Studio Fallback', FALSE, 2),
    ('MSGP-08321M0108A', '/images/parts/msgp/media_1b3b0ed75c632d614043470ef00489fa7a649daa3.jpg', 'LOCK WASHER (08321M0108A)', TRUE, 1),
    ('MSGP-08321M0108A', '/images/parts/msgp/media_17a4f855be68bb4456ab300c043a1fa6a34b5a7bc.jpg', 'LOCK WASHER Studio Fallback', FALSE, 2),
    ('MSGP-09100-10222', '/images/parts/msgp/media_1bc2f846bf67eee802372fdfbf732b77d677d86cc.jpg', 'BOLT (09100-10222)', TRUE, 1),
    ('MSGP-09100-10222', '/images/parts/msgp/media_17a4f855be68bb4456ab300c043a1fa6a34b5a7bc.jpg', 'BOLT Studio Fallback', FALSE, 2),
    ('MSGP-51410M69R20', '/images/parts/msgp/media_1101d66826cb56b408a9814ebc4906c8d82f054e9.jpg', 'BRAKE PIPE (51410M69R20)', TRUE, 1),
    ('MSGP-51410M69R20', '/images/parts/msgp/media_17a4f855be68bb4456ab300c043a1fa6a34b5a7bc.jpg', 'BRAKE PIPE Studio Fallback', FALSE, 2),
    ('MSGP-51450M80T00', '/images/parts/msgp/media_1b3b0ed75c632d614043470ef00489fa7a649daa3.jpg', 'PIPE_HU TO HOSE RR_R (51450M80T00)', TRUE, 1),
    ('MSGP-51450M80T00', '/images/parts/msgp/media_17a4f855be68bb4456ab300c043a1fa6a34b5a7bc.jpg', 'PIPE_HU TO HOSE RR_R Studio Fallback', FALSE, 2),
    ('MSGP-51810M79F00', '/images/parts/msgp/media_1bc2f846bf67eee802372fdfbf732b77d677d86cc.jpg', 'PISTON SET_MASTER CYLINDER (51810M79F00)', TRUE, 1),
    ('MSGP-51810M79F00', '/images/parts/msgp/media_17a4f855be68bb4456ab300c043a1fa6a34b5a7bc.jpg', 'PISTON SET_MASTER CYLINDER Studio Fallback', FALSE, 2),
    ('MSGP-53232M74L00', '/images/parts/msgp/media_10d340a389ce70f843d594df7bb97d23ea4790040.jpg', 'SPRING_ SHOE RETURN LOWER (53232M74L00)', TRUE, 1),
    ('MSGP-53232M74L00', '/images/parts/msgp/media_17a4f855be68bb4456ab300c043a1fa6a34b5a7bc.jpg', 'SPRING_ SHOE RETURN LOWER Studio Fallback', FALSE, 2),
    ('MSGP-T9046M70621-100', '/images/parts/msgp/media_10d340a389ce70f843d594df7bb97d23ea4790040.jpg', 'CLIP (T9046M70621-100)', TRUE, 1),
    ('MSGP-T9046M70621-100', '/images/parts/msgp/media_17a4f855be68bb4456ab300c043a1fa6a34b5a7bc.jpg', 'CLIP Studio Fallback', FALSE, 2),
    ('MSGP-55191M76G10', '/images/parts/msgp/media_12cbf5a9af3e86a48ccc2d9c3f22698c75f24feb2.jpg', 'CALIPER PIN (55191M76G10)', TRUE, 1),
    ('MSGP-55191M76G10', '/images/parts/brake-caliper.jpg', 'CALIPER PIN Studio Fallback', FALSE, 2),
    ('MSGP-23710M53M40', '/images/parts/msgp/media_141face7205225b501a1c7ee0e3119c89c8b74459.jpg', 'CABLE ASSYCLUTCH RH (23710M53M40)', TRUE, 1),
    ('MSGP-23710M53T30', '/images/parts/msgp/media_1389c63f81201526a8523ef3e286f336dfb5bab40.jpg', 'CABLE ASSY_CLUTCH RH (23710M53T30)', TRUE, 1),
    ('MSGP-23710M53T30', '/images/parts/msgp/media_141face7205225b501a1c7ee0e3119c89c8b74459.jpg', 'CABLE ASSY_CLUTCH RH Studio Fallback', FALSE, 2),
    ('MSGP-23710M66L20', '/images/parts/msgp/media_141face7205225b501a1c7ee0e3119c89c8b74459.jpg', 'CABLE ASSY_ CLUTCH RH (23710M66L20)', TRUE, 1),
    ('MSGP-23710M66L21', '/images/parts/msgp/media_18aff15acc43d63b3d7e64651e95c256a196fabf1.jpg', 'CABLE ASSY_ CLUTCH RH (23710M66L21)', TRUE, 1),
    ('MSGP-23710M66L21', '/images/parts/msgp/media_141face7205225b501a1c7ee0e3119c89c8b74459.jpg', 'CABLE ASSY_ CLUTCH RH Studio Fallback', FALSE, 2),
    ('MSGP-23710M66R20', '/images/parts/msgp/media_17941cb15abb5331921406e5b9e3fc6da11bee7f0.jpg', 'CABLE ASSY_CLUTCH RH (23710M66R20)', TRUE, 1),
    ('MSGP-23710M66R20', '/images/parts/msgp/media_141face7205225b501a1c7ee0e3119c89c8b74459.jpg', 'CABLE ASSY_CLUTCH RH Studio Fallback', FALSE, 2),
    ('MSGP-23710M67KC0', '/images/parts/msgp/media_1e9903839e56f63cd5e023cb1380dd16c61c152f9.jpg', 'CABLE ASSY_CLUTCH RH (23710M67KC0)', TRUE, 1),
    ('MSGP-23710M67KC0', '/images/parts/msgp/media_141face7205225b501a1c7ee0e3119c89c8b74459.jpg', 'CABLE ASSY_CLUTCH RH Studio Fallback', FALSE, 2),
    ('MSGP-23710M67L00', '/images/parts/msgp/media_1389c63f81201526a8523ef3e286f336dfb5bab40.jpg', 'CABLE ASSY_CLUTCH RH (23710M67L00)', TRUE, 1),
    ('MSGP-23710M67L00', '/images/parts/msgp/media_141face7205225b501a1c7ee0e3119c89c8b74459.jpg', 'CABLE ASSY_CLUTCH RH Studio Fallback', FALSE, 2),
    ('MSGP-23710M67P01', '/images/parts/msgp/media_1e3548dcfd2f1b55ae923c8d8d17d88baa8236d70.jpg', 'CABLE ASSY_ CLUTCH RH (23710M67P01)', TRUE, 1),
    ('MSGP-23710M67P01', '/images/parts/msgp/media_141face7205225b501a1c7ee0e3119c89c8b74459.jpg', 'CABLE ASSY_ CLUTCH RH Studio Fallback', FALSE, 2),
    ('MSGP-23710M68P21', '/images/parts/msgp/media_14d10570d4834b8a463de6e70da877d97d93584d1.jpg', 'CABLE ASSY CLUTCH RH (23710M68P21)', TRUE, 1),
    ('MSGP-23710M68P21', '/images/parts/msgp/media_141face7205225b501a1c7ee0e3119c89c8b74459.jpg', 'CABLE ASSY CLUTCH RH Studio Fallback', FALSE, 2),
    ('MSGP-23710M68P61', '/images/parts/msgp/media_1f8394af7b92dccbf88f430646a4ae1c1dc3192be.jpg', 'CABLE ASSY_CLUTCH RH (23710M68P61)', TRUE, 1),
    ('MSGP-23710M68P61', '/images/parts/msgp/media_141face7205225b501a1c7ee0e3119c89c8b74459.jpg', 'CABLE ASSY_CLUTCH RH Studio Fallback', FALSE, 2),
    ('MSGP-23710M69R20', '/images/parts/msgp/media_1831e3740260d3a965a58ee777c871ffc2ddacb0d.jpg', 'CABLE ASSY_CLUTCH RH (23710M69R20)', TRUE, 1),
    ('MSGP-23710M69R20', '/images/parts/msgp/media_141face7205225b501a1c7ee0e3119c89c8b74459.jpg', 'CABLE ASSY_CLUTCH RH Studio Fallback', FALSE, 2),
    ('MSGP-22100M50R00', '/images/parts/msgp/media_1f37db9bdfba2c2b6481057c5b3a0c74bb76c3a2e.jpg', 'CLUTCH - COVER ASSY (22100M50R00)', TRUE, 1),
    ('MSGP-22100M50R00', '/images/parts/clutch-kit.jpg', 'CLUTCH - COVER ASSY Studio Fallback', FALSE, 2),
    ('MSGP-22100M50U00', '/images/parts/msgp/media_1ec0297b98844455721221589611feb7e1c1c5fdb.jpg', 'COVER ASSEMBLY CLUTCH (22100M50U00)', TRUE, 1),
    ('MSGP-22100M50U00', '/images/parts/clutch-kit.jpg', 'COVER ASSEMBLY CLUTCH Studio Fallback', FALSE, 2),
    ('MSGP-22100M53M00', '/images/parts/msgp/media_116f4ed1015ba876d74f668f4dfe07c90fe67d886.jpg', 'CLUTCH - COVER ASSY (22100M53M00)', TRUE, 1),
    ('MSGP-22100M53M00', '/images/parts/clutch-kit.jpg', 'CLUTCH - COVER ASSY Studio Fallback', FALSE, 2),
    ('MSGP-22100M53M20', '/images/parts/msgp/media_18b10eb56318fad593555eb745569a6c4c79425e8.jpg', 'CLUTCH - COVER ASSY (22100M53M20)', TRUE, 1),
    ('MSGP-22100M53M20', '/images/parts/clutch-kit.jpg', 'CLUTCH - COVER ASSY Studio Fallback', FALSE, 2),
    ('MSGP-22100M55K01', '/images/parts/msgp/media_15fa2086ab35f19f6897e494f916a66193805f165.jpg', 'CLUTCH - COVER ASSY (22100M55K01)', TRUE, 1),
    ('MSGP-22100M55K01', '/images/parts/clutch-kit.jpg', 'CLUTCH - COVER ASSY Studio Fallback', FALSE, 2),
    ('MSGP-22100M55T00', '/images/parts/msgp/media_1f37db9bdfba2c2b6481057c5b3a0c74bb76c3a2e.jpg', 'COVER ASSEMBLY_CLUTCH (22100M55T00)', TRUE, 1),
    ('MSGP-22100M55T00', '/images/parts/clutch-kit.jpg', 'COVER ASSEMBLY_CLUTCH Studio Fallback', FALSE, 2),
    ('MSGP-22100M60M00', '/images/parts/msgp/media_16e6fab45d863f7ed640caee1f945e700a16f6031.jpg', 'CLUTCH - COVER ASSY (22100M60M00)', TRUE, 1),
    ('MSGP-22100M60M00', '/images/parts/clutch-kit.jpg', 'CLUTCH - COVER ASSY Studio Fallback', FALSE, 2),
    ('MSGP-22100M67K40', '/images/parts/msgp/media_1d928180e8d0c34900e6a4110fc62821448bc162e.jpg', 'COVER ASY CLUTCH (22100M67K40)', TRUE, 1),
    ('MSGP-22100M67K40', '/images/parts/clutch-kit.jpg', 'COVER ASY CLUTCH Studio Fallback', FALSE, 2),
    ('MSGP-22100M67KC0', '/images/parts/msgp/media_16b6d5adcaed5feb790c2f3340d70f1c7636367bd.jpg', 'CLUTCH - COVER ASSY (22100M67KC0)', TRUE, 1),
    ('MSGP-22100M67KC0', '/images/parts/clutch-kit.jpg', 'CLUTCH - COVER ASSY Studio Fallback', FALSE, 2),
    ('MSGP-22100M68K00', '/images/parts/msgp/media_1388ea9ef83a9635574dccabb201eb53aa7b2d841.jpg', 'CLUTCH - COVER ASSY (22100M68K00)', TRUE, 1),
    ('MSGP-22100M68K00', '/images/parts/clutch-kit.jpg', 'CLUTCH - COVER ASSY Studio Fallback', FALSE, 2),
    ('MSGP-22400M53M20', '/images/parts/msgp/media_10709364de625bb9e13a7e1879252a29b108828f0.jpg', 'CLUTCH - DISC (22400M53M20)', TRUE, 1),
    ('MSGP-22400M53M20', '/images/parts/clutch-kit.jpg', 'CLUTCH - DISC Studio Fallback', FALSE, 2),
    ('MSGP-22400M55K01', '/images/parts/msgp/media_14b885214226461b1cc5c08b666c822d68b236fdd.jpg', 'CLUTCH - DISC (22400M55K01)', TRUE, 1),
    ('MSGP-22400M55K01', '/images/parts/clutch-kit.jpg', 'CLUTCH - DISC Studio Fallback', FALSE, 2),
    ('MSGP-22400M60M20', '/images/parts/msgp/media_123e3f4197af787aca64bf7d58acf85e64e5e7159.jpg', 'CLUTCH - DISC (22400M60M20)', TRUE, 1),
    ('MSGP-22400M60M20', '/images/parts/clutch-kit.jpg', 'CLUTCH - DISC Studio Fallback', FALSE, 2),
    ('MSGP-22400M66R00', '/images/parts/msgp/media_1d4a4a5067bc6126bea4ab94f0a0eab3419b8482b.jpg', 'CLUTCH - DISC (22400M66R00)', TRUE, 1),
    ('MSGP-22400M66R00', '/images/parts/clutch-kit.jpg', 'CLUTCH - DISC Studio Fallback', FALSE, 2),
    ('MSGP-22400M67K42', '/images/parts/msgp/media_16f4f4f75c932046d139b352d9ecbf353a8ecf7ff.jpg', 'CLUTCH - DISC (22400M67K42)', TRUE, 1),
    ('MSGP-22400M67K42', '/images/parts/clutch-kit.jpg', 'CLUTCH - DISC Studio Fallback', FALSE, 2),
    ('MSGP-22400M67KC1', '/images/parts/msgp/media_18a6cf30926751c739b320e6bb365fead850795f5.jpg', 'CLUTCH - DISC (22400M67KC1)', TRUE, 1),
    ('MSGP-22400M67KC1', '/images/parts/clutch-kit.jpg', 'CLUTCH - DISC Studio Fallback', FALSE, 2),
    ('MSGP-22400M68K80', '/images/parts/msgp/media_17fa7dbcc09f75e39c85029b2335a4e83b9b66327.jpg', 'CLUTCH - DISC (22400M68K80)', TRUE, 1),
    ('MSGP-22400M68K80', '/images/parts/clutch-kit.jpg', 'CLUTCH - DISC Studio Fallback', FALSE, 2),
    ('MSGP-22400M72R00', '/images/parts/msgp/media_17b008e294054ad6a4b3b5aff23f28a10880b5a05.jpg', 'CLUTCH - DISC (22400M72R00)', TRUE, 1),
    ('MSGP-22400M72R00', '/images/parts/clutch-kit.jpg', 'CLUTCH - DISC Studio Fallback', FALSE, 2),
    ('MSGP-22000M55LA1', '/images/parts/msgp/media_1ee1809e9ed71d0fc8330552b3ae93fca21258f86.jpg', 'CLUTCH ASSY (22000M55LA1)', TRUE, 1),
    ('MSGP-22000M55LA1', '/images/parts/clutch-kit.jpg', 'CLUTCH ASSY Studio Fallback', FALSE, 2),
    ('MSGP-22000M72R20', '/images/parts/msgp/media_1b907a85f005a1e631c0c58b1fbc4ec69031d6631.jpg', 'CLUTCH SET (22000M72R20)', TRUE, 1),
    ('MSGP-22000M72R20', '/images/parts/clutch-kit.jpg', 'CLUTCH SET Studio Fallback', FALSE, 2),
    ('MSGP-22011M53M01', '/images/parts/msgp/media_17a3258f4b44eb67661aca9b180933cb546010d83.jpg', 'CLUTCH SET (22011M53M01)', TRUE, 1),
    ('MSGP-22011M53M01', '/images/parts/clutch-kit.jpg', 'CLUTCH SET Studio Fallback', FALSE, 2),
    ('MSGP-22011M67K42', '/images/parts/msgp/media_1d93c3224ca217a386af714b5b439773242a24120.jpg', 'CLUTCH SET(NEW WAGON-R) (22011M67K42)', TRUE, 1),
    ('MSGP-22011M67K42', '/images/parts/clutch-kit.jpg', 'CLUTCH SET(NEW WAGON-R) Studio Fallback', FALSE, 2),
    ('MSGP-22011M76MA0', '/images/parts/msgp/media_1ee1809e9ed71d0fc8330552b3ae93fca21258f86.jpg', 'CLUTCH SET (22011M76MA0)', TRUE, 1),
    ('MSGP-22011M76MA0', '/images/parts/clutch-kit.jpg', 'CLUTCH SET Studio Fallback', FALSE, 2),
    ('MSGP-22011M77P00', '/images/parts/msgp/media_1a003ceed705099c949835b997fbd891240b0b748.jpg', 'CLUTCH SET (22011M77P00)', TRUE, 1),
    ('MSGP-22011M77P00', '/images/parts/clutch-kit.jpg', 'CLUTCH SET Studio Fallback', FALSE, 2),
    ('MSGP-22011M78L00', '/images/parts/msgp/media_19bbc9c9aaab37f2e46eee10f429236598e53baff.jpg', 'CLUTCH SET (22011M78L00)', TRUE, 1),
    ('MSGP-22011M78L00', '/images/parts/clutch-kit.jpg', 'CLUTCH SET Studio Fallback', FALSE, 2),
    ('MSGP-11518-63J20', '/images/parts/msgp/media_1850c1d3cc1cd8aee107a30d073f30ee7c37d364d.jpg', 'PLUG OIL DRAIN (11518-63J20)', TRUE, 1),
    ('MSGP-11518M63J30', '/images/parts/msgp/media_1850c1d3cc1cd8aee107a30d073f30ee7c37d364d.jpg', 'PLUG OIL DRAIN (11518M63J30)', TRUE, 1),
    ('MSGP-11518M68K00', '/images/parts/msgp/media_10033ae348f409fc3bf8b06047e467d905483d6d2.jpg', 'O RING (11518M68K00)', TRUE, 1),
    ('MSGP-11518M68K00', '/images/parts/msgp/media_1850c1d3cc1cd8aee107a30d073f30ee7c37d364d.jpg', 'O RING Studio Fallback', FALSE, 2),
    ('MSGP-11519M60M00', '/images/parts/msgp/media_1b2da001fa17f3ac24bb6259794690ded61f3bb3f.jpg', 'GASKET-DRAIN PLUG (11519M60M00)', TRUE, 1),
    ('MSGP-11519M60M00', '/images/parts/msgp/media_1850c1d3cc1cd8aee107a30d073f30ee7c37d364d.jpg', 'GASKET-DRAIN PLUG Studio Fallback', FALSE, 2),
    ('MSGP-16590M86J00', '/images/parts/msgp/media_10033ae348f409fc3bf8b06047e467d905483d6d2.jpg', 'PLUG ASSEMBLY OIL DRAIN (16590M86J00)', TRUE, 1),
    ('MSGP-16590M86J00', '/images/parts/msgp/media_1850c1d3cc1cd8aee107a30d073f30ee7c37d364d.jpg', 'PLUG ASSEMBLY OIL DRAIN Studio Fallback', FALSE, 2),
    ('MSGP-16590M86J30', '/images/parts/msgp/media_16d8c2b1146001a941e81626d25765470d21605a1.jpg', 'DRAIN PLUG (16590M86J30)', TRUE, 1),
    ('MSGP-16590M86J30', '/images/parts/msgp/media_1850c1d3cc1cd8aee107a30d073f30ee7c37d364d.jpg', 'DRAIN PLUG Studio Fallback', FALSE, 2),
    ('MSGP-55311M55K01', '/images/parts/msgp/media_177680e242739e5feacecebb67db3a00e2845a7f1.jpg', 'DISC FRONT BRAKE (55311M55K01)', TRUE, 1),
    ('MSGP-55311M55K01', '/images/parts/brake-disc.jpg', 'DISC FRONT BRAKE Studio Fallback', FALSE, 2),
    ('MSGP-55311M55T00', '/images/parts/msgp/media_18dc8be4b1fd3ac786ae4ed7a3fd8bd0ccc86320a.jpg', 'DISC_FRONT BRAKE (55311M55T00)', TRUE, 1),
    ('MSGP-55311M55T00', '/images/parts/brake-disc.jpg', 'DISC_FRONT BRAKE Studio Fallback', FALSE, 2),
    ('MSGP-55311M60M00', '/images/parts/msgp/media_180d946b9b45a17636c8dfae37ba308b00b428514.jpg', 'FRONT BRAKE DISC (55311M60M00)', TRUE, 1),
    ('MSGP-55311M60M00', '/images/parts/brake-disc.jpg', 'FRONT BRAKE DISC Studio Fallback', FALSE, 2),
    ('MSGP-55311M62S00', '/images/parts/msgp/media_1c5c1540e2bff39683fa9af2c86b7f5ec69d8e3f4.jpg', 'DISCFRONT BRAKE (55311M62S00)', TRUE, 1),
    ('MSGP-55311M62S00', '/images/parts/brake-disc.jpg', 'DISCFRONT BRAKE Studio Fallback', FALSE, 2),
    ('MSGP-55311M65L10', '/images/parts/msgp/media_1c7dd9b43d67908c33b7cad6d1bb6e1641c01c1d3.jpg', 'FRONT BRAKE DISC (55311M65L10)', TRUE, 1),
    ('MSGP-55311M65L10', '/images/parts/brake-disc.jpg', 'FRONT BRAKE DISC Studio Fallback', FALSE, 2),
    ('MSGP-55311M65L11', '/images/parts/msgp/media_1e317e476a85b7513cba6b0f900ebb390fcc2fbec.jpg', 'DISC_ FRONT BRAKE (55311M65L11)', TRUE, 1),
    ('MSGP-55311M65L11', '/images/parts/brake-disc.jpg', 'DISC_ FRONT BRAKE Studio Fallback', FALSE, 2),
    ('MSGP-55311M65L21', '/images/parts/msgp/media_177680e242739e5feacecebb67db3a00e2845a7f1.jpg', 'FRONT BRAKE DISC (55311M65L21)', TRUE, 1),
    ('MSGP-55311M65L21', '/images/parts/brake-disc.jpg', 'FRONT BRAKE DISC Studio Fallback', FALSE, 2),
    ('MSGP-55311M65M00', '/images/parts/msgp/media_11b50670b0292cf5a300859f9295e831dcee3b5f3.jpg', 'DISCFRONT BRAKE (55311M65M00)', TRUE, 1),
    ('MSGP-55311M65M00', '/images/parts/brake-disc.jpg', 'DISCFRONT BRAKE Studio Fallback', FALSE, 2),
    ('MSGP-55311M66R00', '/images/parts/msgp/media_1aa60ca6604c8d2d31ed75694248d65b16cd7db35.jpg', 'FRONT BRAKE DISC (55311M66R00)', TRUE, 1),
    ('MSGP-55311M66R00', '/images/parts/brake-disc.jpg', 'FRONT BRAKE DISC Studio Fallback', FALSE, 2),
    ('MSGP-55311M68P00', '/images/parts/msgp/media_18dc8be4b1fd3ac786ae4ed7a3fd8bd0ccc86320a.jpg', 'FRONT BRAKE DISC (55311M68P00)', TRUE, 1),
    ('MSGP-55311M68P00', '/images/parts/brake-disc.jpg', 'FRONT BRAKE DISC Studio Fallback', FALSE, 2),
    ('MSGP-55311M69P10', '/images/parts/msgp/media_13b7a0025781bffd83e026a7cba46135b0c2358a2.jpg', 'FRONT BRAKE DISC (55311M69P10)', TRUE, 1),
    ('MSGP-55311M69P10', '/images/parts/brake-disc.jpg', 'FRONT BRAKE DISC Studio Fallback', FALSE, 2),
    ('MSGP-55311M69P20', '/images/parts/msgp/media_180d946b9b45a17636c8dfae37ba308b00b428514.jpg', 'DISC_ FR BRAKE (55311M69P20)', TRUE, 1),
    ('MSGP-55311M69P20', '/images/parts/brake-disc.jpg', 'DISC_ FR BRAKE Studio Fallback', FALSE, 2),
    ('MSGP-58714M68P00', '/images/parts/msgp/media_15c15db44da7059f218ad6d29791daa412107193b.jpg', '..BRACE_ LAMP SUPPORT LH (58714M68P00)', TRUE, 1),
    ('MSGP-58714M68P00', '/images/parts/front-bumper.jpg', '..BRACE_ LAMP SUPPORT LH Studio Fallback', FALSE, 2),
    ('MSGP-71121M74T00', '/images/parts/msgp/media_1420597ccf6a18bb7bc7b43efc9f8b5b0417573d7.jpg', 'ABSORBER_FR BUMPER LOWER_R (71121M74T00)', TRUE, 1),
    ('MSGP-71121M74T00', '/images/parts/front-bumper.jpg', 'ABSORBER_FR BUMPER LOWER_R Studio Fallback', FALSE, 2),
    ('MSGP-71711M50S00-5PK', '/images/parts/msgp/media_15c15db44da7059f218ad6d29791daa412107193b.jpg', 'BUMPER_FRONT (71711M50S00-5PK)', TRUE, 1),
    ('MSGP-71711M50S00-5PK', '/images/parts/front-bumper.jpg', 'BUMPER_FRONT Studio Fallback', FALSE, 2),
    ('MSGP-71711M53M00-5PK', '/images/parts/msgp/media_1420597ccf6a18bb7bc7b43efc9f8b5b0417573d7.jpg', 'FRONT BUMPER (71711M53M00-5PK)', TRUE, 1),
    ('MSGP-71711M53M00-5PK', '/images/parts/front-bumper.jpg', 'FRONT BUMPER Studio Fallback', FALSE, 2),
    ('MSGP-71711M53MA0-5PK', '/images/parts/msgp/media_113bc28f9ad3687c904338120a8f67e49ba1de57c.jpg', 'FRONT BUMPER (71711M53MA0-5PK)', TRUE, 1),
    ('MSGP-71711M53MA0-5PK', '/images/parts/front-bumper.jpg', 'FRONT BUMPER Studio Fallback', FALSE, 2),
    ('MSGP-71711M53MB0-5PK', '/images/parts/msgp/media_1b3f11ac6f489ac1d414b378e749daaac749c2721.jpg', 'BUMPER_FRONT (71711M53MB0-5PK)', TRUE, 1),
    ('MSGP-71711M53MB0-5PK', '/images/parts/front-bumper.jpg', 'BUMPER_FRONT Studio Fallback', FALSE, 2),
    ('MSGP-71711M76M10-5PK', '/images/parts/msgp/media_1b6846982c8c49ec9177f1badbbbba2cb6cb348c4.jpg', 'FRONT BUMPER (71711M76M10-5PK)', TRUE, 1),
    ('MSGP-71711M76M10-5PK', '/images/parts/front-bumper.jpg', 'FRONT BUMPER Studio Fallback', FALSE, 2),
    ('MSGP-45121M77P00', '/images/parts/msgp/media_1db860d9f4f852bee06ee3eff0d3c73871988b024.jpg', 'ARM_STEERING KNUCKLE_R (45121M77P00)', TRUE, 1),
    ('MSGP-45161M77P00', '/images/parts/msgp/media_13f0c73fa0e511835a2fa630fe409d27626272926.jpg', 'ARM_STEERING KNUCKLE_L (45161M77P00)', TRUE, 1),
    ('MSGP-45161M77P00', '/images/parts/msgp/media_1db860d9f4f852bee06ee3eff0d3c73871988b024.jpg', 'ARM_STEERING KNUCKLE_L Studio Fallback', FALSE, 2),
    ('MSGP-45200M50E21', '/images/parts/msgp/media_1db860d9f4f852bee06ee3eff0d3c73871988b024.jpg', 'FRONT SUSPENSION ARM ASSEMBLY - RIGHT/LEFT (45200M50E21)', TRUE, 1),
    ('MSGP-45200M50E30', '/images/parts/msgp/media_1b7ad1c78a2b1d595072c2163d18477c6e40e2a47.jpg', 'ARM ASSEMBLY_FRONT SUSPENSION CONTROL (45200M50E30)', TRUE, 1),
    ('MSGP-45200M50E30', '/images/parts/msgp/media_1db860d9f4f852bee06ee3eff0d3c73871988b024.jpg', 'ARM ASSEMBLY_FRONT SUSPENSION CONTROL Studio Fallback', FALSE, 2),
    ('MSGP-45200M50E41', '/images/parts/msgp/media_13f0c73fa0e511835a2fa630fe409d27626272926.jpg', 'FRONT SUSPENSION ARM ASSEMBLY - RIGHT/LEFT (45200M50E41)', TRUE, 1),
    ('MSGP-45200M50E41', '/images/parts/msgp/media_1db860d9f4f852bee06ee3eff0d3c73871988b024.jpg', 'FRONT SUSPENSION ARM ASSEMBLY - RIGHT/LEFT Studio Fallback', FALSE, 2),
    ('MSGP-45200M77P00', '/images/parts/msgp/media_1b7ad1c78a2b1d595072c2163d18477c6e40e2a47.jpg', 'FRONT SUSPENSION ARM ASSEMBLY - RIGHT/LEFT (45200M77P00)', TRUE, 1),
    ('MSGP-45200M77P00', '/images/parts/msgp/media_1db860d9f4f852bee06ee3eff0d3c73871988b024.jpg', 'FRONT SUSPENSION ARM ASSEMBLY - RIGHT/LEFT Studio Fallback', FALSE, 2),
    ('MSGP-45200M79F21', '/images/parts/msgp/media_1ad2606cb4dedcbb1c963a22af8e26611be07b0f9.jpg', 'FRONT SUSPENSION ARM ASSEMBLY - RIGHT/LEFT (45200M79F21)', TRUE, 1),
    ('MSGP-45200M79F21', '/images/parts/msgp/media_1db860d9f4f852bee06ee3eff0d3c73871988b024.jpg', 'FRONT SUSPENSION ARM ASSEMBLY - RIGHT/LEFT Studio Fallback', FALSE, 2),
    ('MSGP-45201-54L20', '/images/parts/msgp/media_1e4e406fbe6487e2a83a011883225515d0d8e1b86.jpg', 'FRONT SUSPENSION ARM ASSEMBLY - RIGHT (45201-54L20)', TRUE, 1),
    ('MSGP-45201-54L20', '/images/parts/msgp/media_1db860d9f4f852bee06ee3eff0d3c73871988b024.jpg', 'FRONT SUSPENSION ARM ASSEMBLY - RIGHT Studio Fallback', FALSE, 2),
    ('MSGP-45201M55R00', '/images/parts/msgp/media_16c3cff1742b0c1cc46140bc6ea1e411e3b52354d.jpg', 'FRONT SUSPENSION ARM ASSEMBLY - RIGHT (45201M55R00)', TRUE, 1),
    ('MSGP-45201M55R00', '/images/parts/msgp/media_1db860d9f4f852bee06ee3eff0d3c73871988b024.jpg', 'FRONT SUSPENSION ARM ASSEMBLY - RIGHT Studio Fallback', FALSE, 2),
    ('MSGP-45201M60M01', '/images/parts/msgp/media_176a25523a28260cb7fbdf8374c33b191ba648f62.jpg', 'FRONT SUSPENSION ARM ASSEMBLY - RIGHT (45201M60M01)', TRUE, 1),
    ('MSGP-45201M60M01', '/images/parts/msgp/media_1db860d9f4f852bee06ee3eff0d3c73871988b024.jpg', 'FRONT SUSPENSION ARM ASSEMBLY - RIGHT Studio Fallback', FALSE, 2),
    ('MSGP-45201M62S01', '/images/parts/msgp/media_1ec28faa1b76f8869899b0ddb88193776b6eb3add.jpg', 'ARM ASSY_FRONT SUSPENSION_R (45201M62S01)', TRUE, 1),
    ('MSGP-45201M62S01', '/images/parts/msgp/media_1db860d9f4f852bee06ee3eff0d3c73871988b024.jpg', 'ARM ASSY_FRONT SUSPENSION_R Studio Fallback', FALSE, 2),
    ('MSGP-15140M62S00', '/images/parts/msgp/media_13a7d192a019de52e8e2e04905ace5291d85258f8.jpg', 'FUEL FILTER ASSEMBLY (15140M62S00)', TRUE, 1),
    ('MSGP-15140M62S00', '/images/parts/fuel-filter.jpg', 'FUEL FILTER ASSEMBLY Studio Fallback', FALSE, 2),
    ('MSGP-15140M76M00', '/images/parts/msgp/media_1392ea672a25832672356fcc4a7b23f1dc222c8a5.jpg', 'FUEL FILTER ASSEMBLY (15140M76M00)', TRUE, 1),
    ('MSGP-15140M76M00', '/images/parts/fuel-filter.jpg', 'FUEL FILTER ASSEMBLY Studio Fallback', FALSE, 2),
    ('MSGP-15310M75T00', '/images/parts/msgp/media_124f73c40baf3f0b6c43aaf124ea914e3f0ac02b0.jpg', 'FLANGE SUB ASSEMBLY_WITH FUEL FILTER (15310M75T00)', TRUE, 1),
    ('MSGP-15310M75T00', '/images/parts/fuel-filter.jpg', 'FLANGE SUB ASSEMBLY_WITH FUEL FILTER Studio Fallback', FALSE, 2),
    ('MSGP-15410-80JA0', '/images/parts/msgp/media_13a7d192a019de52e8e2e04905ace5291d85258f8.jpg', 'FUEL FILTER ASSEMBLY (15410-80JA0)', TRUE, 1),
    ('MSGP-15410-80JA0', '/images/parts/fuel-filter.jpg', 'FUEL FILTER ASSEMBLY Studio Fallback', FALSE, 2),
    ('MSGP-15410M53M00', '/images/parts/msgp/media_108f1abde1d4af4565fd7cf92761343f648dc45f2.jpg', 'FUEL FILTER ASSEMBLY (15410M53M00)', TRUE, 1),
    ('MSGP-15410M53M00', '/images/parts/fuel-filter.jpg', 'FUEL FILTER ASSEMBLY Studio Fallback', FALSE, 2),
    ('MSGP-15410M55KD2', '/images/parts/msgp/media_1f28233873712950bc8f4a2fd6c8aaab9fb4ec56e.jpg', 'FUEL FILTER ASSEMBLY (15410M55KD2)', TRUE, 1),
    ('MSGP-15410M55KD2', '/images/parts/fuel-filter.jpg', 'FUEL FILTER ASSEMBLY Studio Fallback', FALSE, 2),
    ('MSGP-15410M60M00', '/images/parts/msgp/media_1cf5977a6789540fa049ce7297793ad20877868f1.jpg', 'FUEL FILTER ASSEMBLY (15410M60M00)', TRUE, 1),
    ('MSGP-15410M60M00', '/images/parts/fuel-filter.jpg', 'FUEL FILTER ASSEMBLY Studio Fallback', FALSE, 2),
    ('MSGP-15410M65MC0', '/images/parts/msgp/media_1c76ed395b5458b1452d7009de1674cc1b729bb05.jpg', 'FUEL FILTER ASSEMBLY (15410M65MC0)', TRUE, 1),
    ('MSGP-15410M65MC0', '/images/parts/fuel-filter.jpg', 'FUEL FILTER ASSEMBLY Studio Fallback', FALSE, 2),
    ('MSGP-15410M66R50', '/images/parts/msgp/media_1c9e9861d9fa6511cb5d239c4cea67c1a5433b888.jpg', 'FUEL FILTER ASSEMBLY (15410M66R50)', TRUE, 1),
    ('MSGP-15410M66R50', '/images/parts/fuel-filter.jpg', 'FUEL FILTER ASSEMBLY Studio Fallback', FALSE, 2),
    ('MSGP-15410M68P00', '/images/parts/msgp/media_13775379a75ec5e625b54d4ff2b967542cba5338b.jpg', 'FUEL FILTER ASSEMBLY (15410M68P00)', TRUE, 1),
    ('MSGP-15410M68P00', '/images/parts/fuel-filter.jpg', 'FUEL FILTER ASSEMBLY Studio Fallback', FALSE, 2),
    ('MSGP-15410M69P00', '/images/parts/msgp/media_13a10b56f688fb5ffe6cc95cacd6ca9bbf59cb088.jpg', 'FUEL FILTER ASSEMBLY (15410M69P00)', TRUE, 1),
    ('MSGP-15410M69P00', '/images/parts/fuel-filter.jpg', 'FUEL FILTER ASSEMBLY Studio Fallback', FALSE, 2),
    ('MSGP-15410M72R00', '/images/parts/msgp/media_171f1a91b26612fce98fe55c3bef0a3bd6bb33ee7.jpg', 'FUEL FILTER ASSEMBLY (15410M72R00)', TRUE, 1),
    ('MSGP-15410M72R00', '/images/parts/fuel-filter.jpg', 'FUEL FILTER ASSEMBLY Studio Fallback', FALSE, 2),
    ('MSGP-15410M72R50', '/images/parts/msgp/media_1b3007ee9bacb03f9cb3bd265592469458e815ed9.jpg', 'FUEL FILTER ASSEMBLY (15410M72R50)', TRUE, 1),
    ('MSGP-15410M72R50', '/images/parts/fuel-filter.jpg', 'FUEL FILTER ASSEMBLY Studio Fallback', FALSE, 2),
    ('MSGP-15310-76T80', '/images/parts/msgp/media_1fadd8135e90a9f80f0ec6cefe6973e8213f1c20d.jpg', 'FLANGE SUB ASSEMBLY FUEL FILTER (15310-76T80)', TRUE, 1),
    ('MSGP-15310-76T80', '/images/parts/fuel-filter.jpg', 'FLANGE SUB ASSEMBLY FUEL FILTER Studio Fallback', FALSE, 2),
    ('MSGP-15310M76T00', '/images/parts/msgp/media_1bf049d84b7ddd833a4058d7642577dd2c5c5f0f1.jpg', 'FILTER FUEL (15310M76T00)', TRUE, 1),
    ('MSGP-15310M76T00', '/images/parts/fuel-filter.jpg', 'FILTER FUEL Studio Fallback', FALSE, 2),
    ('MSGP-15410M60M52', '/images/parts/msgp/media_1fadd8135e90a9f80f0ec6cefe6973e8213f1c20d.jpg', 'FUEL FILTER ASSEMBLY (15410M60M52)', TRUE, 1),
    ('MSGP-15410M60M52', '/images/parts/fuel-filter.jpg', 'FUEL FILTER ASSEMBLY Studio Fallback', FALSE, 2),
    ('MSGP-15410M60MA1', '/images/parts/msgp/media_11f3a70cac6c039950c8de357a9ac0e8746b0eee2.jpg', 'FILTER CNG (15410M60MA1)', TRUE, 1),
    ('MSGP-15410M60MA1', '/images/parts/fuel-filter.jpg', 'FILTER CNG Studio Fallback', FALSE, 2),
    ('MSGP-15410M66T00', '/images/parts/msgp/media_1bf049d84b7ddd833a4058d7642577dd2c5c5f0f1.jpg', 'FUEL FILTER (15410M66T00)', TRUE, 1),
    ('MSGP-15410M66T00', '/images/parts/fuel-filter.jpg', 'FUEL FILTER Studio Fallback', FALSE, 2),
    ('MSGP-15410M67L71', '/images/parts/msgp/media_11f3a70cac6c039950c8de357a9ac0e8746b0eee2.jpg', 'FUEL FILTER AASSEMBLY (CNG) (15410M67L71)', TRUE, 1),
    ('MSGP-15410M67L71', '/images/parts/fuel-filter.jpg', 'FUEL FILTER AASSEMBLY (CNG) Studio Fallback', FALSE, 2),
    ('MSGP-15410M75J01', '/images/parts/msgp/media_12ca685f5e753d52e3d31012a9b6a3528b4763a7d.jpg', 'FUEL FILTER ASSEMBLY (15410M75J01)', TRUE, 1),
    ('MSGP-15410M75J01', '/images/parts/fuel-filter.jpg', 'FUEL FILTER ASSEMBLY Studio Fallback', FALSE, 2),
    ('MSGP-15410M79F01', '/images/parts/msgp/media_178a110c3ea9e627d637938248f989e90c3700c5b.jpg', 'FUEL FILTER ASSEMBLY (15410M79F01)', TRUE, 1),
    ('MSGP-15410M79F01', '/images/parts/fuel-filter.jpg', 'FUEL FILTER ASSEMBLY Studio Fallback', FALSE, 2),
    ('MSGP-15410M79F10', '/images/parts/msgp/media_194b252368153dbb5e67c088bcfd9279b8842ad50.jpg', 'FUEL FILTER ASSEMBLY (15410M79F10)', TRUE, 1),
    ('MSGP-15410M79F10', '/images/parts/fuel-filter.jpg', 'FUEL FILTER ASSEMBLY Studio Fallback', FALSE, 2),
    ('MSGP-15410M82P50', '/images/parts/msgp/media_1ec4a4607e33300eb35194ccdcd5945371c196f48.jpg', 'FUEL FILTER ASSEMBLY (15410M82P50)', TRUE, 1),
    ('MSGP-15410M82P50', '/images/parts/fuel-filter.jpg', 'FUEL FILTER ASSEMBLY Studio Fallback', FALSE, 2),
    ('MSGP-28300M55T00', '/images/parts/msgp/media_141face7205225b501a1c7ee0e3119c89c8b74459.jpg', 'CABLE_GEAR SHIFT (28300M55T00)', TRUE, 1),
    ('MSGP-18550M79J81', '/images/parts/msgp/media_190b82fa3cebbc8b2a82ee739afb8a5bd636b98f6.jpg', 'PLUG_ GLOW (18550M79J81)', TRUE, 1),
    ('MSGP-18550M79J81', '/images/parts/spark-plug.jpg', 'PLUG_ GLOW Studio Fallback', FALSE, 2),
    ('MSGP-18550M83M00', '/images/parts/msgp/media_1ce0e69815135ec82390257347ae012c4c0b1e57e.jpg', 'PLUG_GLOW (18550M83M00)', TRUE, 1),
    ('MSGP-18550M83M00', '/images/parts/spark-plug.jpg', 'PLUG_GLOW Studio Fallback', FALSE, 2),
    ('MSGP-18550M86J00', '/images/parts/msgp/media_1e41511cfd7f7501ba9743b0a506acb984352383c.jpg', 'GLOW PLUG (18550M86J00)', TRUE, 1),
    ('MSGP-18550M86J00', '/images/parts/spark-plug.jpg', 'GLOW PLUG Studio Fallback', FALSE, 2),
    ('MSGP-54401M55R01', '/images/parts/msgp/media_1dbca37e5a979827cf0624b40f360f854975228e7.jpg', 'CABLE COMP_PARKING BRAKE_R (54401M55R01)', TRUE, 1),
    ('MSGP-54401M55T00', '/images/parts/msgp/media_1dbca37e5a979827cf0624b40f360f854975228e7.jpg', 'CABLE_PARKING BRAKE (RIGHT) (54401M55T00)', TRUE, 1),
    ('MSGP-54401M62S00', '/images/parts/msgp/media_1317982c84ebe4575373eaef8dc0151c66b83d575.jpg', 'CABLE COMP_PARKING BRAKE_R (54401M62S00)', TRUE, 1),
    ('MSGP-54401M62S00', '/images/parts/msgp/media_1dbca37e5a979827cf0624b40f360f854975228e7.jpg', 'CABLE COMP_PARKING BRAKE_R Studio Fallback', FALSE, 2),
    ('MSGP-54401M66R00', '/images/parts/msgp/media_1dbca37e5a979827cf0624b40f360f854975228e7.jpg', 'CABLE COMP_PARKING BRAKE_R (54401M66R00)', TRUE, 1),
    ('MSGP-54401M68K00', '/images/parts/msgp/media_1317982c84ebe4575373eaef8dc0151c66b83d575.jpg', 'CABLE_PARKING BRAKE_R (54401M68K00)', TRUE, 1),
    ('MSGP-54401M68K00', '/images/parts/msgp/media_1dbca37e5a979827cf0624b40f360f854975228e7.jpg', 'CABLE_PARKING BRAKE_R Studio Fallback', FALSE, 2),
    ('MSGP-54401M68P10', '/images/parts/msgp/media_1dbca37e5a979827cf0624b40f360f854975228e7.jpg', 'CABLE_ PARKING BRAKE RH (54401M68P10)', TRUE, 1),
    ('MSGP-54402M74L50', '/images/parts/msgp/media_1317982c84ebe4575373eaef8dc0151c66b83d575.jpg', 'CABLE_ PARKING BRAKE LH (54402M74L50)', TRUE, 1),
    ('MSGP-54402M74L50', '/images/parts/msgp/media_1dbca37e5a979827cf0624b40f360f854975228e7.jpg', 'CABLE_ PARKING BRAKE LH Studio Fallback', FALSE, 2),
    ('MSGP-54100M55R00-C48', '/images/parts/msgp/media_1d0dfa00dc23acf278b487f8566859b7804726803.jpg', 'LEVER ASSY_ PARKING BRAKE (54100M55R00-C48)', TRUE, 1),
    ('MSGP-54100M55R00-GMN', '/images/parts/msgp/media_1d0dfa00dc23acf278b487f8566859b7804726803.jpg', 'LEVER ASSY_ PARKING BRAKE (54100M55R00-GMN)', TRUE, 1),
    ('MSGP-54100M55R10-V6N', '/images/parts/msgp/media_1d0dfa00dc23acf278b487f8566859b7804726803.jpg', 'LEVER ASSY_ PARKING BRAKE (54100M55R10-V6N)', TRUE, 1),
    ('MSGP-54100M55T01-C48', '/images/parts/msgp/media_1d0dfa00dc23acf278b487f8566859b7804726803.jpg', 'LEVER ASSEMBLY_PARKING BRAKE (CHROME/BLACK) (54100M55T01-C48)', TRUE, 1),
    ('MSGP-54100M55T11-5PK', '/images/parts/msgp/media_1d0dfa00dc23acf278b487f8566859b7804726803.jpg', 'LEVER ASSEMBLY_PARKING BRAKE (BLACK) (54100M55T11-5PK)', TRUE, 1),
    ('MSGP-54100M60M01-C48', '/images/parts/msgp/media_1d0dfa00dc23acf278b487f8566859b7804726803.jpg', 'LEVER ASSY_ PARKING BRAKE (54100M60M01-C48)', TRUE, 1),
    ('MSGP-54100M68P03-C48', '/images/parts/msgp/media_1d0dfa00dc23acf278b487f8566859b7804726803.jpg', 'LEVER ASSY_ PARKING BRAKE (54100M68P03-C48)', TRUE, 1),
    ('MSGP-54100M69R00-C48', '/images/parts/msgp/media_1d0dfa00dc23acf278b487f8566859b7804726803.jpg', 'LEVER ASSY_PARKING BRAKE (54100M69R00-C48)', TRUE, 1),
    ('MSGP-35100M55R10', '/images/parts/msgp/media_13061b8f28fdc69e9e3cf8a45fd4c41e5eac4394b.jpg', 'HEAD LAMP ASSEMBLY (RIGHT) (35100M55R10)', TRUE, 1),
    ('MSGP-35100M55R10', '/images/parts/headlight-assembly.jpg', 'HEAD LAMP ASSEMBLY (RIGHT) Studio Fallback', FALSE, 2),
    ('MSGP-35100M55RB0', '/images/parts/msgp/media_13061b8f28fdc69e9e3cf8a45fd4c41e5eac4394b.jpg', 'HEAD LAMP ASSEMBLY (RIGHT) (35100M55RB0)', TRUE, 1),
    ('MSGP-35100M55RB0', '/images/parts/headlight-assembly.jpg', 'HEAD LAMP ASSEMBLY (RIGHT) Studio Fallback', FALSE, 2),
    ('MSGP-35100M55UA0', '/images/parts/msgp/media_11578f3db36890813b7f7abc8f1eeff0c6bf4cfcb.jpg', 'HEADLAMP ASSEMBLY_RIGHT HAND (35100M55UA0)', TRUE, 1),
    ('MSGP-35100M55UA0', '/images/parts/headlight-assembly.jpg', 'HEADLAMP ASSEMBLY_RIGHT HAND Studio Fallback', FALSE, 2),
    ('MSGP-35100M66RB1', '/images/parts/msgp/media_11578f3db36890813b7f7abc8f1eeff0c6bf4cfcb.jpg', 'HEADLAMP ASSEMBLY (RIGHT) (35100M66RB1)', TRUE, 1),
    ('MSGP-35100M66RB1', '/images/parts/headlight-assembly.jpg', 'HEADLAMP ASSEMBLY (RIGHT) Studio Fallback', FALSE, 2),
    ('MSGP-35100M66T00', '/images/parts/msgp/media_18e93c336eff33cd120c07a22cd5528104c31b785.jpg', 'HEAD LAMP ASSEMBLY (RIGHT) (35100M66T00)', TRUE, 1),
    ('MSGP-35100M66T00', '/images/parts/headlight-assembly.jpg', 'HEAD LAMP ASSEMBLY (RIGHT) Studio Fallback', FALSE, 2),
    ('MSGP-35100M66T11', '/images/parts/msgp/media_1b033d71f1caf64804be6a3aad0fc52c8dbd15915.jpg', 'HEAD LAMP ASSEMBLY (RIGHT) (35100M66T11)', TRUE, 1),
    ('MSGP-35100M66T11', '/images/parts/headlight-assembly.jpg', 'HEAD LAMP ASSEMBLY (RIGHT) Studio Fallback', FALSE, 2),
    ('MSGP-35100M71U00', '/images/parts/msgp/media_1de6047e5d653248ac69ca1ae375e757975ad2353.jpg', 'HEADLAMP ASSEMBLYRIGHT HAND SIDE (35100M71U00)', TRUE, 1),
    ('MSGP-35100M71U00', '/images/parts/headlight-assembly.jpg', 'HEADLAMP ASSEMBLYRIGHT HAND SIDE Studio Fallback', FALSE, 2),
    ('MSGP-35100M71U10', '/images/parts/msgp/media_1122c35797914081b541e4ab09786650267733b13.jpg', 'HEADLAMP ASSEMBLYRIGHT HAND SIDE (35100M71U10)', TRUE, 1),
    ('MSGP-35100M71U10', '/images/parts/headlight-assembly.jpg', 'HEADLAMP ASSEMBLYRIGHT HAND SIDE Studio Fallback', FALSE, 2),
    ('MSGP-35100M72S04', '/images/parts/msgp/media_18e93c336eff33cd120c07a22cd5528104c31b785.jpg', 'HEAD LAMP ASSEMBLY (RIGHT) (35100M72S04)', TRUE, 1),
    ('MSGP-35100M72S04', '/images/parts/headlight-assembly.jpg', 'HEAD LAMP ASSEMBLY (RIGHT) Studio Fallback', FALSE, 2),
    ('MSGP-35100M75L00', '/images/parts/msgp/media_1e722589b5414f04cbc9de71e256b12a6b713ee12.jpg', 'HEAD LAMP ASSEMBLY (RIGHT) (35100M75L00)', TRUE, 1),
    ('MSGP-35100M75L00', '/images/parts/headlight-assembly.jpg', 'HEAD LAMP ASSEMBLY (RIGHT) Studio Fallback', FALSE, 2),
    ('MSGP-35100M76T03', '/images/parts/msgp/media_1b033d71f1caf64804be6a3aad0fc52c8dbd15915.jpg', 'HEAD LAMP ASSEMBLY (RIGHT) (35100M76T03)', TRUE, 1),
    ('MSGP-35100M76T03', '/images/parts/headlight-assembly.jpg', 'HEAD LAMP ASSEMBLY (RIGHT) Studio Fallback', FALSE, 2),
    ('MSGP-35121M68P00', '/images/parts/msgp/media_1bd0fb12ad5cebb7ae1f4799e01c0b6f9435f6f0f.jpg', 'UNIT HEAD LAMP (RIGHT) (35121M68P00)', TRUE, 1),
    ('MSGP-35121M68P00', '/images/parts/headlight-assembly.jpg', 'UNIT HEAD LAMP (RIGHT) Studio Fallback', FALSE, 2),
    ('MSGP-35321M60M00', '/images/parts/msgp/media_1d0388f71cdd4e3dd16bb619c68dc07831a748c15.jpg', 'UNIT HEAD LAMP (LEFT) (35321M60M00)', TRUE, 1),
    ('MSGP-35321M60M00', '/images/parts/headlight-assembly.jpg', 'UNIT HEAD LAMP (LEFT) Studio Fallback', FALSE, 2),
    ('MSGP-11241M68K00', '/images/parts/msgp/media_1a9adc234a43aa1e7f126d081f1ed1e08f42bcd37.jpg', 'STAND OIL FILTER (11241M68K00)', TRUE, 1),
    ('MSGP-11241M68K00', '/images/parts/oil-filter.jpg', 'STAND OIL FILTER Studio Fallback', FALSE, 2),
    ('MSGP-16510-82703', '/images/parts/msgp/media_10e63ad9c308494c60d64a54a703889d6a482606a.jpg', 'OIL FILTER (16510-82703)', TRUE, 1),
    ('MSGP-16510-82703', '/images/parts/oil-filter.jpg', 'OIL FILTER Studio Fallback', FALSE, 2),
    ('MSGP-16510M55K00', '/images/parts/msgp/media_1aa381a8983e03c2669239db08285850fdf716b40.jpg', 'OIL FILTER (16510M55K00)', TRUE, 1),
    ('MSGP-16510M55K00', '/images/parts/oil-filter.jpg', 'OIL FILTER Studio Fallback', FALSE, 2),
    ('MSGP-16510M62M00', '/images/parts/msgp/media_1d80d26c7966a5ffb0dc92250b4bf852fdb39e5b9.jpg', 'OIL FILTER (16510M62M00)', TRUE, 1),
    ('MSGP-16510M62M00', '/images/parts/oil-filter.jpg', 'OIL FILTER Studio Fallback', FALSE, 2),
    ('MSGP-16510M65L10', '/images/parts/msgp/media_113021ff397bb1ab5274c12eabea05c8e0ca506e2.jpg', 'OIL FILTER (16510M65L10)', TRUE, 1),
    ('MSGP-16510M65L10', '/images/parts/oil-filter.jpg', 'OIL FILTER Studio Fallback', FALSE, 2),
    ('MSGP-16510M65L20', '/images/parts/msgp/media_14798ce0f4f7a21847d0edf738af56bb07e93d2fd.jpg', 'FILTER ASSEMBLY_OIL (16510M65L20)', TRUE, 1),
    ('MSGP-16510M65L20', '/images/parts/oil-filter.jpg', 'FILTER ASSEMBLY_OIL Studio Fallback', FALSE, 2),
    ('MSGP-16510M68K00', '/images/parts/msgp/media_113021ff397bb1ab5274c12eabea05c8e0ca506e2.jpg', 'FILTER ASSEMBLY OIL (16510M68K00)', TRUE, 1),
    ('MSGP-16510M68K00', '/images/parts/oil-filter.jpg', 'FILTER ASSEMBLY OIL Studio Fallback', FALSE, 2),
    ('MSGP-16510M68K10', '/images/parts/msgp/media_113021ff397bb1ab5274c12eabea05c8e0ca506e2.jpg', 'OIL FILTER (16510M68K10)', TRUE, 1),
    ('MSGP-16510M68K10', '/images/parts/oil-filter.jpg', 'OIL FILTER Studio Fallback', FALSE, 2),
    ('MSGP-16510M68K20', '/images/parts/msgp/media_1f83c413ae5b8883ad833359742e17350ff50c483.jpg', 'OIL FILTER (16510M68K20)', TRUE, 1),
    ('MSGP-16510M68K20', '/images/parts/oil-filter.jpg', 'OIL FILTER Studio Fallback', FALSE, 2),
    ('MSGP-16510M83M00', '/images/parts/msgp/media_156d883417b5cb55a100dec90305cbfcf00f0a2d0.jpg', 'OIL FILTER (16510M83M00)', TRUE, 1),
    ('MSGP-16510M83M00', '/images/parts/oil-filter.jpg', 'OIL FILTER Studio Fallback', FALSE, 2),
    ('MSGP-16510M86J00', '/images/parts/msgp/media_1a9adc234a43aa1e7f126d081f1ed1e08f42bcd37.jpg', 'OIL FILTER (16510M86J00)', TRUE, 1),
    ('MSGP-16510M86J00', '/images/parts/oil-filter.jpg', 'OIL FILTER Studio Fallback', FALSE, 2),
    ('MSGP-16510M86J20', '/images/parts/msgp/media_1272232dc9e5bd2af6883e9cdc5a3702193219682.jpg', 'OIL FILTER (16510M86J20)', TRUE, 1),
    ('MSGP-16510M86J20', '/images/parts/oil-filter.jpg', 'OIL FILTER Studio Fallback', FALSE, 2),
    ('MSGP-55401M76T00-999', '/images/parts/brake-disc.jpg', 'CALIPER ASSEMBLY_REAR BRAKE (RIGHT) (55401M76T00-999)', TRUE, 1),
    ('MSGP-55403M76T00', '/images/parts/msgp/media_177680e242739e5feacecebb67db3a00e2845a7f1.jpg', 'HOUSING ASSEMBLY (RIGHT) (55403M76T00)', TRUE, 1),
    ('MSGP-55403M76T00', '/images/parts/brake-disc.jpg', 'HOUSING ASSEMBLY (RIGHT) Studio Fallback', FALSE, 2),
    ('MSGP-55404M76T00', '/images/parts/msgp/media_18dc8be4b1fd3ac786ae4ed7a3fd8bd0ccc86320a.jpg', 'HOUSING ASSEMBLY (LEFT) (55404M76T00)', TRUE, 1),
    ('MSGP-55404M76T00', '/images/parts/brake-disc.jpg', 'HOUSING ASSEMBLY (LEFT) Studio Fallback', FALSE, 2),
    ('MSGP-55405M76T00', '/images/parts/msgp/media_180d946b9b45a17636c8dfae37ba308b00b428514.jpg', '.LEVER (55405M76T00)', TRUE, 1),
    ('MSGP-55405M76T00', '/images/parts/brake-disc.jpg', '.LEVER Studio Fallback', FALSE, 2),
    ('MSGP-55406M76T00', '/images/parts/msgp/media_1c5c1540e2bff39683fa9af2c86b7f5ec69d8e3f4.jpg', '.LEVER (55406M76T00)', TRUE, 1),
    ('MSGP-55406M76T00', '/images/parts/brake-disc.jpg', '.LEVER Studio Fallback', FALSE, 2),
    ('MSGP-55409M68P00', '/images/parts/msgp/media_1c7dd9b43d67908c33b7cad6d1bb6e1641c01c1d3.jpg', '.SPRING RETURN (55409M68P00)', TRUE, 1),
    ('MSGP-55409M68P00', '/images/parts/brake-disc.jpg', '.SPRING RETURN Studio Fallback', FALSE, 2),
    ('MSGP-55410M68P00', '/images/parts/msgp/media_1e317e476a85b7513cba6b0f900ebb390fcc2fbec.jpg', '.SPRING RETURN (55410M68P00)', TRUE, 1),
    ('MSGP-55410M68P00', '/images/parts/brake-disc.jpg', '.SPRING RETURN Studio Fallback', FALSE, 2),
    ('MSGP-55411M68P00', '/images/parts/msgp/media_11b50670b0292cf5a300859f9295e831dcee3b5f3.jpg', 'BOLT GUIDE (55411M68P00)', TRUE, 1),
    ('MSGP-55411M68P00', '/images/parts/brake-disc.jpg', 'BOLT GUIDE Studio Fallback', FALSE, 2),
    ('MSGP-55464M76T00', '/images/parts/msgp/media_1aa60ca6604c8d2d31ed75694248d65b16cd7db35.jpg', 'BOLT BRAKE CALIPER (55464M76T00)', TRUE, 1),
    ('MSGP-55464M76T00', '/images/parts/brake-disc.jpg', 'BOLT BRAKE CALIPER Studio Fallback', FALSE, 2),
    ('MSGP-55534M68P00', '/images/parts/msgp/media_13b7a0025781bffd83e026a7cba46135b0c2358a2.jpg', '.CLIP (55534M68P00)', TRUE, 1),
    ('MSGP-55534M68P00', '/images/parts/brake-disc.jpg', '.CLIP Studio Fallback', FALSE, 2),
    ('MSGP-55621M65M00', '/images/parts/brake-disc.jpg', 'COVERREAR BRAKE DISC DUST (55621M65M00)', TRUE, 1),
    ('MSGP-41700M77P01', '/images/parts/msgp/media_141e075a23991215de8339915560a9a5896a3e59e.jpg', 'ABSORBER ASSEMBLY_REAR SHOCK (41700M77P01)', TRUE, 1),
    ('MSGP-41700M77P01', '/images/parts/shock-absorber.jpg', 'ABSORBER ASSEMBLY_REAR SHOCK Studio Fallback', FALSE, 2),
    ('MSGP-41700M77P21', '/images/parts/msgp/media_141e075a23991215de8339915560a9a5896a3e59e.jpg', 'ABSORBER ASSEMBLY REAR SHOCK (41700M77P21)', TRUE, 1),
    ('MSGP-41700M77P21', '/images/parts/shock-absorber.jpg', 'ABSORBER ASSEMBLY REAR SHOCK Studio Fallback', FALSE, 2),
    ('MSGP-41700M78L00', '/images/parts/msgp/media_19367243b233f3369a4b22d7182e5a593bc8fcc97.jpg', 'ABSORBER ASSY_ REAR SHOCK (41700M78L00)', TRUE, 1),
    ('MSGP-41700M78L00', '/images/parts/shock-absorber.jpg', 'ABSORBER ASSY_ REAR SHOCK Studio Fallback', FALSE, 2),
    ('MSGP-41700M78L10', '/images/parts/msgp/media_1cb25439449ab3d87d56cc00ae6da664809da999a.jpg', 'ABSORBER ASSY_REAR SHOCK (41700M78L10)', TRUE, 1),
    ('MSGP-41700M78L10', '/images/parts/shock-absorber.jpg', 'ABSORBER ASSY_REAR SHOCK Studio Fallback', FALSE, 2),
    ('MSGP-41800M50U01', '/images/parts/msgp/media_19367243b233f3369a4b22d7182e5a593bc8fcc97.jpg', 'ABSORBER ASSY_REAR SHOCK (41800M50U01)', TRUE, 1),
    ('MSGP-41800M50U01', '/images/parts/shock-absorber.jpg', 'ABSORBER ASSY_REAR SHOCK Studio Fallback', FALSE, 2),
    ('MSGP-41800M51U01', '/images/parts/msgp/media_1cb25439449ab3d87d56cc00ae6da664809da999a.jpg', 'ABSORBER ASSY_REAR SHOCK (41800M51U01)', TRUE, 1),
    ('MSGP-41800M51U01', '/images/parts/shock-absorber.jpg', 'ABSORBER ASSY_REAR SHOCK Studio Fallback', FALSE, 2),
    ('MSGP-T4853M08Z20-900', '/images/parts/msgp/media_156fe56de230a0816c26efc8599c504da1046c6d5.jpg', 'ABSORBER ASSY REAR SHOCK (T4853M08Z20-900)', TRUE, 1),
    ('MSGP-T4853M08Z20-900', '/images/parts/shock-absorber.jpg', 'ABSORBER ASSY REAR SHOCK Studio Fallback', FALSE, 2),
    ('MSGP-84701M53M00-5PK', '/images/parts/msgp/media_18fa5ca62615db0412cd01bdab4fae8e34d84a804.jpg', 'OUTSIDE REAR VIEW MIRROR (RIGHT) (84701M53M00-5PK)', TRUE, 1),
    ('MSGP-84701M53M00-5PK', '/images/parts/side-mirror.jpg', 'OUTSIDE REAR VIEW MIRROR (RIGHT) Studio Fallback', FALSE, 2),
    ('MSGP-84701M53M10-5PK', '/images/parts/msgp/media_148d6ac1179e1f252bd40d680e1ffcbe59d6decbf.jpg', 'OUTSIDE REAR VIEW MIRROR (RIGHT) (84701M53M10-5PK)', TRUE, 1),
    ('MSGP-84701M53M10-5PK', '/images/parts/side-mirror.jpg', 'OUTSIDE REAR VIEW MIRROR (RIGHT) Studio Fallback', FALSE, 2),
    ('MSGP-84701M53M40-5PK', '/images/parts/msgp/media_154a802c0a08e3a4c9bf8248be5580926f6a17111.jpg', 'OUTSIDE REAR VIEW MIRROR (RIGHT) (84701M53M40-5PK)', TRUE, 1),
    ('MSGP-84701M53M40-5PK', '/images/parts/side-mirror.jpg', 'OUTSIDE REAR VIEW MIRROR (RIGHT) Studio Fallback', FALSE, 2),
    ('MSGP-84701M53T00-5PK', '/images/parts/msgp/media_1d92a045c48880a8e89d5f645d88efc2251131d5d.jpg', 'MIRROR ASSY_ OUT REAR VIEW RH (BLACK) (84701M53T00-5PK)', TRUE, 1),
    ('MSGP-84701M53T00-5PK', '/images/parts/side-mirror.jpg', 'MIRROR ASSY_ OUT REAR VIEW RH (BLACK) Studio Fallback', FALSE, 2),
    ('MSGP-84701M53T10-5PK', '/images/parts/msgp/media_1b8269821a083e2d0cac7a935624986f61a217e70.jpg', 'MIRROR ASSY_ OUT REAR VIEW RH (BLACK) (84701M53T10-5PK)', TRUE, 1),
    ('MSGP-84701M53T10-5PK', '/images/parts/side-mirror.jpg', 'MIRROR ASSY_ OUT REAR VIEW RH (BLACK) Studio Fallback', FALSE, 2),
    ('MSGP-84701M55K11-5PK', '/images/parts/msgp/media_1699ad811d9ee6bf9250026ca64ca22e7850b79a1.jpg', 'OUTSIDE REAR VIEW MIRROR (RIGHT) (84701M55K11-5PK)', TRUE, 1),
    ('MSGP-84701M55K11-5PK', '/images/parts/side-mirror.jpg', 'OUTSIDE REAR VIEW MIRROR (RIGHT) Studio Fallback', FALSE, 2),
    ('MSGP-84701M55K30-5PK', '/images/parts/msgp/media_1320d68c06cbe62d98361ffd8079d4a50abafe13e.jpg', 'OUTSIDE REAR VIEW MIRROR (RIGHT) (84701M55K30-5PK)', TRUE, 1),
    ('MSGP-84701M55K30-5PK', '/images/parts/side-mirror.jpg', 'OUTSIDE REAR VIEW MIRROR (RIGHT) Studio Fallback', FALSE, 2),
    ('MSGP-84701M55T00-5PK', '/images/parts/msgp/media_105f56a06a752f548b2b32a8eb07d0298311b13a5.jpg', 'MIRROR ASSEMBLY_OUT REAR VIEW (RIGHT) (84701M55T00-5PK)', TRUE, 1),
    ('MSGP-84701M55T00-5PK', '/images/parts/side-mirror.jpg', 'MIRROR ASSEMBLY_OUT REAR VIEW (RIGHT) Studio Fallback', FALSE, 2),
    ('MSGP-84701M55U00-5PK', '/images/parts/msgp/media_15cbf1b09386169e712ae9b1e3f7537037c429910.jpg', 'MIRROR ASSEMBLY_ OUT REAR VIEW RIGHT HAND (BLACK) (84701M55U00-5PK)', TRUE, 1),
    ('MSGP-84701M55U00-5PK', '/images/parts/side-mirror.jpg', 'MIRROR ASSEMBLY_ OUT REAR VIEW RIGHT HAND (BLACK) Studio Fallback', FALSE, 2),
    ('MSGP-84701M56R00-5PK', '/images/parts/msgp/media_14ed6925f8c9893e37ec70a8ee6bb637a9d045de0.jpg', 'OUTSIDE REAR VIEW MIRROR (RIGHT) (84701M56R00-5PK)', TRUE, 1),
    ('MSGP-84701M56R00-5PK', '/images/parts/side-mirror.jpg', 'OUTSIDE REAR VIEW MIRROR (RIGHT) Studio Fallback', FALSE, 2),
    ('MSGP-84701M56R40-5PK', '/images/parts/msgp/media_132efd7aa45d2675448050e62fa838b63c21eb713.jpg', 'OUTSIDE REAR VIEW MIRROR (RIGHT) (84701M56R40-5PK)', TRUE, 1),
    ('MSGP-84701M56R40-5PK', '/images/parts/side-mirror.jpg', 'OUTSIDE REAR VIEW MIRROR (RIGHT) Studio Fallback', FALSE, 2),
    ('MSGP-84701M74L01-5PK', '/images/parts/msgp/media_157354e408eabe02bf0b217b87945786fb93ace00.jpg', 'OUTSIDE REAR VIEW MIRROR (RIGHT) (84701M74L01-5PK)', TRUE, 1),
    ('MSGP-84701M74L01-5PK', '/images/parts/side-mirror.jpg', 'OUTSIDE REAR VIEW MIRROR (RIGHT) Studio Fallback', FALSE, 2),
    ('MSGP-43312M74S01', '/images/parts/engine-oil-care.jpg', 'SEALANT (43312M74S01)', TRUE, 1),
    ('MSGP-55850M53M00', '/images/parts/msgp/media_1d1f8ffdbb583b83246f93759533ae91afc1d5234.jpg', 'KIT_SLIDING PIN (55850M53M00)', TRUE, 1),
    ('MSGP-55850M55K01', '/images/parts/msgp/media_1d1f8ffdbb583b83246f93759533ae91afc1d5234.jpg', 'CALIPER SLIDING PIN SET (55850M55K01)', TRUE, 1),
    ('MSGP-55850M60M00', '/images/parts/msgp/media_141b879b137608f63e09615b760ad72f88be95b11.jpg', 'CALIPER SLIDING PIN SET (55850M60M00)', TRUE, 1),
    ('MSGP-55850M60M00', '/images/parts/msgp/media_1d1f8ffdbb583b83246f93759533ae91afc1d5234.jpg', 'CALIPER SLIDING PIN SET Studio Fallback', FALSE, 2),
    ('MSGP-55850M60M01', '/images/parts/msgp/media_17e559e9f5466da8a5d0f28c3d1926ecd0132dd92.jpg', 'PIN SET_ SLIDING (55850M60M01)', TRUE, 1),
    ('MSGP-55850M60M01', '/images/parts/msgp/media_1d1f8ffdbb583b83246f93759533ae91afc1d5234.jpg', 'PIN SET_ SLIDING Studio Fallback', FALSE, 2),
    ('MSGP-55850M62S00', '/images/parts/msgp/media_14276f13182a3df1a99f6108094518a2d7a25fd5b.jpg', 'SLIDING PIN SET (55850M62S00)', TRUE, 1),
    ('MSGP-55850M62S00', '/images/parts/msgp/media_1d1f8ffdbb583b83246f93759533ae91afc1d5234.jpg', 'SLIDING PIN SET Studio Fallback', FALSE, 2),
    ('MSGP-55850M66R00', '/images/parts/msgp/media_14b277e4165ceb0e979eda4b783e14558f3f54254.jpg', 'KIT SLIDING PIN (55850M66R00)', TRUE, 1),
    ('MSGP-55850M66R00', '/images/parts/msgp/media_1d1f8ffdbb583b83246f93759533ae91afc1d5234.jpg', 'KIT SLIDING PIN Studio Fallback', FALSE, 2),
    ('MSGP-55850M68P01', '/images/parts/msgp/media_184dfc06b381dd66e38818e30e5980b715f436374.jpg', 'CALIPER SLIDING PIN SET (55850M68P01)', TRUE, 1),
    ('MSGP-55850M68P01', '/images/parts/msgp/media_1d1f8ffdbb583b83246f93759533ae91afc1d5234.jpg', 'CALIPER SLIDING PIN SET Studio Fallback', FALSE, 2),
    ('MSGP-55850M72R00', '/images/parts/msgp/media_1abd15218693bef0f8eda81bbed2cf03c91a88ece.jpg', 'PIN/BOOT SLIDING (55850M72R00)', TRUE, 1),
    ('MSGP-55850M72R00', '/images/parts/msgp/media_1d1f8ffdbb583b83246f93759533ae91afc1d5234.jpg', 'PIN/BOOT SLIDING Studio Fallback', FALSE, 2),
    ('MSGP-55850M75J41', '/images/parts/msgp/media_17f7d1a0ee7d588c225d62e09d0d02c1f61a848a5.jpg', 'CALIPER SLIDING PIN SET (55850M75J41)', TRUE, 1),
    ('MSGP-55850M75J41', '/images/parts/msgp/media_1d1f8ffdbb583b83246f93759533ae91afc1d5234.jpg', 'CALIPER SLIDING PIN SET Studio Fallback', FALSE, 2),
    ('MSGP-55850M76G00', '/images/parts/msgp/media_141b879b137608f63e09615b760ad72f88be95b11.jpg', 'PIN/BOOT SET (55850M76G00)', TRUE, 1),
    ('MSGP-55850M76G00', '/images/parts/msgp/media_1d1f8ffdbb583b83246f93759533ae91afc1d5234.jpg', 'PIN/BOOT SET Studio Fallback', FALSE, 2),
    ('MSGP-55850M80T00', '/images/parts/msgp/media_1052bac44daaf3ab7c8b61f7ccea92e8c510dc6a6.jpg', 'PIN/BOOT_ SLIDING (55850M80T00)', TRUE, 1),
    ('MSGP-55850M80T00', '/images/parts/msgp/media_1d1f8ffdbb583b83246f93759533ae91afc1d5234.jpg', 'PIN/BOOT_ SLIDING Studio Fallback', FALSE, 2),
    ('MSGP-T4781M47801', '/images/parts/msgp/media_11147de77983e89a62d746568751469b42f1990d2.jpg', 'PIN_RR CYLINDER SLIDE_NO.1 (T4781M47801)', TRUE, 1),
    ('MSGP-T4781M47801', '/images/parts/msgp/media_1d1f8ffdbb583b83246f93759533ae91afc1d5234.jpg', 'PIN_RR CYLINDER SLIDE_NO.1 Studio Fallback', FALSE, 2),
    ('MSGP-T4781M57801', '/images/parts/msgp/media_184ee40793d5e2c4796d65a7f56a6b12badfabdc2.jpg', 'PIN_RR CYLINDER SLIDE (T4781M57801)', TRUE, 1),
    ('MSGP-T4781M57801', '/images/parts/msgp/media_1d1f8ffdbb583b83246f93759533ae91afc1d5234.jpg', 'PIN_RR CYLINDER SLIDE Studio Fallback', FALSE, 2),
    ('MSGP-09482-00642', '/images/parts/msgp/media_1ca68d326b62394028bb5809fb17d3f36eeb94638.jpg', 'SPARK PLUG (NGK_ILZKR7D8)(PLATINUM- (09482-00642)', TRUE, 1),
    ('MSGP-09482-00642', '/images/parts/spark-plug.jpg', 'SPARK PLUG (NGK_ILZKR7D8)(PLATINUM- Studio Fallback', FALSE, 2),
    ('MSGP-09482-00668', '/images/parts/msgp/media_19c170fe903dd73e038da75c825959efb596515be.jpg', 'CLIP (09482-00668)', TRUE, 1),
    ('MSGP-09482-00668', '/images/parts/spark-plug.jpg', 'CLIP Studio Fallback', FALSE, 2),
    ('MSGP-09482M00448', '/images/parts/msgp/media_1c316da17fbf9c7ecdf2c0ca23b49798411971ac4.jpg', 'Spark Plug (09482M00448)', TRUE, 1),
    ('MSGP-09482M00448', '/images/parts/spark-plug.jpg', 'Spark Plug Studio Fallback', FALSE, 2),
    ('MSGP-09482M00551', '/images/parts/msgp/media_1c316da17fbf9c7ecdf2c0ca23b49798411971ac4.jpg', 'Spark Plug (09482M00551)', TRUE, 1),
    ('MSGP-09482M00551', '/images/parts/spark-plug.jpg', 'Spark Plug Studio Fallback', FALSE, 2),
    ('MSGP-09482M00609', '/images/parts/msgp/media_13720fbc89e8f117656d577a8be72167e68e2f301.jpg', 'Spark Plug (09482M00609)', TRUE, 1),
    ('MSGP-09482M00609', '/images/parts/spark-plug.jpg', 'Spark Plug Studio Fallback', FALSE, 2),
    ('MSGP-09482M00636', '/images/parts/msgp/media_13720fbc89e8f117656d577a8be72167e68e2f301.jpg', 'Spark Plug (09482M00636)', TRUE, 1),
    ('MSGP-09482M00636', '/images/parts/spark-plug.jpg', 'Spark Plug Studio Fallback', FALSE, 2),
    ('MSGP-09482M00640', '/images/parts/msgp/media_1ca68d326b62394028bb5809fb17d3f36eeb94638.jpg', 'PLUG_SPARK (09482M00640)', TRUE, 1),
    ('MSGP-09482M00640', '/images/parts/spark-plug.jpg', 'PLUG_SPARK Studio Fallback', FALSE, 2),
    ('MSGP-09482M00651', '/images/parts/msgp/media_1ab6681f712b4af05245315f6993102a6f2044957.jpg', 'PLUG_SPARK (09482M00651)', TRUE, 1),
    ('MSGP-09482M00651', '/images/parts/spark-plug.jpg', 'PLUG_SPARK Studio Fallback', FALSE, 2),
    ('MSGP-09471M121A0', '/images/parts/msgp/media_1008062521c17dafa73e547d84b201a0cb95574d8.jpg', 'BULB_TAIL LAMP (09471M121A0)', TRUE, 1),
    ('MSGP-09471M121A0', '/images/parts/tail-light.jpg', 'BULB_TAIL LAMP Studio Fallback', FALSE, 2),
    ('MSGP-35650M53M00', '/images/parts/msgp/media_1d8fa9ea67642efdcf9158760ddbdba958efe1c46.jpg', 'TAIL LAMP (RIGHT) (35650M53M00)', TRUE, 1),
    ('MSGP-35650M53M00', '/images/parts/tail-light.jpg', 'TAIL LAMP (RIGHT) Studio Fallback', FALSE, 2),
    ('MSGP-35650M53T00', '/images/parts/msgp/media_111505b1bea96363d4727cbe0b826e1c2cb078b14.jpg', 'TAIL LAMP (RIGHT) (35650M53T00)', TRUE, 1),
    ('MSGP-35650M53T00', '/images/parts/tail-light.jpg', 'TAIL LAMP (RIGHT) Studio Fallback', FALSE, 2),
    ('MSGP-35650M55RA0', '/images/parts/msgp/media_1cf38a7c2c45b98c41472a8f8d72c6ae954a423e5.jpg', 'TAIL LAMP (RIGHT) (35650M55RA0)', TRUE, 1),
    ('MSGP-35650M55RA0', '/images/parts/tail-light.jpg', 'TAIL LAMP (RIGHT) Studio Fallback', FALSE, 2),
    ('MSGP-35650M55T12', '/images/parts/msgp/media_1008062521c17dafa73e547d84b201a0cb95574d8.jpg', 'TAIL LAMP (RIGHT) (35650M55T12)', TRUE, 1),
    ('MSGP-35650M55T12', '/images/parts/tail-light.jpg', 'TAIL LAMP (RIGHT) Studio Fallback', FALSE, 2),
    ('MSGP-35650M55U00', '/images/parts/msgp/media_1aeb9e6cc440017bb657ab7876f107c025a0c4bed.jpg', 'LAMP UNIT_ REAR COMBINATION RIGHT HAND (35650M55U00)', TRUE, 1),
    ('MSGP-35650M55U00', '/images/parts/tail-light.jpg', 'LAMP UNIT_ REAR COMBINATION RIGHT HAND Studio Fallback', FALSE, 2),
    ('MSGP-35650M56R00', '/images/parts/msgp/media_1da87380d5ec3a3f9f3a9a35f15dbf934b9aa280d.jpg', 'TAIL LAMP (RIGHT) (35650M56R00)', TRUE, 1),
    ('MSGP-35650M56R00', '/images/parts/tail-light.jpg', 'TAIL LAMP (RIGHT) Studio Fallback', FALSE, 2),
    ('MSGP-35650M60M00', '/images/parts/msgp/media_1e5a0972583c08b6e8cee14e1e39fc92bb946b781.jpg', 'TAIL LAMP (RIGHT) (35650M60M00)', TRUE, 1),
    ('MSGP-35650M60M00', '/images/parts/tail-light.jpg', 'TAIL LAMP (RIGHT) Studio Fallback', FALSE, 2),
    ('MSGP-17521-72RB0', '/images/parts/msgp/media_19781371b5905b785b64f4ebb5e40221c7028cbf1.jpg', 'BELT_ WATER PUMP (17521-72RB0)', TRUE, 1),
    ('MSGP-17521-72RB0', '/images/parts/timing-belt.jpg', 'BELT_ WATER PUMP Studio Fallback', FALSE, 2),
    ('MSGP-17521-81P00', '/images/parts/msgp/media_163a9f5ac117eecef18b93490b05b6af8bcdbbb1f.jpg', 'BELTWATER PUMP (17521-81P00)', TRUE, 1),
    ('MSGP-17521-81P00', '/images/parts/timing-belt.jpg', 'BELTWATER PUMP Studio Fallback', FALSE, 2),
    ('MSGP-17521-81PB0', '/images/parts/msgp/media_19781371b5905b785b64f4ebb5e40221c7028cbf1.jpg', 'BELT_WATER PUMP (17521-81PB0)', TRUE, 1),
    ('MSGP-17521-81PB0', '/images/parts/timing-belt.jpg', 'BELT_WATER PUMP Studio Fallback', FALSE, 2),
    ('MSGP-17521M50R00', '/images/parts/msgp/media_152e1729ebca9ba0b9205f6b78e4905256cd4046f.jpg', 'BELT_WATER PUMP (17521M50R00)', TRUE, 1),
    ('MSGP-17521M50R00', '/images/parts/timing-belt.jpg', 'BELT_WATER PUMP Studio Fallback', FALSE, 2),
    ('MSGP-17521M52T00', '/images/parts/msgp/media_18620e9de30526407b166a88dbec324de2304b664.jpg', 'BELT_WATER PUMP (17521M52T00)', TRUE, 1),
    ('MSGP-17521M52T00', '/images/parts/timing-belt.jpg', 'BELT_WATER PUMP Studio Fallback', FALSE, 2),
    ('MSGP-17521M53M00', '/images/parts/msgp/media_181c50e82cbc8aef47b7383b2a0a5bc407e8c4786.jpg', 'BELT-WATER PUMP (17521M53M00)', TRUE, 1),
    ('MSGP-17521M53M00', '/images/parts/timing-belt.jpg', 'BELT-WATER PUMP Studio Fallback', FALSE, 2),
    ('MSGP-17521M56RA0', '/images/parts/msgp/media_174386b68541155a2506c4ee90b60812157bf4bfa.jpg', 'BELT_WATER PUMP (17521M56RA0)', TRUE, 1),
    ('MSGP-17521M56RA0', '/images/parts/timing-belt.jpg', 'BELT_WATER PUMP Studio Fallback', FALSE, 2),
    ('MSGP-17521M65L50', '/images/parts/msgp/media_181c50e82cbc8aef47b7383b2a0a5bc407e8c4786.jpg', 'BELT-WATER PUMP (17521M65L50)', TRUE, 1),
    ('MSGP-17521M65L50', '/images/parts/timing-belt.jpg', 'BELT-WATER PUMP Studio Fallback', FALSE, 2),
    ('MSGP-17521M66T00', '/images/parts/msgp/media_1787a9c70274c701e36bb5fee12d18956ee001c65.jpg', 'BELT_WATER PUMP (17521M66T00)', TRUE, 1),
    ('MSGP-17521M66T00', '/images/parts/timing-belt.jpg', 'BELT_WATER PUMP Studio Fallback', FALSE, 2),
    ('MSGP-17521M68K50', '/images/parts/msgp/media_1e151f87bff094685998d081bc4873d579f38ea69.jpg', 'BELT-WATER PUMP (17521M68K50)', TRUE, 1),
    ('MSGP-17521M68K50', '/images/parts/timing-belt.jpg', 'BELT-WATER PUMP Studio Fallback', FALSE, 2),
    ('MSGP-17521M68P00', '/images/parts/msgp/media_14a402ff14090f8038591b393ba526eae3689f984.jpg', 'BELT_ WATER PUMP (17521M68P00)', TRUE, 1),
    ('MSGP-17521M68P00', '/images/parts/timing-belt.jpg', 'BELT_ WATER PUMP Studio Fallback', FALSE, 2),
    ('MSGP-17521M68PA0', '/images/parts/msgp/media_172ea4d538482a5a636abc301a76a4785d1359ade.jpg', 'BELT_WATER PUMP (17521M68PA0)', TRUE, 1),
    ('MSGP-17521M68PA0', '/images/parts/timing-belt.jpg', 'BELT_WATER PUMP Studio Fallback', FALSE, 2),
    ('MSGP-53401M73T00', '/images/parts/msgp/media_1c2101c763dead3f9def96f5a6e224ee86bbf96b3.jpg', 'CYLINDER ASSEMBLY_ REAR WHEEL RH (53401M73T00)', TRUE, 1),
    ('MSGP-53401M77P00', '/images/parts/msgp/media_1a05fc7c98bca64bf44116e34b4b7b5d943850091.jpg', '.CYLINDER ASSY_REAR WHEEL (53401M77P00)', TRUE, 1),
    ('MSGP-53401M77P00', '/images/parts/msgp/media_1c2101c763dead3f9def96f5a6e224ee86bbf96b3.jpg', '.CYLINDER ASSY_REAR WHEEL Studio Fallback', FALSE, 2),
    ('MSGP-53401M78LA0', '/images/parts/msgp/media_15a17142ea9b0c88e6d3506ce30a3b93271ca5f8f.jpg', 'CYLINDER ASSY_RR BRAKE_R (53401M78LA0)', TRUE, 1),
    ('MSGP-53401M78LA0', '/images/parts/msgp/media_1c2101c763dead3f9def96f5a6e224ee86bbf96b3.jpg', 'CYLINDER ASSY_RR BRAKE_R Studio Fallback', FALSE, 2),
    ('MSGP-53401M81A01', '/images/parts/msgp/media_1aa4fecff53948d1e527c0021ccf3f4f4970b8b9c.jpg', 'CYLINDER ASSY_ RR BRAKE_RH (53401M81A01)', TRUE, 1),
    ('MSGP-53401M81A01', '/images/parts/msgp/media_1c2101c763dead3f9def96f5a6e224ee86bbf96b3.jpg', 'CYLINDER ASSY_ RR BRAKE_RH Studio Fallback', FALSE, 2),
    ('MSGP-53402M55K00', '/images/parts/msgp/media_180daaa21541b5a4d43dae20f7ab18d377c2c7b19.jpg', 'CYLINDER ASSY_ REAR WHEEL (53402M55K00)', TRUE, 1),
    ('MSGP-53402M55K00', '/images/parts/msgp/media_1c2101c763dead3f9def96f5a6e224ee86bbf96b3.jpg', 'CYLINDER ASSY_ REAR WHEEL Studio Fallback', FALSE, 2),
    ('MSGP-53402M55K01', '/images/parts/msgp/media_1c2101c763dead3f9def96f5a6e224ee86bbf96b3.jpg', 'CYLINDER ASSY_ REAR WHEEL (53402M55K01)', TRUE, 1),
    ('MSGP-53402M62S00', '/images/parts/msgp/media_10c2b1fb17b3a7a45dce9a6eee1f36326b556d7f7.jpg', 'CYLINDER ASSY_ RR WHEEL (53402M62S00)', TRUE, 1),
    ('MSGP-53402M62S00', '/images/parts/msgp/media_1c2101c763dead3f9def96f5a6e224ee86bbf96b3.jpg', 'CYLINDER ASSY_ RR WHEEL Studio Fallback', FALSE, 2),
    ('MSGP-53402M67L00', '/images/parts/msgp/media_181cd44147bf7f80703ce4ca4b616b35df176518b.jpg', 'CYLINDER ASSY_ REAR WHEEL (53402M67L00)', TRUE, 1),
    ('MSGP-53402M67L00', '/images/parts/msgp/media_1c2101c763dead3f9def96f5a6e224ee86bbf96b3.jpg', 'CYLINDER ASSY_ REAR WHEEL Studio Fallback', FALSE, 2),
    ('MSGP-53402M68K00', '/images/parts/msgp/media_1b5cc3d473a1376e7ffe7daff529904eedcc6f3db.jpg', 'CYLINDER ASSY_REAR WHEEL (53402M68K00)', TRUE, 1),
    ('MSGP-53402M68K00', '/images/parts/msgp/media_1c2101c763dead3f9def96f5a6e224ee86bbf96b3.jpg', 'CYLINDER ASSY_REAR WHEEL Studio Fallback', FALSE, 2),
    ('MSGP-53402M68K10', '/images/parts/msgp/media_17b2d414592d3c2c9a507d4cd74a7c1e7cfe8460e.jpg', 'CYLINDER ASSY_REAR WHEEL (53402M68K10)', TRUE, 1),
    ('MSGP-53402M68K10', '/images/parts/msgp/media_1c2101c763dead3f9def96f5a6e224ee86bbf96b3.jpg', 'CYLINDER ASSY_REAR WHEEL Studio Fallback', FALSE, 2),
    ('MSGP-53402M72R00', '/images/parts/msgp/media_1ab5ee5dfd076573f0c605cd8dee1ed487b28ebb1.jpg', 'CYLINDER ASSY_ REAR WHEEL (53402M72R00)', TRUE, 1),
    ('MSGP-53402M72R00', '/images/parts/msgp/media_1c2101c763dead3f9def96f5a6e224ee86bbf96b3.jpg', 'CYLINDER ASSY_ REAR WHEEL Studio Fallback', FALSE, 2)
)
INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
SELECT pr.id, pi.image_url, pi.alt_text, pi.is_primary, pi.sort_order
FROM p_imgs pi
JOIN public.products pr ON pr.internal_sku = pi.internal_sku;

INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
SELECT p.id, 20, 5
FROM public.products p
WHERE p.internal_sku LIKE 'MSGP-%'
  AND NOT EXISTS (SELECT 1 FROM public.inventory inv WHERE inv.product_id = p.id);
