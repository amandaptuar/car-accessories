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
