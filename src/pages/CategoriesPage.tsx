import React, { useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import { ArrowRight } from 'lucide-react';
import { dataService } from '../services/dataService';
import { SEED_CATEGORIES } from '../data/lightCatalog';
import { SeoHead } from '../components/SeoHead';
import { CategoryGridSkeleton } from '../components/Skeletons';
import { LazyImage } from '../components/LazyImage';
import type { Category } from '../types/database';

const CAT_BATCH = 12;

export function CategoriesPage() {
  const [categories, setCategories] = useState<Category[]>(() => SEED_CATEGORIES);
  const [catCounts, setCatCounts] = useState<Record<string, number>>({});
  const [totalParts, setTotalParts] = useState<number>(339);
  const [visibleLimit, setVisibleLimit] = useState(CAT_BATCH);
  const [loading] = useState(false);

  useEffect(() => {
    let active = true;
    Promise.all([dataService.getCategories(), dataService.getCategoryCounts()]).then(([catRes, countRes]) => {
      if (!active) return;
      if (catRes.categories.length > 0) setCategories(catRes.categories);
      setCatCounts(countRes.counts);
      setTotalParts(countRes.total);
    });
    return () => {
      active = false;
    };
  }, []);

  return (
    <div className="mx-auto max-w-7xl px-3 py-8 sm:px-6">
      <SeoHead
        title="Spare Part Categories — AutoParts Hub"
        description={`Browse Maruti Suzuki spare parts across all ${categories.length} Part Type categories.`}
        canonicalPath="/categories"
      />

      <div className="flex flex-col gap-4 border-b border-slate-200 pb-5 sm:flex-row sm:items-end sm:justify-between">
        <div>
          <div className="flex items-center gap-2">
            <span className="h-6 w-1 rounded-full bg-blue-700" />
            <h1 className="text-2xl font-bold text-slate-900 sm:text-3xl">
              Spare Part Categories ({categories.length})
            </h1>
          </div>
          <p className="mt-1 text-sm text-slate-600">
            Browse all {categories.length} exact part types from our catalog.
          </p>
        </div>
        <Link
          to="/categories/all"
          className="inline-flex items-center gap-1.5 rounded-lg bg-blue-700 px-4 py-2 text-xs font-semibold text-white hover:bg-blue-800"
        >
          View All {totalParts} Parts <ArrowRight className="h-3.5 w-3.5" />
        </Link>
      </div>

      {loading ? (
        <div className="mt-6">
          <CategoryGridSkeleton count={8} />
        </div>
      ) : (
        <>
          <div className="mt-6 grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3">
            {categories.slice(0, visibleLimit).map((cat) => {
              const count = catCounts[cat.id];
              return (
                <div
                  key={cat.id}
                  className="flex items-center justify-between gap-4 rounded-xl border border-slate-200 bg-white p-4 shadow-sm transition hover:border-blue-600"
                >
                  <div className="flex items-center gap-3.5 min-w-0">
                    <div className="h-14 w-14 shrink-0 overflow-hidden rounded-lg border border-slate-100 bg-white p-1.5">
                      <LazyImage
                        src={cat.image_url || '/images/parts/oil-filter.jpg'}
                        alt={cat.name}
                        className="h-full w-full object-contain"
                      />
                    </div>
                    <div className="min-w-0">
                      <h2 className="truncate text-sm font-bold text-slate-900 sm:text-base">{cat.name}</h2>
                      <div className="mt-1 flex items-center gap-2">
                        <span className="rounded-full border border-blue-200 bg-blue-50 px-2 py-0.5 text-[11px] font-semibold text-blue-700">
                          {count !== undefined ? `${count} ${count === 1 ? 'Part' : 'Parts'}` : 'View Parts'}
                        </span>
                      </div>
                    </div>
                  </div>
                  <Link
                    to={`/categories/${cat.slug}`}
                    className="inline-flex shrink-0 items-center gap-1 rounded-lg bg-blue-700 px-3 py-1.5 text-xs font-semibold text-white hover:bg-blue-800"
                  >
                    View <ArrowRight className="h-3.5 w-3.5" />
                  </Link>
                </div>
              );
            })}
          </div>
          {visibleLimit < categories.length && (
            <div className="mt-7 text-center">
              <button
                type="button"
                onClick={() => setVisibleLimit((n) => n + CAT_BATCH)}
                className="inline-flex min-h-[42px] items-center justify-center rounded-lg bg-blue-700 px-6 py-2 text-sm font-semibold text-white shadow-sm transition hover:bg-blue-800 active:scale-95"
              >
                Load More Categories ({categories.length - visibleLimit} remaining)
              </button>
            </div>
          )}
        </>
      )}
    </div>
  );
}
