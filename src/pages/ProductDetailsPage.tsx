import React, { useEffect, useState } from 'react';
import { Link, useParams } from 'react-router-dom';
import {
  CheckCircle2,
  ChevronRight,
  Heart,
  RotateCcw,
  ShieldCheck,
  ShoppingCart,
  Star,
  Truck,
} from 'lucide-react';
import { dataService } from '../services/dataService';
import { formatINR, getEffectivePrice } from '../lib/pricing';
import { useAuth } from '../context/AuthContext';
import { useStore } from '../context/StoreContext';
import { SeoHead } from '../components/SeoHead';
import { ProductCard } from '../components/ProductCard';
import { CheckoutModal } from '../components/CheckoutModal';
import { LazyImage } from '../components/LazyImage';
import { ProductDetailsSkeleton } from '../components/Skeletons';
import type { Product, Review } from '../types/database';

export function ProductDetailsPage() {
  const { productSlug } = useParams<{ productSlug: string }>();
  const { user } = useAuth();
  const {
    settings,
    addToCart,
    wishlistIds,
    toggleWishlist,
    recentlyViewedIds,
    recordProductView,
  } = useStore();

  const [product, setProduct] = useState<Product | null>(null);
  const [related, setRelated] = useState<Product[]>([]);
  const [recentProducts, setRecentProducts] = useState<Product[]>([]);
  const [reviews, setReviews] = useState<Review[]>([]);
  const [selectedImageIdx, setSelectedImageIdx] = useState(0);
  const [quantity, setQuantity] = useState(1);
  const [cartMsg, setCartMsg] = useState<string | null>(null);
  const [checkoutOpen, setCheckoutOpen] = useState(false);
  const [loading, setLoading] = useState(true);

  const [reviewRating, setReviewRating] = useState(5);
  const [reviewTitle, setReviewTitle] = useState('');
  const [reviewComment, setReviewComment] = useState('');
  const [reviewStatus, setReviewStatus] = useState<string | null>(null);

  useEffect(() => {
    if (!productSlug) return;
    let active = true;
    setLoading(true);
    dataService
      .getProducts()
      .then(async (all) => {
        if (!active) return;
        const found = all.find((p) => p.slug === productSlug) || null;
        setProduct(found);
        setSelectedImageIdx(0);
        setQuantity(1);
        if (found) {
          recordProductView(found.id);
          setRelated(
            all.filter((p) => p.id !== found.id && p.category_id === found.category_id).slice(0, 4)
          );
          setRecentProducts(
            recentlyViewedIds
              .filter((id) => id !== found.id)
              .map((id) => all.find((p) => p.id === id))
              .filter((x): x is Product => Boolean(x))
              .slice(0, 4)
          );
          const revs = await dataService.getProductReviews(found.id);
          if (active) setReviews(revs);
        }
      })
      .finally(() => {
        if (active) setLoading(false);
      });
    return () => {
      active = false;
    };
  }, [productSlug, recordProductView, recentlyViewedIds]);

  if (loading) {
    return <ProductDetailsSkeleton />;
  }

  if (!product) {
    return (
      <div className="mx-auto max-w-3xl px-4 py-16 text-center">
        <h1 className="text-2xl font-bold text-slate-900">Spare Part Not Found</h1>
        <p className="mt-2 text-sm text-slate-600">This spare part listing is unavailable or archived.</p>
        <Link to="/categories" className="mt-4 inline-block rounded-lg bg-blue-700 px-5 py-2.5 text-sm font-semibold text-white">
          Browse Categories
        </Link>
      </div>
    );
  }

  const images =
    product.images.length > 0
      ? product.images
      : [{ id: 'fallback', product_id: product.id, image_url: '/images/parts/oil-filter.jpg', alt_text: product.name, is_primary: true, sort_order: 1 }];
  const activeImg = images[selectedImageIdx] || images[0];
  const effectivePrice = getEffectivePrice(product.selling_price, product.discount_percent);
  const stock = product.inventory.stock_quantity;
  const inWishlist = wishlistIds.includes(product.id);
  const avgRating =
    reviews.length > 0
      ? (reviews.reduce((s, r) => s + r.rating, 0) / reviews.length).toFixed(1)
      : null;

  const handleAdd = () => {
    const res = addToCart(product, quantity);
    setCartMsg(res.ok ? 'Added to cart.' : res.error || 'Unable to add');
  };

  const handleBuyNow = () => {
    const res = addToCart(product, quantity);
    if (res.ok) setCheckoutOpen(true);
    else setCartMsg(res.error || 'Unable to proceed');
  };

  const handleReviewSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!user) return;
    try {
      await dataService.submitReview({
        product_id: product.id,
        user_id: user.id,
        user_name: user.full_name,
        rating: reviewRating,
        title: reviewTitle,
        comment: reviewComment,
      });
      const updated = await dataService.getProductReviews(product.id);
      setReviews(updated);
      setReviewTitle('');
      setReviewComment('');
      setReviewStatus('Review submitted.');
    } catch (err) {
      setReviewStatus(err instanceof Error ? err.message : 'Failed to submit review');
    }
  };

  return (
    <div className="mx-auto max-w-7xl px-3 py-6 sm:px-6 sm:py-8">
      <SeoHead
        title={`${product.name} (${product.internal_sku}) — ${settings.site_name}`}
        description={product.description}
        canonicalPath={`/products/${product.slug}`}
        ogImage={activeImg.image_url}
        structuredData={{
          '@context': 'https://schema.org',
          '@type': 'Product',
          name: product.name,
          sku: product.internal_sku,
          mpn: product.oem_number || product.manufacturer_part_number || undefined,
          brand: { '@type': 'Brand', name: product.brand },
          description: product.description,
          offers: {
            '@type': 'Offer',
            priceCurrency: 'INR',
            price: effectivePrice,
            availability: stock > 0 ? 'https://schema.org/InStock' : 'https://schema.org/OutOfStock',
          },
        }}
      />

      {/* Breadcrumb */}
      <nav className="mb-4 flex flex-wrap items-center gap-1.5 text-xs text-slate-500">
        <Link to="/" className="hover:text-blue-700">Home</Link>
        <ChevronRight className="h-3.5 w-3.5" />
        <Link to={`/categories/${product.category_slug || 'engine'}`} className="hover:text-blue-700">
          {product.category_name || 'Spare Parts'}
        </Link>
        <ChevronRight className="h-3.5 w-3.5" />
        <span className="font-medium text-slate-900">{product.name}</span>
      </nav>

      {/* Main Product Panel */}
      <div className="animate-fade-in-up grid grid-cols-1 gap-8 rounded-xl border border-slate-200 bg-white p-4 shadow-sm lg:grid-cols-12 sm:p-8">
        {/* Image Gallery */}
        <div className="lg:col-span-5">
          <div className="aspect-square overflow-hidden rounded-xl border border-slate-200 bg-white p-6">
            <LazyImage eager src={activeImg.image_url} alt={activeImg.alt_text || product.name} className="h-full w-full object-contain" />
          </div>
          {images.length > 1 && (
            <div className="mt-3 flex gap-2 overflow-x-auto">
              {images.map((im, idx) => (
                <button
                  key={im.id}
                  type="button"
                  onClick={() => setSelectedImageIdx(idx)}
                  className={`h-16 w-16 shrink-0 rounded-lg border bg-white p-1 transition ${
                    idx === selectedImageIdx ? 'border-blue-700 ring-2 ring-blue-600/20' : 'border-slate-200'
                  }`}
                >
                  <LazyImage src={im.image_url} alt="" className="h-full w-full object-contain" />
                </button>
              ))}
            </div>
          )}
        </div>

        {/* Product Info */}
        <div className="lg:col-span-7">
          <div className="flex flex-wrap items-center gap-2 text-xs">
            <span className="rounded bg-slate-100 px-2.5 py-0.5 font-semibold text-slate-800">{product.brand}</span>
            <span className="rounded border border-blue-200 bg-blue-50 px-2.5 py-0.5 font-semibold text-blue-700">
              {product.product_type}
            </span>
            {product.subcategory_name && (
              <span className="rounded border border-slate-200 bg-slate-50 px-2.5 py-0.5 text-slate-700">
                {product.subcategory_name}
              </span>
            )}
            {avgRating && (
              <span className="inline-flex items-center gap-1 rounded border border-emerald-200 bg-emerald-50 px-2 py-0.5 font-semibold text-emerald-700">
                <Star className="h-3.5 w-3.5 fill-emerald-600 text-emerald-600" />
                {avgRating} ({reviews.length})
              </span>
            )}
          </div>

          <h1 className="mt-3 text-2xl font-bold text-slate-900 sm:text-3xl">{product.name}</h1>

          <div className="mt-4 grid grid-cols-1 gap-2.5 rounded-lg border border-slate-200 bg-slate-50 p-3.5 text-xs sm:grid-cols-3">
            <div>
              <span className="text-slate-500">Internal SKU</span>
              <div className="mt-0.5 font-mono font-semibold text-slate-900">{product.internal_sku}</div>
            </div>
            <div>
              <span className="text-slate-500">OEM Reference</span>
              <div className="mt-0.5 font-mono font-semibold text-slate-900">{product.oem_number || 'Not Listed'}</div>
            </div>
            <div>
              <span className="text-slate-500">Mfr Part Number</span>
              <div className="mt-0.5 font-mono font-semibold text-slate-900">{product.manufacturer_part_number || 'Not Listed'}</div>
            </div>
          </div>

          {/* Pricing */}
          <div className="mt-5 flex flex-wrap items-baseline gap-3">
            <span className="text-3xl font-bold text-slate-900">{formatINR(effectivePrice)}</span>
            {product.discount_percent > 0 && (
              <>
                <span className="text-base text-slate-400 line-through">{formatINR(product.selling_price)}</span>
                <span className="rounded bg-orange-600 px-2 py-0.5 text-xs font-bold text-white">
                  Save {product.discount_percent}%
                </span>
              </>
            )}
            <span className="text-xs text-slate-500">(Incl. {product.gst_rate}% GST)</span>
          </div>

          <div className="mt-2 text-sm">
            {stock <= 0 ? (
              <span className="font-semibold text-red-600">Currently Out of Stock</span>
            ) : stock <= product.inventory.min_stock_level ? (
              <span className="font-semibold text-amber-700">Low Stock — Only {stock} left</span>
            ) : (
              <span className="inline-flex items-center gap-1.5 font-semibold text-emerald-700">
                <CheckCircle2 className="h-4 w-4" /> In Stock ({stock} available)
              </span>
            )}
          </div>

          <p className="mt-4 text-sm leading-relaxed text-slate-700">{product.description}</p>

          {/* Actions */}
          <div className="mt-6 flex flex-wrap items-center gap-3">
            <div className="flex items-center rounded-lg border border-slate-300 bg-white">
              <button
                type="button"
                onClick={() => setQuantity((q) => Math.max(1, q - 1))}
                className="h-11 w-10 text-base font-semibold text-slate-700 hover:bg-slate-50"
              >
                -
              </button>
              <input
                type="number"
                min={1}
                max={Math.max(1, stock)}
                value={quantity}
                onChange={(e) => setQuantity(Math.min(Math.max(1, stock), Math.max(1, Number(e.target.value) || 1)))}
                className="h-11 w-14 border-x border-slate-300 bg-transparent text-center text-sm font-semibold text-slate-900"
                aria-label="Quantity"
              />
              <button
                type="button"
                onClick={() => setQuantity((q) => Math.min(Math.max(1, stock), q + 1))}
                className="h-11 w-10 text-base font-semibold text-slate-700 hover:bg-slate-50"
              >
                +
              </button>
            </div>

            <button
              type="button"
              disabled={stock <= 0}
              onClick={handleAdd}
              className="flex h-11 flex-1 min-w-[150px] items-center justify-center gap-2 rounded-lg bg-blue-700 px-5 text-sm font-semibold text-white hover:bg-blue-800 disabled:bg-slate-200 disabled:text-slate-500"
            >
              <ShoppingCart className="h-4 w-4" /> Add to Cart
            </button>

            <button
              type="button"
              disabled={stock <= 0}
              onClick={handleBuyNow}
              className="flex h-11 flex-1 min-w-[140px] items-center justify-center rounded-lg bg-orange-600 px-5 text-sm font-semibold text-white hover:bg-orange-700 disabled:bg-slate-200 disabled:text-slate-500"
            >
              Buy Now
            </button>

            <button
              type="button"
              onClick={() => toggleWishlist(product.id)}
              className="flex h-11 items-center justify-center gap-1.5 rounded-lg border border-slate-300 bg-white px-4 text-sm font-medium text-slate-700 hover:border-slate-400"
            >
              <Heart className={`h-4 w-4 ${inWishlist ? 'fill-red-500 text-red-500' : ''}`} />
              <span className="hidden sm:inline">{inWishlist ? 'Saved' : 'Wishlist'}</span>
            </button>
          </div>

          {cartMsg && <p className="mt-2 text-xs font-medium text-emerald-700">{cartMsg}</p>}

          {/* Shipping, Return & Warranty metadata */}
          <div className="mt-6 grid grid-cols-1 gap-3 border-t border-slate-100 pt-5 text-xs text-slate-600 sm:grid-cols-3">
            <div className="flex items-start gap-2">
              <Truck className="h-4 w-4 shrink-0 text-blue-700" />
              <div>
                <div className="font-semibold text-slate-900">Shipping</div>
                <div>Free above {formatINR(settings.free_shipping_threshold)} (₹{settings.default_shipping_charge} std)</div>
              </div>
            </div>
            <div className="flex items-start gap-2">
              <RotateCcw className="h-4 w-4 shrink-0 text-blue-700" />
              <div>
                <div className="font-semibold text-slate-900">Returns</div>
                <div>{product.return_eligible ? `${product.return_window_days}-day return eligible` : 'Non-returnable item'}</div>
              </div>
            </div>
            <div className="flex items-start gap-2">
              <ShieldCheck className="h-4 w-4 shrink-0 text-blue-700" />
              <div>
                <div className="font-semibold text-slate-900">Warranty</div>
                <div>{product.warranty_info || 'Warranty info not specified'}</div>
              </div>
            </div>
          </div>
        </div>
      </div>

      {/* Specifications & Vehicle Compatibility Table */}
      <div className="mt-8 grid grid-cols-1 gap-6 lg:grid-cols-2">
        <div className="rounded-xl border border-slate-200 bg-white p-5 shadow-sm sm:p-6">
          <h2 className="text-lg font-bold text-slate-900">Technical Specifications</h2>
          <dl className="mt-4 divide-y divide-slate-100 text-sm">
            {product.material && (
              <div className="flex justify-between py-2.5 gap-4">
                <dt className="text-slate-500">Material</dt>
                <dd className="text-right font-medium text-slate-900">{product.material}</dd>
              </div>
            )}
            {product.weight_grams && (
              <div className="flex justify-between py-2.5 gap-4">
                <dt className="text-slate-500">Weight</dt>
                <dd className="text-right font-medium text-slate-900">{product.weight_grams} g</dd>
              </div>
            )}
            {product.dimensions_cm && (
              <div className="flex justify-between py-2.5 gap-4">
                <dt className="text-slate-500">Dimensions</dt>
                <dd className="text-right font-medium text-slate-900">{product.dimensions_cm} cm</dd>
              </div>
            )}
            {Object.entries(product.specifications || {}).map(([k, v]) => (
              <div key={k} className="flex justify-between py-2.5 gap-4">
                <dt className="text-slate-500">{k}</dt>
                <dd className="text-right font-medium text-slate-900">{v}</dd>
              </div>
            ))}
          </dl>
        </div>

        <div className="rounded-xl border border-slate-200 bg-white p-5 shadow-sm sm:p-6">
          <h2 className="text-lg font-bold text-slate-900">Compatible Maruti Suzuki Vehicles ({product.compatibility.length})</h2>
          {product.compatibility.length === 0 ? (
            <p className="mt-4 rounded-lg border border-amber-200 bg-amber-50 p-4 text-sm text-amber-800">
              Compatibility not verified. Verify your vehicle configuration before ordering.
            </p>
          ) : (
            <div className="mt-4 max-h-80 overflow-y-auto overflow-x-auto">
              <table className="w-full text-left text-xs">
                <thead>
                  <tr className="border-b border-slate-200 text-slate-500">
                    <th className="py-2 pr-3 font-semibold">Car Model</th>
                    <th className="py-2 pr-3 font-semibold">Generation</th>
                    <th className="py-2 pr-3 font-semibold">Years</th>
                    <th className="py-2 pr-3 font-semibold">Fuel</th>
                    <th className="py-2 font-semibold">Status</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-slate-100">
                  {product.compatibility.map((c) => (
                    <tr key={c.id}>
                      <td className="py-2.5 pr-3 font-semibold text-blue-700">
                        <Link to={`/cars/${c.car_slug || ''}`} className="hover:underline">
                          Maruti {c.car_name}
                        </Link>
                      </td>
                      <td className="py-2.5 pr-3 text-slate-700">{c.generation_name || 'All'}</td>
                      <td className="py-2.5 pr-3 text-slate-700">
                        {c.year_from || '—'}–{c.year_to || 'Present'}
                      </td>
                      <td className="py-2.5 pr-3 text-slate-700">{c.fuel_type || 'All'}</td>
                      <td className="py-2.5">
                        {c.is_verified ? (
                          <span className="font-semibold text-emerald-700">Verified</span>
                        ) : (
                          <span className="font-semibold text-amber-700">Unverified</span>
                        )}
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}
        </div>
      </div>

      {/* Reviews */}
      <section className="mt-8 rounded-xl border border-slate-200 bg-white p-5 shadow-sm sm:p-6">
        <h2 className="text-lg font-bold text-slate-900">Customer Reviews ({reviews.length})</h2>
        <div className="mt-4 grid grid-cols-1 gap-6 lg:grid-cols-12">
          <div className="space-y-3 lg:col-span-7">
            {reviews.length === 0 ? (
              <p className="text-sm text-slate-500">No genuine customer reviews have been posted for this part yet.</p>
            ) : (
              reviews.map((r) => (
                <div key={r.id} className="rounded-lg border border-slate-200 bg-slate-50 p-4">
                  <div className="flex items-center justify-between text-xs">
                    <span className="font-semibold text-slate-900">{r.user_name}</span>
                    <span className="font-semibold text-amber-600">{r.rating} / 5 ★</span>
                  </div>
                  {r.title && <div className="mt-1 text-sm font-semibold text-slate-900">{r.title}</div>}
                  {r.comment && <p className="mt-1 text-xs text-slate-600">{r.comment}</p>}
                </div>
              ))
            )}
          </div>

          <div className="lg:col-span-5">
            {user ? (
              <form onSubmit={handleReviewSubmit} className="space-y-3 rounded-lg border border-slate-200 bg-slate-50 p-4">
                <h3 className="text-sm font-bold text-slate-900">Write a Review</h3>
                <select
                  value={reviewRating}
                  onChange={(e) => setReviewRating(Number(e.target.value))}
                  className="h-9 w-full rounded border border-slate-300 bg-white px-2.5 text-xs text-slate-900"
                >
                  {[5, 4, 3, 2, 1].map((n) => (
                    <option key={n} value={n}>{n} Star{n > 1 ? 's' : ''}</option>
                  ))}
                </select>
                <input
                  type="text"
                  required
                  value={reviewTitle}
                  onChange={(e) => setReviewTitle(e.target.value)}
                  placeholder="Review headline"
                  className="h-9 w-full rounded border border-slate-300 bg-white px-3 text-xs text-slate-900"
                />
                <textarea
                  rows={3}
                  required
                  value={reviewComment}
                  onChange={(e) => setReviewComment(e.target.value)}
                  placeholder="Share fitment and quality feedback..."
                  className="w-full rounded border border-slate-300 bg-white p-2.5 text-xs text-slate-900"
                />
                <button type="submit" className="rounded bg-blue-700 px-4 py-2 text-xs font-semibold text-white">
                  Submit Review
                </button>
                {reviewStatus && <p className="text-xs text-emerald-700">{reviewStatus}</p>}
              </form>
            ) : (
              <div className="rounded-lg border border-slate-200 bg-slate-50 p-4 text-xs text-slate-600">
                <Link to="/login" className="font-semibold text-blue-700 hover:underline">Sign in</Link> to submit a review for this spare part.
              </div>
            )}
          </div>
        </div>
      </section>

      {related.length > 0 && (
        <section className="mt-10">
          <h2 className="text-lg font-bold text-slate-900">Related Spare Parts</h2>
          <div className="mt-4 grid grid-cols-2 gap-2.5 sm:grid-cols-4 sm:gap-4">
            {related.map((p) => (
              <ProductCard key={p.id} product={p} />
            ))}
          </div>
        </section>
      )}

      {recentProducts.length > 0 && (
        <section className="mt-10">
          <h2 className="text-lg font-bold text-slate-900">Recently Viewed Parts</h2>
          <div className="mt-4 grid grid-cols-2 gap-2.5 sm:grid-cols-4 sm:gap-4">
            {recentProducts.map((p) => (
              <ProductCard key={p.id} product={p} />
            ))}
          </div>
        </section>
      )}

      <CheckoutModal open={checkoutOpen} onClose={() => setCheckoutOpen(false)} />
    </div>
  );
}
