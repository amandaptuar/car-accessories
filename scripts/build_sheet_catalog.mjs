import fs from 'node:fs';
import path from 'node:path';

const WORKSPACE = process.cwd();
const INPUT_FILE = path.join(WORKSPACE, 'update.txt');
const MARUTI_IMG_MAP_FILE = path.join(WORKSPACE, 'scripts', 'maruti_part_images.json');
const OUTPUT_TS = path.join(WORKSPACE, 'src', 'data', 'sheetCatalogRaw.ts');
const OUTPUT_LIGHT_TS = path.join(WORKSPACE, 'src', 'data', 'lightCatalog.ts');
const OUTPUT_SQL = path.join(WORKSPACE, 'supabase', 'FULL_SUPABASE_SETUP.sql');

const marutiImageMap = fs.existsSync(MARUTI_IMG_MAP_FILE)
  ? JSON.parse(fs.readFileSync(MARUTI_IMG_MAP_FILE, 'utf8'))
  : {};

const raw = fs.readFileSync(INPUT_FILE, 'utf8');
const lines = raw.split(/\r?\n/);

const modelIndexStart = lines.findIndex((l) => l.includes('Model\tUnique parts\tPart types'));
const partsByModelHeaderStart = lines.findIndex((l, idx) => idx > modelIndexStart && l.includes(' , model'));
const yvStart = lines.findIndex((l) => l.includes('model\tpart_number\tyear_from\tyear_to\tvariant'));
const devGuideStart = lines.findIndex((l) => l.includes('Developer guide\tHow to use this index'));

if (modelIndexStart < 0 || partsByModelHeaderStart < 0 || yvStart < 0 || devGuideStart < 0) {
  throw new Error('Could not find expected table boundaries in update.txt');
}

// 1. Parse Product Gallery (339 parts)
const sec1 = [...lines.slice(10, modelIndexStart), lines[modelIndexStart].split(' , ')[0]];
const gallery = [];
for (let i = 0; i < sec1.length; ) {
  const photo_md = sec1[i++];
  const part_number = sec1[i++];
  const part_type = sec1[i++];
  const product_name = sec1[i++];
  const mrp_raw = sec1[i++];
  const models_count = Number(sec1[i++]);
  const listed_models = sec1[i++];
  const image_status = sec1[i++];
  const image_url = image_status === 'Photo linked' ? sec1[i++] : null;
  const product_url = sec1[i++];
  const mrp_inr = Number(mrp_raw.replace(/[^\d.]/g, '')) || 0;
  gallery.push({
    part_number: part_number.trim(),
    part_type: part_type.trim(),
    product_name: product_name.trim(),
    mrp_inr,
    models_count,
    listed_models: listed_models.trim(),
    image_status: image_status.trim(),
    image_url: image_url ? image_url.trim() : null,
    product_url: product_url.trim(),
    photo_md: photo_md.trim(),
  });
}

// 2. Parse Model Index (25 models)
const modelIndex = [];
for (let i = modelIndexStart + 1; i <= partsByModelHeaderStart; i++) {
  let l = lines[i];
  if (i === partsByModelHeaderStart) l = l.split(' , ')[0];
  const cols = l.split('\t');
  modelIndex.push({
    sheet_model: cols[0].trim(),
    unique_parts: Number(cols[1]),
    part_types: Number(cols[2]),
    variant_matches: Number(cols[3]),
    linked_photos: Number(cols[4]),
    check_source: Number(cols[5]),
    link_coverage: (cols[6] || '').trim(),
  });
}

// 3. Parse Parts by Model (830 model-part pairs)
const sec3 = [...lines.slice(partsByModelHeaderStart + 10, yvStart), lines[yvStart].split(' , ')[0]];
const partsByModel = [];
for (let j = 0; j < sec3.length; ) {
  const model = sec3[j++].trim();
  const part_number = sec3[j++].trim();
  const part_type = sec3[j++].trim();
  const part_name = sec3[j++].trim();
  const mrp_raw = sec3[j++].trim();
  const variant_count = Number(sec3[j++]);
  const product_url = sec3[j++].trim();
  const photo_md = sec3[j++].trim();
  const next = sec3[j++];
  let image_url = null;
  let photo_status = next ? next.trim() : 'Check source';
  if (next && next.startsWith('http')) {
    image_url = next.trim();
    photo_status = sec3[j++].trim();
  }
  partsByModel.push({
    model,
    part_number,
    part_type,
    part_name,
    mrp_inr: Number(mrp_raw.replace(/[^\d.]/g, '')) || 0,
    variant_count,
    product_url,
    photo_md,
    image_url,
    photo_status,
  });
}

// 4. Parse Year and Variant records (6,735 rows)
const yearVariantRecords = [];
for (let k = yvStart + 1; k <= devGuideStart; k++) {
  let l = lines[k];
  if (k === devGuideStart) l = l.split(' , Developer guide')[0];
  const cols = l.split('\t');
  if (cols.length >= 6 && cols[0].trim() && cols[1].trim()) {
    yearVariantRecords.push({
      model: cols[0].trim(),
      part_number: cols[1].trim(),
      year_from: cols[2] ? Number(cols[2]) : null,
      year_to: cols[3] ? Number(cols[3]) : null,
      variant: cols[4].trim(),
      listed: cols[5].trim(),
    });
  }
}

console.log(
  `Parsed: ${modelIndex.length} models, ${gallery.length} parts, ${partsByModel.length} model-part pairs, ${yearVariantRecords.length} year-variant rows.`
);

