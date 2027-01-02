import React, { useState } from 'react';
import { Link } from 'react-router-dom';
import { ShoppingBag, Trash2 } from 'lucide-react';
import { dataService } from '../services/dataService';
import { calculateCartTotals, formatINR, getEffectivePrice } from '../lib/pricing';
import { useAuth } from '../context/AuthContext';
import { useStore } from '../context/StoreContext';
import { SeoHead } from '../components/SeoHead';
import { CheckoutModal } from '../components/CheckoutModal';

export function CartPage() {
  const { user } = useAuth();
  const {
    settings,
    cartProducts,
    cartLoading,
    appliedCoupon,
    setAppliedCoupon,
    updateCartQty,
    removeFromCart,
  } = useStore();

  const [couponInput, setCouponInput] = useState(appliedCoupon?.code || '');
  const [couponMessage, setCouponMessage] = useState<string | null>(null);
  const [qtyError, setQtyError] = useState<string | null>(null);
  const [checkoutOpen, setCheckoutOpen] = useState(false);

  const totals = calculateCartTotals(cartProducts, appliedCoupon, settings);

  const handleApplyCoupon = async (e: React.FormEvent) => {
    e.preventDefault();
    setCouponMessage(null);
    const res = await dataService.validateCoupon(couponInput, totals.subtotal, user?.id);
    if (res.valid && res.coupon) {
      setAppliedCoupon(res.coupon);
      setCouponMessage(`Coupon ${res.coupon.code} applied! Saved ${formatINR(res.discount || 0)}.`);
    } else {
      setAppliedCoupon(null);
      setCouponMessage(res.error || 'Invalid coupon.');
    }
  };

  return (
    <div className="mx-auto max-w-7xl px-3 py-8 sm:px-6">
      <SeoHead
        title={`Shopping Cart (${cartProducts.length}) — ${settings.site_name}`}
        description="Review selected Maruti Suzuki spare parts, update quantities, apply coupons, and proceed to checkout."
        canonicalPath="/cart"
        noIndex
      />

      <h1 className="text-2xl font-bold text-slate-900 sm:text-3xl">Shopping Cart</h1>

      {cartLoading ? (
        <div className="mt-6 space-y-3">
          {[1, 2].map((i) => (
            <div key={i} className="h-24 animate-pulse rounded-xl border border-slate-200 bg-white" />
          ))}
        </div>
      ) : cartProducts.length === 0 ? (
        <div className="mt-6 rounded-xl border border-slate-200 bg-white p-12 text-center shadow-sm">
          <ShoppingBag className="mx-auto h-10 w-10 text-slate-400" />
          <h2 className="mt-3 text-lg font-semibold text-slate-900">Your cart is empty</h2>
          <p className="mt-1 text-sm text-slate-600">Select your Maruti Suzuki car to find compatible spare parts.</p>
          <Link to="/cars" className="mt-5 inline-block rounded-lg bg-blue-700 px-5 py-2.5 text-sm font-semibold text-white">
            Browse Cars
          </Link>
        </div>
      ) : (
        <div className="mt-6 grid grid-cols-1 gap-6 lg:grid-cols-12">
          <div className="space-y-3 lg:col-span-8">
            {qtyError && (
              <div className="rounded-lg border border-red-200 bg-red-50 px-4 py-2 text-xs font-medium text-red-700">
                {qtyError}
              </div>
            )}

            {cartProducts.map(({ product, quantity }) => {
              const img = product.images[0]?.image_url || '/images/parts/oil-filter.jpg';
              const unit = getEffectivePrice(product.selling_price, product.discount_percent);
              const maxStock = product.inventory.stock_quantity;

              return (
                <div
                  key={product.id}
                  className="flex flex-col gap-4 rounded-xl border border-slate-200 bg-white p-4 shadow-sm sm:flex-row sm:items-center sm:justify-between"
                >
                  <div className="flex items-center gap-4">
                    <div className="h-20 w-20 shrink-0 rounded-lg border border-slate-100 bg-white p-1.5">
                      <img src={img} alt={product.name} className="h-full w-full object-contain" />
                    </div>
                    <div>
                      <Link to={`/products/${product.slug}`} className="text-sm font-semibold text-slate-900 hover:text-blue-700">
                        {product.name}
                      </Link>
                      <div className="mt-1 font-mono text-xs text-slate-500">
                        Part Number: {product.oem_number || '—'}
                      </div>
                      <div className="mt-1 text-sm font-bold text-slate-900">{formatINR(unit)}</div>
                    </div>
                  </div>

                  <div className="flex items-center justify-between gap-4 sm:justify-end">
                    <div className="flex items-center rounded-lg border border-slate-300 bg-white">
                      <button
                        type="button"
                        onClick={() => {
                          setQtyError(null);
                          updateCartQty(product, quantity - 1);
                        }}
                        className="h-9 w-9 text-sm font-semibold text-slate-700 hover:bg-slate-50"
                      >
                        -
                      </button>
                      <span className="w-10 text-center text-sm font-semibold text-slate-900">{quantity}</span>
                      <button
                        type="button"
                        onClick={() => {
                          const res = updateCartQty(product, quantity + 1);
                          setQtyError(res.ok ? null : res.error || null);
                        }}
                        disabled={quantity >= maxStock}
                        className="h-9 w-9 text-sm font-semibold text-slate-700 hover:bg-slate-50 disabled:text-slate-300"
                      >
                        +
                      </button>
                    </div>

                    <div className="text-right">
                      <div className="text-sm font-bold text-slate-900">{formatINR(unit * quantity)}</div>
                      <button
                        type="button"
                        onClick={() => removeFromCart(product.id)}
                        className="mt-1 inline-flex items-center gap-1 text-xs text-red-600 hover:underline"
                      >
                        <Trash2 className="h-3.5 w-3.5" /> Remove
                      </button>
                    </div>
                  </div>
                </div>
              );
            })}
          </div>

          <div className="lg:col-span-4">
            <div className="rounded-xl border border-slate-200 bg-white p-5 shadow-sm">
              <h2 className="text-lg font-bold text-slate-900">Order Summary</h2>

              <form onSubmit={handleApplyCoupon} className="mt-4 flex gap-2">
                <input
                  type="text"
                  value={couponInput}
                  onChange={(e) => setCouponInput(e.target.value)}
                  placeholder="Coupon (e.g. MARUTI10)"
                  className="h-10 flex-1 rounded-lg border border-slate-300 bg-white px-3 text-xs uppercase text-slate-900 placeholder:text-slate-400"
                />
                <button
                  type="submit"
                  className="h-10 rounded-lg border border-blue-700 px-3 text-xs font-semibold text-blue-700 hover:bg-blue-50"
                >
                  Apply
                </button>
              </form>
              {couponMessage && <p className="mt-2 text-xs text-slate-600">{couponMessage}</p>}

              <dl className="mt-5 space-y-2.5 border-t border-slate-100 pt-4 text-sm">
                <div className="flex justify-between">
                  <dt className="text-slate-600">Subtotal</dt>
                  <dd className="font-medium text-slate-900">{formatINR(totals.subtotal)}</dd>
                </div>
                {totals.productSavings > 0 && (
                  <div className="flex justify-between text-emerald-700">
                    <dt>Product Discount</dt>
                    <dd>-{formatINR(totals.productSavings)}</dd>
                  </div>
                )}
                {totals.couponDiscount > 0 && (
                  <div className="flex justify-between text-emerald-700">
                    <dt>Coupon ({appliedCoupon?.code})</dt>
                    <dd>-{formatINR(totals.couponDiscount)}</dd>
                  </div>
                )}
                <div className="flex justify-between">
                  <dt className="text-slate-600">Shipping</dt>
                  <dd className="font-medium text-slate-900">
                    {totals.shippingCharge === 0 ? 'FREE' : formatINR(totals.shippingCharge)}
                  </dd>
                </div>
                <div className="flex justify-between text-xs text-slate-500">
                  <dt>GST Included</dt>
                  <dd>{formatINR(totals.taxIncluded)}</dd>
                </div>
                <div className="flex justify-between border-t border-slate-200 pt-3 text-base font-bold text-slate-900">
                  <dt>Total Payable</dt>
                  <dd>{formatINR(totals.finalTotal)}</dd>
                </div>
              </dl>

              {totals.amountToFreeShipping > 0 && (
                <p className="mt-3 rounded-lg border border-blue-200 bg-blue-50 p-2.5 text-xs text-blue-800">
                  Add {formatINR(totals.amountToFreeShipping)} more for free shipping.
                </p>
              )}

              <button
                type="button"
                onClick={() => setCheckoutOpen(true)}
                className="mt-5 flex h-11 w-full items-center justify-center rounded-lg bg-orange-600 text-sm font-semibold text-white hover:bg-orange-700"
              >
                Proceed to Checkout
              </button>
            </div>
          </div>
        </div>
      )}

      <CheckoutModal open={checkoutOpen} onClose={() => setCheckoutOpen(false)} />
    </div>
  );
}
