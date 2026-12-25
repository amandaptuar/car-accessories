import type { Coupon, Product, ShippingRule, WebsiteSettings } from '../types/database';

export function formatINR(amount: number): string {
  return new Intl.NumberFormat('en-IN', {
    style: 'currency',
    currency: 'INR',
    maximumFractionDigits: 2,
  }).format(amount);
}

export function formatMarutiMRP(amount: number): string {
  const whole = Math.round(Math.max(0, Number(amount) || 0));
  return whole.toString().replace(/\B(?=(\d{3})+(?!\d))/g, ' ');
}

export function getEffectivePrice(sellingPrice: number, discountPercent: number): number {
  const safePrice = Math.max(0, Number(sellingPrice) || 0);
  const safeDiscount = Math.min(95, Math.max(0, Number(discountPercent) || 0));
  return Math.round(safePrice * (1 - safeDiscount / 100) * 100) / 100;
}

export function calculateGstIncluded(lineTotal: number, gstRate: number): number {
  const rate = Math.max(0, Number(gstRate) || 0);
  if (rate === 0) return 0;
  return Math.round((lineTotal - lineTotal / (1 + rate / 100)) * 100) / 100;
}

export function findShippingRuleForPin(
  pinCode: string,
  rules: ShippingRule[]
): ShippingRule | undefined {
  const cleanPin = (pinCode || '').trim();
  if (cleanPin.length >= 3) {
    const matching = rules
      .filter((r) => r.pin_prefix !== 'DEFAULT' && cleanPin.startsWith(r.pin_prefix))
      .sort((a, b) => b.pin_prefix.length - a.pin_prefix.length);
    if (matching.length > 0) return matching[0];
  }
  return rules.find((r) => r.pin_prefix === 'DEFAULT');
}

export function calculateCouponDiscount(subtotal: number, coupon: Coupon | null): number {
  if (!coupon || !coupon.is_active) return 0;
  if (subtotal < coupon.min_order_value) return 0;
  if (coupon.discount_type === 'percentage') {
    const raw = Math.round(((subtotal * coupon.discount_value) / 100) * 100) / 100;
    return coupon.max_discount ? Math.min(raw, coupon.max_discount) : raw;
  }
  return Math.min(coupon.discount_value, subtotal);
}

export interface CartTotals {
  subtotal: number;
  mrpTotal: number;
  productSavings: number;
  couponDiscount: number;
  shippingCharge: number;
  taxIncluded: number;
  finalTotal: number;
  freeShippingThreshold: number;
  amountToFreeShipping: number;
}

export function calculateCartTotals(
  items: { product: Product; quantity: number }[],
  coupon: Coupon | null,
  settings: WebsiteSettings,
  shippingRule?: ShippingRule
): CartTotals {
  let subtotal = 0;
  let mrpTotal = 0;
  let taxIncluded = 0;

  for (const item of items) {
    const qty = Math.max(0, item.quantity);
    const unitEffective = getEffectivePrice(item.product.selling_price, item.product.discount_percent);
    const lineTotal = Math.round(unitEffective * qty * 100) / 100;
    subtotal += lineTotal;
    mrpTotal += Math.round(item.product.selling_price * qty * 100) / 100;
    taxIncluded += calculateGstIncluded(lineTotal, item.product.gst_rate);
  }

  subtotal = Math.round(subtotal * 100) / 100;
  mrpTotal = Math.round(mrpTotal * 100) / 100;
  taxIncluded = Math.round(taxIncluded * 100) / 100;

  const couponDiscount = calculateCouponDiscount(subtotal, coupon);
  const netMerchandise = Math.max(0, subtotal - couponDiscount);

  const threshold = shippingRule ? shippingRule.free_shipping_threshold : settings.free_shipping_threshold;
  const baseShipping = shippingRule ? shippingRule.base_charge : settings.default_shipping_charge;
  const shippingCharge = items.length === 0 ? 0 : netMerchandise >= threshold ? 0 : baseShipping;

  const finalTotal = Math.round((netMerchandise + shippingCharge) * 100) / 100;
  const amountToFreeShipping = Math.max(0, Math.round((threshold - netMerchandise) * 100) / 100);

  return {
    subtotal,
    mrpTotal,
    productSavings: Math.max(0, Math.round((mrpTotal - subtotal) * 100) / 100),
    couponDiscount,
    shippingCharge,
    taxIncluded,
    finalTotal,
    freeShippingThreshold: threshold,
    amountToFreeShipping,
  };
}