// Exact 25 Model names from update.txt preserved verbatim!
const MODEL_META = {
  'A-STAR': { slug: 'a-star', body_type: 'Hatchback', image_url: '/images/cars/a-star.jpg', is_discontinued: true },
  'ALTO 800': { slug: 'alto-800', body_type: 'Hatchback', image_url: '/images/cars/alto-800.jpg', is_discontinued: true },
  'ALTO K10': { slug: 'alto-k10', body_type: 'Hatchback', image_url: '/images/cars/alto-k10.jpg', is_discontinued: false },
  BALENO: { slug: 'baleno', body_type: 'Hatchback', image_url: '/images/cars/baleno.jpg', is_discontinued: false },
  BREZZA: { slug: 'brezza', body_type: 'Compact SUV', image_url: '/images/cars/brezza.jpg', is_discontinued: false },
  CELERIO: { slug: 'celerio', body_type: 'Hatchback', image_url: '/images/cars/celerio.jpg', is_discontinued: false },
  CIAZ: { slug: 'ciaz', body_type: 'Sedan', image_url: '/images/cars/ciaz.jpg', is_discontinued: false },
  DZIRE: { slug: 'dzire', body_type: 'Sedan', image_url: '/images/cars/dzire.jpg', is_discontinued: false },
  EECO: { slug: 'eeco', body_type: 'Van', image_url: '/images/cars/eeco.jpg', is_discontinued: false },
  ERTIGA: { slug: 'ertiga', body_type: 'MPV', image_url: '/images/cars/ertiga.jpg', is_discontinued: false },
  FRONX: { slug: 'fronx', body_type: 'Compact SUV', image_url: '/images/cars/fronx.jpg', is_discontinued: false },
  'GRAND VITARA': { slug: 'grand-vitara', body_type: 'SUV', image_url: '/images/cars/grand-vitara.jpg', is_discontinued: false },
  IGNIS: { slug: 'ignis', body_type: 'Hatchback', image_url: '/images/cars/ignis.jpg', is_discontinued: false },
  INVICTO: { slug: 'invicto', body_type: 'MPV', image_url: '/images/cars/invicto.jpg', is_discontinued: false },
  JIMNY: { slug: 'jimny', body_type: 'SUV', image_url: '/images/cars/jimny.jpg', is_discontinued: false },
  RITZ: { slug: 'ritz', body_type: 'Hatchback', image_url: '/images/cars/ritz.jpg', is_discontinued: true },
  'S-CROSS': { slug: 's-cross', body_type: 'Compact SUV', image_url: '/images/cars/s-cross.jpg', is_discontinued: true },
  'S-PRESSO': { slug: 's-presso', body_type: 'Hatchback', image_url: '/images/cars/s-presso.jpg', is_discontinued: false },
  'SUPER CARRY': { slug: 'super-carry', body_type: 'Commercial', image_url: '/images/cars/super-carry.jpg', is_discontinued: false },
  SWIFT: { slug: 'swift', body_type: 'Hatchback', image_url: '/images/cars/swift.jpg', is_discontinued: false },
  SX4: { slug: 'sx4', body_type: 'Sedan', image_url: '/images/cars/sx4.jpg', is_discontinued: true },
  VICTORIS: { slug: 'victoris', body_type: 'SUV', image_url: '/images/cars/victoris.jpg', is_discontinued: false },
  WagonR: { slug: 'wagon-r', body_type: 'Hatchback', image_url: '/images/cars/wagon-r.jpg', is_discontinued: false },
  XL6: { slug: 'xl6', body_type: 'MPV', image_url: '/images/cars/xl6.jpg', is_discontinued: false },
  'ZEN ESTILO': { slug: 'zen-estilo', body_type: 'Hatchback', image_url: '/images/cars/estilo.jpg', is_discontinued: true },
};

