import React, { useEffect, useState } from 'react';
import { Link, useSearchParams } from 'react-router-dom';
import { SearchX } from 'lucide-react';
import { dataService } from '../services/dataService';
import { useStore } from '../context/StoreContext';
import { SeoHead } from '../components/SeoHead';
import { GlobalSearchBar } from '../components/GlobalSearchBar';
import { ProductCard } from '../components/ProductCard';
import { CarCard } from '../components/CarCard';
import { ProductGridSkeleton } from '../components/Skeletons';
import type { Car, Product } from '../types/database';

export function SearchResultsPage() {
  const [searchParams, setSearchParams] = useSearchParams();
  const q = searchParams.get('q') || '';
  const carIdParam = searchParams.get('car') || '';
  const { recentSearches, clearSearchHistory } = useStore();

  const [cars, setCars] = useState<Car[]>([]);
  const [matchedCars, setMatchedCars] = useState<Car[]>([]);
  const [products, setProducts] = useState<Product[]>([]);
  const [loading, setLoading] = useState(true);
  const [visibleLimit, setVisibleLimit] = useState(24);

  useEffect(() => {
    let active = true;
    setLoading(true);
    setVisibleLimit(24);
    Promise.all([
      dataService.getCars(),
      dataService.getProducts({
        searchQuery: q,
        vehicle: carIdParam ? { carId: carIdParam } : undefined,
      }),
    ])
      .then(([allCars, prods]) => {
        if (!active) return;
        setCars(allCars);
        const lower = q.trim().toLowerCase();
        setMatchedCars(
          lower ? allCars.filter((c) => c.name.toLowerCase().includes(lower)) : []
        );
        setProducts(prods);
      })
      .finally(() => {
        if (active) setLoading(false);
      });
    return () => {
      active = false;
    };
  }, [q, carIdParam]);

  const selectedCarObj = cars.find((c) => c.id === carIdParam);

  return (
    <div className="mx-auto max-w-7xl px-3 py-8 sm:px-6">
      <SeoHead
        title={q ? `Search: ${q} — AutoParts Hub` : 'Search Spare Parts — AutoParts Hub'}
        description="Search Maruti Suzuki spare parts by car name, part name, or part number."
        canonicalPath="/search"
      />

      <div className="rounded-xl border border-slate-200 bg-white p-5 shadow-sm sm:p-6">
        <h1 className="text-xl font-bold text-slate-900 sm:text-2xl">
          {q ? `Search Results for "${q}"` : 'Search Spare Parts & Part Numbers'}
        </h1>
        <div className="mt-4 flex flex-col gap-3 sm:flex-row sm:items-center">
          <div className="flex-1">
            <GlobalSearchBar initialQuery={q} />
          </div>
          <select
            value={carIdParam}
            onChange={(e) => {
              const next = new URLSearchParams(searchParams);
              if (e.target.value) next.set('car', e.target.value);
              else next.delete('car');
              setSearchParams(next);
            }}
            aria-label="Filter results by compatible vehicle"
            className="h-10 rounded-lg border border-slate-300 bg-white px-3 text-sm text-slate-900 focus:border-blue-600 focus:outline-none"
          >
            <option value="">All Maruti Suzuki Cars</option>
            {cars.map((c) => (
              <option key={c.id} value={c.id}>Maruti {c.name}</option>
            ))}
          </select>
          {(q || carIdParam) && (
            <button
              type="button"
              onClick={() => setSearchParams({})}
              className="h-10 rounded-lg border border-slate-300 bg-white px-3 text-sm font-medium text-slate-700 hover:bg-slate-50"
            >
              Clear Search
            </button>
          )}
        </div>

        {recentSearches.length > 0 && (
          <div className="mt-3 flex flex-wrap items-center gap-2 text-xs text-slate-500">
            <span>Recent:</span>
            {recentSearches.map((term) => (
              <Link
                key={term}
                to={`/search?q=${encodeURIComponent(term)}`}
                className="rounded border border-slate-200 bg-slate-50 px-2 py-0.5 text-slate-700 hover:border-blue-600"
              >
                {term}
              </Link>
            ))}
            <button type="button" onClick={clearSearchHistory} className="font-medium text-blue-700 hover:underline">
              Clear history
            </button>
          </div>
        )}
      </div>

      {/* Matching Spare Parts Shown First */}
      <section className="mt-8">
        <h2 className="text-lg font-bold text-slate-900">
          Matching Spare Parts ({products.length})
        </h2>

        {loading ? (
          <div className="mt-4">
            <ProductGridSkeleton count={8} />
          </div>
        ) : products.length === 0 ? (
          <div className="mt-4 rounded-xl border border-slate-200 bg-white p-10 text-center">
            <SearchX className="mx-auto h-10 w-10 text-slate-400" />
            <h3 className="mt-3 text-base font-semibold text-slate-900">No Matching Parts Found</h3>
            <p className="mt-1 text-sm text-slate-600">
              Try searching by part name (e.g. Oil Filter, Brake Pads), car name (e.g. Baleno), or part number (e.g. 16510M68K10).
            </p>
            <Link
              to="/cars"
              className="mt-4 inline-block rounded-lg bg-blue-700 px-4 py-2 text-sm font-semibold text-white"
            >
              Browse Cars
            </Link>
          </div>
        ) : (
          <>
            <div className="mt-4 grid grid-cols-2 gap-2.5 sm:grid-cols-3 lg:grid-cols-4 sm:gap-4">
              {products.slice(0, visibleLimit).map((p) => (
                <ProductCard key={p.id} product={p} carName={selectedCarObj?.name} />
              ))}
            </div>
            {products.length > visibleLimit && (
              <div className="mt-6 text-center">
                <button
                  type="button"
                  onClick={() => setVisibleLimit((n) => n + 24)}
                  className="inline-flex min-h-[42px] items-center justify-center rounded-lg border border-slate-300 bg-white px-6 py-2 text-sm font-semibold text-slate-800 shadow-sm transition hover:border-blue-700 hover:text-blue-700"
                >
                  Load More Parts ({products.length - visibleLimit} remaining)
                </button>
              </div>
            )}
          </>
        )}
      </section>

      {matchedCars.length > 0 && !carIdParam && (
        <section className="mt-10">
          <h2 className="text-lg font-bold text-slate-900">Matching Maruti Suzuki Models</h2>
          <div className="mt-3 grid grid-cols-2 gap-2.5 sm:grid-cols-4 lg:grid-cols-5 sm:gap-4">
            {matchedCars.map((car) => (
              <CarCard key={car.id} car={car} />
            ))}
          </div>
        </section>
      )}
    </div>
  );
}
