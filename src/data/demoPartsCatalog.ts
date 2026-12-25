import type { Car, CarVariant, Product } from '../types/database';
import { ALL_PART_IMAGES, PARTS_GROUP_A } from './partsCatalogGroupA.ts';
import { PARTS_GROUP_B } from './partsCatalogGroupB.ts';

const ALL_PART_TEMPLATES = [...PARTS_GROUP_A, ...PARTS_GROUP_B];

// Semantic keyword -> best local photo matching when assigning unique images per category
const KEYWORD_IMAGE_HINTS: [RegExp, string][] = [
  [/air filter|pollen|cabin filter/i, '/images/parts/air-filter.jpg'],
  [/oil filter/i, '/images/parts/oil-filter.jpg'],
  [/spark plug|glow plug/i, '/images/parts/spark-plug.jpg'],
  [/turbo|intercooler/i, '/images/parts/turbocharger.jpg'],
  [/radiator|condenser|evaporator|heater core/i, '/images/parts/radiator.jpg'],
  [/piston/i, '/images/parts/piston.jpg'],
  [/timing|serpentine|drive v-ribbed|belt/i, '/images/parts/timing-belt.jpg'],
  [/water pump|coolant pump/i, '/images/parts/water-pump.jpg'],
  [/camshaft|crankshaft/i, '/images/parts/camshaft.jpg'],
  [/gasket|seal/i, '/images/parts/gasket.jpg'],
  [/muffler|silencer|exhaust|catalytic|resonator|downpipe/i, '/images/parts/muffler.jpg'],
  [/injector/i, '/images/parts/fuel-injector.jpg'],
  [/fuel pump/i, '/images/parts/fuel-pump.jpg'],
  [/mirror|irvm|visor/i, '/images/parts/car-mirror.jpg'],
  [/tail light|brake light/i, '/images/parts/tail-light.jpg'],
  [/headlight|headlamp|fog lamp/i, '/images/parts/headlight-assembly.jpg'],
  [/bumper|grille|bonnet|hood|fender|spoiler|diffuser|cladding/i, '/images/parts/car-bumper.jpg'],
  [/windshield|glass|wiper/i, '/images/parts/windshield.jpg'],
  [/caliper/i, '/images/parts/brake-caliper.jpg'],
  [/drum/i, '/images/parts/brake-drum.jpg'],
  [/brake disc|rotor/i, '/images/parts/brake-disc.jpg'],
  [/brake pad|brake shoe|pad set/i, '/images/parts/brake-pads.jpg'],
  [/starter motor/i, '/images/parts/starter-motor.jpg'],
  [/alternator|compressor|fan motor|blower motor|regulator|throttle/i, '/images/parts/alternator.jpg'],
  [/battery|fuse|relay|ecu|module/i, '/images/parts/car-battery.jpg'],
  [/sensor|oxygen|o2|thermostat|switch/i, '/images/parts/oxygen-sensor.jpg'],
  [/steering|tie rod|clock spring/i, '/images/parts/steering-wheel.jpg'],
  [/bearing|hub|differential|cv joint/i, '/images/parts/wheel-bearing.jpg'],
  [/gearbox|synchro|gear shift|flywheel/i, '/images/parts/gearbox.jpg'],
  [/clutch/i, '/images/parts/clutch-kit.jpg'],
  [/strut|shock absorber|coil spring|control arm|drive shaft|mount|stabilizer|ball joint/i, '/images/parts/strut-absorber.jpg'],
  [/oil|coolant|shampoo|cleaner|polish|fluid|grease|wax/i, '/images/parts/engine-oil-care.jpg'],
];