// Strict component-accurate studio image mapping for all 37 Part Types from update.txt
const PART_TYPE_MAP = {
  'ABS Actuator': {
    icon: 'Disc',
    img: '/images/parts/msgp/media_1e66c3d124744392957624eb0fd416208067d1555.jpg',
    fallback: '/images/parts/msgp/media_1e66c3d124744392957624eb0fd416208067d1555.jpg',
  },
  'Air Bag': {
    icon: 'Car',
    img: '/images/parts/airbag.jpg',
    fallback: '/images/parts/airbag.jpg',
  },
  'Air Filter': {
    icon: 'Wind',
    img: '/images/parts/air-filter.jpg',
    fallback: '/images/parts/air-filter.jpg',
  },
  'Brake Booster Assembly': {
    icon: 'Disc',
    img: '/images/parts/brake-booster.jpg',
    fallback: '/images/parts/brake-booster.jpg',
  },
  'Brake Caliper': {
    icon: 'Disc',
    img: '/images/parts/brake-caliper.jpg',
    fallback: '/images/parts/brake-caliper.jpg',
  },
  'Brake Caliper Grease': {
    icon: 'Sparkles',
    img: '/images/parts/msgp/media_16a369c25f4687bb5b1668e9cd8a890d2c6347434.jpg',
    fallback: '/images/parts/msgp/media_16a369c25f4687bb5b1668e9cd8a890d2c6347434.jpg',
  },
  'Brake Drum': {
    icon: 'Disc',
    img: '/images/parts/brake-drum.jpg',
    fallback: '/images/parts/brake-drum.jpg',
  },
  'Brake Master Cylinder': {
    icon: 'Disc',
    img: '/images/parts/msgp/media_1b014d785be36a9e242a3e39fc91bf5ac916c0599.jpg',
    fallback: '/images/parts/msgp/media_1b014d785be36a9e242a3e39fc91bf5ac916c0599.jpg',
  },
  'Brake Pad Set': {
    icon: 'Disc',
    img: '/images/parts/brake-pads.jpg',
    fallback: '/images/parts/brake-pads.jpg',
  },
  'Brake Shoe Set': {
    icon: 'Disc',
    img: '/images/parts/msgp/media_1c2101c763dead3f9def96f5a6e224ee86bbf96b3.jpg',
    fallback: '/images/parts/brake-drum.jpg',
  },
  'Braking Components': {
    icon: 'Disc',
    img: '/images/parts/msgp/media_17a4f855be68bb4456ab300c043a1fa6a34b5a7bc.jpg',
    fallback: '/images/parts/msgp/media_17a4f855be68bb4456ab300c043a1fa6a34b5a7bc.jpg',
  },
  'Caliper Pin': {
    icon: 'Wrench',
    img: '/images/parts/msgp/media_1d1f8ffdbb583b83246f93759533ae91afc1d5234.jpg',
    fallback: '/images/parts/brake-caliper.jpg',
  },
  'Clutch Cable': {
    icon: 'GitBranch',
    img: '/images/parts/msgp/media_141face7205225b501a1c7ee0e3119c89c8b74459.jpg',
    fallback: '/images/parts/msgp/media_141face7205225b501a1c7ee0e3119c89c8b74459.jpg',
  },
  'Clutch Cover Assembly': {
    icon: 'GitBranch',
    img: '/images/parts/clutch-kit.jpg',
    fallback: '/images/parts/clutch-kit.jpg',
  },
  'Clutch Disc': {
    icon: 'GitBranch',
    img: '/images/parts/clutch-kit.jpg',
    fallback: '/images/parts/clutch-kit.jpg',
  },
  'Clutch Pressure Set': {
    icon: 'GitBranch',
    img: '/images/parts/clutch-kit.jpg',
    fallback: '/images/parts/clutch-kit.jpg',
  },
  'Drain plug & gasket': {
    icon: 'Cog',
    img: '/images/parts/msgp/media_1850c1d3cc1cd8aee107a30d073f30ee7c37d364d.jpg',
    fallback: '/images/parts/msgp/media_1850c1d3cc1cd8aee107a30d073f30ee7c37d364d.jpg',
  },
  'Front Brake Disc': {
    icon: 'Disc',
    img: '/images/parts/brake-disc.jpg',
    fallback: '/images/parts/brake-disc.jpg',
  },
  'Front Bumper': {
    icon: 'Car',
    img: '/images/parts/front-bumper.jpg',
    fallback: '/images/parts/front-bumper.jpg',
  },
  'Front Suspension Arms': {
    icon: 'Sliders',
    img: '/images/parts/msgp/media_1db860d9f4f852bee06ee3eff0d3c73871988b024.jpg',
    fallback: '/images/parts/msgp/media_1db860d9f4f852bee06ee3eff0d3c73871988b024.jpg',
  },
  'Fuel Filter': {
    icon: 'Fuel',
    img: '/images/parts/fuel-filter.jpg',
    fallback: '/images/parts/fuel-filter.jpg',
  },
  'Fuel Filter Assembly': {
    icon: 'Fuel',
    img: '/images/parts/msgp/media_1fadd8135e90a9f80f0ec6cefe6973e8213f1c20d.jpg',
    fallback: '/images/parts/fuel-filter.jpg',
  },
  'Gear Cable': {
    icon: 'GitBranch',
    img: '/images/parts/msgp/media_141face7205225b501a1c7ee0e3119c89c8b74459.jpg',
    fallback: '/images/parts/msgp/media_141face7205225b501a1c7ee0e3119c89c8b74459.jpg',
  },
  'Glow Plug': {
    icon: 'Zap',
    img: '/images/parts/spark-plug.jpg',
    fallback: '/images/parts/spark-plug.jpg',
  },
  'Hand Brake Cable': {
    icon: 'Disc',
    img: '/images/parts/msgp/media_1dbca37e5a979827cf0624b40f360f854975228e7.jpg',
    fallback: '/images/parts/msgp/media_1dbca37e5a979827cf0624b40f360f854975228e7.jpg',
  },
  'Hand Brake Lever': {
    icon: 'Disc',
    img: '/images/parts/msgp/media_1d0dfa00dc23acf278b487f8566859b7804726803.jpg',
    fallback: '/images/parts/msgp/media_1d0dfa00dc23acf278b487f8566859b7804726803.jpg',
  },
  'Head Lamps': {
    icon: 'Zap',
    img: '/images/parts/headlight-assembly.jpg',
    fallback: '/images/parts/headlight-assembly.jpg',
  },
  'Oil Filter': {
    icon: 'Cog',
    img: '/images/parts/msgp/media_113021ff397bb1ab5274c12eabea05c8e0ca506e2.jpg',
    fallback: '/images/parts/oil-filter.jpg',
  },
  'Rear Brake Disc': {
    icon: 'Disc',
    img: '/images/parts/brake-disc.jpg',
    fallback: '/images/parts/brake-disc.jpg',
  },
  'Rear Shock Absorber': {
    icon: 'Sliders',
    img: '/images/parts/shock-absorber.jpg',
    fallback: '/images/parts/shock-absorber.jpg',
  },
  'Rear View Mirrors': {
    icon: 'Car',
    img: '/images/parts/side-mirror.jpg',
    fallback: '/images/parts/side-mirror.jpg',
  },
  'Repair Kits - Others': {
    icon: 'Wrench',
    img: '/images/parts/engine-oil-care.jpg',
    fallback: '/images/parts/engine-oil-care.jpg',
  },
  'Sliding Pin Set': {
    icon: 'Wrench',
    img: '/images/parts/msgp/media_1d1f8ffdbb583b83246f93759533ae91afc1d5234.jpg',
    fallback: '/images/parts/msgp/media_1d1f8ffdbb583b83246f93759533ae91afc1d5234.jpg',
  },
  'Spark Plug': {
    icon: 'Cog',
    img: '/images/parts/msgp/media_13720fbc89e8f117656d577a8be72167e68e2f301.jpg',
    fallback: '/images/parts/spark-plug.jpg',
  },
  'Tail Lamps': {
    icon: 'Zap',
    img: '/images/parts/tail-light.jpg',
    fallback: '/images/parts/tail-light.jpg',
  },
  'Water Pump Belt': {
    icon: 'Cog',
    img: '/images/parts/msgp/media_1e151f87bff094685998d081bc4873d579f38ea69.jpg',
    fallback: '/images/parts/timing-belt.jpg',
  },
  'Wheel Cylinder Assembly': {
    icon: 'Disc',
    img: '/images/parts/msgp/media_1c2101c763dead3f9def96f5a6e224ee86bbf96b3.jpg',
    fallback: '/images/parts/msgp/media_1c2101c763dead3f9def96f5a6e224ee86bbf96b3.jpg',
  },
};

function inferFuel(modelUpper, variant) {
  const v = variant.toUpperCase();
  if (/\b(CNG|S-CNG)\b/.test(v) || v.includes('CNG ')) return 'CNG';
  if (/\b(D13A|D15A|D16A|LDI|VDI|ZDI|ZDI\+|LDI\(O\)|VDI\(O\)|DIESEL|DDIS)\b/.test(v)) return 'Diesel';
  if (modelUpper === 'INVICTO' || /\b(STRONG HYBRID|E-CVT|ECVT)\b/.test(v)) return 'Strong Hybrid';
  return 'Petrol';
}

