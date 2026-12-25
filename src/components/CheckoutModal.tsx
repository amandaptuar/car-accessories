import React, { useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { z } from 'zod';
import {
  AlertCircle,
  ArrowRight,
  Banknote,
  Check,
  CheckCircle2,
  Copy,
  MessageCircle,
  ShoppingBag,
  Truck,
  X,
} from 'lucide-react';
import { dataService } from '../services/dataService';
import { calculateCartTotals, findShippingRuleForPin, formatINR } from '../lib/pricing';
import { buildOrderWhatsAppUrl } from '../lib/whatsapp';
import { useAuth } from '../context/AuthContext';
import { useStore } from '../context/StoreContext';
import type { Order, ShippingRule } from '../types/database';

const dialogCheckoutSchema = z.object({
  full_name: z.string().min(2, 'Enter your full name'),
  phone: z.string().regex(/^[6-9]\d{9}$/, 'Enter a valid 10-digit mobile number'),
  email: z.string().email('Enter a valid email address'),
  house_flat: z.string().min(2, 'House / Flat / Building required'),
  street: z.string().min(2, 'Street / Area required'),
  city: z.string().min(2, 'City is required'),
  state: z.string().min(2, 'State is required'),
  pin_code: z.string().regex(/^\d{6}$/, 'Enter 6-digit PIN code'),
});

type DialogCheckoutValues = z.infer<typeof dialogCheckoutSchema>;

interface CheckoutModalProps {
  open: boolean;
  onClose: () => void;
}

export function CheckoutModal({ open, onClose }: CheckoutModalProps) {
  const navigate = useNavigate();
  const { user } = useAuth();
  const { settings, cartProducts, appliedCoupon, clearCart, refreshSettings } = useStore();

  const [shippingRules, setShippingRules] = useState<ShippingRule[]>([]);
  const [submitting, setSubmitting] = useState(false);
  const [errorMsg, setErrorMsg] = useState<string | null>(null);
  const [completedOrder, setCompletedOrder] = useState<Order | null>(null);
  const [copiedId, setCopiedId] = useState(false);

  const {
    register,
    handleSubmit,
    watch,
    reset,
    formState: { errors },
  } = useForm<DialogCheckoutValues>({
    resolver: zodResolver(dialogCheckoutSchema),
    defaultValues: {
      full_name: user?.full_name || '',
      email: user?.email || '',
      phone: user?.phone || '',
      house_flat: '',
      street: '',
      city: '',
      state: '',
      pin_code: '',
    },
  });

  useEffect(() => {
    if (open) {
      dataService.getShippingRules().then(setShippingRules);
      setErrorMsg(null);
      setCompletedOrder(null);
      setCopiedId(false);
      reset({
        full_name: user?.full_name || '',
        email: user?.email || '',
        phone: user?.phone || '',
        house_flat: '',
        street: '',
        city: '',
        state: '',
        pin_code: '',
      });
    }
  }, [open, user, reset]);

  if (!open) return null;

  const pinCode = watch('pin_code') || '';
  const activeRule = findShippingRuleForPin(pinCode, shippingRules);
  const totals = calculateCartTotals(cartProducts, appliedCoupon, settings, activeRule);

  const onSubmit = async (values: DialogCheckoutValues) => {
    setErrorMsg(null);
    if (cartProducts.length === 0) {
      setErrorMsg('Your cart is empty.');
      return;
    }

    setSubmitting(true);
    try {
      const orderRes = await dataService.placeOrder({
        customer_name: values.full_name,
        customer_email: values.email,
        customer_phone: values.phone,
        shipping_address: {
          house_flat: values.house_flat,
          street: values.street,
          area: values.street,
          city: values.city,
          state: values.state,
          pin_code: values.pin_code,
          country: 'India',
        },
        items: cartProducts.map((cp) => ({ product_id: cp.product.id, quantity: cp.quantity })),
        payment_method: 'cod',
        coupon_code: appliedCoupon?.code || null,
      });

      const created = await dataService.getOrderByNumber(orderRes.order_number);
      clearCart();
      await refreshSettings();
      setCompletedOrder(
        created || {
          id: orderRes.order_id,
          order_number: orderRes.order_number,
          user_id: user?.id || null,
          customer_name: values.full_name,
          customer_email: values.email,
          customer_phone: values.phone,
          shipping_address: {
            house_flat: values.house_flat,
            street: values.street,
            area: values.street,
            city: values.city,
            state: values.state,
            pin_code: values.pin_code,
            country: 'India',
          },
          subtotal: totals.subtotal,
          discount_amount: totals.couponDiscount,
          shipping_charge: totals.shippingCharge,
          tax_amount: totals.taxIncluded,
          total_amount: orderRes.total_amount,
          coupon_code: appliedCoupon?.code || null,
          payment_method: 'cod',
          payment_status: 'pending',
          order_status: 'Order Placed',
          internal_notes: null,
          created_at: new Date().toISOString(),
          updated_at: new Date().toISOString(),
          items: cartProducts.map((c, idx) => ({
            id: `oi-${idx}`,
            order_id: orderRes.order_id,
            product_id: c.product.id,
            product_name: c.product.name,
            internal_sku: c.product.internal_sku,
            oem_number: c.product.oem_number,
            image_url: c.product.images[0]?.image_url || null,
            quantity: c.quantity,
            unit_price: c.product.selling_price,
            gst_rate: c.product.gst_rate,
            tax_amount: 0,
            line_total: c.product.selling_price * c.quantity,
          })),
        }
      );
    } catch (err) {
      setErrorMsg(err instanceof Error ? err.message : 'Unable to place order. Please try again.');
    } finally {
      setSubmitting(false);
    }
  };

  const handleCopyOrderId = () => {
    if (!completedOrder) return;
    navigator.clipboard?.writeText(completedOrder.order_number);
    setCopiedId(true);
    setTimeout(() => setCopiedId(false), 2000);
  };

  const inputClass =
    'h-10 w-full rounded-lg border border-slate-300 bg-white px-3 text-sm text-slate-900 placeholder:text-slate-400 focus:border-blue-600 focus:outline-none focus:ring-2 focus:ring-blue-600/20';

  return (
    <div
      className="fixed inset-0 z-50 flex items-center justify-center bg-slate-900/60 p-3 backdrop-blur-xs sm:p-4"
      role="dialog"
      aria-modal="true"
      aria-label={completedOrder ? 'Order Confirmed' : 'Checkout Dialog'}
    >
      <div className="animate-modal-in relative max-h-[92vh] w-full max-w-lg overflow-y-auto rounded-2xl border border-slate-200 bg-white shadow-2xl">
        {/* Close Button */}
        <button
          type="button"
          onClick={onClose}
          className="absolute right-4 top-4 rounded-lg p-1.5 text-slate-400 transition hover:bg-slate-100 hover:text-slate-700"
          aria-label="Close checkout dialog"
        >
          <X className="h-5 w-5" />
        </button>

        {completedOrder ? (
          /* STATE 2: CLEAN ORDER CONFIRMED VIEW INSIDE DIALOG */
          <div className="p-6 text-center sm:p-8">
            <div className="mx-auto flex h-14 w-14 items-center justify-center rounded-full bg-emerald-100 text-emerald-600">
              <CheckCircle2 className="h-8 w-8" />
            </div>

            <h2 className="mt-4 text-xl font-bold text-slate-900 sm:text-2xl">Order Confirmed!</h2>
            <p className="mt-1 text-sm text-slate-600">
              Your Cash on Delivery order has been placed successfully.
            </p>

            {/* Order Number Pill */}
            <div className="mt-4 inline-flex items-center gap-2 rounded-xl border border-slate-200 bg-slate-50 px-4 py-2">
              <span className="text-xs font-medium text-slate-500">Order ID:</span>
              <span className="font-mono text-sm font-bold text-slate-900">{completedOrder.order_number}</span>
              <button
                type="button"
                onClick={handleCopyOrderId}
                className="inline-flex items-center gap-1 rounded border border-slate-200 bg-white px-2 py-0.5 text-[11px] font-semibold text-slate-700 hover:bg-slate-100"
              >
                {copiedId ? <Check className="h-3 w-3 text-emerald-600" /> : <Copy className="h-3 w-3" />}
                <span>{copiedId ? 'Copied' : 'Copy'}</span>
              </button>
            </div>

            {/* Clean Compact Summary + Ordered Parts with Part Numbers */}
            <div className="mt-5 space-y-3 rounded-xl border border-slate-200 bg-slate-50/70 p-4 text-left text-xs">
              <div className="flex items-center justify-between border-b border-slate-200 pb-2.5">
                <span className="font-semibold text-slate-600">Payment Mode</span>
                <span className="inline-flex items-center gap-1 rounded-full bg-emerald-100 px-2.5 py-0.5 font-bold text-emerald-800">
                  <Banknote className="h-3.5 w-3.5" /> Cash on Delivery
                </span>
              </div>
              <div className="flex items-center justify-between border-b border-slate-200 pb-2.5">
                <span className="font-semibold text-slate-600">Payable at Delivery</span>
                <span className="text-sm font-bold text-slate-900">{formatINR(completedOrder.total_amount)}</span>
              </div>
              {(completedOrder.items || []).length > 0 && (
                <div className="border-b border-slate-200 pb-2.5">
                  <span className="font-semibold text-slate-600">Ordered Parts</span>
                  <div className="mt-1.5 space-y-1.5">
                    {(completedOrder.items || []).map((item) => (
                      <div key={item.id} className="flex items-start justify-between gap-2 rounded-lg bg-white px-2.5 py-1.5 border border-slate-200">
                        <div className="min-w-0">
                          <div className="truncate font-semibold text-slate-900">{item.product_name}</div>
                          <div className="font-mono text-[11px] text-slate-600">
                            Part Number: {item.oem_number || '—'} • Qty: {item.quantity}
                          </div>
                        </div>
                        <span className="shrink-0 font-semibold text-slate-900">{formatINR(item.line_total)}</span>
                      </div>
                    ))}
                  </div>
                </div>
              )}
              <div>
                <span className="font-semibold text-slate-600">Delivering To</span>
                <p className="mt-0.5 leading-relaxed text-slate-700">
                  {completedOrder.customer_name} ({completedOrder.customer_phone}) —{' '}
                  {completedOrder.shipping_address.house_flat}, {completedOrder.shipping_address.street},{' '}
                  {completedOrder.shipping_address.city}, {completedOrder.shipping_address.state} -{' '}
                  {completedOrder.shipping_address.pin_code}
                </p>
              </div>
            </div>

            <a
              href={buildOrderWhatsAppUrl(completedOrder, settings)}
              target="_blank"
              rel="noopener noreferrer"
              className="mt-5 inline-flex h-11 w-full items-center justify-center gap-2 rounded-xl bg-emerald-600 px-4 text-sm font-bold text-white shadow-sm transition hover:bg-emerald-700"
            >
              <MessageCircle className="h-4 w-4" />
              <span>Send Order on WhatsApp (with Part Numbers)</span>
            </a>

            <div className="mt-3 flex flex-col gap-2.5 sm:flex-row">
              <button
                type="button"
                onClick={() => {
                  const ordNum = completedOrder.order_number;
                  onClose();
                  navigate(`/contact?track=${encodeURIComponent(ordNum)}`);
                }}
                className="inline-flex h-11 flex-1 items-center justify-center gap-1.5 rounded-xl border border-blue-200 bg-blue-50 px-4 text-sm font-semibold text-blue-700 transition hover:bg-blue-100"
              >
                <Truck className="h-4 w-4" />
                <span>Track Order</span>
              </button>
              <button
                type="button"
                onClick={() => {
                  onClose();
                  navigate('/');
                }}
                className="inline-flex h-11 flex-1 items-center justify-center gap-1.5 rounded-xl bg-blue-700 px-4 text-sm font-semibold text-white transition hover:bg-blue-600"
              >
                <span>Continue Shopping</span>
                <ArrowRight className="h-4 w-4" />
              </button>
            </div>
          </div>
        ) : (
          /* STATE 1: SIMPLE CHECKOUT FORM DIALOG */
          <form onSubmit={handleSubmit(onSubmit)} className="p-5 sm:p-6">
            <div className="flex items-center gap-2.5 border-b border-slate-100 pb-3.5 pr-8">
              <span className="flex h-9 w-9 items-center justify-center rounded-xl bg-blue-50 text-blue-700">
                <ShoppingBag className="h-4 w-4" />
              </span>
              <div>
                <h2 className="text-base font-bold text-slate-900">Quick COD Checkout</h2>
                <p className="text-xs text-slate-500">
                  {cartProducts.reduce((s, x) => s + x.quantity, 0)} item(s) • Payable on Delivery:{' '}
                  <strong className="text-slate-900">{formatINR(totals.finalTotal)}</strong>
                </p>
              </div>
            </div>

            {errorMsg && (
              <div className="mt-3 flex items-start gap-2 rounded-lg border border-red-200 bg-red-50 p-3 text-xs font-medium text-red-700">
                <AlertCircle className="mt-0.5 h-4 w-4 shrink-0 text-red-600" />
                <span>{errorMsg}</span>
              </div>
            )}

            <div className="mt-4 space-y-3">
              <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
                <div>
                  <label className="mb-1 block text-xs font-semibold text-slate-700">Full Name *</label>
                  <input placeholder="e.g. Rahul Sharma" {...register('full_name')} className={inputClass} />
                  {errors.full_name && <p className="mt-1 text-[11px] text-red-600">{errors.full_name.message}</p>}
                </div>
                <div>
                  <label className="mb-1 block text-xs font-semibold text-slate-700">Mobile Number *</label>
                  <input placeholder="10-digit mobile" {...register('phone')} className={inputClass} />
                  {errors.phone && <p className="mt-1 text-[11px] text-red-600">{errors.phone.message}</p>}
                </div>
              </div>

              <div>
                <label className="mb-1 block text-xs font-semibold text-slate-700">Email *</label>
                <input type="email" placeholder="you@example.com" {...register('email')} className={inputClass} />
                {errors.email && <p className="mt-1 text-[11px] text-red-600">{errors.email.message}</p>}
              </div>

              <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
                <div>
                  <label className="mb-1 block text-xs font-semibold text-slate-700">House / Flat No *</label>
                  <input placeholder="e.g. B-42" {...register('house_flat')} className={inputClass} />
                  {errors.house_flat && <p className="mt-1 text-[11px] text-red-600">{errors.house_flat.message}</p>}
                </div>
                <div>
                  <label className="mb-1 block text-xs font-semibold text-slate-700">Street / Locality *</label>
                  <input placeholder="e.g. Sector 14" {...register('street')} className={inputClass} />
                  {errors.street && <p className="mt-1 text-[11px] text-red-600">{errors.street.message}</p>}
                </div>
              </div>

              <div className="grid grid-cols-3 gap-2.5">
                <div>
                  <label className="mb-1 block text-xs font-semibold text-slate-700">City *</label>
                  <input placeholder="City" {...register('city')} className={inputClass} />
                  {errors.city && <p className="mt-1 text-[11px] text-red-600">{errors.city.message}</p>}
                </div>
                <div>
                  <label className="mb-1 block text-xs font-semibold text-slate-700">State *</label>
                  <input placeholder="State" {...register('state')} className={inputClass} />
                  {errors.state && <p className="mt-1 text-[11px] text-red-600">{errors.state.message}</p>}
                </div>
                <div>
                  <label className="mb-1 block text-xs font-semibold text-slate-700">PIN Code *</label>
                  <input placeholder="6 digits" maxLength={6} {...register('pin_code')} className={inputClass} />
                  {errors.pin_code && <p className="mt-1 text-[11px] text-red-600">{errors.pin_code.message}</p>}
                </div>
              </div>

              {pinCode.length === 6 && activeRule && (
                <p className="text-xs font-medium text-emerald-700">
                  {activeRule.is_serviceable
                    ? `COD Available (${activeRule.region_name}) • Delivery in ${activeRule.estimated_days_min}–${activeRule.estimated_days_max} days`
                    : 'PIN code currently unserviceable.'}
                </p>
              )}

              {/* Compact Order & COD Strip */}
              <div className="rounded-xl border border-slate-200 bg-slate-50 p-3.5 text-xs">
                <div className="flex justify-between text-slate-600">
                  <span>Subtotal</span>
                  <span className="font-medium text-slate-900">{formatINR(totals.subtotal)}</span>
                </div>
                {totals.couponDiscount > 0 && (
                  <div className="mt-1 flex justify-between text-emerald-700">
                    <span>Coupon Discount</span>
                    <span>-{formatINR(totals.couponDiscount)}</span>
                  </div>
                )}
                <div className="mt-1 flex justify-between text-slate-600">
                  <span>Shipping</span>
                  <span className="font-medium text-slate-900">
                    {totals.shippingCharge === 0 ? 'FREE' : formatINR(totals.shippingCharge)}
                  </span>
                </div>
                <div className="mt-2 flex items-center justify-between border-t border-slate-200 pt-2 text-sm font-bold text-slate-900">
                  <span>Total (Cash on Delivery)</span>
                  <span>{formatINR(totals.finalTotal)}</span>
                </div>
              </div>
            </div>

            <button
              type="submit"
              disabled={submitting || (activeRule ? !activeRule.is_serviceable : false)}
              className="mt-4 flex h-11 w-full items-center justify-center gap-2 rounded-xl bg-orange-600 text-sm font-bold text-white shadow-sm transition hover:bg-orange-700 disabled:bg-slate-300"
            >
              <Banknote className="h-4 w-4" />
              <span>{submitting ? 'Confirming Order...' : `Confirm COD Order — ${formatINR(totals.finalTotal)}`}</span>
            </button>
          </form>
        )}
      </div>
    </div>
  );
}
