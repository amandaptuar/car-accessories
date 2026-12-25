import React, { useEffect, useMemo, useState } from 'react';
import { Link } from 'react-router-dom';
import { ArrowRight, Banknote, CheckCircle2, RotateCcw, Truck } from 'lucide-react';
import { dataService } from '../services/dataService';
import { useStore } from '../context/StoreContext';
import { SeoHead } from '../components/SeoHead';
import { GlobalSearchBar } from '../components/GlobalSearchBar';
import { CarCard } from '../components/CarCard';
import { CarGridSkeleton } from '../components/Skeletons';
import type { Car, CarVariant } from '../types/database';

export function HomePage() {
  const { settings } = useStore();
  const [cars, setCars] = useState<Car[]>([]);
  const [variants, setVariants] = useState<CarVariant[]>([]);
  const [fuelFilter, setFuelFilter] = useState<string>('All');
  const [showAllCars, setShowAllCars] = useState(false);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    let active = true;
    Promise.all([dataService.getCars(), dataService.getAllGenerationsAndVariants()])
      .then(([carsRes, gvRes]) => {
        if (!active) return;
        setCars(carsRes);
        setVariants(gvRes.variants);
      })
      .finally(() => {
        if (active) setLoading(false);
      });
    return () => {
      active = false;
    };
  }, []);

  const fuelTypes = ['All', 'Petrol', 'Diesel', 'CNG', 'Strong Hybrid'];

  const fuelsByCar = useMemo(() => {
    const map = new Map<string, string[]>();
    for (const v of variants) {
      const arr = map.get(v.car_id) || [];
      if (!arr.includes(v.fuel_type)) {
        arr.push(v.fuel_type);
        map.set(v.car_id, arr);
      }
    }
    return map;
  }, [variants]);

  const filteredCars = useMemo(() => {
    if (fuelFilter === 'All') return cars;
    return cars.filter((c) => (fuelsByCar.get(c.id) || []).includes(fuelFilter));
  }, [cars, fuelFilter, fuelsByCar]);

  const visibleCars = showAllCars ? filteredCars : filteredCars.slice(0, 10);

  return (
    <div className="bg-[#f4f6f9]">
      <SeoHead
        title={`${settings.site_name} — Maruti Suzuki Compatible Car Spare Parts`}
        description={settings.homepage_hero_subtitle}
        canonicalPath="/"
      />

      {/* Precision Automotive Search Hero */}
      <section className="border-b border-slate-800 bg-slate-900">
        <div className="animate-fade-in-up mx-auto max-w-7xl px-4 py-8 sm:px-6 sm:py-12">
          <div className="mx-auto max-w-3xl text-center">
            <span className="inline-flex items-center rounded-full border border-blue-400/30 bg-blue-500/10 px-3 py-1 text-xs font-semibold uppercase tracking-wider text-blue-300">
              Maruti Suzuki Dedicated Spare Parts Catalog
            </span>
            <h1 className="mt-3 text-2xl font-bold tracking-tight text-white sm:text-4xl">
              {settings.homepage_hero_title}
            </h1>
            <p className="mt-2.5 text-sm text-slate-300 sm:text-base">
              {settings.homepage_hero_subtitle}
            </p>
            <div className="mt-6">
              <GlobalSearchBar large />
            </div>
            <div className="mt-3.5 flex flex-wrap items-center justify-center gap-2 text-xs text-slate-400">
              <span>Quick lookup:</span>
              {['Baleno oil filter', '16510M68K10', 'Swift clutch', 'Brake pads'].map((term) => (
                <Link
                  key={term}
                  to={`/search?q=${encodeURIComponent(term)}`}
                  className="rounded-md border border-slate-700 bg-slate-800 px-2.5 py-1 text-slate-200 transition hover:border-blue-500 hover:text-white"
                >
                  {term}
                </Link>
              ))}
            </div>
          </div>
        </div>
      </section>

      {/* Select Your Car — Immediately Visible */}
      <section className="animate-fade-in-up mx-auto max-w-7xl px-3 py-7 sm:px-6 sm:py-10">
        <div className="flex flex-col gap-3 sm:flex-row sm:items-end sm:justify-between">
          <div>
            <div className="flex items-center gap-2">
              <span className="h-5 w-1 rounded-full bg-blue-700" />
              <h2 className="text-lg font-bold text-slate-900 sm:text-2xl">Select Your Car</h2>
            </div>
            <p className="mt-1 text-xs text-slate-600 sm:text-sm">
              Pick your Maruti Suzuki model and fuel variant to view compatible categories and spare parts.
            </p>
          </div>
          <Link
            to="/cars"
            className="inline-flex items-center gap-1 text-xs font-semibold text-blue-700 hover:underline sm:text-sm"
          >
            View All {cars.length} Models <ArrowRight className="h-4 w-4" />
          </Link>
        </div>

        {/* Clean Fuel Filter Pills */}
        <div className="mt-4 flex items-center gap-1.5 overflow-x-auto pb-1">
          <span className="mr-1 shrink-0 text-xs font-semibold text-slate-600">Fuel:</span>
          {fuelTypes.map((ft) => (
            <button
              key={ft}
              type="button"
              onClick={() => setFuelFilter(ft)}
              className={`shrink-0 rounded-lg border px-3.5 py-1.5 text-xs font-semibold transition active:scale-95 ${
                fuelFilter === ft
                  ? 'border-blue-700 bg-blue-700 text-white shadow-sm'
                  : 'border-slate-200 bg-white text-slate-700 hover:border-slate-300'
              }`}
            >
              {ft === 'All' ? 'All Fuels' : ft}
            </button>
          ))}
        </div>

        {loading ? (
          <div className="mt-5">
            <CarGridSkeleton count={10} />
          </div>
        ) : (
          <>
            {/* Strictly 2 cards per row on mobile, 4-5 on desktop */}
            <div className="mt-5 grid grid-cols-2 gap-2.5 sm:grid-cols-3 md:grid-cols-4 xl:grid-cols-5 sm:gap-4">
              {visibleCars.map((car) => (
                <CarCard
                  key={car.id}
                  car={car}
                  fuelTypes={fuelsByCar.get(car.id) || []}
                  activeFuel={fuelFilter}
                />
              ))}
            </div>

            {filteredCars.length > 10 && (
              <div className="mt-7 text-center">
                <button
                  type="button"
                  onClick={() => setShowAllCars((v) => !v)}
                  className="inline-flex min-h-[42px] items-center justify-center rounded-lg border border-slate-300 bg-white px-6 py-2 text-sm font-semibold text-slate-800 shadow-sm transition hover:border-blue-700 hover:text-blue-700 active:scale-95"
                >
                  {showAllCars ? 'Show Fewer Models' : `Show All ${filteredCars.length} Models`}
                </button>
              </div>
            )}
          </>
        )}
      </section>

      {/* Trust Features */}
      <section className="mx-auto max-w-7xl px-3 py-6 sm:px-6">
        <div className="grid grid-cols-1 gap-4 rounded-xl border border-slate-200 bg-white p-5 shadow-sm sm:grid-cols-2 sm:p-6 lg:grid-cols-4">
          <div className="flex items-start gap-3">
            <CheckCircle2 className="h-6 w-6 shrink-0 text-emerald-600" />
            <div>
              <h3 className="text-sm font-bold text-slate-900">Generation-Exact Fitment</h3>
              <p className="mt-1 text-xs text-slate-600">Parts filtered by exact model year, generation, and fuel type.</p>
            </div>
          </div>
          <div className="flex items-start gap-3">
            <Banknote className="h-6 w-6 shrink-0 text-blue-700" />
            <div>
              <h3 className="text-sm font-bold text-slate-900">Cash on Delivery Available</h3>
              <p className="mt-1 text-xs text-slate-600">Pay conveniently at your doorstep when your spare part arrives.</p>
            </div>
          </div>
          <div className="flex items-start gap-3">
            <Truck className="h-6 w-6 shrink-0 text-blue-700" />
            <div>
              <h3 className="text-sm font-bold text-slate-900">Pan-India Surface Dispatch</h3>
              <p className="mt-1 text-xs text-slate-600">PIN-code checked shipping charges and courier tracking updates.</p>
            </div>
          </div>
          <div className="flex items-start gap-3">
            <RotateCcw className="h-6 w-6 shrink-0 text-blue-700" />
            <div>
              <h3 className="text-sm font-bold text-slate-900">Transparent Returns</h3>
              <p className="mt-1 text-xs text-slate-600">Eligible parts include clear return windows from your order page.</p>
            </div>
          </div>
        </div>
      </section>
    </div>
  );
}
