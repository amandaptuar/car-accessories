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
