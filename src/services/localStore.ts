import {
  SEED_CARS,
  SEED_CATEGORIES,
  SEED_COUPONS,
  SEED_GENERATIONS,
  SEED_SETTINGS,
  SEED_SHIPPING_RULES,
  SEED_SUBCATEGORIES,
} from '../data/lightCatalog.ts';
import { calculateCartTotals, findShippingRuleForPin } from '../lib/pricing.ts';
import type {
  Address,
  Car,
  CarGeneration,
  CarVariant,
  Category,
  Coupon,
  InventoryTransaction,
  Order,
  OrderStatus,
  Product,
  ReturnRequest,
  Review,
  Shipment,
  ShippingRule,
  Subcategory,
  SupportRequest,
  UserProfile,
  VehicleConfiguration,
  WebsiteSettings,
} from '../types/database';

const STORAGE_KEY = 'autoparts_hub_preview_state_v14';

export interface PreviewDatabase {
  users: (UserProfile & { passwordHash?: string })[];
  currentUserId: string | null;
  cars: Car[];
  generations: CarGeneration[];
  variants: CarVariant[];
  configurations: VehicleConfiguration[];
  categories: Category[];
  subcategories: Subcategory[];
  products: Product[];
  inventoryTransactions: InventoryTransaction[];
  wishlists: Record<string, string[]>;
  addresses: Address[];
  orders: Order[];
  coupons: Coupon[];
  shippingRules: ShippingRule[];
  reviews: Review[];
  returns: ReturnRequest[];
  supportRequests: SupportRequest[];
  adminLogs: { id: string; admin_email: string; action: string; entity_type: string; entity_id: string; created_at: string }[];
  settings: WebsiteSettings;
}

interface HeavyCatalogModule {
  SEED_PRODUCTS: Product[];
  SEED_VARIANTS: CarVariant[];
  SEED_CONFIGURATIONS: VehicleConfiguration[];
  SEED_PRODUCT_BY_ID: Map<string, Product>;
}

let heavyModCache: HeavyCatalogModule | null = null;
let heavyModPromise: Promise<HeavyCatalogModule> | null = null;

async function getHeavyCatalog(): Promise<HeavyCatalogModule> {
  if (heavyModCache) return heavyModCache;
  if (!heavyModPromise) {
    heavyModPromise = import('../data/seedCatalog.ts').then((m) => {
      heavyModCache = {
        SEED_PRODUCTS: m.SEED_PRODUCTS,
        SEED_VARIANTS: m.SEED_VARIANTS,
        SEED_CONFIGURATIONS: m.SEED_CONFIGURATIONS,
        SEED_PRODUCT_BY_ID: new Map(m.SEED_PRODUCTS.map((p) => [p.id, p])),
      };
      return heavyModCache;
    });
  }
  return heavyModPromise;
}

function createInitialDb(heavy: HeavyCatalogModule): PreviewDatabase {
  return {
    users: [],
    currentUserId: null,
    cars: SEED_CARS,
    generations: SEED_GENERATIONS,
    variants: heavy.SEED_VARIANTS,
    configurations: heavy.SEED_CONFIGURATIONS,
    categories: SEED_CATEGORIES,
    subcategories: SEED_SUBCATEGORIES,
    products: heavy.SEED_PRODUCTS,
    inventoryTransactions: [],
    wishlists: {},
    addresses: [],
    orders: [],
    coupons: SEED_COUPONS,
    shippingRules: SEED_SHIPPING_RULES,
    reviews: [],
    returns: [],
    supportRequests: [],
    adminLogs: [],
    settings: SEED_SETTINGS,
  };
}

interface PersistedPreviewDelta {
  users: (UserProfile & { passwordHash?: string })[];
  currentUserId: string | null;
  stockByProductId: Record<string, { stock_quantity: number; min_stock_level: number }>;
  customProducts: Product[];
  deletedProductIds: string[];
  cars?: Car[];
  generations?: CarGeneration[];
  variants?: CarVariant[];
  configurations?: VehicleConfiguration[];
  categories?: Category[];
  subcategories?: Subcategory[];
  inventoryTransactions: InventoryTransaction[];
  wishlists: Record<string, string[]>;
  addresses: Address[];
  orders: Order[];
  coupons: Coupon[];
  shippingRules: ShippingRule[];
  reviews: Review[];
  returns: ReturnRequest[];
  supportRequests: SupportRequest[];
  adminLogs: { id: string; admin_email: string; action: string; entity_type: string; entity_id: string; created_at: string }[];
  settings: WebsiteSettings;
}

