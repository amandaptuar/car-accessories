import React, { useEffect, useMemo, useState } from 'react';
import { dataService } from '../services/dataService';
import { SEED_CARS, SHEET_CAR_FUELS } from '../data/lightCatalog';
import { SeoHead } from '../components/SeoHead';
import { CarCard } from '../components/CarCard';
import { CarGridSkeleton } from '../components/Skeletons';
import type { Car } from '../types/database';

const CARS_BATCH_SIZE = 8;

export function AllCarsPage() {
  const [cars, setCars] = useState<Car[]>(() => SEED_CARS);
  const [search, setSearch] = useState('');
  const [fuelFilter, setFuelFilter] = useState('All');
  const [visibleLimit, setVisibleLimit] = useState(CARS_BATCH_SIZE);
  const [loading] = useState(false);

  useEffect(() => {
    let active = true;
    dataService.getCars().then((res) => {
      if (active && res.length > 0) setCars(res);
    });
    return () => {
      active = false;
    };
  }, []);

  const filtered = useMemo(() => {
    return cars.filter((c) => {
      if (fuelFilter !== 'All' && !(SHEET_CAR_FUELS[c.id] || []).includes(fuelFilter)) return false;
      if (search.trim() && !c.name.toLowerCase().includes(search.trim().toLowerCase())) return false;
      return true;
    });
  }, [cars, fuelFilter, search]);

  const visibleCars = filtered.slice(0, visibleLimit);

  return (
    <div className="mx-auto max-w-7xl px-3 py-8 sm:px-6">
      <SeoHead
        title="All Maruti Suzuki Cars — AutoParts Hub"
        description="Browse Maruti Suzuki models to find year- and variant-compatible genuine spare parts."
        canonicalPath="/cars"
      />

      <div className="flex flex-col gap-4 border-b border-slate-200 pb-5 md:flex-row md:items-end md:justify-between">
        <div>
          <div className="flex items-center gap-2">
            <span className="h-6 w-1 rounded-full bg-blue-700" />
            <h1 className="text-2xl font-bold text-slate-900 sm:text-3xl">All Maruti Suzuki Models ({filtered.length})</h1>
          </div>
          <p className="mt-1 text-sm text-slate-600">
            Select any current or legacy model to view compatible spare part categories.
          </p>
        </div>

        <div className="flex flex-col gap-2 sm:flex-row sm:items-center">
          <input
            type="search"
            value={search}
            onChange={(e) => {
              setSearch(e.target.value);
              setVisibleLimit(CARS_BATCH_SIZE);
            }}
            placeholder="Search car model..."
            className="h-10 rounded-lg border border-slate-300 bg-white px-3 text-sm text-slate-900 placeholder:text-slate-400 focus:border-blue-600 focus:outline-none"
          />
          <div className="flex gap-1.5 overflow-x-auto pb-1 sm:pb-0">
            {['All', 'Petrol', 'Diesel', 'CNG', 'Strong Hybrid'].map((fuel) => (
              <button
                key={fuel}
                type="button"
                onClick={() => {
                  setFuelFilter(fuel);
                  setVisibleLimit(CARS_BATCH_SIZE);
                }}
                className={`shrink-0 rounded-lg border px-3 py-2 text-xs font-semibold transition ${
                  fuelFilter === fuel
                    ? 'border-blue-700 bg-blue-700 text-white'
                    : 'border-slate-200 bg-white text-slate-700 hover:border-slate-300'
                }`}
              >
                {fuel === 'All' ? 'All Fuels' : fuel}
              </button>
            ))}
          </div>
        </div>
      </div>

      {loading ? (
        <div className="mt-6">
          <CarGridSkeleton count={8} />
        </div>
      ) : filtered.length === 0 ? (
        <div className="mt-10 rounded-xl border border-slate-200 bg-white p-8 text-center text-sm text-slate-600">
          No Maruti Suzuki models matched your search.
        </div>
      ) : (
        <>
          <div className="animate-fade-in-up mt-6 grid grid-cols-2 gap-2.5 sm:grid-cols-3 md:grid-cols-4 xl:grid-cols-5 sm:gap-4">
            {visibleCars.map((car, idx) => (
              <CarCard
                key={car.id}
                car={car}
                fuelTypes={SHEET_CAR_FUELS[car.id] || []}
                activeFuel={fuelFilter}
                eager={idx < 4}
              />
            ))}
          </div>
          {visibleLimit < filtered.length && (
            <div className="mt-7 text-center">
              <button
                type="button"
                onClick={() => setVisibleLimit((n) => n + CARS_BATCH_SIZE)}
                className="inline-flex min-h-[42px] items-center justify-center rounded-lg bg-blue-700 px-6 py-2 text-sm font-semibold text-white shadow-sm transition hover:bg-blue-800 active:scale-95"
              >
                Load More Cars ({filtered.length - visibleLimit} remaining)
              </button>
            </div>
          )}
        </>
      )}
    </div>
  );
}
