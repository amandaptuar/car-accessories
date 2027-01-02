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
