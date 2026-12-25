import type { Car, CarVariant, Product } from '../types/database';
import { PARTS_GROUP_A } from './partsCatalogGroupA.ts';
import { PARTS_GROUP_B } from './partsCatalogGroupB.ts';

const ALL_PART_TEMPLATES = [...PARTS_GROUP_A, ...PARTS_GROUP_B];

// Unique 2-digit model series code per car for authentic Maruti-format Part Numbers (e.g. 17100M01F01)
const CAR_SERIES_INDEX: Record<string, string> = {
  baleno: '01',
  swift: '02',
  dzire: '03',
  'wagon-r': '04',
  brezza: '05',
  'alto-800': '06',
  'alto-k10': '07',
  ertiga: '08',
  fronx: '09',
  'grand-vitara': '10',
  's-presso': '11',
  celerio: '12',
  ignis: '13',
  xl6: '14',
  jimny: '15',
  eeco: '16',
  invicto: '17',
  ciaz: '18',
  's-cross': '19',
  ritz: '20',
  'a-star': '21',
  estilo: '22',
  omni: '23',
  gypsy: '24',
  '800': '25',
  zen: '26',
  esteem: '27',
  sx4: '28',
  kizashi: '29',
};

export function buildResearchedDemoProducts(cars: Car[], variants: CarVariant[] = []): Product[] {
  const carFuelMap = new Map<string, Set<string>>();
  for (const v of variants) {
    if (!carFuelMap.has(v.car_id)) carFuelMap.set(v.car_id, new Set());
    carFuelMap.get(v.car_id)!.add(v.fuel_type);
  }

  const products: Product[] = [];
  let fallbackCounter = 30;

  for (const car of cars) {
    const seriesCode = CAR_SERIES_INDEX[car.slug] || String(fallbackCounter++).padStart(2, '0');
    const fuels = carFuelMap.get(car.id);
    const hasDiesel = Boolean(fuels && fuels.has('Diesel'));

    ALL_PART_TEMPLATES.forEach((tpl, index) => {
      const excluded = new Set(tpl.exclude_car_slugs || []);
      if (excluded.has(car.slug)) return;

      const fuelType = tpl.code === 'EN02' && car.slug === 'baleno' ? 'Diesel' : tpl.fuel_type ?? null;
      if (tpl.only_diesel_cars && !hasDiesel) return;
      if (tpl.only_petrol_only_cars && hasDiesel) return;

      if (fuelType) {
        const matchesFuel =
          !fuels || fuels.size === 0
            ? fuelType === 'Petrol'
            : fuels.has(fuelType) || (fuelType === 'Petrol' && fuels.has('Mild Hybrid'));
        if (!matchesFuel) return;
      }

      // Build authentic Maruti-style unique Part Number (e.g. 17100M01EN01, 15410M02FL01)
      const partSuffix = tpl.code.replace(/[^A-Z0-9]/g, '');
      const partNumber = `${tpl.part_prefix}${seriesCode}${partSuffix}`;
      const productId = `prod-${car.slug}-${tpl.code.toLowerCase()}`;
      const displayName = `${tpl.name} (${car.name.toUpperCase()})`;
      const slug = `${car.slug}-${tpl.name.toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '')}-${tpl.code.toLowerCase()}`;
      const subId = `sub-${tpl.category_id}-${tpl.subcategory_idx}`;
      const isBalenoGen1 = (tpl.baleno_gen1_only || fuelType === 'Diesel' || tpl.code === 'EN02') && car.slug === 'baleno';

      products.push({
        id: productId,
        name: displayName,
        slug,
        description: `${tpl.description} Part Number: ${partNumber} — Maruti Suzuki ${car.name}.`,
        internal_sku: `MSGP-${partNumber}`,
        oem_number: partNumber,
        manufacturer_part_number: partNumber,
        category_id: tpl.category_id,
        category_name: tpl.category_name,
        category_slug: tpl.category_slug,
        subcategory_id: subId,
        subcategory_name: tpl.subcategory_name,
        brand: tpl.brand,
        purchase_price: Math.round(tpl.price * 0.68),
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
          ...(fuelType ? { 'Fuel Compatibility': `${fuelType} Only` } : { 'Fuel Compatibility': 'All Fuel Variants' }),
        },
        status: 'active',
        is_featured: Boolean(tpl.featured && (car.slug === 'baleno' || car.slug === 'swift' || car.slug === 'brezza')),
        is_demo: true,
        popularity_score: 98 - (index % 30),
        created_at: '2026-02-01T10:00:00Z',
        images: [
          {
            id: `img-${car.slug}-${tpl.code}`,
            product_id: productId,
            image_url: tpl.image,
            alt_text: displayName,
            is_primary: true,
            sort_order: 1,
          },
        ],
        inventory: {
          id: `inv-${car.slug}-${tpl.code}`,
          product_id: productId,
          stock_quantity: tpl.stock,
          reserved_quantity: 0,
          min_stock_level: 5,
          warehouse_location: 'Main Warehouse',
          updated_at: '2026-02-01T10:00:00Z',
        },
        compatibility: [
          {
            id: `cmp-${car.slug}-${tpl.code}`,
            product_id: productId,
            car_id: car.id,
            car_name: car.name,
            car_slug: car.slug,
            generation_id: isBalenoGen1 ? 'gen-baleno-1' : null,
            generation_name: isBalenoGen1 ? '1st Gen (2015–2022)' : null,
            variant_id: null,
            variant_name: null,
            year_from: isBalenoGen1 ? 2015 : car.year_start,
            year_to: isBalenoGen1 ? 2022 : car.year_end,
            fuel_type: fuelType,
            engine_spec: null,
            notes: null,
            is_verified: true,
          },
        ],
      });
    });
  }

  return products;
}
