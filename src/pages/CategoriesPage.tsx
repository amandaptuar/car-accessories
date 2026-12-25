import React, { useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import { ArrowRight } from 'lucide-react';
import { dataService } from '../services/dataService';
import { SeoHead } from '../components/SeoHead';
import { CategoryGridSkeleton } from '../components/Skeletons';
import type { Category, Product, Subcategory } from '../types/database';

export function CategoriesPage() {
  const [categories, setCategories] = useState<Category[]>([]);
  const [subcategories, setSubcategories] = useState<Subcategory[]>([]);
  const [products, setProducts] = useState<Product[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    Promise.all([dataService.getCategories(), dataService.getProducts()])
      .then(([catRes, prodRes]) => {
        setCategories(catRes.categories);
        setSubcategories(catRes.subcategories);
        setProducts(prodRes);
      })
      .finally(() => setLoading(false));
  }, []);

  return (
    <div className="mx-auto max-w-7xl px-3 py-8 sm:px-6">
      <SeoHead
        title="Car Spare Parts Categories — AutoParts Hub"
        description="Browse Maruti Suzuki spare parts across all 14 categories."
        canonicalPath="/categories"
      />

      <div className="flex flex-col gap-4 border-b border-slate-200 pb-5 sm:flex-row sm:items-end sm:justify-between">
        <div>
          <div className="flex items-center gap-2">
            <span className="h-6 w-1 rounded-full bg-blue-700" />
            <h1 className="text-2xl font-bold text-slate-900 sm:text-3xl">Spare Part Categories</h1>
          </div>
          <p className="mt-1 text-sm text-slate-600">
            Explore all {categories.length} automotive spare part divisions and subcategories.
          </p>
        </div>
        <Link
          to="/categories/all"
          className="inline-flex items-center gap-1.5 rounded-lg bg-blue-700 px-4 py-2 text-xs font-semibold text-white hover:bg-blue-800"
        >
          View All {products.length} Parts <ArrowRight className="h-3.5 w-3.5" />
        </Link>
      </div>

      {loading ? (
        <div className="mt-6">
          <CategoryGridSkeleton count={8} />
        </div>
      ) : (
        <div className="mt-6 grid grid-cols-1 gap-5 md:grid-cols-2">
          {categories.map((cat) => {
            const subs = subcategories.filter((s) => s.category_id === cat.id);
            const count = products.filter((p) => p.category_id === cat.id).length;
            return (
              <div key={cat.id} className="rounded-xl border border-slate-200 bg-white p-5 shadow-sm transition hover:border-blue-600">
                <div className="flex items-start justify-between gap-4">
                  <div className="flex items-center gap-4">
                    <div className="h-16 w-16 shrink-0 overflow-hidden rounded-lg border border-slate-100 bg-white p-1.5">
                      <img
                        src={cat.image_url || '/images/parts/oil-filter.jpg'}
                        alt={cat.name}
                        className="h-full w-full object-contain"
                      />
                    </div>
                    <div>
                      <div className="flex items-center gap-2">
                        <h2 className="text-lg font-bold text-slate-900">{cat.name}</h2>
                        <span className="rounded-full border border-blue-200 bg-blue-50 px-2.5 py-0.5 text-[11px] font-semibold text-blue-700">
                          {count} Parts
                        </span>
                      </div>
                      <p className="mt-1 text-xs text-slate-600">{cat.description}</p>
                    </div>
                  </div>
                  <Link
                    to={`/categories/${cat.slug}`}
                    className="inline-flex shrink-0 items-center gap-1 rounded-lg bg-blue-700 px-3 py-1.5 text-xs font-semibold text-white hover:bg-blue-800"
                  >
                    View <ArrowRight className="h-3.5 w-3.5" />
                  </Link>
                </div>

                {subs.length > 0 && (
                  <div className="mt-4 border-t border-slate-100 pt-4">
                    <div className="flex flex-wrap gap-1.5">
                      {subs.map((sub) => (
                        <Link
                          key={sub.id}
                          to={`/categories/${cat.slug}?sub=${sub.slug}`}
                          className="rounded-md border border-slate-200 bg-slate-50 px-2.5 py-1 text-xs text-slate-700 transition hover:border-blue-600 hover:text-blue-700"
                        >
                          {sub.name}
                        </Link>
                      ))}
                    </div>
                  </div>
                )}
              </div>
            );
          })}
        </div>
      )}
    </div>
  );
}
