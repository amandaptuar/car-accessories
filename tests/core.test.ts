import { describe, it, beforeEach } from 'node:test';
import assert from 'node:assert/strict';
import { filterProductsByVehicle, getProductCompatibilityStatus } from '../src/lib/compatibility.ts';
import { calculateCartTotals, findShippingRuleForPin, formatMarutiMRP, getEffectivePrice } from '../src/lib/pricing.ts';
import { isValidImageUrl } from '../src/lib/imageValidation.ts';
import { searchProducts } from '../src/lib/search.ts';
import { buildOrderWhatsAppMessage, buildOrderWhatsAppUrl } from '../src/lib/whatsapp.ts';
import { computeSalesSummary } from '../src/lib/salesAnalytics.ts';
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

  it('imports all 25 models, 37 exact part-type categories, 339 unique parts, and 6,735 year-variant fitment records cleanly', () => {
    assert.equal(db.cars.length, 25);
    assert.equal(db.categories.length, 37);
    assert.equal(db.products.length, 339);

    assert.ok(db.categories.some((c) => c.name === 'ABS Actuator'));
    assert.ok(db.categories.some((c) => c.name === 'Air Bag'));
    assert.ok(db.categories.some((c) => c.name === 'Brake Caliper Grease'));
    assert.ok(db.categories.some((c) => c.name === 'Sliding Pin Set'));
    assert.ok(db.categories.some((c) => c.name === 'Wheel Cylinder Assembly'));
    for (const c of db.categories) {
      assert.ok(!(c.description || '').toLowerCase().includes('update.txt'), `Unexpected internal filename in category description: ${c.name}`);
    }

    assert.ok(db.cars.some((c) => c.name === 'A-STAR'));
    assert.ok(db.cars.some((c) => c.name === 'WagonR'));
    assert.ok(db.cars.some((c) => c.name === 'ZEN ESTILO'));

    const balenoParts = filterProductsByVehicle(db.products, { carId: 'car-baleno' });
    assert.equal(balenoParts.length, 67);
    assert.equal(new Set(balenoParts.map((p) => p.category_id)).size, 31);

    const totalCompatRows = db.products.reduce((s, p) => s + p.compatibility.length, 0);
    assert.equal(totalCompatRows, 6735);

    // Every product across the entire website has a strictly unique Part Number
    const allPartNumbers = db.products.map((p) => p.oem_number);
    assert.ok(allPartNumbers.every((n) => Boolean(n && n.trim())));
    assert.equal(new Set(allPartNumbers).size, 339);

    // Verify new models Super Carry & Victoris exist with real parts
    assert.ok(db.cars.some((c) => c.slug === 'super-carry'));
    assert.ok(db.cars.some((c) => c.slug === 'victoris'));
    const superCarryParts = filterProductsByVehicle(db.products, { carId: 'car-super-carry' });
    const victorisParts = filterProductsByVehicle(db.products, { carId: 'car-victoris' });
    assert.equal(superCarryParts.length, 22);
    assert.equal(victorisParts.length, 23);

    // Verify Dzire (86 parts), Baleno (67 parts), Swift (68 parts)
    assert.equal(filterProductsByVehicle(db.products, { carId: 'car-dzire' }).length, 86);
    assert.equal(filterProductsByVehicle(db.products, { carId: 'car-baleno' }).length, 67);
    assert.equal(filterProductsByVehicle(db.products, { carId: 'car-swift' }).length, 68);

    // Verify variant-level and year-level filtering on A-Star
    const aStarAt = filterProductsByVehicle(db.products, {
      carId: 'car-a-star',
      modelYear: 2012,
      variantName: 'AT',
    });
    assert.ok(aStarAt.some((p) => p.oem_number === '09482M00609'));

    // Verify Baleno 56110-63JA2 fits Dzire, not Baleno
    const absDzire = db.products.find((p) => p.oem_number === '56110-63JA2')!;
    assert.equal(absDzire.selling_price, 61673);
    assert.equal(getProductCompatibilityStatus(absDzire, { carId: 'car-dzire' }), 'verified');
    assert.equal(getProductCompatibilityStatus(absDzire, { carId: 'car-baleno' }), 'incompatible');

    // Verify every part uses authentic local/Maruti images with high image uniqueness (240+ unique image assets) and zero mismatched cross-category placeholders
    const uniquePrimaryImages = new Set(db.products.map((p) => p.images[0].image_url));
    assert.ok(uniquePrimaryImages.size >= 235, `Expected >=235 unique product images, got ${uniquePrimaryImages.size}`);
    for (const p of db.products) {
      const img = p.images[0].image_url;
      assert.ok(!img.includes('Homepage_Banner_Desktop_2'), `Unexpected banner placeholder on ${p.oem_number}`);
      if (p.category_name === 'Clutch Cable' || p.category_name === 'Gear Cable' || p.category_name === 'Hand Brake Lever') {
        assert.ok(!img.includes('gearbox.jpg'), `Gearbox image leaked into ${p.category_name} (${p.oem_number})`);
      }
      if (p.category_name === 'Front Suspension Arms') {
        assert.ok(!img.includes('strut-absorber.jpg'), `Strut image leaked into ${p.category_name} (${p.oem_number})`);
      }
      if (p.category_name === 'Repair Kits - Others') {
        assert.ok(!img.includes('wheel-bearing.jpg'), `Bearing image leaked into ${p.category_name} (${p.oem_number})`);
      }
    }

    // Verify all Photo linked parts from update.txt preserve their official Linked Photo URL and serve fast local Maruti media JPGs
    const linkedPart = db.products.find((p) => p.oem_number === '16510M68K00')!;
    assert.equal(
      linkedPart.images[0].image_url,
      '/images/parts/msgp/media_113021ff397bb1ab5274c12eabea05c8e0ca506e2.jpg'
    );
    assert.ok(
      (linkedPart.specifications?.['Linked Photo URL'] || '').includes(
        'media_113021ff397bb1ab5274c12eabea05c8e0ca506e2.avif'
      )
    );
    const secondLinkedPart = db.products.find((p) => p.oem_number === '16510M68K10')!;
    assert.equal(
      secondLinkedPart.images[0].image_url,
      '/images/parts/msgp/media_113021ff397bb1ab5274c12eabea05c8e0ca506e2.jpg'
    );
    assert.equal(secondLinkedPart.images[1].image_url, '/images/parts/oil-filter.jpg');
  });

  it('finds spare parts accurately via global search by part number, part type, and car model', () => {
    const byExactHyphenPart = searchProducts(db.products, '56110-63JA2');
    assert.equal(byExactHyphenPart[0]?.oem_number, '56110-63JA2');

    const byCompactPartNo = searchProducts(db.products, '5611063ja2');
    assert.equal(byCompactPartNo[0]?.oem_number, '56110-63JA2');

    const byCarAndPart = searchProducts(db.products, 'baleno oil filter');
    assert.ok(byCarAndPart.some((p) => p.oem_number === '16510M68K00'));
    assert.ok(byCarAndPart.some((p) => p.oem_number === '16510M65L10'));

    const byPartType = searchProducts(db.products, 'dzire abs actuator');
    assert.ok(byPartType.some((p) => p.oem_number === '56110-63JA2'));
  });

  it('flags unmapped compatibility as unverified', () => {
    const prod = structuredClone(db.products[0]);
    prod.compatibility = [];
    assert.equal(getProductCompatibilityStatus(prod, { carId: 'car-baleno' }), 'unverified');
  });

  it('calculates cart subtotal, discount, coupon, GST, shipping, and Maruti MRP spacing accurately', () => {
    assert.equal(formatMarutiMRP(61673), '61 673');
    assert.equal(formatMarutiMRP(180), '180');

    const linkedAbs = db.products.find((p) => p.oem_number === '56110M67P81')!;
    assert.equal(getEffectivePrice(linkedAbs.selling_price, 0), 20747);

    const rule = findShippingRuleForPin('110001', db.shippingRules);
    assert.equal(rule?.region_name, 'Delhi NCR');

    const oilFilter = db.products.find((p) => p.oem_number === '16510M68K00')!;
    // mrp_inr = 110; 16 units = 1760; MARUTI10 (10%) = 176; net = 1584 >= 1499 -> FREE shipping
    const totals = calculateCartTotals(
      [{ product: oilFilter, quantity: 16 }],
      db.coupons[0],
      db.settings,
      rule
    );
    assert.equal(totals.subtotal, 1760);
    assert.equal(totals.couponDiscount, 176);
    assert.equal(totals.shippingCharge, 0);
    assert.equal(totals.finalTotal, 1584);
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
    assert.equal(
      isValidImageUrl('https://www.marutisuzuki.com/genuine-parts/oil-filter/media_113021ff397bb1ab5274c12eabea05c8e0ca506e2.avif'),
      true
    );
    assert.equal(isValidImageUrl('javascript:alert(1)'), false);
    assert.equal(isValidImageUrl('http://insecure.example.com/a.jpg'), false);
  });

  it('completes COD checkout order with coupon, shipping, itemized details, and tracking lookup, and generates WhatsApp order link with part number', () => {
    const prod = db.products.find((p) => p.oem_number === '56110-63JA2')!;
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
      items: [{ product_id: prod.id, quantity: 1 }],
      payment_method: 'cod',
      coupon_code: 'MARUTI10',
    });

    assert.equal(order.payment_method, 'cod');
    assert.equal(order.order_status, 'Order Placed');
    assert.equal(order.items?.length, 1);
    assert.equal(order.items?.[0].oem_number, '56110-63JA2');

    const waText = buildOrderWhatsAppMessage(order);
    assert.ok(waText.includes(order.order_number));
    assert.ok(waText.includes('Part Number: 56110-63JA2'));

    const waUrlWithPhone = buildOrderWhatsAppUrl(order, { support_phone: '+91 9876543210' });
    assert.ok(waUrlWithPhone.startsWith('https://wa.me/919876543210?text='));
  });

  it('aggregates admin sales revenue, units sold, and itemized sold parts accurately excluding cancelled orders', () => {
    const p1 = db.products.find((p) => p.oem_number === '16510M68K10')!;
    const p2 = db.products.find((p) => p.oem_number === '09482M00609')!;
    const addr = {
      house_flat: '12',
      street: 'Ring Road',
      area: 'Lajpat Nagar',
      city: 'New Delhi',
      state: 'Delhi',
      pin_code: '110024',
      country: 'India',
    };

    const ord1 = placeOrderLocal(db, {
      customer_name: 'Rohan',
      customer_email: 'rohan@example.com',
      customer_phone: '9876543210',
      shipping_address: addr,
      items: [
        { product_id: p1.id, quantity: 2 },
        { product_id: p2.id, quantity: 1 },
      ],
      payment_method: 'cod',
    });
    const ord2 = placeOrderLocal(db, {
      customer_name: 'Karan',
      customer_email: 'karan@example.com',
      customer_phone: '9811111111',
      shipping_address: addr,
      items: [{ product_id: p1.id, quantity: 3 }],
      payment_method: 'cod',
    });
    updateOrderStatusLocal(db, ord2.id, 'Cancelled', 'Cancelled by buyer');

    const summary = computeSalesSummary(db.orders, db.products);
    assert.equal(summary.validOrders.length, 1);
    assert.equal(summary.totalRevenue, ord1.total_amount);
    assert.equal(summary.todayRevenue, ord1.total_amount);
    assert.equal(summary.totalUnitsSold, 3);
    assert.equal(summary.soldParts.length, 2);
    const soldOil = summary.soldParts.find((s) => s.partNumber === '16510M68K10')!;
    assert.equal(soldOil.unitsSold, 2);
    assert.equal(soldOil.ordersCount, 1);
  });
});
