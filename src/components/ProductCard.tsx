import React, { useState } from 'react';
import { Link } from 'react-router-dom';
import { Check, CheckCircle2, Heart, ShoppingCart } from 'lucide-react';
import { formatINR, getEffectivePrice } from '../lib/pricing';
import { useStore } from '../context/StoreContext';
import { LazyImage } from './LazyImage';
import type { Product } from '../types/database';

interface ProductCardProps {
  product: Product;
  carName?: string;
  fuelLabel?: string;
  compatibilityLabel?: string;
}

export const ProductCard = React.memo(function ProductCard({ product, carName, fuelLabel, compatibilityLabel }: ProductCardProps) {
  const { addToCart, wishlistIds, toggleWishlist } = useStore();
  const [feedback, setFeedback] = useState<string | null>(null);

  const primaryImage =
    product.images.find((i) => i.is_primary)?.image_url ||
    product.images[0]?.image_url ||
    '/images/parts/oil-filter.jpg';
  const effectivePrice = getEffectivePrice(product.selling_price, product.discount_percent);
  const stock = product.inventory.stock_quantity;
  const inWishlist = wishlistIds.includes(product.id);

  const handleAdd = (e: React.MouseEvent) => {
    e.preventDefault();
    const res = addToCart(product, 1);
    setFeedback(res.ok ? 'Added' : res.error || 'Error');
    setTimeout(() => setFeedback(null), 1800);
  };

  const specEntry = Object.entries(product.specifications || {}).find(
    ([k]) => k !== 'Catalog Note' && k !== 'Note' && k !== 'Fuel Compatibility'
  );
  const fuelTypes = Array.from(
    new Set(product.compatibility.map((c) => c.fuel_type).filter((f): f is string => Boolean(f)))
  );
  const fuelBadge =
    fuelTypes.length === 1 ? fuelTypes[0] : fuelTypes.length > 1 ? fuelTypes.join(' / ') : null;

  const uniqueCarNames = [...new Set(product.compatibility.map((c) => c.car_name).filter(Boolean))];
  const fitmentText = carName
    ? `Compatible with Maruti ${carName}${fuelLabel ? ` (${fuelLabel})` : ''}`
    : compatibilityLabel
    ? compatibilityLabel
    : uniqueCarNames.length > 0
    ? `Fits: ${uniqueCarNames.slice(0, 3).map((n) => `Maruti ${n}`).join(', ')}${uniqueCarNames.length > 3 ? ` +${uniqueCarNames.length - 3} more` : ''}`
    : 'Compatibility not verified';

  const isVerifiedFit = Boolean(carName || compatibilityLabel || uniqueCarNames.length > 0);

  return (
    <div className="group flex flex-col overflow-hidden rounded-xl border border-slate-200 bg-white shadow-sm transition-all duration-200 hover:-translate-y-0.5 hover:border-blue-600/60 hover:shadow-md">
      {/* Studio Image Stage */}
      <div className="relative aspect-[4/3] w-full overflow-hidden border-b border-slate-100 bg-white p-3 sm:p-4">
        <Link to={`/products/${product.slug}`} className="block h-full w-full">
          <LazyImage
            src={primaryImage}
            alt={carName ? `${product.name} for Maruti ${carName}` : product.name}
            className="h-full w-full object-contain transition-transform duration-300 group-hover:scale-105"
          />
        </Link>

        {product.discount_percent > 0 && (
          <span className="absolute left-2 top-2 rounded bg-orange-600 px-1.5 py-0.5 text-[10px] font-bold text-white shadow-sm sm:left-2.5 sm:top-2.5 sm:px-2 sm:text-[11px]">
            {product.discount_percent}% OFF
          </span>
        )}

        <button
          type="button"
          onClick={() => toggleWishlist(product.id)}
          aria-label={inWishlist ? 'Remove from wishlist' : 'Add to wishlist'}
          className="absolute right-2 top-2 flex h-8 w-8 items-center justify-center rounded-full border border-slate-200 bg-white text-slate-500 shadow-sm transition hover:border-red-500 hover:text-red-600 sm:right-2.5 sm:top-2.5"
        >
          <Heart className={`h-4 w-4 ${inWishlist ? 'fill-red-500 text-red-500' : ''}`} />
        </button>

        <span className="absolute bottom-1.5 left-2 rounded border border-slate-200 bg-slate-50 px-1.5 py-0.5 text-[9px] font-semibold text-slate-700 sm:bottom-2 sm:left-2.5 sm:text-[10px]">
          {product.product_type}
        </span>

        {fuelBadge && (
          <span
            className={`absolute bottom-1.5 right-2 rounded px-1.5 py-0.5 text-[9px] font-bold uppercase sm:bottom-2 sm:right-2.5 sm:text-[10px] ${
              fuelBadge === 'Diesel'
                ? 'bg-amber-600 text-white'
                : fuelBadge === 'CNG'
                ? 'bg-emerald-600 text-white'
                : 'bg-blue-700 text-white'
            }`}
          >
            {fuelBadge}
          </span>
        )}
      </div>

      {/* Card Body */}
      <div className="flex flex-1 flex-col justify-between p-2.5 sm:p-4">
        <div>
          <div className="flex items-center justify-between gap-1.5 text-[10px] sm:text-[11px]">
            <span className="truncate font-bold uppercase tracking-wide text-blue-700">
              {product.brand}
            </span>
            <span className="hidden shrink-0 font-mono text-[10px] text-slate-400 sm:inline">
              {product.internal_sku}
            </span>
          </div>

          <Link
            to={`/products/${product.slug}`}
            className="mt-1 block line-clamp-2 text-xs font-bold leading-snug text-slate-900 transition hover:text-blue-700 sm:text-sm"
          >
            {carName ? `${product.name} — Maruti ${carName}` : product.name}
          </Link>

          {/* Technical Metadata */}
          <div className="mt-2 space-y-1 rounded-lg border border-slate-100 bg-slate-50 p-2 text-[10px] sm:text-[11px]">
            {product.oem_number && (
              <div className="flex items-center justify-between gap-2">
                <span className="text-slate-500">OEM Ref:</span>
                <span className="truncate font-mono font-semibold text-slate-800">{product.oem_number}</span>
              </div>
            )}
            {specEntry && (
              <div className="flex items-center justify-between gap-2">
                <span className="truncate text-slate-500">{specEntry[0]}:</span>
                <span className="truncate font-medium text-slate-700">{specEntry[1]}</span>
              </div>
            )}
          </div>

          {/* Green Verified Fitment Box showing Car Name */}
          <div
            className={`mt-2 flex items-start gap-1.5 rounded-lg border px-2 py-1.5 text-[10px] font-semibold sm:px-2.5 sm:text-[11px] ${
              isVerifiedFit
                ? 'border-emerald-200 bg-emerald-50 text-emerald-800'
                : 'border-amber-200 bg-amber-50 text-amber-800'
            }`}
          >
            <CheckCircle2 className="mt-0.5 h-3.5 w-3.5 shrink-0" />
            <span className="line-clamp-2">{fitmentText}</span>
          </div>
        </div>

        {/* Pricing + CTA */}
        <div className="mt-3 border-t border-slate-100 pt-2.5 sm:pt-3">
          <div className="flex flex-wrap items-baseline gap-1.5 sm:gap-2">
            <span className="text-sm font-bold text-slate-900 sm:text-lg">
              {formatINR(effectivePrice)}
            </span>
            {product.discount_percent > 0 && (
              <span className="text-[11px] text-slate-400 line-through sm:text-xs">
                {formatINR(product.selling_price)}
              </span>
            )}
          </div>
          <div className="mt-0.5 text-[10px] sm:text-[11px]">
            {stock <= 0 ? (
              <span className="font-semibold text-red-600">Out of Stock</span>
            ) : stock <= product.inventory.min_stock_level ? (
              <span className="font-semibold text-amber-700">Low Stock ({stock} left)</span>
            ) : (
              <span className="font-medium text-emerald-700">In Stock • Ships Today</span>
            )}
          </div>

          <div className="mt-2.5 flex flex-col gap-1.5 sm:mt-3 sm:flex-row sm:gap-2">
            <button
              type="button"
              disabled={stock <= 0}
              onClick={handleAdd}
              className="flex min-h-[36px] flex-1 items-center justify-center gap-1.5 rounded-lg bg-blue-700 px-2.5 text-xs font-semibold text-white transition hover:bg-blue-800 disabled:cursor-not-allowed disabled:bg-slate-200 disabled:text-slate-500 sm:min-h-[38px]"
            >
              {feedback === 'Added' ? (
                <Check className="h-3.5 w-3.5" />
              ) : (
                <ShoppingCart className="h-3.5 w-3.5" />
              )}
              <span>{feedback || 'Add to Cart'}</span>
            </button>
            <Link
              to={`/products/${product.slug}`}
              className="flex min-h-[32px] items-center justify-center rounded-lg border border-slate-200 bg-white px-2.5 text-[11px] font-semibold text-slate-700 transition hover:border-slate-300 hover:bg-slate-50 sm:min-h-[38px] sm:text-xs"
            >
              Specs
            </Link>
          </div>
        </div>
      </div>
    </div>
  );
});
