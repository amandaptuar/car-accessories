import React, { useState } from 'react';
import { Link } from 'react-router-dom';
import { Check, Heart } from 'lucide-react';
import { formatMarutiMRP, getEffectivePrice } from '../lib/pricing';
import { useStore } from '../context/StoreContext';
import { LazyImage } from './LazyImage';
import type { Product } from '../types/database';

interface ProductCardProps {
  product: Product;
  carName?: string;
}

export const ProductCard = React.memo(function ProductCard({ product, carName }: ProductCardProps) {
  const { addToCart, wishlistIds, toggleWishlist } = useStore();
  const [feedback, setFeedback] = useState<string | null>(null);

  const primaryImage =
    product.images.find((i) => i.is_primary)?.image_url ||
    product.images[0]?.image_url ||
    '/images/parts/oil-filter.jpg';
  const fallbackImage =
    product.images.find((i) => !i.is_primary)?.image_url ||
    '/images/parts/oil-filter.jpg';
  const effectivePrice = getEffectivePrice(product.selling_price, product.discount_percent);
  const formattedMrp = formatMarutiMRP(effectivePrice);
  const stock = product.inventory.stock_quantity;
  const inWishlist = wishlistIds.includes(product.id);

  const handleAdd = (e: React.MouseEvent) => {
    e.preventDefault();
    const res = addToCart(product, 1);
    setFeedback(res.ok ? 'Added' : res.error || 'Error');
    setTimeout(() => setFeedback(null), 1600);
  };

  return (
    <div className="group flex flex-col overflow-hidden rounded-[6px] border border-slate-200 bg-[#f4f5f7] transition-shadow duration-200 hover:shadow-md">
      {/* Crisp White Studio Photo Frame */}
      <div className="relative flex aspect-[4/3] w-full items-center justify-center overflow-hidden border-b border-slate-200/70 bg-white p-3.5 sm:p-4">
        <Link to={`/products/${product.slug}`} className="flex h-full w-full items-center justify-center">
          <LazyImage
            src={primaryImage}
            fallbackSrc={fallbackImage}
            alt={carName ? `${product.name} for Maruti ${carName}` : product.name}
            className="h-full w-full object-contain transition-transform duration-300 group-hover:scale-105"
          />
        </Link>

        <button
          type="button"
          onClick={() => toggleWishlist(product.id)}
          aria-label={inWishlist ? 'Remove from wishlist' : 'Add to wishlist'}
          className="absolute right-2 top-2 flex h-7 w-7 items-center justify-center rounded-full border border-slate-200/80 bg-white/90 text-slate-400 transition hover:border-red-400 hover:text-red-500"
        >
          <Heart className={`h-3.5 w-3.5 ${inWishlist ? 'fill-red-500 text-red-500' : ''}`} />
        </button>
      </div>

      {/* Maruti Genuine Parts Card Body */}
      <div className="flex flex-1 flex-col justify-between p-3 sm:p-4">
        <div>
          <Link
            to={`/products/${product.slug}`}
            className="block line-clamp-2 text-[11px] font-bold uppercase leading-snug tracking-tight text-slate-900 transition hover:text-[#26469d] sm:text-[13px]"
          >
            {product.name}
          </Link>

          <p className="mt-1 truncate text-[11px] font-medium text-slate-500 sm:text-xs">
            Part No. - {product.oem_number || '—'}
          </p>

          <div className="mt-2.5 text-base font-extrabold tracking-tight text-slate-800 sm:text-lg">
            MRP: ₹ {formattedMrp}
          </div>
          <div className="mt-0.5 text-[11px] font-medium text-slate-500">
            ( ₹ {formattedMrp} / Unit )
          </div>
          {stock <= 0 && (
            <div className="mt-1 text-[11px] font-semibold text-red-600">Out of Stock</div>
          )}
        </div>

        {/* Side-by-side Action Buttons matching Screenshot */}
        <div className="mt-3.5 grid grid-cols-2 gap-2">
          <button
            type="button"
            disabled={stock <= 0}
            onClick={handleAdd}
            className="flex h-9 items-center justify-center gap-1 rounded-[4px] bg-[#26469d] px-2 text-[11px] font-semibold text-white transition hover:bg-[#1e377d] disabled:cursor-not-allowed disabled:bg-slate-300 disabled:text-slate-500 sm:text-xs"
          >
            {feedback === 'Added' && <Check className="h-3.5 w-3.5" />}
            <span>{feedback || 'Add To Cart'}</span>
          </button>

          <Link
            to={`/products/${product.slug}`}
            className="flex h-9 items-center justify-center rounded-[4px] border border-slate-500 bg-transparent px-2 text-[11px] font-medium text-slate-800 transition hover:bg-slate-200/70 sm:text-xs"
          >
            Details
          </Link>
        </div>
      </div>
    </div>
  );
});
