-- AutoParts Hub Final Clean Supabase SQL Setup
-- Includes optimized local image paths (/images/cars/* and /images/parts/*)

-- === BEGIN 001_schema.sql ===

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
  tagline TEXT NOT NULL DEFAULT 'Maruti Suzuki Genuine-Grade Spare Parts Marketplace',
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
  homepage_hero_subtitle TEXT NOT NULL DEFAULT 'Select your Maruti Suzuki car, generation, and variant to browse strictly verified compatible spare parts.',
  footer_note TEXT NOT NULL DEFAULT 'Independent Maruti Suzuki compatible spare parts marketplace. Brand names and OEM part numbers are used strictly for compatibility identification.',
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Indexes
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


-- === BEGIN 002_rls_and_functions.sql ===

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

-- Public catalogue read policies
CREATE POLICY "Public read active cars" ON public.cars FOR SELECT USING (is_active = TRUE OR public.is_admin());
CREATE POLICY "Public read generations" ON public.car_generations FOR SELECT USING (is_active = TRUE OR public.is_admin());
CREATE POLICY "Public read variants" ON public.car_variants FOR SELECT USING (is_active = TRUE OR public.is_admin());
CREATE POLICY "Public read configurations" ON public.vehicle_configurations FOR SELECT USING (is_active = TRUE OR public.is_admin());
CREATE POLICY "Public read categories" ON public.categories FOR SELECT USING (is_active = TRUE OR public.is_admin());
CREATE POLICY "Public read subcategories" ON public.subcategories FOR SELECT USING (is_active = TRUE OR public.is_admin());
CREATE POLICY "Public read active products" ON public.products FOR SELECT USING (status = 'active' OR public.is_admin());
CREATE POLICY "Public read product images" ON public.product_images FOR SELECT USING (TRUE);
CREATE POLICY "Public read compatibility" ON public.product_compatibility FOR SELECT USING (TRUE);
CREATE POLICY "Public read inventory availability" ON public.inventory FOR SELECT USING (TRUE);
CREATE POLICY "Public read website settings" ON public.website_settings FOR SELECT USING (TRUE);
CREATE POLICY "Public read shipping rules" ON public.shipping_rules FOR SELECT USING (TRUE);
CREATE POLICY "Public read roles" ON public.roles FOR SELECT USING (TRUE);

-- Admin full management policies for Cars, Categories, Products, Inventory & Settings
CREATE POLICY "Admin manage cars" ON public.cars FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());
CREATE POLICY "Admin manage generations" ON public.car_generations FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());
CREATE POLICY "Admin manage variants" ON public.car_variants FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());
CREATE POLICY "Admin manage configurations" ON public.vehicle_configurations FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());
CREATE POLICY "Admin manage categories" ON public.categories FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());
CREATE POLICY "Admin manage subcategories" ON public.subcategories FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());
CREATE POLICY "Admin manage products" ON public.products FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());
CREATE POLICY "Admin manage product images" ON public.product_images FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());
CREATE POLICY "Admin manage compatibility" ON public.product_compatibility FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());
CREATE POLICY "Admin manage inventory" ON public.inventory FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());
CREATE POLICY "Admin manage inventory transactions" ON public.inventory_transactions FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());
CREATE POLICY "Admin manage coupons" ON public.coupons FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());
CREATE POLICY "Admin manage shipping rules" ON public.shipping_rules FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());
CREATE POLICY "Admin manage website settings" ON public.website_settings FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());
CREATE POLICY "Admin manage activity logs" ON public.admin_activity_logs FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());

-- User profile policies (prevent privilege escalation on role_id)
CREATE POLICY "Users read own profile or admin" ON public.users FOR SELECT USING (auth.uid() = id OR public.is_admin());
CREATE POLICY "Users update own profile safe" ON public.users FOR UPDATE
  USING (auth.uid() = id OR public.is_admin())
  WITH CHECK (
    public.is_admin() OR (
      auth.uid() = id AND role_id = (SELECT u.role_id FROM public.users u WHERE u.id = auth.uid())
    )
  );

-- Orders, Items, History, Returns, Shipments, Support Requests
CREATE POLICY "Users read own orders or admin" ON public.orders FOR SELECT USING (auth.uid() = user_id OR public.is_admin());
CREATE POLICY "Admin manage orders" ON public.orders FOR UPDATE USING (public.is_admin()) WITH CHECK (public.is_admin());
CREATE POLICY "Users read own order items or admin" ON public.order_items FOR SELECT
  USING (EXISTS (SELECT 1 FROM public.orders o WHERE o.id = order_id AND (o.user_id = auth.uid() OR public.is_admin())));
CREATE POLICY "Users read own order history or admin" ON public.order_status_history FOR SELECT
  USING (EXISTS (SELECT 1 FROM public.orders o WHERE o.id = order_id AND (o.user_id = auth.uid() OR public.is_admin())));
CREATE POLICY "Users manage own returns or admin" ON public.returns FOR ALL USING (auth.uid() = user_id OR public.is_admin()) WITH CHECK (auth.uid() = user_id OR public.is_admin());
CREATE POLICY "Users read own shipments or admin" ON public.shipments FOR SELECT
  USING (EXISTS (SELECT 1 FROM public.orders o WHERE o.id = order_id AND (o.user_id = auth.uid() OR public.is_admin())));
CREATE POLICY "Admin manage shipments" ON public.shipments FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());

CREATE POLICY "Anyone can create support request" ON public.support_requests FOR INSERT WITH CHECK (TRUE);
CREATE POLICY "Users read own or admin manages support" ON public.support_requests FOR SELECT USING (auth.uid() = user_id OR public.is_admin());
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

  IF FOUND THEN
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
  IF FOUND THEN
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


-- === BEGIN 003_seed.sql ===

-- ============================================================================
-- AutoParts Hub — Initial Seed Data (Maruti Suzuki Catalogue, Categories,
-- Configurations, Shipping Rules, Settings & Clearly-Labeled Demo Parts)
-- ============================================================================

-- 1. Roles
INSERT INTO public.roles (id, name, description, permissions) VALUES
  (1, 'customer', 'Registered shopper account', '["shop","orders:own","wishlist:own","profile:own"]'),
  (2, 'admin', 'Store administrator with full catalog and order permissions', '["admin:*"]'),
  (3, 'super_admin', 'Super administrator including sensitive website and payment settings', '["admin:*","settings:sensitive"]'),
  (4, 'inventory_manager', 'Manages stock, products, and inventory transactions', '["admin:products","admin:inventory"]'),
  (5, 'order_manager', 'Manages orders, shipments, returns, and refunds', '["admin:orders","admin:shipments"]')
ON CONFLICT (name) DO NOTHING;

SELECT setval('public.roles_id_seq', (SELECT MAX(id) FROM public.roles));

-- 2. Default Website Settings
INSERT INTO public.website_settings (id) VALUES (1) ON CONFLICT (id) DO NOTHING;

-- 3. Default Shipping Rules
INSERT INTO public.shipping_rules (pin_prefix, region_name, base_charge, free_shipping_threshold, estimated_days_min, estimated_days_max, cod_available, is_serviceable, courier_partner)
SELECT * FROM (VALUES
  ('110', 'Delhi NCR', 69, 1499, 2, 3, TRUE, TRUE, 'Delhivery Express'),
  ('122', 'Gurugram / Haryana NCR', 59, 1499, 1, 2, TRUE, TRUE, 'Bluedart Surface'),
  ('400', 'Mumbai Metro', 79, 1999, 2, 4, TRUE, TRUE, 'Delhivery Surface'),
  ('560', 'Bengaluru Metro', 89, 1999, 3, 5, TRUE, TRUE, 'Xpressbees Surface'),
  ('DEFAULT', 'Rest of India', 99, 1999, 4, 7, TRUE, TRUE, 'Delhivery Surface')
) AS v(pin_prefix, region_name, base_charge, free_shipping_threshold, estimated_days_min, estimated_days_max, cod_available, is_serviceable, courier_partner)
WHERE NOT EXISTS (SELECT 1 FROM public.shipping_rules);

-- 4. Primary 6 Editable Categories + Subcategories
WITH cat_data(name, slug, description, icon_name, display_order) AS (
  VALUES
    ('Body', 'body', 'Bumpers, headlights, tail lights, mirrors, panels, glass and exterior trim.', 'Car', 1),
    ('Car Care', 'car-care', 'Engine oils, coolants, cleaners, wipers, polishes and maintenance essentials.', 'Sparkles', 2),
    ('Electrical', 'electrical', 'Batteries, alternators, starter motors, sensors, bulbs, fuses and relays.', 'Zap', 3),
    ('Engine', 'engine', 'Filters, spark plugs, gaskets, timing components, pumps, pistons and mounts.', 'Cog', 4),
    ('Suspension And Braking', 'suspension-and-braking', 'Brake pads, discs, shock absorbers, struts, control arms and wheel bearings.', 'Disc', 5),
    ('Transmission', 'transmission', 'Clutch kits, pressure plates, release bearings, gear cables, CV joints and mounts.', 'GitBranch', 6)
)
INSERT INTO public.categories (name, slug, description, icon_name, display_order)
SELECT name, slug, description, icon_name, display_order FROM cat_data
ON CONFLICT (slug) DO NOTHING;

-- Subcategories for all 6 categories
INSERT INTO public.subcategories (category_id, name, slug, display_order)
SELECT c.id, s.sub_name, s.sub_slug, s.ord
FROM public.categories c
JOIN (VALUES
  ('body', 'Front Bumper', 'front-bumper', 1),
  ('body', 'Rear Bumper', 'rear-bumper', 2),
  ('body', 'Bonnet', 'bonnet', 3),
  ('body', 'Fender', 'fender', 4),
  ('body', 'Doors', 'doors', 5),
  ('body', 'Door Handles', 'door-handles', 6),
  ('body', 'Side Mirrors', 'side-mirrors', 7),
  ('body', 'Headlights', 'headlights', 8),
  ('body', 'Tail Lights', 'tail-lights', 9),
  ('body', 'Grille', 'grille', 10),
  ('body', 'Radiator Support', 'radiator-support', 11),
  ('body', 'Mud Flaps', 'mud-flaps', 12),
  ('body', 'Door Glass', 'door-glass', 13),
  ('body', 'Windshield', 'windshield', 14),
  ('body', 'Boot Components', 'boot-components', 15),
  ('body', 'Body Panels', 'body-panels', 16),

  ('car-care', 'Engine Oil', 'engine-oil', 1),
  ('car-care', 'Coolant', 'coolant', 2),
  ('car-care', 'Brake Cleaner', 'brake-cleaner', 3),
  ('car-care', 'Car Shampoo', 'car-shampoo', 4),
  ('car-care', 'Polish', 'polish', 5),
  ('car-care', 'Cleaning Products', 'cleaning-products', 6),
  ('car-care', 'Wiper Blades', 'wiper-blades', 7),
  ('car-care', 'Microfiber Cloth', 'microfiber-cloth', 8),
  ('car-care', 'Car Accessories', 'car-accessories', 9),
  ('car-care', 'Maintenance Products', 'maintenance-products', 10),

  ('electrical', 'Battery', 'battery', 1),
  ('electrical', 'Alternator', 'alternator', 2),
  ('electrical', 'Starter Motor', 'starter-motor', 3),
  ('electrical', 'Wiring Harness', 'wiring-harness', 4),
  ('electrical', 'Sensors', 'sensors', 5),
  ('electrical', 'Fuses', 'fuses', 6),
  ('electrical', 'Relays', 'relays', 7),
  ('electrical', 'Headlight Bulbs', 'headlight-bulbs', 8),
  ('electrical', 'Tail Light Bulbs', 'tail-light-bulbs', 9),
  ('electrical', 'Switches', 'switches', 10),
  ('electrical', 'Horn', 'horn', 11),
  ('electrical', 'Ignition Components', 'ignition-components', 12),
  ('electrical', 'ECU', 'ecu', 13),
  ('electrical', 'Power Window Components', 'power-window-components', 14),

  ('engine', 'Piston', 'piston', 1),
  ('engine', 'Piston Rings', 'piston-rings', 2),
  ('engine', 'Cylinder Head', 'cylinder-head', 3),
  ('engine', 'Engine Block', 'engine-block', 4),
  ('engine', 'Timing Chain', 'timing-chain', 5),
  ('engine', 'Timing Belt', 'timing-belt', 6),
  ('engine', 'Camshaft', 'camshaft', 7),
  ('engine', 'Crankshaft', 'crankshaft', 8),
  ('engine', 'Oil Pump', 'oil-pump', 9),
  ('engine', 'Water Pump', 'water-pump', 10),
  ('engine', 'Air Filter', 'air-filter', 11),
  ('engine', 'Oil Filter', 'oil-filter', 12),
  ('engine', 'Fuel Filter', 'fuel-filter', 13),
  ('engine', 'Engine Mount', 'engine-mount', 14),
  ('engine', 'Gaskets', 'gaskets', 15),
  ('engine', 'Spark Plugs', 'spark-plugs', 16),
  ('engine', 'Injectors', 'injectors', 17),
  ('engine', 'Throttle Body', 'throttle-body', 18),
  ('engine', 'Radiator', 'radiator', 19),
  ('engine', 'Thermostat', 'thermostat', 20),

  ('suspension-and-braking', 'Shock Absorbers', 'shock-absorbers', 1),
  ('suspension-and-braking', 'Struts', 'struts', 2),
  ('suspension-and-braking', 'Control Arms', 'control-arms', 3),
  ('suspension-and-braking', 'Ball Joints', 'ball-joints', 4),
  ('suspension-and-braking', 'Tie Rod Ends', 'tie-rod-ends', 5),
  ('suspension-and-braking', 'Stabilizer Links', 'stabilizer-links', 6),
  ('suspension-and-braking', 'Brake Pads', 'brake-pads', 7),
  ('suspension-and-braking', 'Brake Discs', 'brake-discs', 8),
  ('suspension-and-braking', 'Brake Shoes', 'brake-shoes', 9),
  ('suspension-and-braking', 'Brake Drums', 'brake-drums', 10),
  ('suspension-and-braking', 'Brake Calipers', 'brake-calipers', 11),
  ('suspension-and-braking', 'Master Cylinder', 'master-cylinder', 12),
  ('suspension-and-braking', 'Wheel Bearings', 'wheel-bearings', 13),
  ('suspension-and-braking', 'Suspension Bushes', 'suspension-bushes', 14),

  ('transmission', 'Clutch Plate', 'clutch-plate', 1),
  ('transmission', 'Clutch Assembly', 'clutch-assembly', 2),
  ('transmission', 'Pressure Plate', 'pressure-plate', 3),
  ('transmission', 'Clutch Bearing', 'clutch-bearing', 4),
  ('transmission', 'Gearbox Components', 'gearbox-components', 5),
  ('transmission', 'Transmission Oil', 'transmission-oil', 6),
  ('transmission', 'Gear Shift Cable', 'gear-shift-cable', 7),
  ('transmission', 'Drive Shaft', 'drive-shaft', 8),
  ('transmission', 'CV Joint', 'cv-joint', 9),
  ('transmission', 'Differential Components', 'differential-components', 10),
  ('transmission', 'Transmission Mount', 'transmission-mount', 11)
) AS s(cat_slug, sub_name, sub_slug, ord) ON s.cat_slug = c.slug
ON CONFLICT (category_id, slug) DO NOTHING;

-- 5. Maruti Suzuki Cars (25 core models + 4 historical models)
INSERT INTO public.cars (name, slug, body_type, image_url, summary, year_start, year_end, is_discontinued, display_order) VALUES
  ('Baleno', 'baleno', 'Hatchback', '/images/cars/baleno.jpg', 'Premium NEXA hatchback across 1st Gen (2015–2022) and New Age Baleno (2022–Present).', 2015, NULL, FALSE, 1),
  ('Swift', 'swift', 'Hatchback', '/images/cars/swift.jpg', 'Iconic Maruti Suzuki sporty hatchback spanning four generations.', 2005, NULL, FALSE, 2),
  ('Dzire', 'dzire', 'Sedan', '/images/cars/dzire.jpg', 'India''s leading compact sedan across petrol, diesel (legacy), and CNG configurations.', 2008, NULL, FALSE, 3),
  ('Wagon R', 'wagon-r', 'Hatchback', '/images/cars/wagon-r.jpg', 'Tall-boy family hatchback available in 1.0L K10C and 1.2L K12N engines.', 1999, NULL, FALSE, 4),
  ('Brezza', 'brezza', 'Compact SUV', '/images/cars/brezza.jpg', 'Compact urban SUV (formerly Vitara Brezza DDiS 200, now K15C Smart Hybrid & CNG).', 2016, NULL, FALSE, 5),
  ('Alto 800', 'alto-800', 'Hatchback', '/images/cars/alto-800.jpg', 'Reliable entry hatchback powered by the 796cc F8D engine.', 2012, 2023, TRUE, 6),
  ('Alto K10', 'alto-k10', 'Hatchback', '/images/cars/alto-k10.jpg', 'Peppy 1.0L K-Series hatchback in manual, AGS/AMT, and S-CNG.', 2010, NULL, FALSE, 7),
  ('Ertiga', 'ertiga', 'MPV', '/images/cars/ertiga.jpg', '7-seater family MPV with 1.5L K15B/K15C Smart Hybrid and legacy DDiS.', 2012, NULL, FALSE, 8),
  ('Fronx', 'fronx', 'Compact SUV', '/images/cars/fronx.jpg', 'Coupe-style NEXA compact crossover with 1.2L DualJet and 1.0L Boosterjet.', 2023, NULL, FALSE, 9),
  ('Grand Vitara', 'grand-vitara', 'SUV', '/images/cars/grand-vitara.jpg', 'Mid-size NEXA SUV in Smart Hybrid, Intelligent Electric Hybrid, and ALLGRIP AWD.', 2022, NULL, FALSE, 10),
  ('S-Presso', 's-presso', 'Hatchback', '/images/cars/s-presso.jpg', 'High-stance mini-SUV style hatchback powered by 1.0L K10B/K10C.', 2019, NULL, FALSE, 11),
  ('Celerio', 'celerio', 'Hatchback', '/images/cars/celerio.jpg', 'Fuel-efficient city hatchback with DualJet K10C and AMT options.', 2014, NULL, FALSE, 12),
  ('Ignis', 'ignis', 'Hatchback', '/images/cars/ignis.jpg', 'Compact urban crossover hatchback from NEXA powered by 1.2L K12M.', 2017, NULL, FALSE, 13),
  ('XL6', 'xl6', 'MPV', '/images/cars/xl6.jpg', '6-seater captain-chair NEXA MPV with K15C Smart Hybrid.', 2019, NULL, FALSE, 14),
  ('Jimny', 'jimny', 'SUV', '/images/cars/jimny.jpg', '5-door ladder-frame 4x4 off-roader with ALLGRIP PRO and K15B.', 2023, NULL, FALSE, 15),
  ('Eeco', 'eeco', 'Van', '/images/cars/eeco.jpg', 'Versatile utility & passenger van powered by 1.2L G12B / K12N.', 2010, NULL, FALSE, 16),
  ('Invicto', 'invicto', 'MPV', '/images/cars/invicto.jpg', 'Flagship 2.0L Strong Hybrid NEXA MPV.', 2023, NULL, FALSE, 17),
  ('Ciaz', 'ciaz', 'Sedan', '/images/cars/ciaz.jpg', 'Mid-size executive sedan with K14B, K15B Smart Hybrid, and legacy DDiS.', 2014, NULL, FALSE, 18),
  ('S-Cross', 's-cross', 'Compact SUV', '/images/cars/s-cross.jpg', 'Discontinued NEXA crossover in 1.3/1.6 DDiS and 1.5L K15B Petrol.', 2015, 2022, TRUE, 19),
  ('Ritz', 'ritz', 'Hatchback', '/images/cars/ritz.jpg', 'Discontinued tall hatchback in K12M Petrol and 1.3L DDiS Diesel.', 2009, 2017, TRUE, 20),
  ('A-Star', 'a-star', 'Hatchback', '/images/cars/a-star.jpg', 'Discontinued compact city hatchback with 998cc K10B engine.', 2008, 2014, TRUE, 21),
  ('Estilo', 'estilo', 'Hatchback', '/images/cars/estilo.jpg', 'Discontinued Zen Estilo hatchback in 1.1L F10D and 1.0L K10B.', 2006, 2014, TRUE, 22),
  ('Omni', 'omni', 'Van', '/images/cars/omni.jpg', 'Classic 796cc F8B microvan.', 1984, 2019, TRUE, 23),
  ('Gypsy', 'gypsy', 'Utility', '/images/cars/gypsy.jpg', 'Iconic 4x4 utility SUV (MG410 & Gypsy King MG413W).', 1985, 2019, TRUE, 24),
  ('800', '800', 'Hatchback', '/images/cars/800.jpg', 'Historic 796cc F8B hatchback across SS80, SB308, and MPFI generations.', 1983, 2014, TRUE, 25),
  ('Zen', 'zen', 'Hatchback', '/images/cars/zen.jpg', 'Classic discontinued G10B 993cc hatchback.', 1993, 2006, TRUE, 26),
  ('Esteem', 'esteem', 'Sedan', '/images/cars/esteem.jpg', 'Classic discontinued 1.3L G13BB sedan.', 1994, 2007, TRUE, 27),
  ('SX4', 'sx4', 'Sedan', '/images/cars/sx4.jpg', 'Discontinued M16A 1.6L VVT & 1.3L DDiS sedan.', 2007, 2014, TRUE, 28),
  ('Kizashi', 'kizashi', 'Sedan', '/images/cars/kizashi.jpg', 'Discontinued 2.4L J24B flagship sedan.', 2011, 2014, TRUE, 29)
ON CONFLICT (slug) DO NOTHING;

-- 6. Seed Generations, Variants, and Configurations for key models (and baseline generation for all remaining cars)
DO $$
DECLARE
  v_baleno UUID;
  v_swift UUID;
  v_dzire UUID;
  v_wagonr UUID;
  v_brezza UUID;
  v_gen1 UUID;
  v_gen2 UUID;
  v_var1 UUID;
  v_var2 UUID;
  v_var3 UUID;
  r_car RECORD;
  v_g UUID;
  v_v UUID;
  y INT;
BEGIN
  SELECT id INTO v_baleno FROM public.cars WHERE slug = 'baleno';
  SELECT id INTO v_swift FROM public.cars WHERE slug = 'swift';
  SELECT id INTO v_dzire FROM public.cars WHERE slug = 'dzire';
  SELECT id INTO v_wagonr FROM public.cars WHERE slug = 'wagon-r';
  SELECT id INTO v_brezza FROM public.cars WHERE slug = 'brezza';

  -- Baleno Generations & Variants
  IF v_baleno IS NOT NULL AND NOT EXISTS (SELECT 1 FROM public.car_generations WHERE car_id = v_baleno) THEN
    INSERT INTO public.car_generations (car_id, name, code, year_from, year_to) VALUES (v_baleno, '1st Gen (2015–2022)', 'WB-G1', 2015, 2022) RETURNING id INTO v_gen1;
    INSERT INTO public.car_generations (car_id, name, code, year_from, year_to) VALUES (v_baleno, '2nd Gen New Age (2022–Present)', 'WB-G2', 2022, NULL) RETURNING id INTO v_gen2;

    INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission) VALUES (v_baleno, v_gen1, 'Delta 1.2 K12M', 'Petrol', '1.2L K12M VVT (1197 cc)', 'Manual') RETURNING id INTO v_var1;
    INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission) VALUES (v_baleno, v_gen1, 'Zeta 1.3 DDiS 190', 'Diesel', '1.3L D13A DDiS (1248 cc)', 'Manual') RETURNING id INTO v_var2;
    INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission) VALUES (v_baleno, v_gen2, 'Alpha 1.2 K12N DualJet', 'Petrol', '1.2L K12N DualJet (1197 cc)', 'Manual') RETURNING id INTO v_var3;

    FOR y IN 2015..2022 LOOP
      INSERT INTO public.vehicle_configurations (car_id, generation_id, variant_id, model_year, fuel_type, engine_code, transmission) VALUES (v_baleno, v_gen1, v_var1, y, 'Petrol', 'K12M', 'Manual') ON CONFLICT DO NOTHING;
    END LOOP;
    FOR y IN 2015..2019 LOOP
      INSERT INTO public.vehicle_configurations (car_id, generation_id, variant_id, model_year, fuel_type, engine_code, transmission) VALUES (v_baleno, v_gen1, v_var2, y, 'Diesel', 'D13A', 'Manual') ON CONFLICT DO NOTHING;
    END LOOP;
    FOR y IN 2022..2026 LOOP
      INSERT INTO public.vehicle_configurations (car_id, generation_id, variant_id, model_year, fuel_type, engine_code, transmission) VALUES (v_baleno, v_gen2, v_var3, y, 'Petrol', 'K12N', 'Manual') ON CONFLICT DO NOTHING;
    END LOOP;
  END IF;

  -- Swift Generations & Variants
  IF v_swift IS NOT NULL AND NOT EXISTS (SELECT 1 FROM public.car_generations WHERE car_id = v_swift) THEN
    INSERT INTO public.car_generations (car_id, name, code, year_from, year_to) VALUES (v_swift, '3rd Gen (2018–2024)', 'AZH-G3', 2018, 2024) RETURNING id INTO v_gen1;
    INSERT INTO public.car_generations (car_id, name, code, year_from, year_to) VALUES (v_swift, '4th Gen Epic New Swift (2024–Present)', 'AZH-G4', 2024, NULL) RETURNING id INTO v_gen2;

    INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission) VALUES (v_swift, v_gen1, 'VXi 1.2 K12M/K12N', 'Petrol', '1.2L K-Series (1197 cc)', 'Manual') RETURNING id INTO v_var1;
    INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission) VALUES (v_swift, v_gen2, 'ZXi 1.2 Z12E', 'Petrol', '1.2L Z12E 3-Cyl (1197 cc)', 'Manual') RETURNING id INTO v_var2;

    FOR y IN 2018..2024 LOOP
      INSERT INTO public.vehicle_configurations (car_id, generation_id, variant_id, model_year, fuel_type, engine_code, transmission) VALUES (v_swift, v_gen1, v_var1, y, 'Petrol', 'K12N', 'Manual') ON CONFLICT DO NOTHING;
    END LOOP;
    FOR y IN 2024..2026 LOOP
      INSERT INTO public.vehicle_configurations (car_id, generation_id, variant_id, model_year, fuel_type, engine_code, transmission) VALUES (v_swift, v_gen2, v_var2, y, 'Petrol', 'Z12E', 'Manual') ON CONFLICT DO NOTHING;
    END LOOP;
  END IF;

  -- Baseline generation & variant for every other car so selectors work cleanly
  FOR r_car IN SELECT * FROM public.cars WHERE id NOT IN (SELECT DISTINCT car_id FROM public.car_generations)
  LOOP
    INSERT INTO public.car_generations (car_id, name, code, year_from, year_to)
    VALUES (r_car.id, 'Standard Generation (' || r_car.year_start || '–' || COALESCE(r_car.year_end::text, 'Present') || ')', upper(left(r_car.slug, 4)) || '-G1', r_car.year_start, r_car.year_end)
    RETURNING id INTO v_g;

    INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission)
    VALUES (r_car.id, v_g, 'Standard Petrol Variant', 'Petrol', 'Maruti Suzuki OEM Petrol Spec', 'Manual')
    RETURNING id INTO v_v;

    INSERT INTO public.vehicle_configurations (car_id, generation_id, variant_id, model_year, fuel_type, engine_code, transmission)
    VALUES (r_car.id, v_g, v_v, COALESCE(r_car.year_end, 2025), 'Petrol', 'OEM', 'Manual')
    ON CONFLICT DO NOTHING;
  END LOOP;
END $$;

-- 7. Sample Demo Products (Explicitly marked is_demo = TRUE with genuine structured compatibility)
DO $$
DECLARE
  v_cat_engine UUID;
  v_cat_brake UUID;
  v_cat_body UUID;
  v_cat_trans UUID;
  v_cat_elec UUID;
  v_cat_care UUID;
  v_sub_oilf UUID;
  v_sub_bpads UUID;
  v_sub_head UUID;
  v_sub_clutch UUID;
  v_sub_alt UUID;
  v_sub_oil UUID;
  v_baleno UUID;
  v_baleno_g1 UUID;
  v_baleno_g2 UUID;
  v_swift UUID;
  v_swift_g3 UUID;
  v_wagonr UUID;
  v_brezza UUID;
  v_p1 UUID; v_p2 UUID; v_p3 UUID; v_p4 UUID; v_p5 UUID; v_p6 UUID;
BEGIN
  SELECT id INTO v_cat_engine FROM public.categories WHERE slug = 'engine';
  SELECT id INTO v_cat_brake FROM public.categories WHERE slug = 'suspension-and-braking';
  SELECT id INTO v_cat_body FROM public.categories WHERE slug = 'body';
  SELECT id INTO v_cat_trans FROM public.categories WHERE slug = 'transmission';
  SELECT id INTO v_cat_elec FROM public.categories WHERE slug = 'electrical';
  SELECT id INTO v_cat_care FROM public.categories WHERE slug = 'car-care';

  SELECT id INTO v_sub_oilf FROM public.subcategories WHERE category_id = v_cat_engine AND slug = 'oil-filter';
  SELECT id INTO v_sub_bpads FROM public.subcategories WHERE category_id = v_cat_brake AND slug = 'brake-pads';
  SELECT id INTO v_sub_head FROM public.subcategories WHERE category_id = v_cat_body AND slug = 'headlights';
  SELECT id INTO v_sub_clutch FROM public.subcategories WHERE category_id = v_cat_trans AND slug = 'clutch-assembly';
  SELECT id INTO v_sub_alt FROM public.subcategories WHERE category_id = v_cat_elec AND slug = 'alternator';
  SELECT id INTO v_sub_oil FROM public.subcategories WHERE category_id = v_cat_care AND slug = 'engine-oil';

  SELECT id INTO v_baleno FROM public.cars WHERE slug = 'baleno';
  SELECT id INTO v_baleno_g1 FROM public.car_generations WHERE car_id = v_baleno AND code = 'WB-G1';
  SELECT id INTO v_baleno_g2 FROM public.car_generations WHERE car_id = v_baleno AND code = 'WB-G2';
  SELECT id INTO v_swift FROM public.cars WHERE slug = 'swift';
  SELECT id INTO v_swift_g3 FROM public.car_generations WHERE car_id = v_swift AND code = 'AZH-G3';
  SELECT id INTO v_wagonr FROM public.cars WHERE slug = 'wagon-r';
  SELECT id INTO v_brezza FROM public.cars WHERE slug = 'brezza';

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-16510M68K10') THEN
    INSERT INTO public.products (
      name, slug, description, internal_sku, oem_number, manufacturer_part_number,
      category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
      weight_grams, dimensions_cm, material, warranty_info, return_eligible, product_type,
      specifications, status, is_featured, is_demo, popularity_score
    ) VALUES (
      'Demo Spin-On Engine Oil Filter (K12M / K12N Petrol)',
      'demo-spin-on-engine-oil-filter-k12',
      'Sample catalog item (demo data). Spin-on cartridge oil filter engineered for 1.2L K-Series petrol engines with anti-drainback valve.',
      'APH-DEMO-16510M68K10',
      '16510M68K10',
      'DEMO-OF-K12',
      v_cat_engine, v_sub_oilf, 'Demo OEM Spec', 110, 185, 10, 18,
      240, '8 x 8 x 8.5', 'Pleated Cellulose & Steel Canister', 'Demo sample — verify manufacturer warranty before live listing', TRUE, 'OEM Equivalent',
      '{"Thread Size":"3/4-16 UNF","Bypass Valve":"1.0 bar","Note":"Sample demo record"}'::jsonb,
      'active', TRUE, TRUE, 98
    ) RETURNING id INTO v_p1;

    INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
    VALUES (v_p1, '/images/parts/oil-filter.jpg', 'Spin-on engine oil filter studio photo', TRUE, 1);

    INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level) VALUES (v_p1, 24, 5);

    INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
    VALUES
      (v_p1, v_baleno, v_baleno_g1, 2015, 2022, 'Petrol', '1.2L K12M', TRUE),
      (v_p1, v_baleno, v_baleno_g2, 2022, 2026, 'Petrol', '1.2L K12N', TRUE),
      (v_p1, v_swift, v_swift_g3, 2018, 2024, 'Petrol', '1.2L K12M/K12N', TRUE);
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-BP-BAL') THEN
    INSERT INTO public.products (
      name, slug, description, internal_sku, oem_number, manufacturer_part_number,
      category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
      weight_grams, dimensions_cm, material, warranty_info, return_eligible, product_type,
      specifications, status, is_featured, is_demo, popularity_score
    ) VALUES (
      'Demo Front Disc Brake Pad Set (Baleno)',
      'demo-front-disc-brake-pad-set-baleno',
      'Sample catalog item (demo data). Low-dust ceramic-metallic front brake pad set for Baleno disc brake calipers.',
      'APH-DEMO-BP-BAL',
      '55810M68P00',
      'DEMO-BP-68P',
      v_cat_brake, v_sub_bpads, 'Demo Friction Systems', 850, 1490, 12, 18,
      1150, '14 x 10 x 6', 'Copper-Free Ceramic Friction Compound', 'Demo sample — verify manufacturer warranty before live listing', TRUE, 'OEM Equivalent',
      '{"Axle":"Front","Set Contents":"4 Pads + Clips","Note":"Sample demo record"}'::jsonb,
      'active', TRUE, TRUE, 92
    ) RETURNING id INTO v_p2;

    INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
    VALUES (v_p2, '/images/parts/brake-pads.jpg', 'Front disc brake pads set studio photo', TRUE, 1);

    INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level) VALUES (v_p2, 16, 4);

    INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, is_verified)
    VALUES
      (v_p2, v_baleno, v_baleno_g1, 2015, 2022, 'Petrol', TRUE),
      (v_p2, v_baleno, v_baleno_g2, 2022, 2026, 'Petrol', TRUE);
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-HL-BAL22') THEN
    INSERT INTO public.products (
      name, slug, description, internal_sku, oem_number, manufacturer_part_number,
      category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
      weight_grams, dimensions_cm, material, warranty_info, return_eligible, product_type,
      specifications, status, is_featured, is_demo, popularity_score
    ) VALUES (
      'Demo LED Projector Headlight Assembly (Baleno 2022+)',
      'demo-led-projector-headlight-baleno-2022',
      'Sample catalog item (demo data). Right-hand side projector headlamp assembly with integrated DRL strip for 2nd Gen New Age Baleno.',
      'APH-DEMO-HL-BAL22',
      '35120M55T00',
      'DEMO-HL-55T',
      v_cat_body, v_sub_head, 'Demo Lighting OEM', 4200, 6850, 8, 18,
      2800, '56 x 32 x 28', 'Polycarbonate Lens & ABS Housing', 'Demo sample — verify manufacturer warranty before live listing', TRUE, 'OEM Equivalent',
      '{"Side":"Right (Driver)","Light Source":"LED Projector + DRL","Note":"Sample demo record"}'::jsonb,
      'active', TRUE, TRUE, 84
    ) RETURNING id INTO v_p3;

    INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
    VALUES (v_p3, '/images/parts/headlight-assembly.jpg', 'Projector headlight assembly studio photo', TRUE, 1);

    INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level) VALUES (v_p3, 7, 3);

    INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, is_verified)
    VALUES (v_p3, v_baleno, v_baleno_g2, 2022, 2026, 'Petrol', TRUE);
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-CK-SWF') THEN
    INSERT INTO public.products (
      name, slug, description, internal_sku, oem_number, manufacturer_part_number,
      category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
      weight_grams, dimensions_cm, material, warranty_info, return_eligible, product_type,
      specifications, status, is_featured, is_demo, popularity_score
    ) VALUES (
      'Demo 3-Piece Clutch Assembly Kit (Swift / Baleno 1.2L)',
      'demo-3-piece-clutch-kit-1-2l',
      'Sample catalog item (demo data). Complete clutch disc, diaphragm pressure plate, and release bearing kit.',
      'APH-DEMO-CK-SWF',
      '22100M68K00',
      'DEMO-CK-68K',
      v_cat_trans, v_sub_clutch, 'Demo Drivetrain', 2400, 3690, 10, 18,
      4600, '28 x 28 x 11', 'High-Carbon Steel & Organic Friction', 'Demo sample — verify manufacturer warranty before live listing', TRUE, 'OEM Equivalent',
      '{"Diameter":"190 mm","Spline Count":"18","Note":"Sample demo record"}'::jsonb,
      'active', TRUE, TRUE, 88
    ) RETURNING id INTO v_p4;

    INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
    VALUES (v_p4, '/images/parts/clutch-kit.jpg', 'Complete 3-piece clutch kit studio photo', TRUE, 1);

    INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level) VALUES (v_p4, 9, 3);

    INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, is_verified)
    VALUES
      (v_p4, v_swift, v_swift_g3, 2018, 2024, 'Petrol', TRUE),
      (v_p4, v_baleno, v_baleno_g1, 2015, 2022, 'Petrol', TRUE);
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-ALT-12V') THEN
    INSERT INTO public.products (
      name, slug, description, internal_sku, oem_number, manufacturer_part_number,
      category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
      weight_grams, dimensions_cm, material, warranty_info, return_eligible, product_type,
      specifications, status, is_featured, is_demo, popularity_score
    ) VALUES (
      'Demo 12V 90A Alternator Assembly (K-Series)',
      'demo-12v-90a-alternator-k-series',
      'Sample catalog item (demo data). 12V 90A serpentine-pulley alternator assembly for K12/K15 petrol engines.',
      'APH-DEMO-ALT-12V',
      '31400M68K10',
      'DEMO-ALT-90A',
      v_cat_elec, v_sub_alt, 'Demo Auto Electrics', 5100, 7450, 5, 18,
      4900, '22 x 19 x 19', 'Cast Aluminum & Copper Windings', 'Demo sample — verify manufacturer warranty before live listing', TRUE, 'OEM Equivalent',
      '{"Voltage":"12V","Output":"90A","Pulley":"4-Rib","Note":"Sample demo record"}'::jsonb,
      'active', FALSE, TRUE, 75
    ) RETURNING id INTO v_p5;

    INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
    VALUES (v_p5, '/images/parts/alternator.jpg', '12V alternator assembly studio photo', TRUE, 1);

    INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level) VALUES (v_p5, 4, 5);

    INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, is_verified)
    VALUES
      (v_p5, v_baleno, v_baleno_g2, 2022, 2026, 'Petrol', TRUE),
      (v_p5, v_brezza, NULL, 2020, 2026, 'Petrol', TRUE);
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-OIL-5W30') THEN
    INSERT INTO public.products (
      name, slug, description, internal_sku, oem_number, manufacturer_part_number,
      category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
      weight_grams, dimensions_cm, material, warranty_info, return_eligible, product_type,
      specifications, status, is_featured, is_demo, popularity_score
    ) VALUES (
      'Demo 5W-30 Full Synthetic Engine Oil (4L) + Coolant Pack',
      'demo-5w30-synthetic-oil-coolant-pack',
      'Sample catalog item (demo data). API SP / ILSAC GF-6 5W-30 synthetic oil paired with premixed radiator coolant.',
      'APH-DEMO-OIL-5W30',
      '99000M24120',
      'DEMO-OIL-4L',
      v_cat_care, v_sub_oil, 'Demo Lubes', 1350, 2150, 15, 18,
      4800, '30 x 24 x 14', 'Full Synthetic Base Oil', 'Sealed container return eligible', TRUE, 'Maintenance Fluid',
      '{"Viscosity":"SAE 5W-30","Volume":"4L Oil + 1L Coolant","Note":"Sample demo record"}'::jsonb,
      'active', TRUE, TRUE, 95
    ) RETURNING id INTO v_p6;

    INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
    VALUES (v_p6, '/images/parts/engine-oil-care.jpg', 'Synthetic engine oil and coolant bottles studio photo', TRUE, 1);

    INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level) VALUES (v_p6, 35, 8);

    INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, is_verified)
    VALUES
      (v_p6, v_baleno, NULL, 2015, 2026, 'Petrol', TRUE),
      (v_p6, v_swift, NULL, 2018, 2026, 'Petrol', TRUE),
      (v_p6, v_wagonr, NULL, 2019, 2026, 'Petrol', TRUE);
  END IF;
END $$;

-- Sample active coupon
INSERT INTO public.coupons (code, description, discount_type, discount_value, min_order_value, max_discount, usage_limit, per_customer_limit, is_active)
VALUES ('MARUTI10', '10% off on orders above ₹999 (max ₹500)', 'percentage', 10, 999, 500, 1000, 3, TRUE)
ON CONFLICT (code) DO NOTHING;


-- === BEGIN 004_storage.sql ===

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


-- === BEGIN 005_seed_120_parts.sql ===

-- Auto-generated parity migration for 14 categories, 60 fuel variants, and 74 researched Maruti Suzuki spare parts

INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'Delta 1.2 K12M Petrol', 'Petrol', '1.2L K12M VVT (1197 cc)', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'baleno'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'Delta 1.2 K12M Petrol');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'Zeta 1.3 DDiS 190 Diesel', 'Diesel', '1.3L D13A DDiS (1248 cc)', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'baleno'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'Zeta 1.3 DDiS 190 Diesel');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'Alpha 1.2 K12N DualJet Petrol', 'Petrol', '1.2L K12N DualJet (1197 cc)', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'baleno'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'Alpha 1.2 K12N DualJet Petrol');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'Zeta 1.2 S-CNG', 'CNG', '1.2L K12N S-CNG (1197 cc)', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'baleno'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'Zeta 1.2 S-CNG');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'VXi 1.2 K12M/K12N Petrol', 'Petrol', '1.2L K-Series (1197 cc)', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'swift'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'VXi 1.2 K12M/K12N Petrol');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'VDi / ZDi 1.3 DDiS Diesel', 'Diesel', '1.3L D13A DDiS (1248 cc)', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'swift'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'VDi / ZDi 1.3 DDiS Diesel');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'ZXi 1.2 Z12E Petrol', 'Petrol', '1.2L Z12E 3-Cyl (1197 cc)', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'swift'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'ZXi 1.2 Z12E Petrol');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'VXi 1.2 Z12E S-CNG', 'CNG', '1.2L Z12E S-CNG (1197 cc)', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'swift'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'VXi 1.2 Z12E S-CNG');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'Dzire Petrol', 'Petrol', 'Maruti Suzuki OEM Petrol Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'dzire'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'Dzire Petrol');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'Dzire DDiS Diesel', 'Diesel', 'Maruti Suzuki DDiS Turbo Diesel Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'dzire'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'Dzire DDiS Diesel');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'Dzire S-CNG', 'CNG', 'Maruti Suzuki Factory S-CNG Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'dzire'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'Dzire S-CNG');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'Wagon R Petrol', 'Petrol', 'Maruti Suzuki OEM Petrol Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'wagon-r'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'Wagon R Petrol');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'Wagon R S-CNG', 'CNG', 'Maruti Suzuki Factory S-CNG Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'wagon-r'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'Wagon R S-CNG');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'Brezza Petrol', 'Petrol', 'Maruti Suzuki OEM Petrol Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'brezza'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'Brezza Petrol');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'Brezza DDiS Diesel', 'Diesel', 'Maruti Suzuki DDiS Turbo Diesel Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'brezza'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'Brezza DDiS Diesel');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'Brezza S-CNG', 'CNG', 'Maruti Suzuki Factory S-CNG Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'brezza'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'Brezza S-CNG');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'Alto 800 Petrol', 'Petrol', 'Maruti Suzuki OEM Petrol Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'alto-800'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'Alto 800 Petrol');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'Alto 800 S-CNG', 'CNG', 'Maruti Suzuki Factory S-CNG Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'alto-800'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'Alto 800 S-CNG');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'Alto K10 Petrol', 'Petrol', 'Maruti Suzuki OEM Petrol Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'alto-k10'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'Alto K10 Petrol');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'Alto K10 S-CNG', 'CNG', 'Maruti Suzuki Factory S-CNG Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'alto-k10'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'Alto K10 S-CNG');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'Ertiga Petrol', 'Petrol', 'Maruti Suzuki OEM Petrol Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'ertiga'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'Ertiga Petrol');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'Ertiga DDiS Diesel', 'Diesel', 'Maruti Suzuki DDiS Turbo Diesel Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'ertiga'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'Ertiga DDiS Diesel');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'Ertiga S-CNG', 'CNG', 'Maruti Suzuki Factory S-CNG Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'ertiga'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'Ertiga S-CNG');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'Fronx Petrol', 'Petrol', 'Maruti Suzuki OEM Petrol Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'fronx'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'Fronx Petrol');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'Fronx S-CNG', 'CNG', 'Maruti Suzuki Factory S-CNG Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'fronx'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'Fronx S-CNG');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'Grand Vitara Petrol', 'Petrol', 'Maruti Suzuki OEM Petrol Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'grand-vitara'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'Grand Vitara Petrol');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'Grand Vitara S-CNG', 'CNG', 'Maruti Suzuki Factory S-CNG Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'grand-vitara'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'Grand Vitara S-CNG');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'Grand Vitara Strong Hybrid', 'Strong Hybrid', 'Intelligent Electric Hybrid e-CVT', 'CVT', TRUE
FROM public.cars c
WHERE c.slug = 'grand-vitara'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'Grand Vitara Strong Hybrid');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'S-Presso Petrol', 'Petrol', 'Maruti Suzuki OEM Petrol Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 's-presso'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'S-Presso Petrol');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'S-Presso S-CNG', 'CNG', 'Maruti Suzuki Factory S-CNG Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 's-presso'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'S-Presso S-CNG');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'Celerio Petrol', 'Petrol', 'Maruti Suzuki OEM Petrol Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'celerio'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'Celerio Petrol');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'Celerio S-CNG', 'CNG', 'Maruti Suzuki Factory S-CNG Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'celerio'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'Celerio S-CNG');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'Ignis Petrol', 'Petrol', 'Maruti Suzuki OEM Petrol Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'ignis'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'Ignis Petrol');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'XL6 Petrol', 'Petrol', 'Maruti Suzuki OEM Petrol Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'xl6'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'XL6 Petrol');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'XL6 S-CNG', 'CNG', 'Maruti Suzuki Factory S-CNG Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'xl6'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'XL6 S-CNG');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'Jimny Petrol', 'Petrol', 'Maruti Suzuki OEM Petrol Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'jimny'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'Jimny Petrol');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'Eeco Petrol', 'Petrol', 'Maruti Suzuki OEM Petrol Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'eeco'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'Eeco Petrol');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'Eeco S-CNG', 'CNG', 'Maruti Suzuki Factory S-CNG Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'eeco'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'Eeco S-CNG');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'Invicto Petrol', 'Petrol', 'Maruti Suzuki OEM Petrol Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'invicto'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'Invicto Petrol');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'Invicto Strong Hybrid', 'Strong Hybrid', 'Intelligent Electric Hybrid e-CVT', 'CVT', TRUE
FROM public.cars c
WHERE c.slug = 'invicto'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'Invicto Strong Hybrid');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'Ciaz Petrol', 'Petrol', 'Maruti Suzuki OEM Petrol Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'ciaz'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'Ciaz Petrol');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'Ciaz DDiS Diesel', 'Diesel', 'Maruti Suzuki DDiS Turbo Diesel Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'ciaz'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'Ciaz DDiS Diesel');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'S-Cross Petrol', 'Petrol', 'Maruti Suzuki OEM Petrol Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 's-cross'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'S-Cross Petrol');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'S-Cross DDiS Diesel', 'Diesel', 'Maruti Suzuki DDiS Turbo Diesel Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 's-cross'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'S-Cross DDiS Diesel');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'Ritz Petrol', 'Petrol', 'Maruti Suzuki OEM Petrol Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'ritz'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'Ritz Petrol');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'Ritz DDiS Diesel', 'Diesel', 'Maruti Suzuki DDiS Turbo Diesel Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'ritz'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'Ritz DDiS Diesel');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'A-Star Petrol', 'Petrol', 'Maruti Suzuki OEM Petrol Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'a-star'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'A-Star Petrol');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'Estilo Petrol', 'Petrol', 'Maruti Suzuki OEM Petrol Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'estilo'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'Estilo Petrol');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'Estilo S-CNG', 'CNG', 'Maruti Suzuki Factory S-CNG Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'estilo'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'Estilo S-CNG');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'Omni Petrol', 'Petrol', 'Maruti Suzuki OEM Petrol Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'omni'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'Omni Petrol');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'Omni S-CNG', 'CNG', 'Maruti Suzuki Factory S-CNG Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'omni'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'Omni S-CNG');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'Gypsy Petrol', 'Petrol', 'Maruti Suzuki OEM Petrol Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'gypsy'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'Gypsy Petrol');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), '800 Petrol', 'Petrol', 'Maruti Suzuki OEM Petrol Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = '800'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = '800 Petrol');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'Zen Petrol', 'Petrol', 'Maruti Suzuki OEM Petrol Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'zen'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'Zen Petrol');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'Zen DDiS Diesel', 'Diesel', 'Maruti Suzuki DDiS Turbo Diesel Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'zen'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'Zen DDiS Diesel');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'Esteem Petrol', 'Petrol', 'Maruti Suzuki OEM Petrol Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'esteem'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'Esteem Petrol');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'Esteem DDiS Diesel', 'Diesel', 'Maruti Suzuki DDiS Turbo Diesel Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'esteem'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'Esteem DDiS Diesel');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'SX4 Petrol', 'Petrol', 'Maruti Suzuki OEM Petrol Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'sx4'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'SX4 Petrol');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'SX4 DDiS Diesel', 'Diesel', 'Maruti Suzuki DDiS Turbo Diesel Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'sx4'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'SX4 DDiS Diesel');
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT id FROM public.car_generations WHERE car_id = c.id ORDER BY year_from ASC LIMIT 1), 'Kizashi Petrol', 'Petrol', 'Maruti Suzuki OEM Petrol Spec', 'Manual', TRUE
FROM public.cars c
WHERE c.slug = 'kizashi'
  AND NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = 'Kizashi Petrol');

INSERT INTO public.categories (name, slug, description, image_url, icon_name, display_order, is_active)
VALUES ('AC / Heater', 'ac-heater', 'AC compressors, condensers, evaporators, blowers, heater cores, and cabin filters.', '/images/parts/alternator.jpg', 'Snowflake', 1, TRUE)
ON CONFLICT (slug) DO UPDATE SET name = EXCLUDED.name, description = EXCLUDED.description, display_order = EXCLUDED.display_order;
INSERT INTO public.categories (name, slug, description, image_url, icon_name, display_order, is_active)
VALUES ('Body', 'body', 'Bumpers, headlights, tail lights, mirrors, panels, glass, and exterior doors.', '/images/parts/headlight-assembly.jpg', 'Car', 2, TRUE)
ON CONFLICT (slug) DO UPDATE SET name = EXCLUDED.name, description = EXCLUDED.description, display_order = EXCLUDED.display_order;
INSERT INTO public.categories (name, slug, description, image_url, icon_name, display_order, is_active)
VALUES ('Brakes', 'brakes', 'Disc brake pads, rotors, brake shoes, drums, calipers, boosters, and ABS sensors.', '/images/parts/brake-pads.jpg', 'Disc', 3, TRUE)
ON CONFLICT (slug) DO UPDATE SET name = EXCLUDED.name, description = EXCLUDED.description, display_order = EXCLUDED.display_order;
INSERT INTO public.categories (name, slug, description, image_url, icon_name, display_order, is_active)
VALUES ('Electric Components', 'electric-components', 'Batteries, alternators, starter motors, ignition coils, sensors, switches, and relays.', '/images/parts/alternator.jpg', 'Zap', 4, TRUE)
ON CONFLICT (slug) DO UPDATE SET name = EXCLUDED.name, description = EXCLUDED.description, display_order = EXCLUDED.display_order;
INSERT INTO public.categories (name, slug, description, image_url, icon_name, display_order, is_active)
VALUES ('Engine', 'engine', 'Filters, spark plugs, timing chains/belts, water pumps, radiators, and engine internals.', '/images/parts/oil-filter.jpg', 'Cog', 5, TRUE)
ON CONFLICT (slug) DO UPDATE SET name = EXCLUDED.name, description = EXCLUDED.description, display_order = EXCLUDED.display_order;
INSERT INTO public.categories (name, slug, description, image_url, icon_name, display_order, is_active)
VALUES ('Exhaust System', 'exhaust-system', 'Catalytic converters, mufflers, exhaust pipes, manifolds, gaskets, and EGR valves.', '/images/parts/alternator.jpg', 'Wind', 6, TRUE)
ON CONFLICT (slug) DO UPDATE SET name = EXCLUDED.name, description = EXCLUDED.description, display_order = EXCLUDED.display_order;
INSERT INTO public.categories (name, slug, description, image_url, icon_name, display_order, is_active)
VALUES ('Fuel Supply', 'fuel-supply', 'Fuel pumps, filters, injectors, fuel rails, pressure regulators, and S-CNG hardware.', '/images/parts/oil-filter.jpg', 'Fuel', 7, TRUE)
ON CONFLICT (slug) DO UPDATE SET name = EXCLUDED.name, description = EXCLUDED.description, display_order = EXCLUDED.display_order;
INSERT INTO public.categories (name, slug, description, image_url, icon_name, display_order, is_active)
VALUES ('Interior', 'interior', 'IRVM mirrors, sun visors, gear knobs, 3D mats, door trims, consoles, and seat parts.', '/images/parts/headlight-assembly.jpg', 'Armchair', 8, TRUE)
ON CONFLICT (slug) DO UPDATE SET name = EXCLUDED.name, description = EXCLUDED.description, display_order = EXCLUDED.display_order;
INSERT INTO public.categories (name, slug, description, image_url, icon_name, display_order, is_active)
VALUES ('Steering', 'steering', 'EPS steering racks, columns, tie rods, clock springs, knuckles, and steering wheels.', '/images/parts/strut-absorber.jpg', 'Navigation', 9, TRUE)
ON CONFLICT (slug) DO UPDATE SET name = EXCLUDED.name, description = EXCLUDED.description, display_order = EXCLUDED.display_order;
INSERT INTO public.categories (name, slug, description, image_url, icon_name, display_order, is_active)
VALUES ('Suspensions', 'suspensions', 'MacPherson struts, shock absorbers, control arms, coil springs, links, and bushes.', '/images/parts/strut-absorber.jpg', 'Sliders', 10, TRUE)
ON CONFLICT (slug) DO UPDATE SET name = EXCLUDED.name, description = EXCLUDED.description, display_order = EXCLUDED.display_order;
INSERT INTO public.categories (name, slug, description, image_url, icon_name, display_order, is_active)
VALUES ('Transmission', 'transmission', 'Clutch kits, clutch plates, release bearings, gear cables, mounts, and gearbox oils.', '/images/parts/clutch-kit.jpg', 'GitBranch', 11, TRUE)
ON CONFLICT (slug) DO UPDATE SET name = EXCLUDED.name, description = EXCLUDED.description, display_order = EXCLUDED.display_order;
INSERT INTO public.categories (name, slug, description, image_url, icon_name, display_order, is_active)
VALUES ('Trims', 'trims', 'Body moldings, fender cladding, scuff plates, pillar trims, spoilers, and emblems.', '/images/parts/headlight-assembly.jpg', 'Layers', 12, TRUE)
ON CONFLICT (slug) DO UPDATE SET name = EXCLUDED.name, description = EXCLUDED.description, display_order = EXCLUDED.display_order;
INSERT INTO public.categories (name, slug, description, image_url, icon_name, display_order, is_active)
VALUES ('Wheel Drive', 'wheel-drive', 'Drive shafts, CV joints & boots, wheel hub bearings, differentials, and axle seals.', '/images/parts/clutch-kit.jpg', 'CircleDot', 13, TRUE)
ON CONFLICT (slug) DO UPDATE SET name = EXCLUDED.name, description = EXCLUDED.description, display_order = EXCLUDED.display_order;
INSERT INTO public.categories (name, slug, description, image_url, icon_name, display_order, is_active)
VALUES ('Car Care', 'car-care', 'Engine oils, coolants, wipers, brake cleaners, shampoos, polishes, and accessories.', '/images/parts/engine-oil-care.jpg', 'Sparkles', 14, TRUE)
ON CONFLICT (slug) DO UPDATE SET name = EXCLUDED.name, description = EXCLUDED.description, display_order = EXCLUDED.display_order;

INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'AC Compressor', 'ac-compressor', 1, TRUE FROM public.categories WHERE slug = 'ac-heater'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'AC Condenser', 'ac-condenser', 2, TRUE FROM public.categories WHERE slug = 'ac-heater'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Evaporator Core', 'evaporator-core', 3, TRUE FROM public.categories WHERE slug = 'ac-heater'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Blower Motor', 'blower-motor', 4, TRUE FROM public.categories WHERE slug = 'ac-heater'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Heater Core', 'heater-core', 5, TRUE FROM public.categories WHERE slug = 'ac-heater'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Expansion Valve', 'expansion-valve', 6, TRUE FROM public.categories WHERE slug = 'ac-heater'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Cabin Filter', 'cabin-filter', 7, TRUE FROM public.categories WHERE slug = 'ac-heater'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Blower Resistor', 'blower-resistor', 8, TRUE FROM public.categories WHERE slug = 'ac-heater'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'AC Hoses & Pipes', 'ac-hoses-pipes', 9, TRUE FROM public.categories WHERE slug = 'ac-heater'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'AC Sensors & Switches', 'ac-sensors-switches', 10, TRUE FROM public.categories WHERE slug = 'ac-heater'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Front Bumper', 'front-bumper', 1, TRUE FROM public.categories WHERE slug = 'body'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Rear Bumper', 'rear-bumper', 2, TRUE FROM public.categories WHERE slug = 'body'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Bonnet', 'bonnet', 3, TRUE FROM public.categories WHERE slug = 'body'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Fender', 'fender', 4, TRUE FROM public.categories WHERE slug = 'body'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Doors', 'doors', 5, TRUE FROM public.categories WHERE slug = 'body'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Door Handles', 'door-handles', 6, TRUE FROM public.categories WHERE slug = 'body'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Side Mirrors', 'side-mirrors', 7, TRUE FROM public.categories WHERE slug = 'body'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Headlights', 'headlights', 8, TRUE FROM public.categories WHERE slug = 'body'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Tail Lights', 'tail-lights', 9, TRUE FROM public.categories WHERE slug = 'body'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Grille', 'grille', 10, TRUE FROM public.categories WHERE slug = 'body'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Radiator Support', 'radiator-support', 11, TRUE FROM public.categories WHERE slug = 'body'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Mud Flaps', 'mud-flaps', 12, TRUE FROM public.categories WHERE slug = 'body'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Door Glass', 'door-glass', 13, TRUE FROM public.categories WHERE slug = 'body'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Windshield', 'windshield', 14, TRUE FROM public.categories WHERE slug = 'body'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Boot Components', 'boot-components', 15, TRUE FROM public.categories WHERE slug = 'body'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Body Panels', 'body-panels', 16, TRUE FROM public.categories WHERE slug = 'body'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Brake Pads', 'brake-pads', 1, TRUE FROM public.categories WHERE slug = 'brakes'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Brake Discs', 'brake-discs', 2, TRUE FROM public.categories WHERE slug = 'brakes'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Brake Shoes', 'brake-shoes', 3, TRUE FROM public.categories WHERE slug = 'brakes'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Brake Drums', 'brake-drums', 4, TRUE FROM public.categories WHERE slug = 'brakes'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Brake Calipers', 'brake-calipers', 5, TRUE FROM public.categories WHERE slug = 'brakes'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Master Cylinder', 'master-cylinder', 6, TRUE FROM public.categories WHERE slug = 'brakes'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Wheel Cylinders', 'wheel-cylinders', 7, TRUE FROM public.categories WHERE slug = 'brakes'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Brake Boosters', 'brake-boosters', 8, TRUE FROM public.categories WHERE slug = 'brakes'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Brake Hoses & Lines', 'brake-hoses-lines', 9, TRUE FROM public.categories WHERE slug = 'brakes'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Handbrake Cables', 'handbrake-cables', 10, TRUE FROM public.categories WHERE slug = 'brakes'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'ABS Components', 'abs-components', 11, TRUE FROM public.categories WHERE slug = 'brakes'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Battery', 'battery', 1, TRUE FROM public.categories WHERE slug = 'electric-components'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Alternator', 'alternator', 2, TRUE FROM public.categories WHERE slug = 'electric-components'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Starter Motor', 'starter-motor', 3, TRUE FROM public.categories WHERE slug = 'electric-components'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Wiring Harness', 'wiring-harness', 4, TRUE FROM public.categories WHERE slug = 'electric-components'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Sensors', 'sensors', 5, TRUE FROM public.categories WHERE slug = 'electric-components'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Fuses', 'fuses', 6, TRUE FROM public.categories WHERE slug = 'electric-components'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Relays', 'relays', 7, TRUE FROM public.categories WHERE slug = 'electric-components'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Headlight Bulbs', 'headlight-bulbs', 8, TRUE FROM public.categories WHERE slug = 'electric-components'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Tail Light Bulbs', 'tail-light-bulbs', 9, TRUE FROM public.categories WHERE slug = 'electric-components'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Switches', 'switches', 10, TRUE FROM public.categories WHERE slug = 'electric-components'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Horn', 'horn', 11, TRUE FROM public.categories WHERE slug = 'electric-components'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Ignition Components', 'ignition-components', 12, TRUE FROM public.categories WHERE slug = 'electric-components'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'ECU', 'ecu', 13, TRUE FROM public.categories WHERE slug = 'electric-components'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Power Window Components', 'power-window-components', 14, TRUE FROM public.categories WHERE slug = 'electric-components'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Piston', 'piston', 1, TRUE FROM public.categories WHERE slug = 'engine'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Piston Rings', 'piston-rings', 2, TRUE FROM public.categories WHERE slug = 'engine'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Cylinder Head', 'cylinder-head', 3, TRUE FROM public.categories WHERE slug = 'engine'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Engine Block', 'engine-block', 4, TRUE FROM public.categories WHERE slug = 'engine'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Timing Chain', 'timing-chain', 5, TRUE FROM public.categories WHERE slug = 'engine'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Timing Belt', 'timing-belt', 6, TRUE FROM public.categories WHERE slug = 'engine'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Camshaft', 'camshaft', 7, TRUE FROM public.categories WHERE slug = 'engine'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Crankshaft', 'crankshaft', 8, TRUE FROM public.categories WHERE slug = 'engine'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Oil Pump', 'oil-pump', 9, TRUE FROM public.categories WHERE slug = 'engine'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Water Pump', 'water-pump', 10, TRUE FROM public.categories WHERE slug = 'engine'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Air Filter', 'air-filter', 11, TRUE FROM public.categories WHERE slug = 'engine'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Oil Filter', 'oil-filter', 12, TRUE FROM public.categories WHERE slug = 'engine'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Fuel Filter', 'fuel-filter', 13, TRUE FROM public.categories WHERE slug = 'engine'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Engine Mount', 'engine-mount', 14, TRUE FROM public.categories WHERE slug = 'engine'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Gaskets', 'gaskets', 15, TRUE FROM public.categories WHERE slug = 'engine'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Spark Plugs', 'spark-plugs', 16, TRUE FROM public.categories WHERE slug = 'engine'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Injectors', 'injectors', 17, TRUE FROM public.categories WHERE slug = 'engine'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Throttle Body', 'throttle-body', 18, TRUE FROM public.categories WHERE slug = 'engine'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Radiator', 'radiator', 19, TRUE FROM public.categories WHERE slug = 'engine'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Thermostat', 'thermostat', 20, TRUE FROM public.categories WHERE slug = 'engine'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Catalytic Converter', 'catalytic-converter', 1, TRUE FROM public.categories WHERE slug = 'exhaust-system'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Muffler & Silencer', 'muffler-silencer', 2, TRUE FROM public.categories WHERE slug = 'exhaust-system'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Exhaust Pipes', 'exhaust-pipes', 3, TRUE FROM public.categories WHERE slug = 'exhaust-system'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Exhaust Manifold', 'exhaust-manifold', 4, TRUE FROM public.categories WHERE slug = 'exhaust-system'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Exhaust Gaskets', 'exhaust-gaskets', 5, TRUE FROM public.categories WHERE slug = 'exhaust-system'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'EGR Valve', 'egr-valve', 6, TRUE FROM public.categories WHERE slug = 'exhaust-system'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Exhaust Mounts', 'exhaust-mounts', 7, TRUE FROM public.categories WHERE slug = 'exhaust-system'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Exhaust Sensors', 'exhaust-sensors', 8, TRUE FROM public.categories WHERE slug = 'exhaust-system'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Heat Shields', 'heat-shields', 9, TRUE FROM public.categories WHERE slug = 'exhaust-system'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Fuel Pump', 'fuel-pump', 1, TRUE FROM public.categories WHERE slug = 'fuel-supply'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Fuel Filter', 'fuel-filter', 2, TRUE FROM public.categories WHERE slug = 'fuel-supply'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Fuel Injectors', 'fuel-injectors', 3, TRUE FROM public.categories WHERE slug = 'fuel-supply'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Fuel Pressure Regulator', 'fuel-pressure-regulator', 4, TRUE FROM public.categories WHERE slug = 'fuel-supply'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Fuel Rail', 'fuel-rail', 5, TRUE FROM public.categories WHERE slug = 'fuel-supply'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'EVAP & Canister', 'evap-canister', 6, TRUE FROM public.categories WHERE slug = 'fuel-supply'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Fuel Tank Components', 'fuel-tank-components', 7, TRUE FROM public.categories WHERE slug = 'fuel-supply'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Fuel Lines', 'fuel-lines', 8, TRUE FROM public.categories WHERE slug = 'fuel-supply'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Throttle & Pedal', 'throttle-pedal', 9, TRUE FROM public.categories WHERE slug = 'fuel-supply'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'CNG Components', 'cng-components', 10, TRUE FROM public.categories WHERE slug = 'fuel-supply'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Mirrors & Visors', 'mirrors-visors', 1, TRUE FROM public.categories WHERE slug = 'interior'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Console & Shifter', 'console-shifter', 2, TRUE FROM public.categories WHERE slug = 'interior'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Floor & Carpets', 'floor-carpets', 3, TRUE FROM public.categories WHERE slug = 'interior'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Door Interiors', 'door-interiors', 4, TRUE FROM public.categories WHERE slug = 'interior'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Dashboard Parts', 'dashboard-parts', 5, TRUE FROM public.categories WHERE slug = 'interior'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Boot & Parcel', 'boot-parcel', 6, TRUE FROM public.categories WHERE slug = 'interior'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Cabin Lighting', 'cabin-lighting', 7, TRUE FROM public.categories WHERE slug = 'interior'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Seats & Hardware', 'seats-hardware', 8, TRUE FROM public.categories WHERE slug = 'interior'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Steering Rack', 'steering-rack', 1, TRUE FROM public.categories WHERE slug = 'steering'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Steering Column', 'steering-column', 2, TRUE FROM public.categories WHERE slug = 'steering'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Tie Rods', 'tie-rods', 3, TRUE FROM public.categories WHERE slug = 'steering'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Clock Spring & Switches', 'clock-spring-switches', 4, TRUE FROM public.categories WHERE slug = 'steering'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Steering Boots & Bushes', 'steering-boots-bushes', 5, TRUE FROM public.categories WHERE slug = 'steering'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Steering Knuckle', 'steering-knuckle', 6, TRUE FROM public.categories WHERE slug = 'steering'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Steering Wheel', 'steering-wheel', 7, TRUE FROM public.categories WHERE slug = 'steering'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Struts & Shock Absorbers', 'struts-shock-absorbers', 1, TRUE FROM public.categories WHERE slug = 'suspensions'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Control Arms', 'control-arms', 2, TRUE FROM public.categories WHERE slug = 'suspensions'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Stabilizer Links', 'stabilizer-links', 3, TRUE FROM public.categories WHERE slug = 'suspensions'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Ball Joints', 'ball-joints', 4, TRUE FROM public.categories WHERE slug = 'suspensions'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Strut Mounts & Bearings', 'strut-mounts-bearings', 5, TRUE FROM public.categories WHERE slug = 'suspensions'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Suspension Bushes', 'suspension-bushes', 6, TRUE FROM public.categories WHERE slug = 'suspensions'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Coil Springs', 'coil-springs', 7, TRUE FROM public.categories WHERE slug = 'suspensions'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Subframe & Crossmember', 'subframe-crossmember', 8, TRUE FROM public.categories WHERE slug = 'suspensions'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Clutch Plate', 'clutch-plate', 1, TRUE FROM public.categories WHERE slug = 'transmission'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Clutch Assembly', 'clutch-assembly', 2, TRUE FROM public.categories WHERE slug = 'transmission'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Pressure Plate', 'pressure-plate', 3, TRUE FROM public.categories WHERE slug = 'transmission'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Clutch Bearing', 'clutch-bearing', 4, TRUE FROM public.categories WHERE slug = 'transmission'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Gearbox Components', 'gearbox-components', 5, TRUE FROM public.categories WHERE slug = 'transmission'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Transmission Oil', 'transmission-oil', 6, TRUE FROM public.categories WHERE slug = 'transmission'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Gear Shift Cable', 'gear-shift-cable', 7, TRUE FROM public.categories WHERE slug = 'transmission'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Transmission Mount', 'transmission-mount', 8, TRUE FROM public.categories WHERE slug = 'transmission'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Exterior Moldings', 'exterior-moldings', 1, TRUE FROM public.categories WHERE slug = 'trims'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Cladding & Flares', 'cladding-flares', 2, TRUE FROM public.categories WHERE slug = 'trims'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Scuff & Sill Plates', 'scuff-sill-plates', 3, TRUE FROM public.categories WHERE slug = 'trims'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Pillar & Window Trim', 'pillar-window-trim', 4, TRUE FROM public.categories WHERE slug = 'trims'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Bumper & Grille Trim', 'bumper-grille-trim', 5, TRUE FROM public.categories WHERE slug = 'trims'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Roof & Spoiler Trim', 'roof-spoiler-trim', 6, TRUE FROM public.categories WHERE slug = 'trims'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Emblems & Clips', 'emblems-clips', 7, TRUE FROM public.categories WHERE slug = 'trims'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Interior Trim Bezels', 'interior-trim-bezels', 8, TRUE FROM public.categories WHERE slug = 'trims'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Drive Shafts', 'drive-shafts', 1, TRUE FROM public.categories WHERE slug = 'wheel-drive'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'CV Joints & Boots', 'cv-joints-boots', 2, TRUE FROM public.categories WHERE slug = 'wheel-drive'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Wheel Bearings & Hubs', 'wheel-bearings-hubs', 3, TRUE FROM public.categories WHERE slug = 'wheel-drive'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Differential & Seals', 'differential-seals', 4, TRUE FROM public.categories WHERE slug = 'wheel-drive'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Wheel Hardware', 'wheel-hardware', 5, TRUE FROM public.categories WHERE slug = 'wheel-drive'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Engine Oil', 'engine-oil', 1, TRUE FROM public.categories WHERE slug = 'car-care'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Coolant', 'coolant', 2, TRUE FROM public.categories WHERE slug = 'car-care'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Brake Cleaner', 'brake-cleaner', 3, TRUE FROM public.categories WHERE slug = 'car-care'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Car Shampoo', 'car-shampoo', 4, TRUE FROM public.categories WHERE slug = 'car-care'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Polish', 'polish', 5, TRUE FROM public.categories WHERE slug = 'car-care'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Cleaning Products', 'cleaning-products', 6, TRUE FROM public.categories WHERE slug = 'car-care'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Wiper Blades', 'wiper-blades', 7, TRUE FROM public.categories WHERE slug = 'car-care'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Microfiber Cloth', 'microfiber-cloth', 8, TRUE FROM public.categories WHERE slug = 'car-care'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Car Accessories', 'car-accessories', 9, TRUE FROM public.categories WHERE slug = 'car-care'
ON CONFLICT (category_id, slug) DO NOTHING;
INSERT INTO public.subcategories (category_id, name, slug, display_order, is_active)
SELECT id, 'Maintenance Products', 'maintenance-products', 10, TRUE FROM public.categories WHERE slug = 'car-care'
ON CONFLICT (category_id, slug) DO NOTHING;

DO $$
DECLARE
  v_pid UUID;
  v_cat_id UUID;
  v_sub_id UUID;
  r_car RECORD;
BEGIN

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-ACH-01') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'ac-heater' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'AC Compressor' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Rotary Vane AC Compressor Assembly with Clutch', 'rotary-vane-ac-compressor-assembly-with-clutch-ach-01', 'Factory-charged PAG oil AC compressor engineered for rapid cabin cooling. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-ACH-01', 'DEMO-MGP-ACH01', 'OES-ACH-01',
        v_cat_id, v_sub_id, 'Subros / Sanden', 7443, 11450, 8, 18,
        4850, '24 x 18 x 18', 'Die-Cast Aluminum & Electromagnetic Clutch', '12 Months (Demo Spec)', true, 7,
        'Genuine OEM', '{"Refrigerant":"R134a / R1234yf","Oil":"PAG-46 Pre-Filled","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', true, TRUE, 98
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/ac-compressor.jpg', 'Rotary Vane AC Compressor Assembly with Clutch', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 12, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-ACH-02') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'ac-heater' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'AC Condenser' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Aluminum AC Condenser & Dual Cooling Fan Core', 'aluminum-ac-condenser-dual-cooling-fan-core-ach-02', 'High-efficiency aluminum condenser core with dual electric cooling fans. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-ACH-02', 'DEMO-MGP-ACH02', 'OES-ACH-02',
        v_cat_id, v_sub_id, 'Subros Thermal', 3153, 4850, 10, 18,
        3450, '60 x 38 x 9', 'Brazed Micro-Channel Aluminum & Dual Fans', '12 Months (Demo Spec)', true, 7,
        'Genuine OEM', '{"Core Type":"Parallel Flow","Fans":"Dual Electric","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 97
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/radiator.jpg', 'Aluminum AC Condenser & Dual Cooling Fan Core', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 14, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-ACH-03') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'ac-heater' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Cabin Filter' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Activated Carbon Cabin AC Air Cleaner Housing', 'activated-carbon-cabin-ac-air-cleaner-housing-ach-03', 'Captures PM2.5 dust, pollen, and traffic fumes entering the HVAC blower. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-ACH-03', 'DEMO-MGP-ACH03', 'OES-ACH-03',
        v_cat_id, v_sub_id, 'Mahle / Purolator', 449, 690, 12, 18,
        420, '24 x 20 x 5', 'Electrostatic Media & ABS Housing', '6 Months (Demo Spec)', true, 7,
        'OEM Equivalent', '{"Filtration":"PM2.5 > 95%","Interval":"10,000 km","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 96
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/air-filter.jpg', 'Activated Carbon Cabin AC Air Cleaner Housing', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 34, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-ACH-04') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'ac-heater' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Blower Resistor' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Dashboard HVAC Rotary Blower & Temp Control Console', 'dashboard-hvac-rotary-blower-temp-control-console-ach-04', 'Factory-fit climate dial panel controlling cabin fan speed and hot/cold airflow blend. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-ACH-04', 'DEMO-MGP-ACH04', 'OES-ACH-04',
        v_cat_id, v_sub_id, 'UNO Minda / Denso', 1099, 1690, 10, 18,
        390, '24 x 14 x 8', 'ABS Trim Bezel & Dual Rotary Dials', '12 Months (Demo Spec)', true, 7,
        'OEM Equivalent', '{"Dials":"Dual Temperature & Fan Control","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 95
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/gearbox.jpg', 'Dashboard HVAC Rotary Blower & Temp Control Console', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 18, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-ACH-05') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'ac-heater' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Heater Core' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Long-Life Radiator & HVAC Heater Coolant Pack (1L + 4L)', 'long-life-radiator-hvac-heater-coolant-pack-1l-4l-ach-05', 'Silicate-free radiator and cabin heater matrix coolant preventing internal corrosion. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-ACH-05', 'DEMO-MGP-ACH05', 'OES-ACH-05',
        v_cat_id, v_sub_id, 'Ecstar / Golden Cruiser', 774, 1190, 10, 18,
        4400, '28 x 22 x 12', 'OAT Ethylene Glycol Coolant', 'Sealed Pack (Demo Spec)', true, 7,
        'Maintenance Fluid', '{"Boiling":"128 °C","Type":"OAT Pre-Mix","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 94
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/engine-oil-care.jpg', 'Long-Life Radiator & HVAC Heater Coolant Pack (1L + 4L)', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 28, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-BDY-01') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'body' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Headlights' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Halogen / LED Projector Headlight Assembly (RH)', 'halogen-led-projector-headlight-assembly-rh-bdy-01', 'Right-hand projector headlamp unit with integrated DRL guide and dust-sealed rear cap. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-BDY-01', 'DEMO-MGP-BDY01', 'OES-BDY-01',
        v_cat_id, v_sub_id, 'Lumax Industries', 4193, 6450, 8, 18,
        2800, '56 x 32 x 28', 'UV-Coated Polycarbonate Lens & ABS Housing', '12 Months (Demo Spec)', true, 7,
        'Genuine OEM', '{"Side":"Right (Driver)","Beam Pattern":"RHD India Spec","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 93
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/headlight-assembly.jpg', 'Halogen / LED Projector Headlight Assembly (RH)', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 11, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, (SELECT g.id FROM public.car_generations g WHERE g.car_id = cr.id AND g.name = '1st Gen (2015–2022)' LIMIT 1), 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-BDY-02') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'body' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Tail Lights' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Clear-Lens Rear LED Tail Light Assembly (RH)', 'clear-lens-rear-led-tail-light-assembly-rh-bdy-02', 'Weather-sealed LED tail lamp delivering crisp brake, reverse, and turn illumination. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-BDY-02', 'DEMO-MGP-BDY02', 'OES-BDY-02',
        v_cat_id, v_sub_id, 'UNO Minda', 1814, 2790, 10, 18,
        1250, '38 x 24 x 18', 'PMMA Acrylic Lens & ABS Base', '12 Months (Demo Spec)', true, 7,
        'OEM Equivalent', '{"Side":"Right-Hand","Rating":"IP65 Sealed","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 92
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/tail-light.jpg', 'Clear-Lens Rear LED Tail Light Assembly (RH)', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 16, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-BDY-03') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'body' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Side Mirrors' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Power-Folding Exterior Side Wing Mirror (ORVM)', 'power-folding-exterior-side-wing-mirror-orvm-bdy-03', 'Motorized exterior mirror assembly with LED turn indicator strip and convex glass. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-BDY-03', 'DEMO-MGP-BDY03', 'OES-BDY-03',
        v_cat_id, v_sub_id, 'Ficosa / UNO Minda', 1879, 2890, 12, 18,
        1350, '30 x 20 x 16', 'ABS Housing & Convex Anti-Glare Glass', '12 Months (Demo Spec)', true, 7,
        'OEM Equivalent', '{"Glass":"Convex Wide-Angle","Feature":"LED Indicator","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 91
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/side-mirror.jpg', 'Power-Folding Exterior Side Wing Mirror (ORVM)', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 15, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-BDY-04') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'body' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Front Bumper' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Primed Polypropylene Front Bumper Fascia Cover', 'primed-polypropylene-front-bumper-fascia-cover-bdy-04', 'Grey-primed front bumper cover featuring factory grille mountings and fog-lamp cutouts. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-BDY-04', 'DEMO-MGP-BDY04', 'OES-BDY-04',
        v_cat_id, v_sub_id, 'Motherson / OEM', 2243, 3450, 10, 18,
        4800, '165 x 55 x 48', 'Injection-Molded PP-EPDM Polymer', '6 Months (Demo Spec)', true, 7,
        'OEM Equivalent', '{"Finish":"Primer Ready","Mount":"Direct Bolt-On","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 90
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/front-bumper.jpg', 'Primed Polypropylene Front Bumper Fascia Cover', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 14, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-BDY-05') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'body' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Fender' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Front Fender Flare & Wheel Arch Cladding Kit', 'front-fender-flare-wheel-arch-cladding-kit-bdy-05', 'Contoured wheel-arch flare and lower side cladding protecting body edges from stone chips. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-BDY-05', 'DEMO-MGP-BDY05', 'OES-BDY-05',
        v_cat_id, v_sub_id, 'JBM Auto / MGA', 1593, 2450, 8, 18,
        1950, '85 x 38 x 14', 'UV-Stabilized Polymer & Fender Trim', '6 Months (Demo Spec)', true, 7,
        'OEM Equivalent', '{"Fitment":"Wheel Arch & Lower Sill","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 89
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/alloy-wheel.jpg', 'Front Fender Flare & Wheel Arch Cladding Kit', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 12, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-BRK-01') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'brakes' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Brake Pads' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Copper-Free Ceramic Front Disc Brake Pad Set', 'copper-free-ceramic-front-disc-brake-pad-set-brk-01', 'Chamfered and slotted low-dust front brake pads with anti-squeal shims. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-BRK-01', 'DEMO-MGP-BRK01', 'OES-BRK-01',
        v_cat_id, v_sub_id, 'TVS Girling / Rane', 969, 1490, 12, 18,
        1150, '14 x 10 x 6', 'Copper-Free Ceramic Friction Compound', '6 Months (Demo Spec)', true, 7,
        'OEM Equivalent', '{"Axle":"Front","Contents":"4 Pads Set","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', true, TRUE, 88
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/brake-pads.jpg', 'Copper-Free Ceramic Front Disc Brake Pad Set', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 26, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-BRK-02') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'brakes' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Brake Discs' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Ventilated Cast-Iron Front Brake Disc Rotor', 'ventilated-cast-iron-front-brake-disc-rotor-brk-02', 'Mill-balanced ventilated front brake rotor with anti-corrosion hub finish. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-BRK-02', 'DEMO-MGP-BRK02', 'OES-BRK-02',
        v_cat_id, v_sub_id, 'TVS Girling / Bosch', 1203, 1850, 10, 18,
        4200, '27 x 27 x 5', 'GG20 High-Carbon Cast Iron', '12 Months (Demo Spec)', true, 7,
        'OEM Equivalent', '{"Type":"Vented Rotor","PCD":"4 x 100 mm","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 87
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/brake-disc.jpg', 'Ventilated Cast-Iron Front Brake Disc Rotor', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 20, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-BRK-03') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'brakes' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Brake Calipers' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Front Floating Disc Brake Caliper & Hub Assembly', 'front-floating-disc-brake-caliper-hub-assembly-brk-03', 'Single-piston floating front brake caliper assembly with slider pins and EPDM boots. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-BRK-03', 'DEMO-MGP-BRK03', 'OES-BRK-03',
        v_cat_id, v_sub_id, 'Brakes India / TVS Girling', 2373, 3650, 8, 18,
        3100, '20 x 16 x 12', 'SG Cast Iron & Hard-Chrome Piston', '12 Months (Demo Spec)', true, 7,
        'OEM Equivalent', '{"Piston":"51 mm","Side":"Front Assembly","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 86
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/brake-caliper.jpg', 'Front Floating Disc Brake Caliper & Hub Assembly', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 9, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-BRK-04') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'brakes' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Brake Shoes' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Rear Drum Brake Shoe & Wheel Cylinder Assembly', 'rear-drum-brake-shoe-wheel-cylinder-assembly-brk-04', 'Complete rear drum shoe, return spring, and hydraulic wheel cylinder mechanism. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-BRK-04', 'DEMO-MGP-BRK04', 'OES-BRK-04',
        v_cat_id, v_sub_id, 'TVS Girling', 1034, 1590, 10, 18,
        1750, '24 x 24 x 8', 'Cast Iron Drum Plate & Organic Shoes', '12 Months (Demo Spec)', true, 7,
        'Genuine OEM', '{"Axle":"Rear","Type":"Drum Assembly","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 85
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/brake-drum.jpg', 'Rear Drum Brake Shoe & Wheel Cylinder Assembly', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 24, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-BRK-05') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'brakes' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Brake Boosters' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Vacuum Tandem Brake Booster Servo Unit', 'vacuum-tandem-brake-booster-servo-unit-brk-05', 'Vacuum brake servo unit multiplying pedal force for effortless stopping power. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-BRK-05', 'DEMO-MGP-BRK05', 'OES-BRK-05',
        v_cat_id, v_sub_id, 'Bosch / Brakes India', 3153, 4850, 8, 18,
        3200, '26 x 26 x 15', 'Powder-Coated Steel Shell & Diaphragm', '12 Months (Demo Spec)', true, 7,
        'OEM Equivalent', '{"Diameter":"9 Inch Vacuum Servo","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 84
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/brake-booster.jpg', 'Vacuum Tandem Brake Booster Servo Unit', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 8, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-ELC-01') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'electric-components' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Alternator' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        '12V 90A High-Output Alternator Assembly', '12v-90a-high-output-alternator-assembly-elc-01', 'Built-in IC voltage regulator alternator engineered for steady battery charging. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-ELC-01', 'DEMO-MGP-ELC01', 'OES-ELC-01',
        v_cat_id, v_sub_id, 'Denso / Bosch', 4843, 7450, 8, 18,
        4900, '22 x 19 x 19', 'Die-Cast Aluminum & Copper Windings', '12 Months (Demo Spec)', true, 7,
        'OEM Equivalent', '{"Voltage":"12V DC","Output":"90 Amps","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', true, TRUE, 83
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/alternator.jpg', '12V 90A High-Output Alternator Assembly', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 11, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-ELC-02') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'electric-components' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Starter Motor' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        '12V Planetary Gear Reduction Starter Motor', '12v-planetary-gear-reduction-starter-motor-elc-02', 'High-torque planetary gear reduction starter motor for reliable cold cranking. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-ELC-02', 'DEMO-MGP-ELC02', 'OES-ELC-02',
        v_cat_id, v_sub_id, 'Valeo / Denso', 3348, 5150, 10, 18,
        3400, '23 x 14 x 12', 'Steel Solenoid & Copper Armature', '12 Months (Demo Spec)', true, 7,
        'OEM Equivalent', '{"Power":"1.0 kW","Rotation":"Clockwise","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 82
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/starter-motor.jpg', '12V Planetary Gear Reduction Starter Motor', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 10, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-ELC-03') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'electric-components' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Battery' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        '12V Maintenance-Free Car Battery & Terminal Harness', '12v-maintenance-free-car-battery-terminal-harness-elc-03', 'Zero-maintenance 12V battery with positive/negative harness clamp terminals. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-ELC-03', 'DEMO-MGP-ELC03', 'OES-ELC-03',
        v_cat_id, v_sub_id, 'Amaron / Exide OEM', 2763, 4250, 10, 18,
        10800, '20 x 13 x 22', 'Calcium-Silver Grid Polypropylene Case', '36 Months Pro-Rata (Demo Spec)', true, 7,
        'Genuine OEM', '{"Capacity":"38Ah / 45Ah","Polarity":"Left Positive","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 81
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/car-battery.jpg', '12V Maintenance-Free Car Battery & Terminal Harness', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 18, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-ELC-04') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'electric-components' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Switches' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Steering Stalk Light & Audio Control Switch Console', 'steering-stalk-light-audio-control-switch-console-elc-04', 'Steering-mounted Bluetooth, volume, and headlamp combination switch controls. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-ELC-04', 'DEMO-MGP-ELC04', 'OES-ELC-04',
        v_cat_id, v_sub_id, 'UNO Minda', 1073, 1650, 10, 18,
        320, '24 x 14 x 9', 'Matte ABS & Tactile Microswitches', '12 Months (Demo Spec)', true, 7,
        'OEM Equivalent', '{"Spec":"RHD OEM Harness Plug","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 80
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/suzuki-interior.jpg', 'Steering Stalk Light & Audio Control Switch Console', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 18, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-ELC-05') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'electric-components' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Headlight Bulbs' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'LED Projector Headlight Electrical & DRL Optics Unit', 'led-projector-headlight-electrical-drl-optics-unit-elc-05', 'Integrated 12V LED projector optics module and daytime running lamp driver. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-ELC-05', 'DEMO-MGP-ELC05', 'OES-ELC-05',
        v_cat_id, v_sub_id, 'Lumax / Osram Spec', 3218, 4950, 10, 18,
        2100, '48 x 28 x 24', 'Integrated LED Driver & Polycarbonate', '12 Months (Demo Spec)', true, 7,
        'Genuine OEM', '{"Wattage":"12V LED Driver","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 79
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/headlight-assembly.jpg', 'LED Projector Headlight Electrical & DRL Optics Unit', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 12, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-DSL-ELC-01') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'electric-components' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Ignition Components' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        '12V Ceramic Fast-Heat Diesel Glow Plug Set (DDiS)', '12v-ceramic-fast-heat-diesel-glow-plug-set-ddis-dsl-elc-01', 'Rapid pre-heating diesel glow plugs engineered for crisp cold starts on DDiS engines. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-DSL-ELC-01', 'DEMO-MGP-DSLELC-01', 'OES-DSL-ELC-01',
        v_cat_id, v_sub_id, 'Bosch / NGK Diesel', 1424, 2190, 10, 18,
        220, '14 x 10 x 4', 'Inconel & Silicon Nitride Ceramic', '12 Months (Demo Spec)', true, 7,
        'Genuine OEM', '{"Voltage":"11V / 4.4V DDiS","Fuel":"Diesel","Fuel Compatibility":"Diesel Only","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 78
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/spark-plug.jpg', '12V Ceramic Fast-Heat Diesel Glow Plug Set (DDiS)', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 18, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, 'Diesel', NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, 'Diesel', NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, 'Diesel', NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, 'Diesel', NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, 'Diesel', NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, 'Diesel', NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, 'Diesel', NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, 'Diesel', NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, 'Diesel', NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, 'Diesel', NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, 'Diesel', NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-ENG-01') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'engine' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Oil Filter' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Spin-On Engine Oil Filter Cartridge', 'spin-on-engine-oil-filter-cartridge-eng-01', 'High-efficiency spin-on oil filter equipped with silicone anti-drainback valve. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-ENG-01', 'DEMO-MGP-ENG01', 'OES-ENG-01',
        v_cat_id, v_sub_id, 'Mahle Original', 127, 195, 10, 18,
        240, '8 x 8 x 8.5', 'Pleated Cellulose-Synthetic Media', '6 Months (Demo Spec)', true, 7,
        'OEM Equivalent', '{"Thread":"3/4-16 UNF","Bypass Valve":"1.0 bar","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 77
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/oil-filter.jpg', 'Spin-On Engine Oil Filter Cartridge', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 34, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-ENG-02') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'engine' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Air Filter' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Engine Intake Air Filter Housing & Element', 'engine-intake-air-filter-housing-element-eng-02', 'High-flow engine intake air filter protecting pistons and throttle body from dust. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-ENG-02', 'DEMO-MGP-ENG02', 'OES-ENG-02',
        v_cat_id, v_sub_id, 'Purolator / Mahle', 442, 680, 12, 18,
        540, '26 x 22 x 6', 'Resin-Impregnated Media & ABS Duct', '6 Months (Demo Spec)', true, 7,
        'OEM Equivalent', '{"Interval":"10,000 km","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 76
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/air-filter.jpg', 'Engine Intake Air Filter Housing & Element', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 28, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-ENG-03') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'engine' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Spark Plugs' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Iridium-Tip Ignition Spark Plug (Petrol)', 'iridium-tip-ignition-spark-plug-petrol-eng-03', 'Laser-iridium spark plug set calibrated to Suzuki petrol thermal heat ranges. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-ENG-03', 'DEMO-MGP-ENG03', 'OES-ENG-03',
        v_cat_id, v_sub_id, 'NGK Spark Plugs', 962, 1480, 10, 18,
        190, '11 x 9 x 3', 'Iridium Center Electrode & Ceramic', '12 Months (Demo Spec)', true, 7,
        'Genuine OEM', '{"Gap":"0.9 mm","Fuel":"Petrol","Fuel Compatibility":"Petrol Only","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', true, TRUE, 75
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/spark-plug.jpg', 'Iridium-Tip Ignition Spark Plug (Petrol)', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 22, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, 'Petrol', NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, 'Petrol', NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, 'Petrol', NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, 'Petrol', NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, 'Petrol', NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, 'Petrol', NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, 'Petrol', NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, 'Petrol', NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, 'Petrol', NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, 'Petrol', NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, 'Petrol', NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, 'Petrol', NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, 'Petrol', NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, 'Petrol', NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, 'Petrol', NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, 'Petrol', NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, 'Petrol', NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, 'Petrol', NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, 'Petrol', NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, 'Petrol', NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, 'Petrol', NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, 'Petrol', NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, 'Petrol', NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, 'Petrol', NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, 'Petrol', NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, 'Petrol', NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, 'Petrol', NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, 'Petrol', NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, 'Petrol', NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-ENG-04') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'engine' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Timing Belt' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'HNBR Reinforced Timing Belt & Steel Tensioner Kit', 'hnbr-reinforced-timing-belt-steel-tensioner-kit-eng-04', 'Complete timing drive belt paired with tensioner, idler pulley, and mounting bolts. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-ENG-04', 'DEMO-MGP-ENG04', 'OES-ENG-04',
        v_cat_id, v_sub_id, 'Gates PowerGrip', 1229, 1890, 12, 18,
        680, '24 x 18 x 6', 'HNBR Elastomer & NSK Tensioner Pulley', '12 Months (Demo Spec)', true, 7,
        'OEM Equivalent', '{"Contents":"Belt + Tensioner + Idler + Bolts","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 74
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/timing-belt.jpg', 'HNBR Reinforced Timing Belt & Steel Tensioner Kit', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 16, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-ENG-05') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'engine' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Piston' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Hypereutectic Aluminum Piston & Connecting Rod Assembly', 'hypereutectic-aluminum-piston-connecting-rod-assembly-eng-05', 'Precision-weighted aluminum piston with compression rings and forged connecting rod. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-ENG-05', 'DEMO-MGP-ENG05', 'OES-ENG-05',
        v_cat_id, v_sub_id, 'Mahle', 2730, 4200, 10, 18,
        1450, '24 x 14 x 10', 'Silicon-Aluminum Piston & Forged Steel Rod', '12 Months (Demo Spec)', true, 7,
        'OEM Equivalent', '{"Size":"Standard Bore","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 73
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/piston.jpg', 'Hypereutectic Aluminum Piston & Connecting Rod Assembly', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 10, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-DSL-ENG-02') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'engine' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Cylinder Head' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Variable Geometry Diesel Turbocharger Core (DDiS)', 'variable-geometry-diesel-turbocharger-core-ddis-dsl-eng-02', 'Balanced turbocharger assembly delivering crisp low-end torque for 1.3L & 1.5L DDiS diesels. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-DSL-ENG-02', 'DEMO-MGP-DSLENG-02', 'OES-DSL-ENG-02',
        v_cat_id, v_sub_id, 'Garrett / BorgWarner Spec', 13975, 21500, 5, 18,
        4900, '26 x 24 x 22', 'Inconel Turbine & Aluminum Compressor', '12 Months (Demo Spec)', true, 7,
        'Genuine OEM', '{"Boost":"1.4 bar Max","Fuel":"Diesel","Fuel Compatibility":"Diesel Only","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 72
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/turbocharger.jpg', 'Variable Geometry Diesel Turbocharger Core (DDiS)', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 6, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, 'Diesel', NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, 'Diesel', NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, 'Diesel', NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, 'Diesel', NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, 'Diesel', NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, 'Diesel', NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, 'Diesel', NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, 'Diesel', NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, 'Diesel', NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, 'Diesel', NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, 'Diesel', NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-EXH-01') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'exhaust-system' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Catalytic Converter' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Three-Way Exhaust Catalytic Converter Assembly', 'three-way-exhaust-catalytic-converter-assembly-exh-01', 'Precious-metal washcoat ceramic monolith reducing CO, HC, and NOx tailpipe emissions. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-EXH-01', 'DEMO-MGP-EXH01', 'OES-EXH-01',
        v_cat_id, v_sub_id, 'Tenneco / Faurecia', 10725, 16500, 5, 18,
        5200, '42 x 28 x 22', '409 Stainless Steel & Cordierite Substrate', '12 Months (Demo Spec)', true, 7,
        'Genuine OEM', '{"Compliance":"BS4 / BS6 Spec","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', true, TRUE, 71
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/catalytic-converter.jpg', 'Three-Way Exhaust Catalytic Converter Assembly', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 6, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-EXH-02') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'exhaust-system' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Muffler & Silencer' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Rear Stainless Exhaust Muffler Silencer with Chrome Tip', 'rear-stainless-exhaust-muffler-silencer-with-chrome-tip-exh-02', 'Brushed stainless exhaust silencer with mirror-chrome tip reducing exhaust boom. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-EXH-02', 'DEMO-MGP-EXH02', 'OES-EXH-02',
        v_cat_id, v_sub_id, 'Tenneco / Mark Exhaust', 2243, 3450, 10, 18,
        5200, '68 x 22 x 18', 'TIG-Welded Stainless Steel', '12 Months (Demo Spec)', true, 7,
        'OEM Equivalent', '{"Finish":"TIG Stainless + Chrome Tip","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 70
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/muffler.jpg', 'Rear Stainless Exhaust Muffler Silencer with Chrome Tip', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 14, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-EXH-03') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'exhaust-system' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Exhaust Gaskets' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Multi-Layer Cylinder & Exhaust Port Gasket', 'multi-layer-cylinder-exhaust-port-gasket-exh-03', 'High-temperature MLS port sealing gasket preventing exhaust leaks and ticking noises. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-EXH-03', 'DEMO-MGP-EXH03', 'OES-EXH-03',
        v_cat_id, v_sub_id, 'Elring / Talbros', 377, 580, 10, 18,
        190, '38 x 14 x 1', 'Copper-Coated Multi-Layer Steel', '6 Months (Demo Spec)', true, 7,
        'OEM Equivalent', '{"Temp":"Up to 850 °C","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 69
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/gasket.jpg', 'Multi-Layer Cylinder & Exhaust Port Gasket', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 32, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-EXH-04') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'exhaust-system' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'EGR Valve' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Aluminum Exhaust EGR Coolant Cooler & Fan Core', 'aluminum-exhaust-egr-coolant-cooler-fan-core-exh-04', 'Cools recirculated exhaust gases using engine coolant to lower NOx emissions. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-EXH-04', 'DEMO-MGP-EXH04', 'OES-EXH-04',
        v_cat_id, v_sub_id, 'Subros / Wahler Spec', 3153, 4850, 8, 18,
        2400, '48 x 32 x 9', 'Brazed Aluminum Thermal Core', '12 Months (Demo Spec)', true, 7,
        'OEM Equivalent', '{"Fitting":"OEM Flange Mount","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 98
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/radiator.jpg', 'Aluminum Exhaust EGR Coolant Cooler & Fan Core', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 9, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-EXH-05') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'exhaust-system' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Exhaust Manifold' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Exhaust Manifold Clamp & Bearing Cap Hardware', 'exhaust-manifold-clamp-bearing-cap-hardware-exh-05', 'Machined heavy-duty manifold retaining brackets ensuring distortion-free thermal clamping. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-EXH-05', 'DEMO-MGP-EXH05', 'OES-EXH-05',
        v_cat_id, v_sub_id, 'OEM Exhaust Spec', 514, 790, 10, 18,
        640, '24 x 10 x 6', 'Machined Cast Iron Clamps', '12 Months (Demo Spec)', true, 7,
        'OEM Equivalent', '{"Pieces":"4-Piece Clamp Set","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 97
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/camshaft.jpg', 'Exhaust Manifold Clamp & Bearing Cap Hardware', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 22, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-FUL-01') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'fuel-supply' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Fuel Injectors' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'High-Pressure Solenoid / CRDi Fuel Injector', 'high-pressure-solenoid-crdi-fuel-injector-ful-01', 'Calibrated flow-matched fuel injector delivering fine fuel atomization across RPMs. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-FUL-01', 'DEMO-MGP-FUL01', 'OES-FUL-01',
        v_cat_id, v_sub_id, 'Bosch / Denso', 2503, 3850, 8, 18,
        320, '18 x 6 x 5', 'Hardened Steel Nozzle & Solenoid Top', '12 Months (Demo Spec)', true, 7,
        'Genuine OEM', '{"Calibration":"Flow Matched","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', true, TRUE, 96
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/fuel-injector.jpg', 'High-Pressure Solenoid / CRDi Fuel Injector', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 16, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-FUL-02') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'fuel-supply' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Fuel Filter' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Spin-On Inline Fuel Filter Cartridge', 'spin-on-inline-fuel-filter-cartridge-ful-02', 'Traps rust, water, and sediment down to 5 microns to protect high-pressure injectors. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-FUL-02', 'DEMO-MGP-FUL02', 'OES-FUL-02',
        v_cat_id, v_sub_id, 'Bosch / Mahle', 299, 460, 8, 18,
        260, '13 x 8 x 8', 'Micro-Glass Media & Steel Canister', '6 Months (Demo Spec)', true, 7,
        'OEM Equivalent', '{"Rating":"5 Micron","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 95
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/oil-filter.jpg', 'Spin-On Inline Fuel Filter Cartridge', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 32, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-FUL-03') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'fuel-supply' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'EVAP & Canister' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Fuel System Air-Fuel Intake Cleaner Housing', 'fuel-system-air-fuel-intake-cleaner-housing-ful-03', 'Maintains clean volumetric air metering matched to electronic fuel injection. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-FUL-03', 'DEMO-MGP-FUL03', 'OES-FUL-03',
        v_cat_id, v_sub_id, 'Motherson / Denso', 969, 1490, 10, 18,
        580, '26 x 22 x 5', 'Molded Polymer Housing', '12 Months (Demo Spec)', true, 7,
        'OEM Equivalent', '{"Flow":"OEM Spec Mass Flow","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 94
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/air-filter.jpg', 'Fuel System Air-Fuel Intake Cleaner Housing', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 18, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-FUL-04') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'fuel-supply' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Fuel Pump' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Fuel Pump Timing Belt & Steel Pulley Drive Kit', 'fuel-pump-timing-belt-steel-pulley-drive-kit-ful-04', 'Synchronized toothed drive belt and pulley hardware for cam/fuel pump drive. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-FUL-04', 'DEMO-MGP-FUL04', 'OES-FUL-04',
        v_cat_id, v_sub_id, 'Gates / Bosch Spec', 1268, 1950, 10, 18,
        620, '22 x 16 x 6', 'HNBR Belt & Machined Tensioner', '12 Months (Demo Spec)', true, 7,
        'OEM Equivalent', '{"Material":"Oil-Resistant HNBR","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 93
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/timing-belt.jpg', 'Fuel Pump Timing Belt & Steel Pulley Drive Kit', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 15, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-FUL-05') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'fuel-supply' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Fuel Rail' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Fuel Injection Intake & Manifold Gasket Kit', 'fuel-injection-intake-manifold-gasket-kit-ful-05', 'Precision 4-port sealing gasket preventing vacuum leaks around fuel injector runners. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-FUL-05', 'DEMO-MGP-FUL05', 'OES-FUL-05',
        v_cat_id, v_sub_id, 'Elring / Talbros', 449, 690, 10, 18,
        210, '36 x 14 x 1', 'Copper & MLS Reinforced Gasket', '6 Months (Demo Spec)', true, 7,
        'OEM Equivalent', '{"Ports":"4-Cylinder Inline","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 92
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/gasket.jpg', 'Fuel Injection Intake & Manifold Gasket Kit', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 26, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-INT-01') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'interior' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Console & Shifter' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        '5-Speed Leatherette Gear Shift Knob & HVAC Console Trim', '5-speed-leatherette-gear-shift-knob-hvac-console-trim-int-01', 'Complete 5-speed + reverse shift knob flanked by factory climate control dial trim. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-INT-01', 'DEMO-MGP-INT01', 'OES-INT-01',
        v_cat_id, v_sub_id, 'MGA / OEM Spec', 839, 1290, 12, 18,
        360, '22 x 16 x 12', 'PU Leatherette & Satin Bezel', '12 Months (Demo Spec)', true, 7,
        'OEM Equivalent', '{"Speeds":"5-Speed + Reverse","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', true, TRUE, 91
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/gearbox.jpg', '5-Speed Leatherette Gear Shift Knob & HVAC Console Trim', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 24, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-INT-02') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'interior' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Dashboard Parts' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Suzuki Flat-Bottom Multi-Function Steering Wheel & Airbag Pad', 'suzuki-flat-bottom-multi-function-steering-wheel-airbag-pad-int-02', 'Genuine 3-spoke flat-bottom steering wheel featuring integrated audio and MID buttons. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-INT-02', 'DEMO-MGP-INT02', 'OES-INT-02',
        v_cat_id, v_sub_id, 'Toyoda Gosei / MGA', 3543, 5450, 8, 18,
        1650, '38 x 38 x 14', 'Sculpted PU Leatherette & Satin Chrome Trim', '12 Months (Demo Spec)', true, 7,
        'Genuine OEM', '{"Diameter":"370 mm","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 90
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/steering-wheel.jpg', 'Suzuki Flat-Bottom Multi-Function Steering Wheel & Airbag Pad', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 9, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-INT-03') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'interior' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Dashboard Parts' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Suzuki Keyless Dashboard & Audio Control Interior Pod', 'suzuki-keyless-dashboard-audio-control-interior-pod-int-03', 'Cabin steering hub with Bluetooth call controls, cruise/audio pod, and side AC vent. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-INT-03', 'DEMO-MGP-INT03', 'OES-INT-03',
        v_cat_id, v_sub_id, 'Motherson / UNO Minda', 2113, 3250, 10, 18,
        1420, '38 x 32 x 16', 'Matte ABS & Tactile Switches', '12 Months (Demo Spec)', true, 7,
        'OEM Equivalent', '{"Controls":"Audio + Phone + AC Vent","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 89
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/suzuki-interior.jpg', 'Suzuki Keyless Dashboard & Audio Control Interior Pod', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 12, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-INT-04') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'interior' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Mirrors & Visors' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Interior Door Side Mirror Housing & Glass Reflector', 'interior-door-side-mirror-housing-glass-reflector-int-04', 'Anti-glare wide-angle mirror glass and motorized interior adjustment housing. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-INT-04', 'DEMO-MGP-INT04', 'OES-INT-04',
        v_cat_id, v_sub_id, 'Ficosa / Motherson', 943, 1450, 10, 18,
        680, '26 x 18 x 14', 'Anti-Glare Convex Glass & ABS Base', '12 Months (Demo Spec)', true, 7,
        'Genuine OEM', '{"Glass":"Anti-Dazzle Convex","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 88
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/side-mirror.jpg', 'Interior Door Side Mirror Housing & Glass Reflector', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 20, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-INT-05') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'interior' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Cabin Lighting' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        '12V Cabin Battery & Interior Fuse Junction Harness', '12v-cabin-battery-interior-fuse-junction-harness-int-05', 'Primary 12V junction terminal assembly powering cabin dome lamps, infotainment, and sockets. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-INT-05', 'DEMO-MGP-INT05', 'OES-INT-05',
        v_cat_id, v_sub_id, 'Motherson Sumi', 1619, 2490, 10, 18,
        1850, '24 x 18 x 14', 'XLPE Copper Loom & Sealed Terminals', '12 Months (Demo Spec)', true, 7,
        'OEM Equivalent', '{"Rating":"12V DC Main Feed","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 87
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/car-battery.jpg', '12V Cabin Battery & Interior Fuse Junction Harness', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 15, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-STR-01') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'steering' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Steering Rack' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Electric Power Steering (EPS) Rack & Pinion Assembly', 'electric-power-steering-eps-rack-pinion-assembly-str-01', 'Factory-calibrated steering rack and pinion assembly pre-fitted with dust bellows boot. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-STR-01', 'DEMO-MGP-STR01', 'OES-STR-01',
        v_cat_id, v_sub_id, 'Rane NSK / JTEKT', 6403, 9850, 8, 18,
        6400, '118 x 18 x 16', 'Forged Alloy Rack Bar & Aluminum Housing', '12 Months (Demo Spec)', true, 7,
        'Genuine OEM', '{"Type":"EPS Rack & Pinion","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', true, TRUE, 86
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/steering-rack.jpg', 'Electric Power Steering (EPS) Rack & Pinion Assembly', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 8, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-STR-02') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'steering' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Steering Wheel' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Suzuki 3-Spoke Steering Wheel with Audio Controls', 'suzuki-3-spoke-steering-wheel-with-audio-controls-str-02', 'Direct-fit Suzuki steering wheel with integrated horn pad and thumb-grip bolsters. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-STR-02', 'DEMO-MGP-STR02', 'OES-STR-02',
        v_cat_id, v_sub_id, 'Toyoda Gosei / MGA', 3673, 5650, 8, 18,
        1650, '38 x 38 x 14', 'Magnesium Core & Leatherette Grip', '12 Months (Demo Spec)', true, 7,
        'Genuine OEM', '{"Diameter":"370 mm","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 85
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/steering-wheel.jpg', 'Suzuki 3-Spoke Steering Wheel with Audio Controls', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 9, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-STR-03') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'steering' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Tie Rods' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'MacPherson Steering Knuckle & Tie-Rod Linkage Assembly', 'macpherson-steering-knuckle-tie-rod-linkage-assembly-str-03', 'Zero-play tie rod steering linkage restoring precise toe alignment and feedback. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-STR-03', 'DEMO-MGP-STR03', 'OES-STR-03',
        v_cat_id, v_sub_id, 'Rane TRW', 1879, 2890, 10, 18,
        2450, '42 x 24 x 14', 'Forged Steel Linkage & Lower Arm', '12 Months (Demo Spec)', true, 7,
        'OEM Equivalent', '{"Fitment":"Steering Knuckle Interface","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 84
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/strut-absorber.jpg', 'MacPherson Steering Knuckle & Tie-Rod Linkage Assembly', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 14, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-STR-04') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'steering' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Steering Column' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'EPS Column Electric Power Assist Motor Assembly', 'eps-column-electric-power-assist-motor-assembly-str-04', '12V electric assist motor delivering speed-sensitive urban parking lightness. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-STR-04', 'DEMO-MGP-STR04', 'OES-STR-04',
        v_cat_id, v_sub_id, 'JTEKT / Valeo', 3023, 4650, 10, 18,
        2150, '22 x 13 x 12', '12V Brushless Motor & Pinion Housing', '12 Months (Demo Spec)', true, 7,
        'OEM Equivalent', '{"Voltage":"12V EPS","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 83
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/starter-motor.jpg', 'EPS Column Electric Power Assist Motor Assembly', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 10, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-STR-05') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'steering' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Steering Boots & Bushes' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Steering Column Upper Thrust Roller Bearing', 'steering-column-upper-thrust-roller-bearing-str-05', 'Low-friction cylindrical roller bearing eliminating steering column shaft play. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-STR-05', 'DEMO-MGP-STR05', 'OES-STR-05',
        v_cat_id, v_sub_id, 'SKF / NSK', 449, 690, 10, 18,
        260, '8 x 8 x 4', '100Cr6 Bearing Steel', '12 Months (Demo Spec)', true, 7,
        'Genuine OEM', '{"Spec":"ISO Precision Bearing","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 82
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/wheel-bearing.jpg', 'Steering Column Upper Thrust Roller Bearing', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 26, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-SUS-01') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'suspensions' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Struts & Shock Absorbers' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Gas-Charged Front Shock Absorber Strut & Coil Spring Pair', 'gas-charged-front-shock-absorber-strut-coil-spring-pair-sus-01', 'Complete matched left & right front MacPherson strut and coil spring assemblies. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-SUS-01', 'DEMO-MGP-SUS01', 'OES-SUS-01',
        v_cat_id, v_sub_id, 'Gabriel India', 3153, 4850, 10, 18,
        6800, '56 x 28 x 16', 'Twin-Tube Nitrogen Gas Cylinder & SAE 9254 Coils', '12 Months (Demo Spec)', true, 7,
        'Genuine OEM', '{"Pair":"Front Left + Right","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', true, TRUE, 81
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/shock-absorber.jpg', 'Gas-Charged Front Shock Absorber Strut & Coil Spring Pair', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 14, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-SUS-02') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'suspensions' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Control Arms' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Front MacPherson Strut & Lower Control Arm Assembly', 'front-macpherson-strut-lower-control-arm-assembly-sus-02', 'Complete front corner suspension linkage pairing lower wishbone arm, sway rod, and strut. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-SUS-02', 'DEMO-MGP-SUS02', 'OES-SUS-02',
        v_cat_id, v_sub_id, 'Rane TRW / Gabriel', 2113, 3250, 10, 18,
        3850, '48 x 32 x 18', 'Stamped High-Tensile Steel Wishbone & Strut', '12 Months (Demo Spec)', true, 7,
        'OEM Equivalent', '{"Axle":"Front Corner","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 80
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/strut-absorber.jpg', 'Front MacPherson Strut & Lower Control Arm Assembly', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 14, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-SUS-03') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'suspensions' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Strut Mounts & Bearings' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Strut Top Mount & Hub Suspension Roller Bearing', 'strut-top-mount-hub-suspension-roller-bearing-sus-03', 'Eliminates spring-bind groaning noise when turning the steering wheel. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-SUS-03', 'DEMO-MGP-SUS03', 'OES-SUS-03',
        v_cat_id, v_sub_id, 'SKF / Gabriel', 839, 1290, 10, 18,
        480, '10 x 10 x 5', '100Cr6 Bearing Steel & Cage', '12 Months (Demo Spec)', true, 7,
        'Genuine OEM', '{"Type":"Heavy-Duty Roller Bearing","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 79
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/wheel-bearing.jpg', 'Strut Top Mount & Hub Suspension Roller Bearing', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 22, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-SUS-04') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'suspensions' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Subframe & Crossmember' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Front Suspension Axle CV Drive Shaft Link', 'front-suspension-axle-cv-drive-shaft-link-sus-04', 'Articulated front half-shaft accommodating full MacPherson suspension travel. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-SUS-04', 'DEMO-MGP-SUS04', 'OES-SUS-04',
        v_cat_id, v_sub_id, 'GKN / Sona Comstar', 2698, 4150, 8, 18,
        4650, '72 x 12 x 12', 'Induction-Hardened Alloy Steel & Boot', '12 Months (Demo Spec)', true, 7,
        'OEM Equivalent', '{"Boots":"Molded TPE Gaiter","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 78
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/drive-shaft.jpg', 'Front Suspension Axle CV Drive Shaft Link', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 11, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-SUS-05') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'suspensions' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Ball Joints' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Front Knuckle Carrier & Caliper Suspension Upright', 'front-knuckle-carrier-caliper-suspension-upright-sus-05', 'Complete steering knuckle hub upright supporting suspension struts and disc brake caliper. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-SUS-05', 'DEMO-MGP-SUS05', 'OES-SUS-05',
        v_cat_id, v_sub_id, 'Sona / Brakes India', 2243, 3450, 8, 18,
        3600, '26 x 22 x 16', 'SG Cast Iron Knuckle & Caliper Bracket', '12 Months (Demo Spec)', true, 7,
        'OEM Equivalent', '{"Studs":"Hub Mounted","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 77
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/brake-caliper.jpg', 'Front Knuckle Carrier & Caliper Suspension Upright', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 10, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-TRN-01') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'transmission' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Clutch Assembly' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        '3-Piece Complete Clutch Assembly Kit (Disc + Cover + Bearing)', '3-piece-complete-clutch-assembly-kit-disc-cover-bearing-trn-01', 'Matched 3-piece clutch pressure plate, torsion-sprung disc, and release bearing. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-TRN-01', 'DEMO-MGP-TRN01', 'OES-TRN-01',
        v_cat_id, v_sub_id, 'Valeo / Exedy OEM', 2399, 3690, 10, 18,
        4600, '28 x 28 x 11', 'High-Carbon Steel & Organic Friction', '12 Months (Demo Spec)', true, 7,
        'Genuine OEM', '{"Diameter":"190 mm","Splines":"18 Teeth","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', true, TRUE, 76
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/clutch-kit.jpg', '3-Piece Complete Clutch Assembly Kit (Disc + Cover + Bearing)', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 16, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-TRN-02') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'transmission' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Gear Shift Cable' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        '5-Speed Manual Gear Shift Lever & Console Selector', '5-speed-manual-gear-shift-lever-console-selector-trn-02', 'Ergonomic 5-speed gear selector turret restoring crisp, rattle-free gear changes. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-TRN-02', 'DEMO-MGP-TRN02', 'OES-TRN-02',
        v_cat_id, v_sub_id, 'Suprajit / Hi-Lex', 969, 1490, 10, 18,
        680, '26 x 16 x 12', 'Weighted Steel Selector & Leatherette Knob', '12 Months (Demo Spec)', true, 7,
        'OEM Equivalent', '{"Pattern":"5-Speed + Reverse","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 75
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/gearbox.jpg', '5-Speed Manual Gear Shift Lever & Console Selector', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 18, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-TRN-03') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'transmission' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Gearbox Components' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Manual Gearbox Input Shaft Cylindrical Roller Bearing', 'manual-gearbox-input-shaft-cylindrical-roller-bearing-trn-03', 'Low-friction mainshaft and differential roller bearing for quiet 5-speed transaxles. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-TRN-03', 'DEMO-MGP-TRN03', 'OES-TRN-03',
        v_cat_id, v_sub_id, 'SKF / NSK', 943, 1450, 10, 18,
        420, '9 x 9 x 4', '100Cr6 Precision Bearing Steel', '12 Months (Demo Spec)', true, 7,
        'Genuine OEM', '{"Grade":"ABEC-5 Precision","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 74
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/wheel-bearing.jpg', 'Manual Gearbox Input Shaft Cylindrical Roller Bearing', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 20, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-TRN-04') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'transmission' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Drive Shaft' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Transaxle Half-Shaft Splined Axle & CV Joint', 'transaxle-half-shaft-splined-axle-cv-joint-trn-04', 'Balanced differential-to-hub output shaft with flexible CV joint boot. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-TRN-04', 'DEMO-MGP-TRN04', 'OES-TRN-04',
        v_cat_id, v_sub_id, 'GKN / Sona Comstar', 2893, 4450, 8, 18,
        4900, '78 x 12 x 12', 'Forged 40Cr Alloy Steel', '12 Months (Demo Spec)', true, 7,
        'Genuine OEM', '{"Splines":"23 / 25 Teeth","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 73
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/drive-shaft.jpg', 'Transaxle Half-Shaft Splined Axle & CV Joint', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 11, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-TRN-05') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'transmission' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Transmission Oil' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Synthetic Drivetrain & Engine Maintenance Oil Pack', 'synthetic-drivetrain-engine-maintenance-oil-pack-trn-05', 'High-stability synthetic lubrication combo protecting internal gears and seals. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-TRN-05', 'DEMO-MGP-TRN05', 'OES-TRN-05',
        v_cat_id, v_sub_id, 'Ecstar Suzuki Genuine', 1268, 1950, 8, 18,
        4400, '28 x 22 x 12', 'Full Synthetic Lubricant & Coolant', 'Sealed Pack (Demo Spec)', true, 7,
        'Maintenance Fluid', '{"Volume":"4L + 1L Combo","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 72
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/engine-oil-care.jpg', 'Synthetic Drivetrain & Engine Maintenance Oil Pack', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 26, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-TRM-01') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'trims' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Cladding & Flares' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Suzuki Machined Diamond-Cut Alloy Wheel & Fender Garnish', 'suzuki-machined-diamond-cut-alloy-wheel-fender-garnish-trm-01', 'Factory 16-inch diamond-cut dual-tone Suzuki alloy wheel with matching sill flare trim. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-TRM-01', 'DEMO-MGP-TRM01', 'OES-TRM-01',
        v_cat_id, v_sub_id, 'MGA / Enkei OEM', 3868, 5950, 10, 18,
        7800, '42 x 42 x 20', 'Die-Cast Aluminum Alloy & Black Cladding', '12 Months (Demo Spec)', true, 7,
        'Genuine OEM', '{"Finish":"Machined Gloss Black","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', true, TRUE, 71
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/alloy-wheel.jpg', 'Suzuki Machined Diamond-Cut Alloy Wheel & Fender Garnish', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 12, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-TRM-02') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'trims' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Bumper & Grille Trim' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Front Bumper Lower Chin & Grille Styling Fascia', 'front-bumper-lower-chin-grille-styling-fascia-trm-02', 'Factory front bumper styling cover with lower air dam grille and fog bezel ports. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-TRM-02', 'DEMO-MGP-TRM02', 'OES-TRM-02',
        v_cat_id, v_sub_id, 'MGA / Motherson', 2048, 3150, 10, 18,
        4200, '162 x 52 x 44', 'Primed PP-EPDM Polymer', '6 Months (Demo Spec)', true, 7,
        'OEM Equivalent', '{"Finish":"Satin Dark Grey","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 70
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/front-bumper.jpg', 'Front Bumper Lower Chin & Grille Styling Fascia', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 14, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-TRM-03') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'trims' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Exterior Moldings' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Dual-Tone Gloss Black & Silver ORVM Side Mirror Trim', 'dual-tone-gloss-black-silver-orvm-side-mirror-trim-trm-03', 'Aerodynamic exterior wing mirror assembly with brushed silver accent garnish. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-TRM-03', 'DEMO-MGP-TRM03', 'OES-TRM-03',
        v_cat_id, v_sub_id, 'UNO Minda / MGA', 1593, 2450, 12, 18,
        1150, '28 x 18 x 15', 'Gloss ABS & Brushed Silver Trim', '12 Months (Demo Spec)', true, 7,
        'OEM Equivalent', '{"Finish":"Gloss Black + Silver","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 69
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/side-mirror.jpg', 'Dual-Tone Gloss Black & Silver ORVM Side Mirror Trim', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 16, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-TRM-04') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'trims' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Bumper & Grille Trim' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Rear Smoked-Red LED Tail Light Exterior Trim Lens', 'rear-smoked-red-led-tail-light-exterior-trim-lens-trm-04', 'Sleek red-and-clear LED rear quarter tail lamp upgrading exterior rear styling. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-TRM-04', 'DEMO-MGP-TRM04', 'OES-TRM-04',
        v_cat_id, v_sub_id, 'Lumax / UNO Minda', 1814, 2790, 10, 18,
        1200, '38 x 24 x 18', 'Optical PMMA Lens', '12 Months (Demo Spec)', true, 7,
        'OEM Equivalent', '{"Optics":"LED Light-Guide Bar","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 98
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/tail-light.jpg', 'Rear Smoked-Red LED Tail Light Exterior Trim Lens', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 15, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-TRM-05') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'trims' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Bumper & Grille Trim' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Next-Gen Chrome DRL Projector Headlamp Exterior Trim', 'next-gen-chrome-drl-projector-headlamp-exterior-trim-trm-05', 'Signature chrome-accented DRL headlamp assembly giving a factory top-variant look. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-TRM-05', 'DEMO-MGP-TRM05', 'OES-TRM-05',
        v_cat_id, v_sub_id, 'Lumax Industries', 4193, 6450, 8, 18,
        2750, '56 x 32 x 28', 'Chrome Bezel & UV Polycarbonate', '12 Months (Demo Spec)', true, 7,
        'Genuine OEM', '{"Trim":"Top-Variant Chrome DRL","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 97
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/headlight-assembly.jpg', 'Next-Gen Chrome DRL Projector Headlamp Exterior Trim', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 10, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-WHD-01') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'wheel-drive' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Drive Shafts' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Front Drive Shaft CV Axle Assembly with Boot', 'front-drive-shaft-cv-axle-assembly-with-boot-whd-01', 'Factory-balanced half-shaft assembly with splined hub end, lock nut, and CV boot. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-WHD-01', 'DEMO-MGP-WHD01', 'OES-WHD-01',
        v_cat_id, v_sub_id, 'GKN / Sona Comstar', 2893, 4450, 8, 18,
        4900, '78 x 12 x 12', 'Induction-Hardened Alloy Steel & TPE Boot', '12 Months (Demo Spec)', true, 7,
        'Genuine OEM', '{"Side":"Front Axle","Includes":"Hub Nut + Boot","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', true, TRUE, 96
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/drive-shaft.jpg', 'Front Drive Shaft CV Axle Assembly with Boot', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 11, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-WHD-02') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'wheel-drive' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Wheel Bearings & Hubs' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Double-Row Wheel Hub Cylindrical Roller Bearing', 'double-row-wheel-hub-cylindrical-roller-bearing-whd-02', 'Pre-greased precision wheel hub bearing eliminating humming road noise at highway speeds. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-WHD-02', 'DEMO-MGP-WHD02', 'OES-WHD-02',
        v_cat_id, v_sub_id, 'SKF Automotive', 943, 1450, 10, 18,
        690, '9 x 9 x 5', '100Cr6 Bearing Steel', '12 Months (Demo Spec)', true, 7,
        'Genuine OEM', '{"Grade":"Heavy-Duty Hub Spec","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 95
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/wheel-bearing.jpg', 'Double-Row Wheel Hub Cylindrical Roller Bearing', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 24, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-WHD-03') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'wheel-drive' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Wheel Hardware' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Suzuki 15"/16" Machined Alloy Wheel & Hub Stud Kit', 'suzuki-15-16-machined-alloy-wheel-hub-stud-kit-whd-03', 'Precision-balanced OEM wheel rim clearing front disc brake calipers effortlessly. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-WHD-03', 'DEMO-MGP-WHD03', 'OES-WHD-03',
        v_cat_id, v_sub_id, 'Enkei / MGA OEM', 4193, 6450, 8, 18,
        8200, '42 x 42 x 20', 'Forged/Cast Aluminum Alloy', '12 Months (Demo Spec)', true, 7,
        'Genuine OEM', '{"PCD":"4 x 100 / 5 x 114.3 mm","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 94
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/alloy-wheel.jpg', 'Suzuki 15"/16" Machined Alloy Wheel & Hub Stud Kit', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 10, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-WHD-04') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'wheel-drive' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Wheel Bearings & Hubs' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Front Wheel Hub Mounting Rotor Flange Plate', 'front-wheel-hub-mounting-rotor-flange-plate-whd-04', 'Hub-centric mounting rotor flange ensuring zero wheel vibration under braking. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-WHD-04', 'DEMO-MGP-WHD04', 'OES-WHD-04',
        v_cat_id, v_sub_id, 'Sona / TVS Girling', 1164, 1790, 10, 18,
        3900, '27 x 27 x 5', 'GG20 Machined Cast Iron', '12 Months (Demo Spec)', true, 7,
        'OEM Equivalent', '{"Balance":"Mill Balanced","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 93
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/brake-disc.jpg', 'Front Wheel Hub Mounting Rotor Flange Plate', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 18, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-WHD-05') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'wheel-drive' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Differential & Seals' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Differential Carrier Bearing Cap & Axle Retainer Set', 'differential-carrier-bearing-cap-axle-retainer-set-whd-05', 'Precision-bored differential bearing caps maintaining exact ring-and-pinion preload. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-WHD-05', 'DEMO-MGP-WHD05', 'OES-WHD-05',
        v_cat_id, v_sub_id, 'Sona Comstar / OEM', 1073, 1650, 10, 18,
        980, '24 x 10 x 6', 'Machined Nodular Cast Iron', '12 Months (Demo Spec)', true, 7,
        'OEM Equivalent', '{"Pieces":"4-Piece Cap Kit","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 92
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/camshaft.jpg', 'Differential Carrier Bearing Cap & Axle Retainer Set', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 14, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-CRC-01') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'car-care' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Engine Oil' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        '5W-30 Full Synthetic Engine Oil (4L) & Coolant Combo', '5w-30-full-synthetic-engine-oil-4l-coolant-combo-crc-01', 'Fuel-saving 5W-30 full synthetic engine oil paired with 1L long-life radiator coolant. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-CRC-01', 'DEMO-MGP-CRC01', 'OES-CRC-01',
        v_cat_id, v_sub_id, 'Ecstar / Castrol Edge', 1398, 2150, 15, 18,
        4800, '30 x 24 x 14', 'API SP / ILSAC GF-6 Synthetic Oil + Coolant', 'Sealed Pack (Demo Spec)', true, 7,
        'Maintenance Fluid', '{"Oil":"4L 5W-30 Synthetic","Coolant":"1L Included","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', true, TRUE, 91
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/engine-oil-care.jpg', '5W-30 Full Synthetic Engine Oil (4L) & Coolant Combo', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 38, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-CRC-02') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'car-care' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Maintenance Products' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Periodic Maintenance Spin-On Oil Filter Cartridge', 'periodic-maintenance-spin-on-oil-filter-cartridge-crc-02', 'Essential periodic oil-change service filter keeping synthetic engine oil clean. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-CRC-02', 'DEMO-MGP-CRC02', 'OES-CRC-02',
        v_cat_id, v_sub_id, 'Mahle / Purolator', 143, 220, 10, 18,
        240, '8 x 8 x 8.5', 'Pleated Cellulose Media', '6 Months (Demo Spec)', true, 7,
        'OEM Equivalent', '{"Interval":"10,000 km","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 90
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/oil-filter.jpg', 'Periodic Maintenance Spin-On Oil Filter Cartridge', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 42, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-CRC-03') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'car-care' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Maintenance Products' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Periodic Service Engine Air Filter Cleaner Element', 'periodic-service-engine-air-filter-cleaner-element-crc-03', 'Restores crisp throttle response and fuel economy during routine 10,000 km servicing. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-CRC-03', 'DEMO-MGP-CRC03', 'OES-CRC-03',
        v_cat_id, v_sub_id, 'Purolator / Mahle', 319, 490, 10, 18,
        380, '25 x 20 x 5', 'Electrostatic Non-Woven Media', '6 Months (Demo Spec)', true, 7,
        'OEM Equivalent', '{"Filtration":"Dual-Stage Dust Trap","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 89
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/air-filter.jpg', 'Periodic Service Engine Air Filter Cleaner Element', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 34, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-CRC-04') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'car-care' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Brake Cleaner' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Brake Service Front Ceramic Pad Maintenance Kit', 'brake-service-front-ceramic-pad-maintenance-kit-crc-04', 'Quiet, low-dust ceramic brake pad maintenance kit keeping alloy wheels clean. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-CRC-04', 'DEMO-MGP-CRC04', 'OES-CRC-04',
        v_cat_id, v_sub_id, 'TVS Girling / Bosch', 969, 1490, 12, 18,
        1150, '14 x 10 x 6', 'Copper-Free Ceramic Compound', '6 Months (Demo Spec)', true, 7,
        'OEM Equivalent', '{"Dust":"Low-Dust Formula","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 88
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/brake-pads.jpg', 'Brake Service Front Ceramic Pad Maintenance Kit', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 26, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-CRC-05') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'car-care' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Maintenance Products' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Tune-Up Iridium Spark Plug Maintenance Replacement', 'tune-up-iridium-spark-plug-maintenance-replacement-crc-05', 'Improves cold starting, idle smoothness, and highway mileage during periodic tune-ups. (Demo catalog entry with researched technical specifications.)', 'APH-DEMO-CRC-05', 'DEMO-MGP-CRC05', 'OES-CRC-05',
        v_cat_id, v_sub_id, 'NGK / Bosch', 254, 390, 10, 18,
        65, '10 x 4 x 3', 'Ceramic Insulator & Nickel/Iridium Tip', '12 Months (Demo Spec)', true, 7,
        'Genuine OEM', '{"Grade":"OEM Heat Range","Fuel Compatibility":"All Car Fuel Variants","Catalog Note":"Demo Sample Record"}'::jsonb, 'active', false, TRUE, 87
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/spark-plug.jpg', 'Tune-Up Iridium Spark Plug Maintenance Replacement', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 44, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2005, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'dzire';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1999, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'wagon-r';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2016, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'brezza';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, 2023, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'alto-k10';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2012, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ertiga';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'fronx';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2022, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'grand-vitara';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-presso';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'celerio';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2017, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ignis';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2019, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'xl6';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'jimny';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2010, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'eeco';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2023, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'invicto';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2014, NULL, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ciaz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2015, 2022, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 's-cross';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2009, 2017, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'ritz';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2008, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'a-star';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2006, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'estilo';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1984, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'omni';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1985, 2019, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'gypsy';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1983, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = '800';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1993, 2006, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'zen';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 1994, 2007, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'esteem';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2007, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'sx4';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, NULL, 2011, 2014, NULL, NULL, true
      FROM public.cars cr WHERE cr.slug = 'kizashi';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-16510M68K10') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'engine' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Oil Filter' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'Baleno / Swift K12M & K12N Genuine Spin-On Oil Filter', 'baleno-swift-k12-genuine-spin-on-oil-filter', 'Engine-specific spin-on oil filter calibrated strictly for 1.2L K12M and K12N DualJet petrol engines. (Demo catalog entry.)', 'APH-DEMO-16510M68K10', '16510M68K10', 'MGP-16510-K12',
        v_cat_id, v_sub_id, 'Maruti Genuine Spec (Demo)', 115, 195, 10, 18,
        240, '8 x 8 x 8.5', 'Pleated Cellulose & Steel Canister', 'Demo sample — verify manufacturer warranty before live listing', true, 7,
        'Genuine OEM', '{"Thread Size":"3/4-16 UNF","Bypass Valve":"1.0 bar","Engine":"1.2L K12M / K12N Petrol"}'::jsonb, 'active', true, TRUE, 99
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/oil-filter.jpg', 'Baleno / Swift K12M & K12N Genuine Spin-On Oil Filter', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 24, 5);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, (SELECT g.id FROM public.car_generations g WHERE g.car_id = cr.id AND g.name = '1st Gen (2015–2022)' LIMIT 1), 2015, 2022, 'Petrol', '1.2L K12M', true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, (SELECT g.id FROM public.car_generations g WHERE g.car_id = cr.id AND g.name = '2nd Gen New Age (2022–Present)' LIMIT 1), 2022, 2026, 'Petrol', '1.2L K12N', true
      FROM public.cars cr WHERE cr.slug = 'baleno';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, (SELECT g.id FROM public.car_generations g WHERE g.car_id = cr.id AND g.name = '3rd Gen (2018–2024)' LIMIT 1), 2018, 2024, 'Petrol', '1.2L K12M/K12N', true
      FROM public.cars cr WHERE cr.slug = 'swift';

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, (SELECT g.id FROM public.car_generations g WHERE g.car_id = cr.id AND g.name = '4th Gen Epic New Swift (2024–Present)' LIMIT 1), 2024, 2026, 'Petrol', '1.2L Z12E', true
      FROM public.cars cr WHERE cr.slug = 'swift';
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.products WHERE internal_sku = 'APH-DEMO-35120M55T00') THEN
    SELECT id INTO v_cat_id FROM public.categories WHERE slug = 'body' LIMIT 1;
    SELECT id INTO v_sub_id FROM public.subcategories WHERE category_id = v_cat_id AND name = 'Headlights' LIMIT 1;
    IF v_cat_id IS NOT NULL THEN
      INSERT INTO public.products (
        name, slug, description, internal_sku, oem_number, manufacturer_part_number,
        category_id, subcategory_id, brand, purchase_price, selling_price, discount_percent, gst_rate,
        weight_grams, dimensions_cm, material, warranty_info, return_eligible, return_window_days,
        product_type, specifications, status, is_featured, is_demo, popularity_score
      ) VALUES (
        'New Age Baleno (2022+) Next-Gen LED Projector Headlamp (RH)', 'new-age-baleno-2022-led-projector-headlamp-rh', 'Generation-specific 2022+ Baleno headlamp with triple-LED DRL signature and integrated motor. Does not fit 1st Gen Baleno or Swift. (Demo catalog entry.)', 'APH-DEMO-35120M55T00', '35120M55T00', 'LUM-BAL22-RH',
        v_cat_id, v_sub_id, 'Lumax Industries', 4400, 6990, 8, 18,
        2800, '56 x 32 x 28', 'Polycarbonate Lens & ABS Housing', '12 Months (Demo Spec)', true, 7,
        'Genuine OEM', '{"Side":"Right (Driver)","Generation":"2nd Gen New Age (2022+)","Light Source":"LED Projector + 3-Element DRL"}'::jsonb, 'active', true, TRUE, 96
      ) RETURNING id INTO v_pid;

      INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
      VALUES (v_pid, '/images/parts/headlight-assembly.jpg', 'New Age Baleno (2022+) Next-Gen LED Projector Headlamp (RH)', TRUE, 1);

      INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
      VALUES (v_pid, 9, 3);

      INSERT INTO public.product_compatibility (product_id, car_id, generation_id, year_from, year_to, fuel_type, engine_spec, is_verified)
      SELECT v_pid, cr.id, (SELECT g.id FROM public.car_generations g WHERE g.car_id = cr.id AND g.name = '2nd Gen New Age (2022–Present)' LIMIT 1), 2022, 2026, 'Petrol', NULL, true
      FROM public.cars cr WHERE cr.slug = 'baleno';
    END IF;
  END IF;
END $$;
