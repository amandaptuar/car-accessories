import React, { useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import { Heart } from 'lucide-react';
import { dataService } from '../services/dataService';
import { useStore } from '../context/StoreContext';
import { SeoHead } from '../components/SeoHead';
import { ProductCard } from '../components/ProductCard';
import { ProductGridSkeleton } from '../components/Skeletons';
import type { Product } from '../types/database';

export function WishlistPage() {
  const { wishlistIds } = useStore();
  const [products, setProducts] = useState<Product[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    if (wishlistIds.length === 0) {
      setProducts([]);
      setLoading(false);
      return;
    }
    setLoading(true);
    dataService
      .getProductsByIds(wishlistIds)
      .then(setProducts)
      .finally(() => setLoading(false));
  }, [wishlistIds]);

  return (
    <div className="mx-auto max-w-7xl px-3 py-8 sm:px-6">
      <SeoHead title="Wishlist — AutoParts Hub" description="Your saved Maruti Suzuki spare parts." canonicalPath="/wishlist" noIndex />
      <h1 className="text-2xl font-bold text-slate-900">Saved Wishlist ({products.length})</h1>

      {loading ? (
        <div className="mt-6">
          <ProductGridSkeleton count={4} />
        </div>
      ) : products.length === 0 ? (
        <div className="mt-6 rounded-xl border border-slate-200 bg-white p-12 text-center shadow-sm">
          <Heart className="mx-auto h-10 w-10 text-slate-400" />
          <h2 className="mt-3 text-base font-semibold text-slate-900">Your wishlist is empty</h2>
          <Link to="/cars" className="mt-4 inline-block rounded-lg bg-blue-700 px-5 py-2 text-sm font-semibold text-white">
            Explore Spare Parts
          </Link>
        </div>
      ) : (
        <div className="mt-6 grid grid-cols-2 gap-2.5 sm:grid-cols-3 lg:grid-cols-4 sm:gap-4">
          {products.map((p) => (
            <ProductCard key={p.id} product={p} />
          ))}
        </div>
      )}
    </div>
  );
}