let cachedDb: PreviewDatabase | null = null;
let lastRawSnapshot: string | null = null;
let persistTimer: ReturnType<typeof setTimeout> | null = null;

if (typeof window !== 'undefined' && typeof window.addEventListener === 'function') {
  window.addEventListener('storage', (e) => {
    if (e.key === STORAGE_KEY) {
      cachedDb = null;
      lastRawSnapshot = null;
    }
  });
}

function buildDelta(db: PreviewDatabase): PersistedPreviewDelta {
  const stockByProductId: Record<string, { stock_quantity: number; min_stock_level: number }> = {};
  const customProducts: Product[] = [];
  const currentIds = new Set<string>();
  const seedProducts = heavyModCache?.SEED_PRODUCTS || [];
  const seedMap = heavyModCache?.SEED_PRODUCT_BY_ID || new Map<string, Product>();

  for (const p of db.products) {
    currentIds.add(p.id);
    const seed = seedMap.get(p.id);
    const isModifiedSeed =
      seed &&
      (p.name !== seed.name ||
        p.slug !== seed.slug ||
        p.description !== seed.description ||
        p.internal_sku !== seed.internal_sku ||
        p.oem_number !== seed.oem_number ||
        p.category_id !== seed.category_id ||
        p.brand !== seed.brand ||
        p.purchase_price !== seed.purchase_price ||
        p.selling_price !== seed.selling_price ||
        p.discount_percent !== seed.discount_percent ||
        p.gst_rate !== seed.gst_rate ||
        p.status !== seed.status ||
        p.is_featured !== seed.is_featured ||
        p.images !== seed.images ||
        p.compatibility !== seed.compatibility);

    if (!seed || isModifiedSeed) {
      customProducts.push(p);
    } else if (
      p.inventory.stock_quantity !== seed.inventory.stock_quantity ||
      p.inventory.min_stock_level !== seed.inventory.min_stock_level
    ) {
      stockByProductId[p.id] = {
        stock_quantity: p.inventory.stock_quantity,
        min_stock_level: p.inventory.min_stock_level,
      };
    }
  }

  const deletedProductIds = seedProducts.filter((sp) => !currentIds.has(sp.id)).map((sp) => sp.id);

  return {
    users: db.users,
    currentUserId: db.currentUserId,
    stockByProductId,
    customProducts,
    deletedProductIds,
    cars: db.cars !== SEED_CARS ? db.cars : undefined,
    generations: db.generations !== SEED_GENERATIONS ? db.generations : undefined,
    variants: heavyModCache && db.variants !== heavyModCache.SEED_VARIANTS ? db.variants : undefined,
    configurations: heavyModCache && db.configurations !== heavyModCache.SEED_CONFIGURATIONS ? db.configurations : undefined,
    categories: db.categories !== SEED_CATEGORIES ? db.categories : undefined,
    subcategories: db.subcategories !== SEED_SUBCATEGORIES ? db.subcategories : undefined,
    inventoryTransactions: db.inventoryTransactions,
    wishlists: db.wishlists,
    addresses: db.addresses,
    orders: db.orders,
    coupons: db.coupons,
    shippingRules: db.shippingRules,
    reviews: db.reviews,
    returns: db.returns,
    supportRequests: db.supportRequests,
    adminLogs: db.adminLogs,
    settings: db.settings,
  };
}

