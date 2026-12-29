import type {
  CarVariant,
  Product,
  ProductCompatibility,
  VehicleConfiguration,
} from '../types/database';
import {
  SEED_CARS,
  SEED_CATEGORIES,
  SEED_COUPONS,
  SEED_GENERATIONS,
  SEED_SETTINGS,
  SEED_SHIPPING_RULES,
  SEED_SUBCATEGORIES,
  SHEET_MODELS,
} from './lightCatalog.ts';
import {
  SHEET_CAR_VARIANTS,
  SHEET_PARTS,
  SHEET_VARIANT_STRINGS,
  SHEET_YEAR_VARIANT_TUPLES,
} from './sheetCatalogRaw.ts';

export {
  SEED_CARS,
  SEED_CATEGORIES,
  SEED_COUPONS,
  SEED_GENERATIONS,
  SEED_SETTINGS,
  SEED_SHIPPING_RULES,
  SEED_SUBCATEGORIES,
  SHEET_MODELS,
};

const CAR_VARIANT_LOOKUP = new Map<string, (typeof SHEET_CAR_VARIANTS)[number]>();
for (const cv of SHEET_CAR_VARIANTS) {
  CAR_VARIANT_LOOKUP.set(`${cv.car_idx}|${cv.name}`, cv);
}

export const SEED_VARIANTS: CarVariant[] = SHEET_CAR_VARIANTS.map((v) => ({
  id: v.id,
  car_id: v.car_id,
  generation_id: `gen-${SHEET_MODELS[v.car_idx].slug}-all`,
  name: v.name,
  fuel_type: v.fuel_type,
  engine_spec: `Maruti ${SHEET_MODELS[v.car_idx].name} ${v.name}`,
  transmission: v.transmission,
  is_active: true,
}));

export const SEED_CONFIGURATIONS: VehicleConfiguration[] = [];

const CAT_BY_ID = new Map(SEED_CATEGORIES.map((c) => [c.id, c]));

// Group all 6,735 year-and-variant tuples by partIdx
const COMPAT_BY_PART_IDX: ProductCompatibility[][] = Array.from({ length: SHEET_PARTS.length }, () => []);
SHEET_YEAR_VARIANT_TUPLES.forEach((tuple, idx) => {
  const [partIdx, carIdx, yearFrom, yearTo, varIdx, customListedLabel] = tuple;
  const part = SHEET_PARTS[partIdx];
  const car = SHEET_MODELS[carIdx];
  const variantName = SHEET_VARIANT_STRINGS[varIdx];
  const varMeta = CAR_VARIANT_LOOKUP.get(`${carIdx}|${variantName}`);
  const listedLabel = customListedLabel || `${yearFrom ?? ''} - ${yearTo ?? 'Till Present'} ${variantName}`;
  const productId = `prod-${part.part_number.toLowerCase().replace(/[^a-z0-9]+/g, '-')}`;

  COMPAT_BY_PART_IDX[partIdx].push({
    id: `cmp-${idx + 1}`,
    product_id: productId,
    car_id: car.id,
    car_name: car.name,
    car_slug: car.slug,
    generation_id: `gen-${car.slug}-all`,
    generation_name: `${car.year_start}–${car.year_end ?? 'Present'}`,
    variant_id: varMeta?.id || null,
    variant_name: variantName,
    year_from: yearFrom,
    year_to: yearTo,
    fuel_type: varMeta?.fuel_type || 'Petrol',
    engine_spec: varMeta?.transmission || null,
    notes: listedLabel,
    is_verified: true,
  });
});

export const SEED_PRODUCTS: Product[] = SHEET_PARTS.map((p, idx) => {
  const productId = `prod-${p.part_number.toLowerCase().replace(/[^a-z0-9]+/g, '-')}`;
  const cleanSlug = `${p.product_name.toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '')}-${p.part_number.toLowerCase().replace(/[^a-z0-9]+/g, '')}`;
  const cat = CAT_BY_ID.get(p.category_id);
  const compatRows = COMPAT_BY_PART_IDX[idx] || [];
  const hasLinkedPhoto = Boolean(p.linked_image_url);

  // Every product within a category gets a strictly unique primary image; external linked photo adds fallback
  const images =
    p.image_url !== p.fallback_img
      ? [
          {
            id: `img-${productId}-1`,
            product_id: productId,
            image_url: p.image_url,
            alt_text: `${p.product_name} (${p.part_number})`,
            is_primary: true,
            sort_order: 1,
          },
          {
            id: `img-${productId}-2`,
            product_id: productId,
            image_url: p.fallback_img,
            alt_text: `${p.product_name} Studio Fallback`,
            is_primary: false,
            sort_order: 2,
          },
        ]
      : [
          {
            id: `img-${productId}-1`,
            product_id: productId,
            image_url: p.image_url,
            alt_text: `${p.product_name} (${p.part_number})`,
            is_primary: true,
            sort_order: 1,
          },
        ];

  return {
    id: productId,
    name: p.product_name,
    slug: cleanSlug,
    description: `${p.product_name} (${p.part_type}) — Part No: ${p.part_number}. Compatible models: ${p.listed_models}.`,
    internal_sku: `MSGP-${p.part_number}`,
    oem_number: p.part_number,
    manufacturer_part_number: p.part_number,
    category_id: p.category_id,
    category_name: cat?.name || p.part_type,
    category_slug: cat?.slug || 'engine',
    subcategory_id: p.subcategory_id,
    subcategory_name: p.part_type,
    brand: 'Maruti Suzuki Genuine Parts',
    purchase_price: Math.round(p.mrp_inr * 0.72),
    selling_price: p.mrp_inr,
    discount_percent: 0,
    gst_rate: 18,
    weight_grams: null,
    dimensions_cm: null,
    material: null,
    warranty_info: 'Genuine Maruti Suzuki Spare Part Specification',
    return_eligible: true,
    return_window_days: 7,
    product_type: p.part_type,
    specifications: {
      'Part Number': p.part_number,
      'Part Type': p.part_type,
      'Listed Models': p.listed_models,
      'Models Count': String(p.models_count),
      'Variant Matches': String(compatRows.length),
      'Image Status': p.image_status,
      'Source URL': p.product_url,
      ...(p.linked_image_url ? { 'Linked Photo URL': p.linked_image_url } : {}),
    },
    status: 'active',
    is_featured: hasLinkedPhoto || p.models_count >= 4,
    is_demo: false,
    popularity_score: Math.min(100, 60 + p.models_count * 5 + (hasLinkedPhoto ? 15 : 0)),
    created_at: '2026-02-01T10:00:00Z',
    images,
    inventory: {
      id: `inv-${productId}`,
      product_id: productId,
      stock_quantity: 20,
      reserved_quantity: 0,
      min_stock_level: 5,
      warehouse_location: 'Main Warehouse',
      updated_at: '2026-02-01T10:00:00Z',
    },
    compatibility: compatRows,
  };
});
