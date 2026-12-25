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