function inferTransmission(variant) {
  const v = variant.toUpperCase();
  if (/\b(AGS|5AGS|AMT)\b/.test(v)) return 'AGS / AMT';
  if (/\b(E-CVT|ECVT|CVT)\b/.test(v)) return 'e-CVT / CVT';
  if (/\b(4AT|6AT|AT)\b/.test(v)) return 'Automatic';
  return 'Manual';
}

// Compute per-model years & counts directly from update.txt (exact sheet Model name preserved!)
const modelIdxMap = new Map();
const carsOut = modelIndex.map((m, idx) => {
  const meta = MODEL_META[m.sheet_model];
  if (!meta) throw new Error(`Missing MODEL_META for ${m.sheet_model}`);
  modelIdxMap.set(m.sheet_model, idx);
  const rows = yearVariantRecords.filter((r) => r.model === m.sheet_model);
  let minY = 9999;
  let maxY = 0;
  let hasOpen = false;
  for (const r of rows) {
    if (r.year_from && r.year_from < minY) minY = r.year_from;
    if (r.year_to && r.year_to > maxY) maxY = r.year_to;
    if (!r.year_to) hasOpen = true;
  }
  return {
    id: `car-${meta.slug}`,
    sheet_model: m.sheet_model,
    name: m.sheet_model,
    slug: meta.slug,
    body_type: meta.body_type,
    image_url: meta.image_url,
    year_start: minY < 9999 ? minY : 2010,
    year_end: hasOpen ? null : maxY || null,
    is_discontinued: meta.is_discontinued,
    unique_parts: m.unique_parts,
    part_types: m.part_types,
    variant_matches: m.variant_matches,
    linked_photos: m.linked_photos,
    summary: `${m.unique_parts} unique parts • ${m.part_types} part types • ${m.variant_matches} variant matches`,
    display_order: idx + 1,
  };
});

// Build exact 37 Categories directly from update.txt Part type column
const partTypeCounts = new Map();
const realPoolByPartType = new Map();
for (const g of gallery) {
  partTypeCounts.set(g.part_type, (partTypeCounts.get(g.part_type) || 0) + 1);
  const mapped = marutiImageMap[g.part_number];
  if (mapped && mapped.local_url) {
    if (!realPoolByPartType.has(g.part_type)) realPoolByPartType.set(g.part_type, []);
    const arr = realPoolByPartType.get(g.part_type);
    if (!arr.includes(mapped.local_url)) arr.push(mapped.local_url);
  }
}

const categoriesOut = Object.keys(PART_TYPE_MAP)
  .sort((a, b) => a.localeCompare(b))
  .map((pt, idx) => {
    const info = PART_TYPE_MAP[pt];
    const realPool = realPoolByPartType.get(pt) || [];
    const catImage = realPool[0] || info.img;
    const slug = pt.toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '');
    const count = partTypeCounts.get(pt) || 0;
    return {
      id: `cat-${slug}`,
      name: pt,
      slug,
      description: `Genuine Maruti Suzuki ${pt} spare parts.`,
      image_url: catImage,
      icon_name: info.icon,
      display_order: idx + 1,
      is_active: true,
    };
  });

const catByPartType = new Map(categoriesOut.map((c) => [c.name, c]));

// Build variant dictionary & per-car variants
const variantStrings = [];
const variantIdxMap = new Map();
function getVariantIdx(v) {
  if (!variantIdxMap.has(v)) {
    variantIdxMap.set(v, variantStrings.length);
    variantStrings.push(v);
  }
  return variantIdxMap.get(v);
}

const carVariantsOut = [];
const seenCarVar = new Set();
for (const r of yearVariantRecords) {
  const cIdx = modelIdxMap.get(r.model);
  const car = carsOut[cIdx];
  const key = `${car.id}|${r.variant}`;
  if (!seenCarVar.has(key)) {
    seenCarVar.add(key);
    carVariantsOut.push({
      id: `var-${car.slug}-${seenCarVar.size}`,
      car_id: car.id,
      car_idx: cIdx,
      name: r.variant,
      fuel_type: inferFuel(r.model, r.variant),
      transmission: inferTransmission(r.variant),
    });
  }
}

// Build parts list:
// 1. Every part with a real downloaded Maruti Suzuki photo gets its exact local photo (/images/parts/msgp/...)
// 2. Parts without a photo on marutisuzuki.com rotate cleanly across THAT EXACT Part Type's real Maruti photos (+ studio fallback), never mismatched cross-category photos!
const partIdxMap = new Map();
const fallbackCursorByPt = new Map();
const frontDiscPool = realPoolByPartType.get('Front Brake Disc') || [];
const clutchCablePool = realPoolByPartType.get('Clutch Cable') || [];

const partsOut = gallery.map((g, idx) => {
  partIdxMap.set(g.part_number, idx);
  const cat = catByPartType.get(g.part_type);
  const ptMeta = PART_TYPE_MAP[g.part_type];
  if (!cat || !ptMeta) throw new Error(`Missing category for Part type: ${g.part_type}`);

  const scraped = marutiImageMap[g.part_number];
  const samePtPool = realPoolByPartType.get(g.part_type) || [];
  let fallbackPool = [...samePtPool];
  if (g.part_type === 'Rear Brake Disc') {
    fallbackPool = ['/images/parts/brake-disc.jpg', ...frontDiscPool];
  } else if (g.part_type === 'Gear Cable' && fallbackPool.length === 0) {
    fallbackPool = clutchCablePool.slice(0, 1);
  }
  if (!fallbackPool.includes(ptMeta.fallback)) {
    fallbackPool.push(ptMeta.fallback);
  }

  let assignedPrimary;
  if (scraped && scraped.local_url) {
    assignedPrimary = scraped.local_url;
  } else {
    const cursor = fallbackCursorByPt.get(g.part_type) || 0;
    assignedPrimary = fallbackPool[cursor % fallbackPool.length];
    fallbackCursorByPt.set(g.part_type, cursor + 1);
  }

  const remoteLinkedUrl = g.image_url || scraped?.remote_url || null;
  const fallbackImg = ptMeta.fallback;

  return {
    part_number: g.part_number,
    part_type: g.part_type,
    product_name: g.product_name,
    mrp_inr: g.mrp_inr,
    models_count: g.models_count,
    listed_models: g.listed_models,
    image_status: g.image_status,
    image_url: assignedPrimary,
    linked_image_url: remoteLinkedUrl,
    fallback_img: fallbackImg,
    product_url: g.product_url,
    category_id: cat.id,
    subcategory_id: null,
  };
});