function hydrateFromDelta(delta: PersistedPreviewDelta, heavy: HeavyCatalogModule): PreviewDatabase {
  const deletedSet = new Set(delta.deletedProductIds || []);
  const stockOverrides = delta.stockByProductId || {};
  const customMap = new Map((delta.customProducts || []).map((p) => [p.id, p]));

  const products: Product[] = [];
  for (const sp of heavy.SEED_PRODUCTS) {
    if (deletedSet.has(sp.id)) continue;
    if (customMap.has(sp.id)) {
      products.push(customMap.get(sp.id)!);
      customMap.delete(sp.id);
      continue;
    }
    const ov = stockOverrides[sp.id];
    if (ov) {
      products.push({
        ...sp,
        inventory: {
          ...sp.inventory,
          stock_quantity: ov.stock_quantity,
          min_stock_level: ov.min_stock_level,
        },
      });
    } else {
      products.push(sp);
    }
  }
  for (const cp of customMap.values()) {
    products.unshift(cp);
  }

  return {
    users: delta.users || [],
    currentUserId: delta.currentUserId || null,
    cars: delta.cars || SEED_CARS,
    generations: delta.generations || SEED_GENERATIONS,
    variants: delta.variants || heavy.SEED_VARIANTS,
    configurations: delta.configurations || heavy.SEED_CONFIGURATIONS,
    categories: delta.categories || SEED_CATEGORIES,
    subcategories: delta.subcategories || SEED_SUBCATEGORIES,
    products,
    inventoryTransactions: delta.inventoryTransactions || [],
    wishlists: delta.wishlists || {},
    addresses: delta.addresses || [],
    orders: delta.orders || [],
    coupons: delta.coupons || SEED_COUPONS,
    shippingRules: delta.shippingRules || SEED_SHIPPING_RULES,
    reviews: delta.reviews || [],
    returns: delta.returns || [],
    supportRequests: delta.supportRequests || [],
    adminLogs: delta.adminLogs || [],
    settings: delta.settings || SEED_SETTINGS,
  };
}

// Fast light readers that avoid downloading heavy parts catalog on Homepage
function readDeltaSync(): Partial<PersistedPreviewDelta> | null {
  try {
    const raw = localStorage.getItem(STORAGE_KEY);
    return raw ? (JSON.parse(raw) as Partial<PersistedPreviewDelta>) : null;
  } catch {
    return null;
  }
}

export function loadCarsLight(): Car[] {
  if (cachedDb) return cachedDb.cars;
  return readDeltaSync()?.cars || SEED_CARS;
}

export function loadCategoriesLight(): { categories: Category[]; subcategories: Subcategory[] } {
  if (cachedDb) return { categories: cachedDb.categories, subcategories: cachedDb.subcategories };
  const delta = readDeltaSync();
  return {
    categories: delta?.categories || SEED_CATEGORIES,
    subcategories: delta?.subcategories || SEED_SUBCATEGORIES,
  };
}

export function loadSettingsLight(): WebsiteSettings {
  if (cachedDb) return cachedDb.settings;
  return readDeltaSync()?.settings || SEED_SETTINGS;
}

export function loadCurrentUserLight(): UserProfile | null {
  if (cachedDb) {
    if (!cachedDb.currentUserId) return null;
    return cachedDb.users.find((u) => u.id === cachedDb!.currentUserId) || null;
  }
  const delta = readDeltaSync();
  if (!delta?.currentUserId || !delta.users) return null;
  return delta.users.find((u) => u.id === delta.currentUserId) || null;
}

export async function loadPreviewDb(): Promise<PreviewDatabase> {
  const heavy = await getHeavyCatalog();
  try {
    localStorage.removeItem('autoparts_hub_preview_db_v4');
    localStorage.removeItem('autoparts_hub_preview_db_v5');
    localStorage.removeItem('autoparts_hub_preview_state_v7');
    localStorage.removeItem('autoparts_hub_preview_state_v8');
    localStorage.removeItem('autoparts_hub_preview_state_v9');
    localStorage.removeItem('autoparts_hub_preview_state_v10');
    localStorage.removeItem('autoparts_hub_preview_state_v11');
    const raw = localStorage.getItem(STORAGE_KEY);
    if (cachedDb && raw === lastRawSnapshot) {
      return cachedDb;
    }
    lastRawSnapshot = raw;
    if (!raw) {
      cachedDb = cachedDb || createInitialDb(heavy);
      return cachedDb;
    }
    const delta = JSON.parse(raw) as PersistedPreviewDelta;
    cachedDb = hydrateFromDelta(delta, heavy);
    return cachedDb;
  } catch {
    cachedDb = cachedDb || createInitialDb(heavy);
    return cachedDb;
  }
}

function flushPreviewDb(db: PreviewDatabase): void {
  try {
    const delta = buildDelta(db);
    const raw = JSON.stringify(delta);
    localStorage.setItem(STORAGE_KEY, raw);
    lastRawSnapshot = raw;
  } catch {
    // Ignore storage quota errors
  }
}

