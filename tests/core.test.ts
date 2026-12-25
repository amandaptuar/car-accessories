import { describe, it, beforeEach } from 'node:test';
import assert from 'node:assert/strict';
import { filterProductsByVehicle, getProductCompatibilityStatus } from '../src/lib/compatibility.ts';
import { calculateCartTotals, findShippingRuleForPin, formatMarutiMRP, getEffectivePrice } from '../src/lib/pricing.ts';
import { isValidImageUrl } from '../src/lib/imageValidation.ts';
import { searchProducts } from '../src/lib/search.ts';
import { buildOrderWhatsAppMessage, buildOrderWhatsAppUrl } from '../src/lib/whatsapp.ts';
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

  it('filters spare parts strictly by car, generation, year, and fuel type and provides 6 unique-image parts per car across all 15 Maruti Genuine Parts categories', () => {
    assert.equal(db.categories.length, 15);
    assert.ok(db.categories.some((c) => c.slug === 'air-conditioning'));
    assert.ok(db.categories.some((c) => c.slug === 'do-it-yourself'));
    assert.ok(db.categories.some((c) => c.slug === 'service-combo-packs'));
    assert.ok(db.categories.some((c) => c.slug === 'suspension-braking'));

    const baleno2022Engine = filterProductsByVehicle(
      db.products.filter((p) => p.category_slug === 'engine'),
      { carId: 'car-baleno', generationId: 'gen-baleno-2', modelYear: 2022, fuelType: 'Petrol' }
    );
    assert.equal(baleno2022Engine.length, 6);
    assert.ok(baleno2022Engine.some((p) => p.oem_number === '16510M68K10'));

    // Every product across the entire website must have a strictly unique Part Number
    const allPartNumbers = db.products.map((p) => p.oem_number);
    assert.ok(allPartNumbers.every((n) => Boolean(n && n.trim())));
    assert.equal(
      new Set(allPartNumbers).size,
      db.products.length,
      'Expected every product across the website to have a unique Part Number'
    );

    // Every car x every one of the 15 categories must have 6 distinct parts with unique images
    for (const car of db.cars) {
      for (const cat of db.categories) {
        const genId = car.id === 'car-baleno' ? 'gen-baleno-2' : undefined;
        const matched = filterProductsByVehicle(
          db.products.filter((p) => p.category_id === cat.id),
          { carId: car.id, generationId: genId, fuelType: 'Petrol' }
        );
        assert.equal(matched.length, 6, `Expected 6 Petrol parts for ${car.name} / ${cat.name}, got ${matched.length}`);
        const imgs = matched.map((p) => p.images[0]?.image_url);
        const uniqueImgs = new Set(imgs);
        assert.equal(
          uniqueImgs.size,
          matched.length,
          `Expected unique part images in ${car.name} / ${cat.name}, got ${uniqueImgs.size} unique out of ${matched.length}`
        );
      }
    }

    // Petrol vs Diesel separation on Swift / Baleno with distinct car-specific part numbers
    const swiftPetrol = filterProductsByVehicle(db.products, { carId: 'car-swift', fuelType: 'Petrol' });
    const swiftDiesel = filterProductsByVehicle(db.products, { carId: 'car-swift', fuelType: 'Diesel' });

    assert.ok(swiftPetrol.some((p) => p.id === 'prod-swift-en06')); // Petrol Spark Plug
    assert.ok(swiftPetrol.some((p) => p.id === 'prod-swift-en02')); // Swift Oil Filter
    assert.equal(swiftPetrol.some((p) => p.id === 'prod-swift-en07d'), false); // No Diesel Turbo in Petrol
    assert.equal(swiftPetrol.some((p) => p.id === 'prod-swift-el07d'), false); // No Glow plugs in Petrol

    assert.ok(swiftDiesel.some((p) => p.id === 'prod-swift-en07d')); // Diesel Turbocharger
    assert.ok(swiftDiesel.some((p) => p.id === 'prod-swift-el07d')); // Diesel Glow Plugs
    assert.equal(swiftDiesel.some((p) => p.id === 'prod-swift-en06'), false); // No Spark plugs in Diesel
    assert.equal(swiftDiesel.some((p) => p.oem_number === '16510M68K10'), false);

    // Diesel 2018 Baleno must NOT match Petrol-only K12 oil filter, and gets 6 Engine parts
    const balenoDieselEngine = filterProductsByVehicle(
      db.products.filter((p) => p.category_slug === 'engine'),
      {
        carId: 'car-baleno',
        generationId: 'gen-baleno-1',
        modelYear: 2018,
        fuelType: 'Diesel',
      }
    );
    assert.equal(balenoDieselEngine.length, 6);
    assert.equal(balenoDieselEngine.some((p) => p.oem_number === '16510M68K10'), false);

    // 2022+ Baleno Headlight must NOT appear for Swift
    const swiftBody = filterProductsByVehicle(
      db.products.filter((p) => p.category_slug === 'body'),
      { carId: 'car-swift' }
    );
    assert.equal(swiftBody.some((p) => p.oem_number === '35120M55T00'), false);
  });

  it('finds spare parts accurately via global search by car, part name, plural words, and part number', () => {
    const byCarAndPart = searchProducts(db.products, 'maruti baleno oil filter');
    assert.ok(byCarAndPart.some((p) => p.oem_number === '16510M68K10'));

    const byPlural = searchProducts(db.products, 'swift brake pads');
    assert.ok(byPlural.some((p) => p.oem_number === '55810M02SB01'));

    const byCompactPartNo = searchProducts(db.products, '17100m01en01');
    assert.equal(byCompactPartNo[0]?.oem_number, '17100M01EN01');

    const byOemNo = searchProducts(db.products, '16510M68K10');
    assert.equal(byOemNo[0]?.oem_number, '16510M68K10');
  });

  it('flags unmapped compatibility as unverified', () => {
    const prod = structuredClone(db.products[0]);
    prod.compatibility = [];
    assert.equal(getProductCompatibilityStatus(prod, { carId: 'car-baleno' }), 'unverified');
  });

  it('calculates cart subtotal, discount, coupon, GST, shipping, and Maruti MRP spacing accurately', () => {
    assert.equal(formatMarutiMRP(5167), '5 167');
    assert.equal(formatMarutiMRP(180), '180');

    const brakePads = db.products.find((p) => p.id === 'prod-baleno-sb01')!;
    assert.equal(getEffectivePrice(1390, 0), 1390);

    const rule = findShippingRuleForPin('110001', db.shippingRules);
    assert.equal(rule?.region_name, 'Delhi NCR');

    const totals = calculateCartTotals(
      [{ product: brakePads, quantity: 2 }], // 2780
      db.coupons[0], // MARUTI10 -> 10% = 278
      db.settings,
      rule
    );
    assert.equal(totals.subtotal, 2780);
    assert.equal(totals.couponDiscount, 278);
    assert.equal(totals.shippingCharge, 0); // 2780 - 278 = 2502 >= 1499
    assert.equal(totals.finalTotal, 2502);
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

  it('completes COD checkout order with coupon, shipping, itemized details, and tracking lookup, and generates WhatsApp order link with part number', () => {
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

    const waText = buildOrderWhatsAppMessage(order);
    assert.ok(waText.includes(order.order_number));
    assert.ok(waText.includes(`Part Number: ${prod.oem_number}`));

    const waUrlWithPhone = buildOrderWhatsAppUrl(order, { support_phone: '+91 9876543210' });
    assert.ok(waUrlWithPhone.startsWith('https://wa.me/919876543210?text='));
  });
});
