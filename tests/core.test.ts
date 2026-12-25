import { describe, it, beforeEach } from 'node:test';
import assert from 'node:assert/strict';
import { filterProductsByVehicle, getProductCompatibilityStatus } from '../src/lib/compatibility.ts';
import { calculateCartTotals, findShippingRuleForPin, getEffectivePrice } from '../src/lib/pricing.ts';
import { isValidImageUrl } from '../src/lib/imageValidation.ts';
import {
  SEED_CARS,
  SEED_CATEGORIES,
  SEED_COUPONS,
  SEED_GENERATIONS,
  SEED_PRODUCTS,
  SEED_SETTINGS,
  SEED_SHIPPING_RULES,
  SEED_SUBCATEGORIES,
  SEED_VARIANTS,
  SEED_CONFIGURATIONS,
} from '../src/data/seedCatalog.ts';
import { adjustInventoryLocal, placeOrderLocal, updateOrderStatusLocal, type PreviewDatabase } from '../src/services/localStore.ts';

// Minimal localStorage shim for Node test runner
const memStore = new Map<string, string>();
(globalThis as unknown as { localStorage: Storage }).localStorage = {
  getItem: (k: string) => memStore.get(k) ?? null,
  setItem: (k: string, v: string) => {
    memStore.set(k, v);
  },
  removeItem: (k: string) => {
    memStore.delete(k);
  },
  clear: () => memStore.clear(),
  key: () => null,
  length: 0,
};

function makeFreshDb(): PreviewDatabase {
  return {
    users: [],
    currentUserId: null,
    cars: structuredClone(SEED_CARS),
    generations: structuredClone(SEED_GENERATIONS),
    variants: structuredClone(SEED_VARIANTS),
    configurations: structuredClone(SEED_CONFIGURATIONS),
    categories: structuredClone(SEED_CATEGORIES),
    subcategories: structuredClone(SEED_SUBCATEGORIES),
    products: structuredClone(SEED_PRODUCTS),
    inventoryTransactions: [],
    wishlists: {},
    addresses: [],
    orders: [],
    coupons: structuredClone(SEED_COUPONS),
    shippingRules: structuredClone(SEED_SHIPPING_RULES),
    reviews: [],
    returns: [],
    supportRequests: [],
    adminLogs: [],
    settings: structuredClone(SEED_SETTINGS),
  };
}

