import React, { useEffect, useMemo, useState } from 'react';
import { dataService } from '../services/dataService';
import { SeoHead } from '../components/SeoHead';
import { CarCard } from '../components/CarCard';
import { CarGridSkeleton } from '../components/Skeletons';
import type { Car, CarVariant } from '../types/database';

export function AllCarsPage() {
  const [cars, setCars] = useState<Car[]>([]);
  const [variants, setVariants] = useState<CarVariant[]>([]);
  const [search, setSearch] = useState('');
  const [fuelFilter, setFuelFilter] = useState('All');
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    Promise.all([dataService.getCars(), dataService.getAllGenerationsAndVariants()])
      .then(([c, gv]) => {
        setCars(c);
        setVariants(gv.variants);
      })
      .finally(() => setLoading(false));
  }, []);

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

  const filtered = useMemo(() => {
    return cars.filter((c) => {
      if (fuelFilter !== 'All' && !(fuelsByCar.get(c.id) || []).includes(fuelFilter)) return false;
      if (search.trim() && !c.name.toLowerCase().includes(search.trim().toLowerCase())) return false;
      return true;
    });
  }, [cars, fuelFilter, search, fuelsByCar]);

  return (
    <div className="mx-auto max-w-7xl px-3 py-8 sm:px-6">
      <SeoHead
        title="All Maruti Suzuki Cars — AutoParts Hub"
        description="Browse current and discontinued Maruti Suzuki models to find generation-compatible spare parts."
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
            onChange={(e) => setSearch(e.target.value)}
            placeholder="Search car model..."
            className="h-10 rounded-lg border border-slate-300 bg-white px-3 text-sm text-slate-900 placeholder:text-slate-400 focus:border-blue-600 focus:outline-none"
          />
          <div className="flex gap-1.5 overflow-x-auto pb-1 sm:pb-0">
            {['All', 'Petrol', 'Diesel', 'CNG', 'Strong Hybrid'].map((fuel) => (
              <button
                key={fuel}
                type="button"
                onClick={() => setFuelFilter(fuel)}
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
          <CarGridSkeleton count={10} />
        </div>
      ) : filtered.length === 0 ? (
        <div className="mt-10 rounded-xl border border-slate-200 bg-white p-8 text-center text-sm text-slate-600">
          No Maruti Suzuki models matched your search.
        </div>
      ) : (
        <div className="animate-fade-in-up mt-6 grid grid-cols-2 gap-2.5 sm:grid-cols-3 md:grid-cols-4 xl:grid-cols-5 sm:gap-4">
          {filtered.map((car) => (
            <CarCard
              key={car.id}
              car={car}
              fuelTypes={fuelsByCar.get(car.id) || []}
              activeFuel={fuelFilter}
            />
          ))}
        </div>
      )}
    </div>
  );
}