// Build variant_count per model|part_number from Parts by Model
const variantCountMap = {};
for (const p of partsByModel) {
  variantCountMap[`${p.model}|${p.part_number}`] = p.variant_count;
}

// Build all 6,735 year-and-variant tuples
let nonStandardListed = 0;
const yvTuples = yearVariantRecords.map((r) => {
  const pIdx = partIdxMap.get(r.part_number);
  const cIdx = modelIdxMap.get(r.model);
  if (pIdx === undefined || cIdx === undefined) {
    throw new Error(`Missing ref in YV: ${r.model} | ${r.part_number}`);
  }
  const vIdx = getVariantIdx(r.variant);
  const expected = `${r.year_from ?? ''} - ${r.year_to ?? 'Till Present'} ${r.variant}`;
  if (r.listed !== expected) nonStandardListed++;
  return r.listed === expected
    ? [pIdx, cIdx, r.year_from, r.year_to, vIdx]
    : [pIdx, cIdx, r.year_from, r.year_to, vIdx, r.listed];
});

console.log(`Categories (exact Part types): ${categoriesOut.length}, Non-standard labels: ${nonStandardListed}`);

// Build distinct fuel types per car id
const carFuelsObj = {};
for (const cv of carVariantsOut) {
  if (!carFuelsObj[cv.car_id]) carFuelsObj[cv.car_id] = [];
  if (!carFuelsObj[cv.car_id].includes(cv.fuel_type)) {
    carFuelsObj[cv.car_id].push(cv.fuel_type);
  }
}

const lightContent = `// Lightweight core catalog for fast <1s Homepage boot (100% derived from update.txt)
import type { Car, CarGeneration, Category, Coupon, ShippingRule, Subcategory, WebsiteSettings } from '../types/database';

export interface SheetModelRaw {
  id: string;
  sheet_model: string;
  name: string;
  slug: string;
  body_type: string;
  image_url: string;
  year_start: number;
  year_end: number | null;
  is_discontinued: boolean;
  unique_parts: number;
  part_types: number;
  variant_matches: number;
  linked_photos: number;
  summary: string;
  display_order: number;
}

export const SEED_SETTINGS: WebsiteSettings = {
  id: 1,
  site_name: 'AutoParts Hub',
  tagline: 'Maruti Suzuki Genuine Spare Parts Marketplace',
  logo_url: '',
  favicon_url: '',
  support_phone: '+91 1800-000-0000',
  support_email: 'support@autopartshub.in',
  business_address: 'Plot 42, Auto Ancillary Industrial Area, Gurugram, Haryana 122015',
  gstin: 'Pending Live GSTIN Verification',
  social_links: { instagram: '', facebook: '', youtube: '', linkedin: '' },
  default_shipping_charge: 99,
  free_shipping_threshold: 1999,
  default_gst_rate: 18,
  cod_enabled: true,
  razorpay_enabled: false,
  return_policy_days: 7,
  homepage_hero_title: 'Find the Right Spare Part for Your Car',
  homepage_hero_subtitle:
    'Select your car model, year, and variant to browse verified spare parts.',
  footer_note:
    'AutoParts Hub — Complete spare parts data mapped by car model, part type, year, and variant.',
};

export const SEED_SHIPPING_RULES: ShippingRule[] = [
  { id: 'sr-110', pin_prefix: '110', region_name: 'Delhi NCR', base_charge: 69, free_shipping_threshold: 1499, estimated_days_min: 2, estimated_days_max: 3, cod_available: true, is_serviceable: true, courier_partner: 'Delhivery Express' },
  { id: 'sr-122', pin_prefix: '122', region_name: 'Gurugram / Haryana NCR', base_charge: 59, free_shipping_threshold: 1499, estimated_days_min: 1, estimated_days_max: 2, cod_available: true, is_serviceable: true, courier_partner: 'Bluedart Surface' },
  { id: 'sr-400', pin_prefix: '400', region_name: 'Mumbai Metro', base_charge: 79, free_shipping_threshold: 1999, estimated_days_min: 2, estimated_days_max: 4, cod_available: true, is_serviceable: true, courier_partner: 'Delhivery Surface' },
  { id: 'sr-560', pin_prefix: '560', region_name: 'Bengaluru Metro', base_charge: 89, free_shipping_threshold: 1999, estimated_days_min: 3, estimated_days_max: 5, cod_available: true, is_serviceable: true, courier_partner: 'Xpressbees Surface' },
  { id: 'sr-default', pin_prefix: 'DEFAULT', region_name: 'Rest of India', base_charge: 99, free_shipping_threshold: 1999, estimated_days_min: 4, estimated_days_max: 7, cod_available: true, is_serviceable: true, courier_partner: 'Delhivery Surface' },
];

export const SEED_COUPONS: Coupon[] = [
  { id: 'cpn-maruti10', code: 'MARUTI10', description: '10% off on orders above ₹999 (max ₹500)', discount_type: 'percentage', discount_value: 10, min_order_value: 999, max_discount: 500, usage_limit: 1000, used_count: 0, per_customer_limit: 3, starts_at: '2025-01-01T00:00:00Z', expires_at: null, is_active: true },
];

export const SHEET_MODELS: SheetModelRaw[] = ${JSON.stringify(carsOut, null, 2)};

export const SHEET_CAR_FUELS: Record<string, string[]> = ${JSON.stringify(carFuelsObj)};

export const SEED_CARS: Car[] = SHEET_MODELS.map((m) => ({
  id: m.id,
  name: m.name,
  slug: m.slug,
  body_type: m.body_type,
  image_url: m.image_url,
  summary: m.summary,
  year_start: m.year_start,
  year_end: m.year_end,
  is_discontinued: m.is_discontinued,
  is_active: true,
  display_order: m.display_order,
}));

export const SEED_GENERATIONS: CarGeneration[] = SHEET_MODELS.map((m) => ({
  id: \`gen-\${m.slug}-all\`,
  car_id: m.id,
  name: \`\${m.year_start}–\${m.year_end ?? 'Present'}\`,
  code: m.slug.slice(0, 4).toUpperCase(),
  year_from: m.year_start,
  year_to: m.year_end,
  is_active: true,
}));

export const SEED_CATEGORIES: Category[] = ${JSON.stringify(categoriesOut, null, 2)};

export const SEED_SUBCATEGORIES: Subcategory[] = [];
`;