export function buildResearchedDemoProducts(cars: Car[], variants: CarVariant[] = []): Product[] {
  const carFuelMap = new Map<string, Set<string>>();
  for (const v of variants) {
    if (!carFuelMap.has(v.car_id)) carFuelMap.set(v.car_id, new Set());
    carFuelMap.get(v.car_id)!.add(v.fuel_type);
  }

  // Track used image URLs per category so every single part inside a category gets a unique photo.
  // Pre-reserve images used by the dedicated Baleno demo entries in seedCatalog.ts so Baleno never sees duplicates.
  const usedImagesByCat = new Map<string, Set<string>>([
    ['cat-engine', new Set(['/images/parts/oil-filter.jpg'])],
    ['cat-body', new Set(['/images/parts/headlight-assembly.jpg'])],
  ]);
  const categoryRotationCursor = new Map<string, number>();

  const pickUniqueCategoryImage = (catId: string, name: string, fallbackImg: string): string => {
    let used = usedImagesByCat.get(catId);
    if (!used) {
      used = new Set<string>();
      usedImagesByCat.set(catId, used);
    }

    for (const [pattern, candidate] of KEYWORD_IMAGE_HINTS) {
      if (pattern.test(name) && !used.has(candidate)) {
        used.add(candidate);
        return candidate;
      }
    }

    if (!used.has(fallbackImg)) {
      used.add(fallbackImg);
      return fallbackImg;
    }

    // Offset starting index per category so different categories don't show the exact same sequence
    const catOffset = (categoryRotationCursor.get(catId) ?? usedImagesByCat.size * 3) % ALL_PART_IMAGES.length;
    for (let i = 0; i < ALL_PART_IMAGES.length; i++) {
      const candidate = ALL_PART_IMAGES[(catOffset + i) % ALL_PART_IMAGES.length];
      if (!used.has(candidate)) {
        used.add(candidate);
        categoryRotationCursor.set(catId, catOffset + i + 1);
        return candidate;
      }
    }

    return fallbackImg;
  };

  return ALL_PART_TEMPLATES.map((tpl, index) => {
    const productId = `prod-${tpl.code.toLowerCase()}`;
    const slug = `${tpl.name.toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '')}-${tpl.code.toLowerCase()}`;
    const subId = `sub-${tpl.category_id}-${tpl.subcategory_idx}`;
    const sku = `APH-DEMO-${tpl.code}`;
    const mpn = `OES-${tpl.code}`;
    const oemRef = `DEMO-MGP-${tpl.code.replace('-', '')}`;
    const fuelType = tpl.fuel_type ?? null;
    const assignedImage = pickUniqueCategoryImage(tpl.category_id, tpl.name, tpl.image);

    const targetCars = fuelType
      ? cars.filter((c) => {
          const fuels = carFuelMap.get(c.id);
          if (!fuels || fuels.size === 0) return fuelType === 'Petrol';
          return fuels.has(fuelType) || (fuelType === 'Petrol' && fuels.has('Mild Hybrid'));
        })
      : cars;

    return {
      id: productId,
      name: tpl.name,
      slug,
      description: `${tpl.description} (Demo catalog entry with researched technical specifications.)`,
      internal_sku: sku,
      oem_number: oemRef,
      manufacturer_part_number: mpn,
      category_id: tpl.category_id,
      category_name: tpl.category_name,
      category_slug: tpl.category_slug,
      subcategory_id: subId,
      subcategory_name: tpl.subcategory_name,
      brand: tpl.brand,
      purchase_price: Math.round(tpl.price * 0.65),
      selling_price: tpl.price,
      discount_percent: tpl.discount,
      gst_rate: 18,
      weight_grams: tpl.weight_grams,
      dimensions_cm: tpl.dimensions_cm,
      material: tpl.material,
      warranty_info: tpl.warranty,
      return_eligible: true,
      return_window_days: 7,
      product_type: tpl.product_type,
      specifications: {
        ...tpl.specs,
        ...(fuelType ? { 'Fuel Compatibility': `${fuelType} Only` } : { 'Fuel Compatibility': 'All Car Fuel Variants' }),
        'Catalog Note': 'Demo Sample Record',
      },
      status: 'active',
      is_featured: Boolean(tpl.featured),
      is_demo: true,
      popularity_score: 98 - (index % 30),
      created_at: '2026-02-01T10:00:00Z',
      images: [
        {
          id: `img-${tpl.code}`,
          product_id: productId,
          image_url: assignedImage,
          alt_text: tpl.name,
          is_primary: true,
          sort_order: 1,
        },
      ],
      inventory: {
        id: `inv-${tpl.code}`,
        product_id: productId,
        stock_quantity: tpl.stock,
        reserved_quantity: 0,
        min_stock_level: 5,
        warehouse_location: 'Main Warehouse',
        updated_at: '2026-02-01T10:00:00Z',
      },
      compatibility: targetCars.map((car) => ({
        id: `cmp-${tpl.code}-${car.slug}`,
        product_id: productId,
        car_id: car.id,
        car_name: car.name,
        car_slug: car.slug,
        generation_id: null,
        generation_name: null,
        variant_id: null,
        variant_name: null,
        year_from: car.year_start,
        year_to: car.year_end,
        fuel_type: fuelType,
        engine_spec: null,
        notes: null,
        is_verified: true,
      })),
    };
  });
}