describe('AutoParts Hub Core Domain Logic', () => {
  let db: PreviewDatabase;

  beforeEach(() => {
    db = makeFreshDb();
  });

  it('filters spare parts strictly by car, generation, year, and fuel type and provides 20+ parts per car category across all 14 categories', () => {
    assert.equal(db.categories.length, 14);
    const baleno2022Engine = filterProductsByVehicle(
      db.products.filter((p) => p.category_slug === 'engine'),
      { carId: 'car-baleno', generationId: 'gen-baleno-2', modelYear: 2022, fuelType: 'Petrol' }
    );
    assert.ok(baleno2022Engine.length >= 20);
    assert.ok(baleno2022Engine.some((p) => p.internal_sku === 'APH-DEMO-16510M68K10'));

    // Every car x every one of the 14 categories must have at least 20 distinct parts
    // AND every part displayed in a category must have a unique image_url (no duplicates in a category)
    for (const car of db.cars) {
      for (const cat of db.categories) {
        const matched = filterProductsByVehicle(
          db.products.filter((p) => p.category_id === cat.id),
          { carId: car.id }
        );
        assert.ok(matched.length >= 20, `Expected >=20 parts for ${car.name} / ${cat.name}, got ${matched.length}`);
        const imgs = matched.map((p) => p.images[0]?.image_url);
        const uniqueImgs = new Set(imgs);
        assert.equal(
          uniqueImgs.size,
          matched.length,
          `Expected unique part images in ${car.name} / ${cat.name}, got ${uniqueImgs.size} unique out of ${matched.length}`
        );
      }
    }

    // Petrol vs Diesel separation on Swift / Baleno
    const swiftPetrol = filterProductsByVehicle(db.products, { carId: 'car-swift', fuelType: 'Petrol' });
    const swiftDiesel = filterProductsByVehicle(db.products, { carId: 'car-swift', fuelType: 'Diesel' });

    assert.ok(swiftPetrol.some((p) => p.id === 'prod-eng-03')); // Iridium Spark Plugs
    assert.equal(swiftPetrol.some((p) => p.id === 'prod-dsl-eng-01'), false); // No Diesel filter in Petrol
    assert.equal(swiftPetrol.some((p) => p.id === 'prod-dsl-elc-01'), false); // No Glow plugs in Petrol

    assert.ok(swiftDiesel.some((p) => p.id === 'prod-dsl-eng-01')); // Diesel Oil Filter
    assert.ok(swiftDiesel.some((p) => p.id === 'prod-dsl-elc-01')); // Diesel Glow Plugs
    assert.ok(swiftDiesel.some((p) => p.id === 'prod-dsl-ful-03')); // Diesel Water Separator
    assert.equal(swiftDiesel.some((p) => p.id === 'prod-eng-03'), false); // No Spark plugs in Diesel
    assert.equal(swiftDiesel.some((p) => p.id === 'prod-elc-04'), false); // No Petrol Ignition Coil in Diesel
    assert.equal(swiftDiesel.some((p) => p.id === 'prod-ful-03'), false); // No MPFI Petrol Injector in Diesel

    // Diesel 2018 Baleno must NOT match Petrol-only K12 oil filter
    const balenoDiesel = filterProductsByVehicle(db.products, {
      carId: 'car-baleno',
      generationId: 'gen-baleno-1',
      modelYear: 2018,
      fuelType: 'Diesel',
    });
    assert.equal(balenoDiesel.some((p) => p.internal_sku === 'APH-DEMO-16510M68K10'), false);

    // 2022+ Baleno Headlight must NOT appear for Swift
    const swiftBody = filterProductsByVehicle(
      db.products.filter((p) => p.category_slug === 'body'),
      { carId: 'car-swift' }
    );
    assert.equal(swiftBody.some((p) => p.internal_sku === 'APH-DEMO-35120M55T00'), false);
  });

  it('flags unmapped compatibility as unverified', () => {
    const prod = structuredClone(db.products[0]);
    prod.compatibility = [];
    assert.equal(getProductCompatibilityStatus(prod, { carId: 'car-baleno' }), 'unverified');
  });

  it('calculates cart subtotal, discount, coupon, GST, and shipping accurately', () => {
    const brakePads = db.products.find((p) => p.id === 'prod-brk-01')!;
    // 1490 * 0.88 = 1311.20
    assert.equal(getEffectivePrice(1490, 12), 1311.2);

    const rule = findShippingRuleForPin('110001', db.shippingRules);
    assert.equal(rule?.region_name, 'Delhi NCR');

    const totals = calculateCartTotals(
      [{ product: brakePads, quantity: 2 }], // 2622.40
      db.coupons[0], // MARUTI10 -> 10% = 262.24
      db.settings,
      rule
    );
    assert.equal(totals.subtotal, 2622.4);
    assert.equal(totals.couponDiscount, 262.24);
    assert.equal(totals.shippingCharge, 0); // 2622.4 - 262.24 = 2360.16 >= 1499
    assert.equal(totals.finalTotal, 2360.16);
  });

  it('prevents overselling when two customers try to purchase the last available unit', () => {
    const prod = db.products[0];
    prod.inventory.stock_quantity = 1;

    const payload = {
      customer_name: 'Customer One',
      customer_email: 'one@example.com',
      customer_phone: '9876543210',
      shipping_address: {
        house_flat: '12A',
        street: 'MG Road',
        area: 'DLF Phase 2',
        city: 'Gurugram',
        state: 'Haryana',
        pin_code: '122002',
        country: 'India',
      },
      items: [{ product_id: prod.id, quantity: 1 }],
      payment_method: 'cod' as const,
    };

    const order1 = placeOrderLocal(db, payload);
    assert.ok(order1.order_number.startsWith('APH-'));
    assert.equal(prod.inventory.stock_quantity, 0);

    assert.throws(
      () => placeOrderLocal(db, { ...payload, customer_name: 'Customer Two' }),
      /Insufficient stock/
    );
  });

  it('restores stock atomically when admin cancels an order and blocks negative manual stock', () => {
    const prod = db.products[0];
    const startStock = prod.inventory.stock_quantity;

    const order = placeOrderLocal(db, {
      customer_name: 'Test Buyer',
      customer_email: 'buyer@example.com',
      customer_phone: '9876543210',
      shipping_address: {
        house_flat: '1',
        street: 'Main',
        area: 'Sector 14',
        city: 'Gurugram',
        state: 'Haryana',
        pin_code: '122001',
        country: 'India',
      },
      items: [{ product_id: prod.id, quantity: 2 }],
      payment_method: 'cod',
    });

    assert.equal(prod.inventory.stock_quantity, startStock - 2);
    updateOrderStatusLocal(db, order.id, 'Cancelled', 'Customer cancelled');
    assert.equal(prod.inventory.stock_quantity, startStock);

    assert.throws(
      () => adjustInventoryLocal(db, prod.id, 'stock_out', -(startStock + 5), 'Invalid over-deduction'),
      /cannot become negative/
    );
  });

  it('validates safe image URLs', () => {
    assert.equal(isValidImageUrl('/images/parts/oil-filter.jpg'), true);
    assert.equal(isValidImageUrl('https://upload.wikimedia.org/wikipedia/commons/a/ac/Maruti_800.jpg'), true);
    assert.equal(isValidImageUrl('javascript:alert(1)'), false);
    assert.equal(isValidImageUrl('http://insecure.example.com/a.jpg'), false);
  });

  it('completes COD checkout order with coupon, shipping, itemized details, and tracking lookup', () => {
    const prod = db.products.find((p) => p.inventory.stock_quantity >= 3)!;
    const order = placeOrderLocal(db, {
      customer_name: 'Aman Verma',
      customer_email: 'aman@example.com',
      customer_phone: '9876543210',
      shipping_address: {
        house_flat: 'B-42',
        street: 'MG Road',
        area: 'Sector 14',
        city: 'Gurugram',
        state: 'Haryana',
        pin_code: '122001',
        country: 'India',
      },
      items: [{ product_id: prod.id, quantity: 2 }],
      payment_method: 'cod',
      coupon_code: 'MARUTI10',
    });

    assert.equal(order.payment_method, 'cod');
    assert.equal(order.order_status, 'Order Placed');
    assert.equal(order.items?.length, 1);
    assert.equal(order.items?.[0].quantity, 2);
    assert.equal(order.shipping_address.city, 'Gurugram');

    const tracked = db.orders.find((o) => o.order_number === order.order_number);
    assert.ok(tracked);
    assert.equal(tracked.customer_phone, '9876543210');
  });
});