fs.writeFileSync(OUTPUT_LIGHT_TS, lightContent, 'utf8');
console.log(`Wrote ${OUTPUT_LIGHT_TS} (${Math.round(fs.statSync(OUTPUT_LIGHT_TS).size / 1024)} KB)`);

const tsContent = `// Heavy part & compatibility catalog lazily loaded when browsing parts (${partsOut.length} unique parts, ${yvTuples.length} year-variant records)
// Do not edit manually; run node scripts/build_sheet_catalog.mjs to regenerate.

export interface SheetPartRaw {
  part_number: string;
  part_type: string;
  product_name: string;
  mrp_inr: number;
  models_count: number;
  listed_models: string;
  image_status: string;
  image_url: string;
  linked_image_url: string | null;
  fallback_img: string;
  product_url: string;
  category_id: string;
  subcategory_id: string | null;
}

export type SheetYvTuple = [
  partIdx: number,
  carIdx: number,
  yearFrom: number | null,
  yearTo: number | null,
  variantIdx: number,
  customListedLabel?: string,
];

export const SHEET_VARIANT_STRINGS: string[] = ${JSON.stringify(variantStrings)};

export const SHEET_CAR_VARIANTS = ${JSON.stringify(carVariantsOut)};

export const SHEET_PARTS: SheetPartRaw[] = ${JSON.stringify(partsOut, null, 2)};

export const SHEET_MODEL_PART_VARIANT_COUNTS: Record<string, number> = ${JSON.stringify(variantCountMap)};

export const SHEET_YEAR_VARIANT_TUPLES: SheetYvTuple[] = ${JSON.stringify(yvTuples)};
`;

fs.writeFileSync(OUTPUT_TS, tsContent, 'utf8');
console.log(`Wrote ${OUTPUT_TS} (${Math.round(fs.statSync(OUTPUT_TS).size / 1024)} KB)`);

// Generate Supabase SQL migration (006_sheet_catalog_sync.sql) & sync FULL_SUPABASE_SETUP.sql
const esc = (v) => (v === null || v === undefined ? 'NULL' : `'${String(v).replace(/'/g, "''")}'`);