export function savePreviewDb(db: PreviewDatabase, immediate = false): void {
  cachedDb = db;
  if (persistTimer) {
    clearTimeout(persistTimer);
    persistTimer = null;
  }
  if (immediate) {
    flushPreviewDb(db);
    return;
  }
  persistTimer = setTimeout(() => {
    flushPreviewDb(db);
  }, 50);
}

export function newId(prefix: string): string {
  if (typeof crypto !== 'undefined' && crypto.randomUUID) {
    return `${prefix}-${crypto.randomUUID()}`;
  }
  return `${prefix}-${Date.now()}-${Math.random().toString(36).slice(2, 8)}`;
}

export function placeOrderLocal(
  db: PreviewDatabase,
  payload: {
    customer_name: string;
    customer_email: string;
    customer_phone: string;
    shipping_address: Order['shipping_address'];
    items: { product_id: string; quantity: number }[];
    payment_method: 'cod' | 'razorpay';
    coupon_code?: string | null;
  }
): Order {
  if (!payload.items.length) {
    throw new Error('Your cart is empty.');
  }
  if (payload.payment_method === 'cod' && !db.settings.cod_enabled) {
    throw new Error('Cash on Delivery is currently disabled.');
  }

  const rule = findShippingRuleForPin(payload.shipping_address.pin_code, db.shippingRules);
  if (rule && !rule.is_serviceable) {
    throw new Error(`Delivery is not available for PIN code ${payload.shipping_address.pin_code}.`);
  }
  if (payload.payment_method === 'cod' && rule && !rule.cod_available) {
    throw new Error(`Cash on Delivery is not available for PIN code ${payload.shipping_address.pin_code}.`);
  }

  const lineInputs: { product: Product; quantity: number }[] = [];
  for (const item of payload.items) {
    const prod = db.products.find((p) => p.id === item.product_id && p.status === 'active');
    if (!prod) {
      throw new Error('One of the selected parts is no longer available.');
    }
    if (item.quantity <= 0) {
      throw new Error('Invalid quantity.');
    }
    if (prod.inventory.stock_quantity < item.quantity) {
      throw new Error(`Insufficient stock for ${prod.name} (available: ${prod.inventory.stock_quantity}).`);
    }
    lineInputs.push({ product: prod, quantity: item.quantity });
  }

  let coupon: Coupon | null = null;
  if (payload.coupon_code) {
    const found = db.coupons.find(
      (c) => c.code.toUpperCase() === payload.coupon_code!.trim().toUpperCase() && c.is_active
    );
    if (!found) throw new Error('Invalid or inactive coupon code.');
    coupon = found;
  }

  const totals = calculateCartTotals(lineInputs, coupon, db.settings, rule);
  const now = new Date().toISOString();
  const orderId = newId('ord');
  const orderNumber = `APH-${now.slice(2, 10).replace(/-/g, '')}-${Math.random().toString(36).slice(2, 8).toUpperCase()}`;

  const orderItems = lineInputs.map(({ product, quantity }) => {
    const unitPrice = Math.round(product.selling_price * (1 - product.discount_percent / 100) * 100) / 100;
    const lineTotal = Math.round(unitPrice * quantity * 100) / 100;
    const taxAmount = Math.round((lineTotal - lineTotal / (1 + product.gst_rate / 100)) * 100) / 100;
    return {
      id: newId('oi'),
      order_id: orderId,
      product_id: product.id,
      product_name: product.name,
      internal_sku: product.internal_sku,
      oem_number: product.oem_number,
      image_url: product.images[0]?.image_url || null,
      quantity,
      unit_price: unitPrice,
      gst_rate: product.gst_rate,
      tax_amount: taxAmount,
      line_total: lineTotal,
    };
  });

  // Deduct stock atomically
  for (const { product, quantity } of lineInputs) {
    const before = product.inventory.stock_quantity;
    const after = before - quantity;
    product.inventory.stock_quantity = after;
    product.inventory.updated_at = now;
    db.inventoryTransactions.unshift({
      id: newId('itx'),
      product_id: product.id,
      product_name: product.name,
      internal_sku: product.internal_sku,
      transaction_type: 'order_deduct',
      quantity_change: -quantity,
      stock_before: before,
      stock_after: after,
      notes: `Reserved for order ${orderNumber}`,
      created_at: now,
    });
  }

  if (coupon && totals.couponDiscount > 0) {
    coupon.used_count += 1;
  }

  const order: Order = {
    id: orderId,
    order_number: orderNumber,
    user_id: db.currentUserId,
    customer_name: payload.customer_name,
    customer_email: payload.customer_email,
    customer_phone: payload.customer_phone,
    shipping_address: payload.shipping_address,
    subtotal: totals.subtotal,
    discount_amount: totals.couponDiscount,
    shipping_charge: totals.shippingCharge,
    tax_amount: totals.taxIncluded,
    total_amount: totals.finalTotal,
    coupon_code: coupon ? coupon.code : null,
    payment_method: payload.payment_method,
    payment_status: 'pending',
    order_status: 'Order Placed' as OrderStatus,
    internal_notes: null,
    created_at: now,
    updated_at: now,
    items: orderItems,
    history: [
      {
        id: newId('osh'),
        order_id: orderId,
        status: 'Order Placed',
        note: `Order submitted via ${payload.payment_method.toUpperCase()}`,
        created_at: now,
      },
    ],
    shipment: null,
    payment: {
      id: newId('pmt'),
      order_id: orderId,
      provider: payload.payment_method,
      razorpay_order_id: null,
      razorpay_payment_id: null,
      amount: totals.finalTotal,
      currency: 'INR',
      status: 'pending',
      method_detail: null,
      verified_at: null,
      created_at: now,
    },
  };

  db.orders.unshift(order);
  savePreviewDb(db, true);
  return order;
}

