import React, { useEffect, useRef, useState } from 'react';
import { Link, useParams } from 'react-router-dom';
import {
  CheckCircle2,
  ChevronRight,
  ExternalLink,
  Heart,
  RotateCcw,
  ShieldCheck,
  ShoppingCart,
  Star,
  Truck,
} from 'lucide-react';
import { dataService } from '../services/dataService';
import { formatMarutiMRP, getEffectivePrice } from '../lib/pricing';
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
  const [compatModelFilter, setCompatModelFilter] = useState<string>('ALL');
  const [loading, setLoading] = useState(true);

  const [reviewerName, setReviewerName] = useState(user?.full_name || '');
  const [reviewRating, setReviewRating] = useState(5);
  const [reviewTitle, setReviewTitle] = useState('');
  const [reviewComment, setReviewComment] = useState('');
  const [reviewSubmitting, setReviewSubmitting] = useState(false);
  const [reviewStatus, setReviewStatus] = useState<string | null>(null);

  // Keep a ref to recentlyViewedIds so calling recordProductView inside useEffect does NOT re-trigger loading loops
  const recentIdsRef = useRef<string[]>(recentlyViewedIds);
  useEffect(() => {
    recentIdsRef.current = recentlyViewedIds;
  }, [recentlyViewedIds]);

  useEffect(() => {
    if (user?.full_name && !reviewerName) {
      setReviewerName(user.full_name);
    }
  }, [user, reviewerName]);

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
        setCompatModelFilter('ALL');
        setQuantity(1);
        setCartMsg(null);
        setReviewStatus(null);
        if (found) {
          recordProductView(found.id);
          setRelated(
            all.filter((p) => p.id !== found.id && p.category_id === found.category_id).slice(0, 4)
          );
          setRecentProducts(
            recentIdsRef.current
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
  }, [productSlug, recordProductView]);

  if (loading) {
    return <ProductDetailsSkeleton />;
  }

  if (!product) {
    return (
      <div className="mx-auto max-w-3xl px-4 py-16 text-center">
        <div className="rounded-xl border border-slate-200 bg-white p-8 shadow-sm">
          <h1 className="text-2xl font-bold text-slate-900">Spare Part Not Found</h1>
          <p className="mt-2 text-sm text-slate-600">This spare part listing is unavailable or archived.</p>
          <Link to="/cars" className="mt-4 inline-block rounded-lg bg-blue-700 px-5 py-2.5 text-sm font-semibold text-white">
            Browse Maruti Cars
          </Link>
        </div>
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
    setReviewSubmitting(true);
    setReviewStatus(null);
    try {
      await dataService.submitReview({
        product_id: product.id,
        user_id: user?.id || null,
        user_name: user?.full_name || reviewerName || 'Verified Customer',
        rating: reviewRating,
        title: reviewTitle,
        comment: reviewComment,
      });
      const updated = await dataService.getProductReviews(product.id);
      setReviews(updated);
      setReviewTitle('');
      setReviewComment('');
      setReviewStatus('Thank you! Your review has been posted.');
    } catch (err) {
      setReviewStatus(err instanceof Error ? err.message : 'Failed to submit review');
    } finally {
      setReviewSubmitting(false);
    }
  };

  return (
    <div className="mx-auto max-w-7xl px-3 py-6 sm:px-6 sm:py-8">
      <SeoHead
        title={`${product.name}${product.oem_number ? ` (${product.oem_number})` : ''} — ${settings.site_name}`}
        description={`${product.name} — Part Number: ${product.oem_number || 'N/A'}`}
        canonicalPath={`/products/${product.slug}`}
        ogImage={activeImg.image_url}
        structuredData={{
          '@context': 'https://schema.org',
          '@type': 'Product',
          name: product.name,
          mpn: product.oem_number || undefined,
          description: `${product.name} — Part Number: ${product.oem_number || 'N/A'}`,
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
            <LazyImage
              eager
              src={activeImg.image_url}
              fallbackSrc={images[1]?.image_url || '/images/parts/oil-filter.jpg'}
              alt={activeImg.alt_text || product.name}
              className="h-full w-full object-contain"
            />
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
                  <LazyImage
                    src={im.image_url}
                    fallbackSrc="/images/parts/oil-filter.jpg"
                    alt=""
                    className="h-full w-full object-contain"
                  />
                </button>
              ))}
            </div>
          )}
        </div>

        {/* Product Info */}
        <div className="lg:col-span-7">
          <div className="flex flex-wrap items-center gap-2 text-xs">
            {product.subcategory_name && (
              <span className="rounded border border-blue-200 bg-blue-50 px-2.5 py-0.5 font-semibold text-blue-700">
                {product.subcategory_name}
              </span>
            )}
            <a
              href="#reviews"
              className="inline-flex items-center gap-1 rounded border border-emerald-200 bg-emerald-50 px-2.5 py-0.5 font-semibold text-emerald-700 hover:bg-emerald-100"
            >
              <Star className="h-3.5 w-3.5 fill-emerald-600 text-emerald-600" />
              {avgRating ? `${avgRating} (${reviews.length} Reviews)` : `Write a Review (${reviews.length})`}
            </a>
          </div>

          <h1 className="mt-3 text-2xl font-bold uppercase text-slate-900 sm:text-3xl">{product.name}</h1>

          <div className="mt-2 text-sm font-medium text-slate-600">
            Part No. - <span className="font-mono font-bold text-slate-900">{product.oem_number || 'Not Listed'}</span>
          </div>

          {/* Pricing */}
          <div className="mt-4">
            <div className="flex flex-wrap items-baseline gap-2.5">
              <span className="text-3xl font-extrabold text-slate-900">MRP: ₹ {formatMarutiMRP(effectivePrice)}</span>
              {product.discount_percent > 0 && (
                <span className="text-base text-slate-400 line-through">₹ {formatMarutiMRP(product.selling_price)}</span>
              )}
            </div>
            <div className="mt-0.5 text-xs font-medium text-slate-500">
              ( ₹ {formatMarutiMRP(effectivePrice)} / Unit )
            </div>
          </div>

          {/* Sheet Catalog Fitment Summary */}
          <div className="mt-4 grid grid-cols-1 gap-2 rounded-lg border border-slate-200 bg-slate-50 p-3 text-xs sm:grid-cols-2">
            <div>
              <span className="font-semibold text-slate-500">Part Type:</span>{' '}
              <span className="font-semibold text-slate-900">{product.subcategory_name || product.product_type}</span>
            </div>
            <div>
              <span className="font-semibold text-slate-500">Image Status:</span>{' '}
              <span className="font-semibold text-slate-900">{product.specifications?.['Image Status'] || 'Verified'}</span>
            </div>
            <div className="sm:col-span-2">
              <span className="font-semibold text-slate-500">Listed Models:</span>{' '}
              <span className="font-medium text-slate-900">
                {product.specifications?.['Listed Models'] ||
                  Array.from(new Set(product.compatibility.map((c) => c.car_name).filter(Boolean))).join(', ')}
              </span>
            </div>
            {product.specifications?.['Source URL'] && (
              <div className="sm:col-span-2">
                <a
                  href={product.specifications['Source URL']}
                  target="_blank"
                  rel="noopener noreferrer"
                  className="inline-flex items-center gap-1 font-semibold text-blue-700 hover:underline"
                >
                  <span>Maruti Suzuki Genuine Parts Reference</span>
                  <ExternalLink className="h-3.5 w-3.5" />
                </a>
              </div>
            )}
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
              className="flex h-11 min-w-[150px] flex-1 items-center justify-center gap-2 rounded-lg bg-blue-700 px-5 text-sm font-semibold text-white transition hover:bg-blue-800 disabled:bg-slate-200 disabled:text-slate-500"
            >
              <ShoppingCart className="h-4 w-4" /> Add to Cart
            </button>

            <button
              type="button"
              disabled={stock <= 0}
              onClick={handleBuyNow}
              className="flex h-11 min-w-[140px] flex-1 items-center justify-center rounded-lg bg-orange-600 px-5 text-sm font-semibold text-white transition hover:bg-orange-700 disabled:bg-slate-200 disabled:text-slate-500"
            >
              Buy Now (COD)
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
                <div>Free above ₹ {formatMarutiMRP(settings.free_shipping_threshold)} (₹ {formatMarutiMRP(settings.default_shipping_charge)} std)</div>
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

      {/* Compatible Vehicles — Exact Year & Variant Records */}
      <div className="mt-8 rounded-xl border border-slate-200 bg-white p-5 shadow-sm sm:p-6">
        <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
          <h2 className="text-lg font-bold text-slate-900">
            Compatible Maruti Suzuki Vehicles ({product.compatibility.length} Year &amp; Variant Records)
          </h2>
          {product.compatibility.length > 0 && (
            <div className="flex flex-wrap gap-1.5">
              <button
                type="button"
                onClick={() => setCompatModelFilter('ALL')}
                className={`rounded-lg border px-2.5 py-1 text-xs font-semibold ${
                  compatModelFilter === 'ALL'
                    ? 'border-blue-700 bg-blue-700 text-white'
                    : 'border-slate-200 bg-slate-50 text-slate-700'
                }`}
              >
                All Models
              </button>
              {Array.from(new Set(product.compatibility.map((c) => c.car_name).filter((n): n is string => Boolean(n)))).map(
                (mName) => (
                  <button
                    key={mName}
                    type="button"
                    onClick={() => setCompatModelFilter(mName)}
                    className={`rounded-lg border px-2.5 py-1 text-xs font-semibold ${
                      compatModelFilter === mName
                        ? 'border-blue-700 bg-blue-700 text-white'
                        : 'border-slate-200 bg-slate-50 text-slate-700'
                    }`}
                  >
                    {mName}
                  </button>
                )
              )}
            </div>
          )}
        </div>

        {product.compatibility.length === 0 ? (
          <p className="mt-4 rounded-lg border border-amber-200 bg-amber-50 p-4 text-sm text-amber-800">
            Compatibility not verified. Verify your vehicle configuration before ordering.
          </p>
        ) : (
          <div className="mt-4 max-h-96 overflow-x-auto overflow-y-auto">
            <table className="w-full text-left text-xs">
              <thead>
                <tr className="border-b border-slate-200 text-slate-500">
                  <th className="py-2 pr-3 font-semibold">Car Model</th>
                  <th className="py-2 pr-3 font-semibold">Variant</th>
                  <th className="py-2 pr-3 font-semibold">Year &amp; Variant (As Listed)</th>
                  <th className="py-2 pr-3 font-semibold">Fuel</th>
                  <th className="py-2 font-semibold">Status</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {product.compatibility
                  .filter((c) => compatModelFilter === 'ALL' || c.car_name === compatModelFilter)
                  .map((c) => (
                    <tr key={c.id}>
                      <td className="py-2 pr-3 font-semibold text-blue-700">
                        <Link to={`/cars/${c.car_slug || ''}`} className="hover:underline">
                          Maruti {c.car_name}
                        </Link>
                      </td>
                      <td className="py-2 pr-3 font-medium text-slate-800">{c.variant_name || 'All'}</td>
                      <td className="py-2 pr-3 text-slate-600">
                        {c.notes || `${c.year_from || '—'} - ${c.year_to || 'Till Present'} ${c.variant_name || ''}`}
                      </td>
                      <td className="py-2 pr-3 text-slate-700">{c.fuel_type || 'Petrol'}</td>
                      <td className="py-2">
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

      {/* Reviews */}
      <section id="reviews" className="mt-8 rounded-xl border border-slate-200 bg-white p-5 shadow-sm sm:p-6">
        <h2 className="text-lg font-bold text-slate-900">Customer Reviews ({reviews.length})</h2>
        <div className="mt-4 grid grid-cols-1 gap-6 lg:grid-cols-12">
          <div className="space-y-3 lg:col-span-7">
            {reviews.length === 0 ? (
              <p className="rounded-lg border border-slate-200 bg-slate-50 p-4 text-sm text-slate-500">
                No customer reviews posted yet. Be the first to review this spare part!
              </p>
            ) : (
              reviews.map((r) => (
                <div key={r.id} className="rounded-lg border border-slate-200 bg-slate-50 p-4">
                  <div className="flex items-center justify-between text-xs">
                    <span className="font-semibold text-slate-900">{r.user_name}</span>
                    <span className="font-semibold text-amber-600">
                      {'★'.repeat(r.rating)}{'☆'.repeat(5 - r.rating)} ({r.rating}/5)
                    </span>
                  </div>
                  {r.title && <div className="mt-1 text-sm font-semibold text-slate-900">{r.title}</div>}
                  {r.comment && <p className="mt-1 text-xs leading-relaxed text-slate-600">{r.comment}</p>}
                </div>
              ))
            )}
          </div>

          <div className="lg:col-span-5">
            <form onSubmit={handleReviewSubmit} className="space-y-3 rounded-lg border border-slate-200 bg-slate-50 p-4">
              <h3 className="text-sm font-bold text-slate-900">Write a Review</h3>
              {!user && (
                <input
                  type="text"
                  required
                  value={reviewerName}
                  onChange={(e) => setReviewerName(e.target.value)}
                  placeholder="Your Name"
                  className="h-9 w-full rounded-lg border border-slate-300 bg-white px-3 text-xs text-slate-900 focus:border-blue-600 focus:outline-none"
                />
              )}
              <div className="flex items-center gap-1">
                {[1, 2, 3, 4, 5].map((star) => (
                  <button
                    key={star}
                    type="button"
                    onClick={() => setReviewRating(star)}
                    className="p-0.5 transition hover:scale-110"
                    aria-label={`Rate ${star} stars`}
                  >
                    <Star
                      className={`h-5 w-5 ${
                        star <= reviewRating ? 'fill-amber-400 text-amber-400' : 'text-slate-300'
                      }`}
                    />
                  </button>
                ))}
                <span className="ml-2 text-xs font-semibold text-slate-600">{reviewRating} / 5</span>
              </div>
              <input
                type="text"
                required
                value={reviewTitle}
                onChange={(e) => setReviewTitle(e.target.value)}
                placeholder="Review headline (e.g. Exact fit for my Baleno)"
                className="h-9 w-full rounded-lg border border-slate-300 bg-white px-3 text-xs text-slate-900 focus:border-blue-600 focus:outline-none"
              />
              <textarea
                rows={3}
                required
                value={reviewComment}
                onChange={(e) => setReviewComment(e.target.value)}
                placeholder="Share fitment and quality feedback..."
                className="w-full rounded-lg border border-slate-300 bg-white p-2.5 text-xs text-slate-900 focus:border-blue-600 focus:outline-none"
              />
              <button
                type="submit"
                disabled={reviewSubmitting}
                className="h-9 rounded-lg bg-blue-700 px-4 text-xs font-semibold text-white transition hover:bg-blue-600 disabled:bg-slate-400"
              >
                {reviewSubmitting ? 'Submitting...' : 'Submit Review'}
              </button>
              {reviewStatus && <p className="text-xs font-medium text-emerald-700">{reviewStatus}</p>}
            </form>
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