const sqlParts = [];
sqlParts.push('-- ============================================================================');
sqlParts.push(`-- AutoParts Hub — Authoritative Catalog Sync (${carsOut.length} Models, ${categoriesOut.length} Exact Sheet Part-Type Categories, ${partsOut.length} Unique Parts, ${yvTuples.length} Year-Variant Fitment Rows)`);
sqlParts.push('-- Generated directly from update.txt');
sqlParts.push('-- ============================================================================');
sqlParts.push('');
sqlParts.push('-- 1. Sync 25 Exact Models from update.txt');
sqlParts.push(
  `UPDATE public.cars SET is_active = FALSE WHERE slug NOT IN (${carsOut.map((c) => esc(c.slug)).join(', ')});`
);
sqlParts.push(
  'INSERT INTO public.cars (name, slug, body_type, image_url, summary, year_start, year_end, is_discontinued, is_active, display_order)'
);
sqlParts.push('VALUES');
sqlParts.push(
  carsOut
    .map(
      (c) =>
        `  (${esc(c.name)}, ${esc(c.slug)}, ${esc(c.body_type)}, ${esc(c.image_url)}, ${esc(c.summary)}, ${c.year_start}, ${c.year_end ?? 'NULL'}, ${c.is_discontinued ? 'TRUE' : 'FALSE'}, TRUE, ${c.display_order})`
    )
    .join(',\n')
);
sqlParts.push(
  'ON CONFLICT (slug) DO UPDATE SET name = EXCLUDED.name, body_type = EXCLUDED.body_type, image_url = EXCLUDED.image_url, summary = EXCLUDED.summary, year_start = EXCLUDED.year_start, year_end = EXCLUDED.year_end, is_discontinued = EXCLUDED.is_discontinued, is_active = TRUE, display_order = EXCLUDED.display_order;'
);
sqlParts.push('');
sqlParts.push('-- 2. Generations & Exact Variants per Model');
sqlParts.push(
  `INSERT INTO public.car_generations (car_id, name, code, year_from, year_to, is_active)
SELECT c.id, c.year_start::text || '–' || COALESCE(c.year_end::text, 'Present'), upper(left(replace(c.slug, '-', ''), 4)), c.year_start, c.year_end, TRUE
FROM public.cars c
WHERE c.is_active = TRUE
  AND NOT EXISTS (SELECT 1 FROM public.car_generations g WHERE g.car_id = c.id);`
);
sqlParts.push('');
sqlParts.push(
  `WITH v_data(car_slug, v_name, fuel_type, transmission) AS (
  VALUES
${carVariantsOut
  .map((v) => {
    const car = carsOut[v.car_idx];
    return `    (${esc(car.slug)}, ${esc(v.name)}, ${esc(v.fuel_type)}, ${esc(v.transmission)})`;
  })
  .join(',\n')}
)
INSERT INTO public.car_variants (car_id, generation_id, name, fuel_type, engine_spec, transmission, is_active)
SELECT c.id, (SELECT g.id FROM public.car_generations g WHERE g.car_id = c.id ORDER BY g.year_from ASC LIMIT 1), v.v_name, v.fuel_type, c.name || ' ' || v.v_name, v.transmission, TRUE
FROM v_data v
JOIN public.cars c ON c.slug = v.car_slug
WHERE NOT EXISTS (SELECT 1 FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = v.v_name);`
);
sqlParts.push('');
sqlParts.push('-- 3. Sync 37 Exact Part Type Categories directly from update.txt');
sqlParts.push(
  `UPDATE public.categories SET is_active = FALSE WHERE slug NOT IN (${categoriesOut.map((c) => esc(c.slug)).join(', ')});`
);
sqlParts.push(
  'INSERT INTO public.categories (name, slug, description, image_url, icon_name, display_order, is_active)'
);
sqlParts.push('VALUES');
sqlParts.push(
  categoriesOut
    .map(
      (c) =>
        `  (${esc(c.name)}, ${esc(c.slug)}, ${esc(c.description)}, ${esc(c.image_url)}, ${esc(c.icon_name)}, ${c.display_order}, TRUE)`
    )
    .join(',\n')
);
sqlParts.push(
  'ON CONFLICT (slug) DO UPDATE SET name = EXCLUDED.name, description = EXCLUDED.description, image_url = EXCLUDED.image_url, icon_name = EXCLUDED.icon_name, display_order = EXCLUDED.display_order, is_active = TRUE;'
);
sqlParts.push('');
sqlParts.push('-- 4. Sync 339 Genuine Spare Parts, Images & Inventory');
sqlParts.push(
  `UPDATE public.products SET status = 'archived' WHERE is_demo = TRUE OR internal_sku NOT IN (${partsOut.map((p) => esc(`MSGP-${p.part_number}`)).join(', ')});`
);
sqlParts.push(
  `WITH p_data(name, slug, description, internal_sku, oem_number, manufacturer_part_number, cat_slug, selling_price, product_type, specs, is_featured, popularity_score, primary_img, fallback_img) AS (
  VALUES
${partsOut
  .map((p) => {
    const cat = catByPartType.get(p.part_type);
    const cleanSlug = `${p.product_name.toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '')}-${p.part_number.toLowerCase().replace(/[^a-z0-9]+/g, '')}`;
    const desc = `${p.product_name} (${p.part_type}) — Part No: ${p.part_number}. Compatible models: ${p.listed_models}.`;
    const specsObj = {
      'Part Number': p.part_number,
      'Part Type': p.part_type,
      'Listed Models': p.listed_models,
      'Models Count': String(p.models_count),
      'Image Status': p.image_status,
      'Source URL': p.product_url,
      ...(p.linked_image_url ? { 'Linked Photo URL': p.linked_image_url } : {}),
    };
    const hasLinked = Boolean(p.linked_image_url);
    const primaryImg = p.image_url;
    const pop = Math.min(100, 60 + p.models_count * 5 + (hasLinked ? 15 : 0));
    const feat = hasLinked || p.models_count >= 4 ? 'TRUE' : 'FALSE';
    return `    (${esc(p.product_name)}, ${esc(cleanSlug)}, ${esc(desc)}, ${esc(`MSGP-${p.part_number}`)}, ${esc(p.part_number)}, ${esc(p.part_number)}, ${esc(cat.slug)}, ${p.mrp_inr}, ${esc(p.part_type)}, ${esc(JSON.stringify(specsObj))}::jsonb, ${feat}, ${pop}, ${esc(primaryImg)}, ${esc(p.fallback_img)})`;
  })
  .join(',\n')}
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
  specifications = EXCLUDED.specifications, status = 'active', is_featured = EXCLUDED.is_featured, is_demo = FALSE;`
);
sqlParts.push('');
sqlParts.push(
  `DELETE FROM public.product_images WHERE product_id IN (SELECT id FROM public.products WHERE internal_sku LIKE 'MSGP-%');`
);
sqlParts.push(
  `WITH p_imgs(internal_sku, image_url, alt_text, is_primary, sort_order) AS (
  VALUES
${partsOut
  .flatMap((p) => {
    const rows = [
      `    (${esc(`MSGP-${p.part_number}`)}, ${esc(p.image_url)}, ${esc(`${p.product_name} (${p.part_number})`)}, TRUE, 1)`,
    ];
    if (p.image_url !== p.fallback_img) {
      rows.push(
        `    (${esc(`MSGP-${p.part_number}`)}, ${esc(p.fallback_img)}, ${esc(`${p.product_name} Studio Fallback`)}, FALSE, 2)`
      );
    }
    return rows;
  })
  .join(',\n')}
)
INSERT INTO public.product_images (product_id, image_url, alt_text, is_primary, sort_order)
SELECT pr.id, pi.image_url, pi.alt_text, pi.is_primary, pi.sort_order
FROM p_imgs pi
JOIN public.products pr ON pr.internal_sku = pi.internal_sku;`
);
sqlParts.push('');
sqlParts.push(
  `INSERT INTO public.inventory (product_id, stock_quantity, min_stock_level)
SELECT p.id, 20, 5
FROM public.products p
WHERE p.internal_sku LIKE 'MSGP-%'
  AND NOT EXISTS (SELECT 1 FROM public.inventory inv WHERE inv.product_id = p.id);`
);
sqlParts.push('');
const catalogHeadSql = sqlParts.join('\n');

const yvRowSqlLines = yvTuples.map((t) => {
  const [pIdx, cIdx, yf, yt, vIdx, customLabel] = t;
  const part = partsOut[pIdx];
  const car = carsOut[cIdx];
  const vName = variantStrings[vIdx];
  const fuel = inferFuel(car.sheet_model, vName);
  const label = customLabel || `${yf ?? ''} - ${yt ?? 'Till Present'} ${vName}`;
  return `    (${esc(`MSGP-${part.part_number}`)}, ${esc(car.slug)}, ${esc(vName)}, ${yf ?? 'NULL'}, ${yt ?? 'NULL'}, ${esc(fuel)}, ${esc(label)})`;
});

function buildCompatBatchSql(rows, includeDelete) {
  const out = [];
  if (includeDelete) {
    out.push('-- Replace exact Year & Variant Compatibility for imported MSGP parts');
    out.push(
      `DELETE FROM public.product_compatibility WHERE product_id IN (SELECT id FROM public.products WHERE internal_sku LIKE 'MSGP-%');`
    );
  }
  out.push(
    `WITH yv_data(sku, car_slug, variant_name, year_from, year_to, fuel_type, notes) AS (
  VALUES
${rows.join(',\n')}
)
INSERT INTO public.product_compatibility (product_id, car_id, generation_id, variant_id, year_from, year_to, fuel_type, notes, is_verified)
SELECT
  p.id,
  c.id,
  (SELECT g.id FROM public.car_generations g WHERE g.car_id = c.id LIMIT 1),
  (SELECT cv.id FROM public.car_variants cv WHERE cv.car_id = c.id AND cv.name = yv.variant_name LIMIT 1),
  yv.year_from,
  yv.year_to,
  yv.fuel_type,
  yv.notes,
  TRUE
FROM yv_data yv
JOIN public.products p ON p.internal_sku = yv.sku
JOIN public.cars c ON c.slug = yv.car_slug
WHERE NOT EXISTS (
  SELECT 1 FROM public.product_compatibility ex
  WHERE ex.product_id = p.id
    AND ex.car_id = c.id
    AND COALESCE(ex.notes, '') = COALESCE(yv.notes, '')
);`
  );
  return out.join('\n');
}