export function adjustInventoryLocal(
  db: PreviewDatabase,
  productId: string,
  type: InventoryTransaction['transaction_type'],
  delta: number,
  notes: string
): void {
  const prod = db.products.find((p) => p.id === productId);
  if (!prod) throw new Error('Product not found');
  const before = prod.inventory.stock_quantity;
  const after = before + delta;
  if (after < 0) {
    throw new Error(`Stock cannot become negative (current: ${before}).`);
  }
  const now = new Date().toISOString();
  prod.inventory.stock_quantity = after;
  prod.inventory.updated_at = now;
  db.inventoryTransactions.unshift({
    id: newId('itx'),
    product_id: prod.id,
    product_name: prod.name,
    internal_sku: prod.internal_sku,
    transaction_type: type,
    quantity_change: delta,
    stock_before: before,
    stock_after: after,
    notes,
    created_at: now,
  });
  savePreviewDb(db, true);
}

export function updateOrderStatusLocal(
  db: PreviewDatabase,
  orderId: string,
  newStatus: OrderStatus,
  note?: string
): Order {
  const order = db.orders.find((o) => o.id === orderId);
  if (!order) throw new Error('Order not found');
  const now = new Date().toISOString();

  if ((newStatus === 'Cancelled' || newStatus === 'Refunded') && !['Cancelled', 'Refunded'].includes(order.order_status)) {
    for (const item of order.items || []) {
      const prod = db.products.find((p) => p.id === item.product_id);
      if (prod) {
        const before = prod.inventory.stock_quantity;
        prod.inventory.stock_quantity = before + item.quantity;
        prod.inventory.updated_at = now;
        db.inventoryTransactions.unshift({
          id: newId('itx'),
          product_id: prod.id,
          product_name: prod.name,
          internal_sku: prod.internal_sku,
          transaction_type: 'order_restore',
          quantity_change: item.quantity,
          stock_before: before,
          stock_after: before + item.quantity,
          notes: `Restored on ${newStatus} for ${order.order_number}`,
          created_at: now,
        });
      }
    }
  }

  order.order_status = newStatus;
  order.updated_at = now;
  order.history = order.history || [];
  order.history.push({
    id: newId('osh'),
    order_id: order.id,
    status: newStatus,
    note: note || 'Updated by administrator',
    created_at: now,
  });
  savePreviewDb(db, true);
  return order;
}

export function updateShipmentLocal(
  db: PreviewDatabase,
  orderId: string,
  shipmentInput: Partial<Shipment>
): Shipment {
  const order = db.orders.find((o) => o.id === orderId);
  if (!order) throw new Error('Order not found');
  const existing = order.shipment || {
    id: newId('shp'),
    order_id: orderId,
    courier_name: null,
    tracking_number: null,
    tracking_url: null,
    estimated_delivery_date: null,
    shipped_at: null,
    delivered_at: null,
  };
  const updated: Shipment = { ...existing, ...shipmentInput };
  order.shipment = updated;
  order.updated_at = new Date().toISOString();
  savePreviewDb(db, true);
  return updated;
}
