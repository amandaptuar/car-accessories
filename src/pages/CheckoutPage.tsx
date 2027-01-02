import React, { useEffect, useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { z } from 'zod';
import { AlertCircle, Banknote, CheckCircle2, Lock, Truck } from 'lucide-react';
import { dataService } from '../services/dataService';
import { calculateCartTotals, findShippingRuleForPin, formatINR } from '../lib/pricing';
import { useAuth } from '../context/AuthContext';
import { useStore } from '../context/StoreContext';
import { SeoHead } from '../components/SeoHead';
import type { Address, ShippingRule } from '../types/database';

const checkoutSchema = z.object({
  full_name: z.string().min(2, 'Full name is required'),
  email: z.string().email('Valid email is required'),
  phone: z.string().regex(/^[6-9]\d{9}$/, 'Enter a valid 10-digit Indian mobile number'),
  house_flat: z.string().min(1, 'House / Flat number is required'),
  street: z.string().min(2, 'Street is required'),
  area: z.string().min(2, 'Area / Locality is required'),
  city: z.string().min(2, 'City is required'),
  state: z.string().min(2, 'State is required'),
  pin_code: z.string().regex(/^\d{6}$/, 'Enter a valid 6-digit PIN code'),
  country: z.string().min(2, 'Country is required'),
  payment_method: z.literal('cod'),
});

type CheckoutFormValues = z.infer<typeof checkoutSchema>;

export function CheckoutPage() {
  const navigate = useNavigate();
  const { user } = useAuth();
  const { settings, cartProducts, appliedCoupon, clearCart, refreshSettings } = useStore();

  const [shippingRules, setShippingRules] = useState<ShippingRule[]>([]);
  const [savedAddresses, setSavedAddresses] = useState<Address[]>([]);
  const [submitting, setSubmitting] = useState(false);
  const [errorMsg, setErrorMsg] = useState<string | null>(null);

  const {
    register,
    handleSubmit,
    watch,
    setValue,
    formState: { errors },
  } = useForm<CheckoutFormValues>({
    resolver: zodResolver(checkoutSchema),
    defaultValues: {
      full_name: user?.full_name || '',
      email: user?.email || '',
      phone: user?.phone || '',
      country: 'India',
      payment_method: 'cod',
    },
  });

  useEffect(() => {
    dataService.getShippingRules().then(setShippingRules);
    if (user) {
      setValue('full_name', user.full_name);
      setValue('email', user.email);
      if (user.phone) setValue('phone', user.phone);
      dataService.getAddresses(user.id).then(setSavedAddresses);
    }
  }, [user, setValue]);

  const pinCode = watch('pin_code') || '';
  const activeRule = findShippingRuleForPin(pinCode, shippingRules);
  const totals = calculateCartTotals(cartProducts, appliedCoupon, settings, activeRule);

  const fillAddress = (addr: Address) => {
    setValue('full_name', addr.full_name);
    setValue('phone', addr.phone);
    setValue('house_flat', addr.house_flat);
    setValue('street', addr.street);
    setValue('area', addr.area);
    setValue('city', addr.city);
    setValue('state', addr.state);
    setValue('pin_code', addr.pin_code);
    setValue('country', addr.country);
  };

  const onSubmit = async (values: CheckoutFormValues) => {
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
          area: values.area,
          city: values.city,
          state: values.state,
          pin_code: values.pin_code,
          country: values.country,
        },
        items: cartProducts.map((cp) => ({ product_id: cp.product.id, quantity: cp.quantity })),
        payment_method: 'cod',
        coupon_code: appliedCoupon?.code || null,
      });

      clearCart();
      await refreshSettings();
      navigate(`/order-confirmation/${orderRes.order_number}`);
    } catch (err) {
      setErrorMsg(err instanceof Error ? err.message : 'Checkout failed.');
    } finally {
      setSubmitting(false);
    }
  };

  if (cartProducts.length === 0) {
    return (
      <div className="mx-auto max-w-3xl px-4 py-16 text-center">
        <div className="rounded-xl border border-slate-200 bg-white p-8 shadow-sm">
          <h1 className="text-2xl font-bold text-slate-900">Your Cart is Empty</h1>
          <Link to="/cars" className="mt-4 inline-block rounded-lg bg-blue-700 px-5 py-2.5 text-sm font-semibold text-white hover:bg-blue-600">
            Shop Maruti Suzuki Parts
          </Link>
        </div>
      </div>
    );
  }

  const inputClass =
    'h-10 w-full rounded-lg border border-slate-300 bg-white px-3 text-sm text-slate-900 placeholder:text-slate-400 focus:border-blue-600 focus:outline-none focus:ring-2 focus:ring-blue-600/20';

  return (
    <div className="mx-auto max-w-7xl px-3 py-8 sm:px-6">
      <SeoHead
        title={`Checkout — ${settings.site_name}`}
        description="Complete your spare parts order with Cash on Delivery."
        canonicalPath="/checkout"
        noIndex
      />

      <h1 className="text-2xl font-bold text-slate-900 sm:text-3xl">Secure Checkout</h1>
      <p className="mt-1 text-sm text-slate-500">Confirm your delivery address and place your Cash on Delivery order.</p>

      {errorMsg && (
        <div className="mt-4 flex items-start gap-2 rounded-xl border border-red-200 bg-red-50 p-4 text-sm text-red-800">
          <AlertCircle className="mt-0.5 h-4 w-4 shrink-0 text-red-600" />
          <span>{errorMsg}</span>
        </div>
      )}

      <form onSubmit={handleSubmit(onSubmit)} className="mt-6 grid grid-cols-1 gap-8 lg:grid-cols-12">
        <div className="space-y-6 lg:col-span-8">
          <section className="rounded-xl border border-slate-200 bg-white p-5 shadow-sm sm:p-6">
            <h2 className="text-base font-bold text-slate-900">1. Customer Information</h2>
            <div className="mt-4 grid grid-cols-1 gap-4 sm:grid-cols-3">
              <div>
                <label className="mb-1 block text-xs font-semibold text-slate-700">Full Name *</label>
                <input {...register('full_name')} className={inputClass} />
                {errors.full_name && <p className="mt-1 text-xs text-red-600">{errors.full_name.message}</p>}
              </div>
              <div>
                <label className="mb-1 block text-xs font-semibold text-slate-700">Email *</label>
                <input type="email" {...register('email')} className={inputClass} />
                {errors.email && <p className="mt-1 text-xs text-red-600">{errors.email.message}</p>}
              </div>
              <div>
                <label className="mb-1 block text-xs font-semibold text-slate-700">Mobile Number *</label>
                <input {...register('phone')} placeholder="10-digit mobile" className={inputClass} />
                {errors.phone && <p className="mt-1 text-xs text-red-600">{errors.phone.message}</p>}
              </div>
            </div>
          </section>

          <section className="rounded-xl border border-slate-200 bg-white p-5 shadow-sm sm:p-6">
            <div className="flex flex-wrap items-center justify-between gap-2">
              <h2 className="text-base font-bold text-slate-900">2. Shipping Address</h2>
              {savedAddresses.length > 0 && (
                <div className="flex flex-wrap gap-2">
                  {savedAddresses.map((addr) => (
                    <button
                      key={addr.id}
                      type="button"
                      onClick={() => fillAddress(addr)}
                      className="rounded border border-blue-200 bg-blue-50 px-2.5 py-1 text-xs font-medium text-blue-700 hover:bg-blue-100"
                    >
                      Use {addr.city} ({addr.pin_code})
                    </button>
                  ))}
                </div>
              )}
            </div>

            <div className="mt-4 grid grid-cols-1 gap-4 sm:grid-cols-2">
              <div>
                <label className="mb-1 block text-xs font-semibold text-slate-700">House / Flat Number *</label>
                <input {...register('house_flat')} className={inputClass} />
                {errors.house_flat && <p className="mt-1 text-xs text-red-600">{errors.house_flat.message}</p>}
              </div>
              <div>
                <label className="mb-1 block text-xs font-semibold text-slate-700">Street *</label>
                <input {...register('street')} className={inputClass} />
                {errors.street && <p className="mt-1 text-xs text-red-600">{errors.street.message}</p>}
              </div>
              <div>
                <label className="mb-1 block text-xs font-semibold text-slate-700">Area / Locality *</label>
                <input {...register('area')} className={inputClass} />
                {errors.area && <p className="mt-1 text-xs text-red-600">{errors.area.message}</p>}
              </div>
              <div>
                <label className="mb-1 block text-xs font-semibold text-slate-700">City *</label>
                <input {...register('city')} className={inputClass} />
                {errors.city && <p className="mt-1 text-xs text-red-600">{errors.city.message}</p>}
              </div>
              <div>
                <label className="mb-1 block text-xs font-semibold text-slate-700">State *</label>
                <input {...register('state')} className={inputClass} />
                {errors.state && <p className="mt-1 text-xs text-red-600">{errors.state.message}</p>}
              </div>
              <div>
                <label className="mb-1 block text-xs font-semibold text-slate-700">PIN Code *</label>
                <input {...register('pin_code')} maxLength={6} className={inputClass} />
                {errors.pin_code && <p className="mt-1 text-xs text-red-600">{errors.pin_code.message}</p>}
                {pinCode.length === 6 && activeRule && (
                  <p className="mt-1 text-xs font-medium text-emerald-700">
                    {activeRule.is_serviceable
                      ? `Serviceable (${activeRule.region_name}): Est. ${activeRule.estimated_days_min}–${activeRule.estimated_days_max} business days via ${activeRule.courier_partner}.`
                      : 'PIN code currently unserviceable.'}
                  </p>
                )}
              </div>
              <div className="sm:col-span-2">
                <label className="mb-1 block text-xs font-semibold text-slate-700">Country *</label>
                <input {...register('country')} className={inputClass} />
              </div>
            </div>
          </section>

          <section className="rounded-xl border border-slate-200 bg-white p-5 shadow-sm sm:p-6">
            <h2 className="text-base font-bold text-slate-900">4. Payment Method</h2>

            <div className="mt-4">
              <label className="flex cursor-pointer items-start gap-3 rounded-xl border-2 border-blue-600 bg-blue-50/50 p-4">
                <input type="radio" value="cod" checked readOnly {...register('payment_method')} className="mt-1 accent-blue-700" />
                <div className="flex-1">
                  <div className="flex items-center justify-between gap-2">
                    <div className="flex items-center gap-2 text-sm font-bold text-slate-900">
                      <Banknote className="h-4 w-4 text-emerald-600" />
                      <span>Cash on Delivery (COD)</span>
                    </div>
                    <span className="rounded-full bg-emerald-100 px-2.5 py-0.5 text-[11px] font-bold text-emerald-800">
                      Active
                    </span>
                  </div>
                  <p className="mt-1 text-xs text-slate-600">
                    Pay in cash or UPI directly to the courier executive at your doorstep upon delivery.
                  </p>
                </div>
              </label>
            </div>
          </section>
        </div>

        <div className="lg:col-span-4">
          <div className="sticky top-24 rounded-xl border border-slate-200 bg-white p-5 shadow-sm">
            <h2 className="text-base font-bold text-slate-900">3. Order Summary</h2>

            <div className="mt-4 max-h-64 divide-y divide-slate-100 overflow-y-auto">
              {cartProducts.map(({ product, quantity }) => (
                <div key={product.id} className="flex items-center gap-3 py-2.5 text-xs">
                  <div className="h-12 w-12 shrink-0 rounded border border-slate-100 bg-white p-1">
                    <img
                      src={product.images[0]?.image_url || '/images/parts/oil-filter.jpg'}
                      alt={product.name}
                      className="h-full w-full object-contain"
                    />
                  </div>
                  <div className="min-w-0 flex-1">
                    <div className="truncate font-semibold text-slate-900">{product.name}</div>
                    <div className="font-mono text-slate-500">
                      Part No: {product.oem_number || '—'} • Qty: {quantity}
                    </div>
                  </div>
                </div>
              ))}
            </div>

            <dl className="mt-4 space-y-2 border-t border-slate-100 pt-4 text-sm">
              <div className="flex justify-between">
                <dt className="text-slate-600">Subtotal</dt>
                <dd className="text-slate-900">{formatINR(totals.subtotal)}</dd>
              </div>
              {totals.couponDiscount > 0 && (
                <div className="flex justify-between text-emerald-700">
                  <dt>Discount</dt>
                  <dd>-{formatINR(totals.couponDiscount)}</dd>
                </div>
              )}
              <div className="flex justify-between">
                <dt className="text-slate-600">Shipping</dt>
                <dd className="text-slate-900">{totals.shippingCharge === 0 ? 'FREE' : formatINR(totals.shippingCharge)}</dd>
              </div>
              <div className="flex justify-between text-xs text-slate-500">
                <dt>GST Included</dt>
                <dd>{formatINR(totals.taxIncluded)}</dd>
              </div>
              <div className="flex justify-between border-t border-slate-200 pt-3 text-base font-bold text-slate-900">
                <dt>Payable on Delivery</dt>
                <dd>{formatINR(totals.finalTotal)}</dd>
              </div>
            </dl>

            <button
              type="submit"
              disabled={submitting || (activeRule ? !activeRule.is_serviceable : false)}
              className="mt-5 flex h-11 w-full items-center justify-center gap-2 rounded-lg bg-orange-600 text-sm font-semibold text-white transition hover:bg-orange-700 disabled:bg-slate-200 disabled:text-slate-500"
            >
              <Lock className="h-4 w-4" />
              <span>{submitting ? 'Placing COD Order...' : `Place COD Order (${formatINR(totals.finalTotal)})`}</span>
            </button>

            <div className="mt-3 space-y-1 text-[11px] text-slate-500">
              <p className="flex items-center justify-center gap-1">
                <CheckCircle2 className="h-3.5 w-3.5 text-emerald-600" />
                Stock locked atomically during checkout.
              </p>
              <p className="flex items-center justify-center gap-1">
                <Truck className="h-3.5 w-3.5 text-blue-700" />
                Cash on Delivery verified across serviceable PIN codes.
              </p>
            </div>
          </div>
        </div>
      </form>
    </div>
  );
}