const fullCompatSql = buildCompatBatchSql(yvRowSqlLines, true);
const sqlText = `${catalogHeadSql}\n-- 5. Replace exact Year & Variant Compatibility for imported MSGP parts (${yvRowSqlLines.length} records)\n${fullCompatSql}\n`;
const MIGRATION_PATH = path.join(WORKSPACE, 'supabase', 'migrations', '006_sheet_catalog_sync.sql');
fs.writeFileSync(MIGRATION_PATH, sqlText, 'utf8');
console.log(`Wrote ${MIGRATION_PATH} (${Math.round(fs.statSync(MIGRATION_PATH).size / 1024)} KB)`);

const m001 = fs.readFileSync(path.join(WORKSPACE, 'supabase', 'migrations', '001_schema.sql'), 'utf8');
const m002 = fs.readFileSync(path.join(WORKSPACE, 'supabase', 'migrations', '002_rls_and_functions.sql'), 'utf8');
const m003 = fs.readFileSync(path.join(WORKSPACE, 'supabase', 'migrations', '003_seed.sql'), 'utf8');
const m004 = fs.readFileSync(path.join(WORKSPACE, 'supabase', 'migrations', '004_storage.sql'), 'utf8');

const adminPromoFooter = [
  '-- ============================================================================',
  '-- OPTIONAL ADMIN SETUP: After registering an account via Supabase Auth,',
  '-- run this command with your admin email to grant full Admin Panel access:',
  "-- UPDATE public.users SET role_id = (SELECT id FROM public.roles WHERE name = 'super_admin') WHERE email = 'admin@autopartshub.in';",
  '-- ============================================================================',
  '',
].join('\n');

const part1Sql = [
  '-- ============================================================================',
  '-- AutoParts Hub — SUPABASE SETUP PART 1 OF 3 (Run FIRST in SQL Editor)',
  '-- Schema + RLS + Atomic RPCs + Storage + Roles/Settings + 25 Cars +',
  '-- 390 Variants + 37 Categories + 339 Spare Parts + 637 Images + Inventory',
  '-- ============================================================================',
  '',
  m001.trim(),
  '',
  m002.trim(),
  '',
  m003.trim(),
  '',
  m004.trim(),
  '',
  catalogHeadSql.trim(),
  '',
].join('\n');

const halfIdx = Math.ceil(yvRowSqlLines.length / 2);
const part2Rows = yvRowSqlLines.slice(0, halfIdx);
const part3Rows = yvRowSqlLines.slice(halfIdx);

const part2Sql = [
  '-- ============================================================================',
  `-- AutoParts Hub — SUPABASE SETUP PART 2 OF 3 (Run SECOND, after Part 1)`,
  `-- Inserts Year-Variant Fitment Batch 1 of 2 (${part2Rows.length} of ${yvRowSqlLines.length} rows)`,
  '-- ============================================================================',
  '',
  buildCompatBatchSql(part2Rows, true),
  '',
].join('\n');

const part3Sql = [
  '-- ============================================================================',
  `-- AutoParts Hub — SUPABASE SETUP PART 3 OF 3 (Run THIRD, after Part 2)`,
  `-- Inserts Year-Variant Fitment Batch 2 of 2 (${part3Rows.length} of ${yvRowSqlLines.length} rows)`,
  '-- ============================================================================',
  '',
  buildCompatBatchSql(part3Rows, false),
  '',
  adminPromoFooter,
].join('\n');

const p1Path = path.join(WORKSPACE, 'supabase', 'SETUP_PART_1_SCHEMA_AND_CORE_SEED.sql');
const p2Path = path.join(WORKSPACE, 'supabase', 'SETUP_PART_2_COMPATIBILITY_1.sql');
const p3Path = path.join(WORKSPACE, 'supabase', 'SETUP_PART_3_COMPATIBILITY_2.sql');
fs.writeFileSync(p1Path, part1Sql, 'utf8');
fs.writeFileSync(p2Path, part2Sql, 'utf8');
fs.writeFileSync(p3Path, part3Sql, 'utf8');
console.log(`Wrote Part 1: ${p1Path} (${Math.round(fs.statSync(p1Path).size / 1024)} KB)`);
console.log(`Wrote Part 2: ${p2Path} (${Math.round(fs.statSync(p2Path).size / 1024)} KB)`);
console.log(`Wrote Part 3: ${p3Path} (${Math.round(fs.statSync(p3Path).size / 1024)} KB)`);

const assembledFullSql = [
  '-- ============================================================================',
  '-- AutoParts Hub — Complete Production Supabase Setup & Live Catalog Seed',
  '-- Includes Schema + RLS + Atomic RPCs + Storage + Exact 25 Cars / 37 Categories /',
  '-- 390 Variants / 339 Genuine Parts / 637 Images / 6,735 Year-Variant Fitment Rows',
  '-- Cart & Wishlist are stored strictly in browser localStorage.',
  '-- Safe & Idempotent: can be executed cleanly via psql CLI (or use SETUP_PART_1/2/3 in SQL Editor).',
  '-- ============================================================================',
  '',
  '-- === BEGIN 001_schema.sql ===',
  m001.trim(),
  '',
  '-- === BEGIN 002_rls_and_functions.sql ===',
  m002.trim(),
  '',
  '-- === BEGIN 003_seed.sql ===',
  m003.trim(),
  '',
  '-- === BEGIN 004_storage.sql ===',
  m004.trim(),
  '',
  '-- === BEGIN 006_sheet_catalog_sync.sql ===',
  sqlText.trim(),
  '',
  adminPromoFooter,
].join('\n');

fs.writeFileSync(OUTPUT_SQL, assembledFullSql, 'utf8');
console.log(`Rebuilt ${OUTPUT_SQL} cleanly (${Math.round(fs.statSync(OUTPUT_SQL).size / 1024)} KB)`);
