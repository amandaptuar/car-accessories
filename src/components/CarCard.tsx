import React from 'react';
import { Link } from 'react-router-dom';
import { ArrowRight } from 'lucide-react';
import { LazyImage } from './LazyImage';
import type { Car } from '../types/database';

interface CarCardProps {
  car: Car;
  fuelTypes?: string[];
  activeFuel?: string;
  eager?: boolean;
}

export const CarCard = React.memo(function CarCard({ car, fuelTypes = [], activeFuel, eager = false }: CarCardProps) {
  const yearRange = `${car.year_start}–${car.year_end ?? 'Present'}`;
  const targetUrl =
    activeFuel && activeFuel !== 'All'
      ? `/cars/${car.slug}?fuel=${encodeURIComponent(activeFuel)}`
      : `/cars/${car.slug}`;

  return (
    <Link
      to={targetUrl}
      className="group flex flex-col overflow-hidden rounded-xl border border-slate-200 bg-white shadow-sm transition-all duration-200 hover:-translate-y-0.5 hover:border-blue-600 hover:shadow-md active:scale-[0.99]"
    >
      <div className="relative aspect-[16/10] w-full overflow-hidden bg-slate-100">
        <LazyImage
          eager={eager}
          src={car.image_url}
          alt={`Maruti Suzuki ${car.name}`}
          fallbackSrc="/images/parts/headlight-assembly.jpg"
          className="h-full w-full object-cover transition-transform duration-300 group-hover:scale-[1.04]"
        />
        <span className="absolute right-1.5 top-1.5 rounded bg-slate-900/80 px-1.5 py-0.5 text-[9px] font-semibold uppercase tracking-wide text-white sm:right-2 sm:top-2 sm:text-[10px]">
          {car.body_type}
        </span>
        {car.is_discontinued && (
          <span className="absolute left-1.5 top-1.5 rounded bg-amber-600 px-1.5 py-0.5 text-[9px] font-semibold text-white sm:left-2 sm:top-2 sm:text-[10px]">
            Legacy
          </span>
        )}
      </div>

      <div className="flex flex-1 flex-col justify-between p-2.5 sm:p-4">
        <div>
          <h3 className="text-xs font-bold text-slate-900 transition-colors group-hover:text-blue-700 sm:text-base">
            {car.name}
          </h3>
          <p className="mt-0.5 text-[11px] text-slate-500 sm:text-xs">{yearRange}</p>

          {fuelTypes.length > 0 && (
            <div className="mt-2 flex flex-wrap gap-1">
              {fuelTypes.map((fuel) => (
                <span
                  key={fuel}
                  className={`rounded px-1.5 py-0.5 text-[9px] font-semibold sm:text-[10px] ${
                    fuel === 'Diesel'
                      ? 'border border-amber-200 bg-amber-50 text-amber-800'
                      : fuel === 'CNG'
                      ? 'border border-emerald-200 bg-emerald-50 text-emerald-800'
                      : 'border border-blue-200 bg-blue-50 text-blue-700'
                  }`}
                >
                  {fuel}
                </span>
              ))}
            </div>
          )}
        </div>

        <div className="mt-3 inline-flex min-h-[34px] items-center justify-between rounded-lg border border-slate-200 bg-slate-50 px-2.5 py-1.5 text-[11px] font-semibold text-slate-800 transition-colors group-hover:border-blue-700 group-hover:bg-blue-700 group-hover:text-white sm:min-h-[36px] sm:px-3 sm:text-xs">
          <span className="truncate">{activeFuel && activeFuel !== 'All' ? `${activeFuel} Parts` : 'View Parts'}</span>
          <ArrowRight className="h-3.5 w-3.5 shrink-0 transition-transform group-hover:translate-x-0.5" />
        </div>
      </div>
    </Link>
  );
});
