import React from 'react';

export function CarGridSkeleton({ count = 10 }: { count?: number }) {
  return (
    <div className="grid grid-cols-2 gap-2.5 sm:grid-cols-3 md:grid-cols-4 xl:grid-cols-5 sm:gap-4">
      {Array.from({ length: count }).map((_, i) => (
        <div key={i} className="overflow-hidden rounded-xl border border-slate-200 bg-white shadow-sm">
          <div className="skeleton-shimmer aspect-[16/10] w-full" />
          <div className="space-y-2.5 p-3 sm:p-4">
            <div className="skeleton-shimmer h-4 w-3/4 rounded" />
            <div className="skeleton-shimmer h-3 w-1/2 rounded" />
            <div className="flex gap-1.5 pt-1">
              <div className="skeleton-shimmer h-4 w-12 rounded" />
              <div className="skeleton-shimmer h-4 w-12 rounded" />
            </div>
            <div className="skeleton-shimmer h-8 w-full rounded-lg" />
          </div>
        </div>
      ))}
    </div>
  );
}

export function ProductGridSkeleton({ count = 8, cols = 4 }: { count?: number; cols?: 3 | 4 }) {
  const gridClass =
    cols === 3
      ? 'grid grid-cols-2 gap-2.5 sm:grid-cols-3 sm:gap-4'
      : 'grid grid-cols-2 gap-2.5 sm:grid-cols-3 lg:grid-cols-4 sm:gap-4';
  return (
    <div className={gridClass}>
      {Array.from({ length: count }).map((_, i) => (
        <div key={i} className="overflow-hidden rounded-xl border border-slate-200 bg-white shadow-sm">
          <div className="skeleton-shimmer aspect-[4/3] w-full border-b border-slate-100" />
          <div className="space-y-2.5 p-3 sm:p-4">
            <div className="flex justify-between">
              <div className="skeleton-shimmer h-3 w-16 rounded" />
              <div className="skeleton-shimmer h-3 w-20 rounded" />
            </div>
            <div className="skeleton-shimmer h-4 w-full rounded" />
            <div className="skeleton-shimmer h-4 w-2/3 rounded" />
            <div className="skeleton-shimmer h-10 w-full rounded-lg" />
            <div className="skeleton-shimmer h-7 w-full rounded-lg" />
            <div className="pt-1">
              <div className="skeleton-shimmer h-5 w-24 rounded" />
              <div className="mt-2.5 flex gap-2">
                <div className="skeleton-shimmer h-9 flex-1 rounded-lg" />
                <div className="skeleton-shimmer h-9 w-16 rounded-lg" />
              </div>
            </div>
          </div>
        </div>
      ))}
    </div>
  );
}

export function CategoryGridSkeleton({ count = 8 }: { count?: number }) {
  return (
    <div className="grid grid-cols-1 gap-3 sm:grid-cols-2 sm:gap-4 lg:grid-cols-3 xl:grid-cols-4">
      {Array.from({ length: count }).map((_, i) => (
        <div key={i} className="rounded-xl border border-slate-200 bg-white p-4 shadow-sm">
          <div className="flex items-start gap-3">
            <div className="skeleton-shimmer h-10 w-10 shrink-0 rounded-lg" />
            <div className="flex-1 space-y-2">
              <div className="skeleton-shimmer h-4 w-2/3 rounded" />
              <div className="skeleton-shimmer h-3 w-full rounded" />
              <div className="skeleton-shimmer h-3 w-4/5 rounded" />
            </div>
          </div>
        </div>
      ))}
    </div>
  );
}

export function CarDetailsSkeleton() {
  return (
    <div className="mx-auto max-w-7xl space-y-6 px-3 py-6 sm:px-6 sm:py-8">
      <div className="skeleton-shimmer h-4 w-48 rounded" />
      <div className="grid grid-cols-1 gap-6 rounded-xl border border-slate-200 bg-white p-4 shadow-sm lg:grid-cols-12 sm:p-6">
        <div className="skeleton-shimmer aspect-[16/10] rounded-lg lg:col-span-5" />
        <div className="space-y-4 lg:col-span-7">
          <div className="flex gap-2">
            <div className="skeleton-shimmer h-5 w-20 rounded" />
            <div className="skeleton-shimmer h-5 w-24 rounded" />
          </div>
          <div className="skeleton-shimmer h-8 w-2/3 rounded" />
          <div className="skeleton-shimmer h-4 w-full rounded" />
          <div className="grid grid-cols-3 gap-3 pt-2">
            <div className="skeleton-shimmer h-16 rounded-lg" />
            <div className="skeleton-shimmer h-16 rounded-lg" />
            <div className="skeleton-shimmer h-16 rounded-lg" />
          </div>
        </div>
      </div>
      <div className="skeleton-shimmer h-16 rounded-xl border border-slate-200" />
      <CategoryGridSkeleton count={8} />
    </div>
  );
}

export function ProductDetailsSkeleton() {
  return (
    <div className="mx-auto max-w-7xl space-y-6 px-3 py-6 sm:px-6 sm:py-8">
      <div className="skeleton-shimmer h-4 w-64 rounded" />
      <div className="grid grid-cols-1 gap-8 rounded-xl border border-slate-200 bg-white p-4 shadow-sm lg:grid-cols-12 sm:p-8">
        <div className="skeleton-shimmer aspect-square rounded-xl lg:col-span-5" />
        <div className="space-y-4 lg:col-span-7">
          <div className="flex gap-2">
            <div className="skeleton-shimmer h-5 w-24 rounded" />
            <div className="skeleton-shimmer h-5 w-28 rounded" />
          </div>
          <div className="skeleton-shimmer h-8 w-4/5 rounded" />
          <div className="skeleton-shimmer h-16 w-full rounded-lg" />
          <div className="skeleton-shimmer h-9 w-40 rounded" />
          <div className="skeleton-shimmer h-20 w-full rounded" />
          <div className="flex gap-3 pt-2">
            <div className="skeleton-shimmer h-11 w-32 rounded-lg" />
            <div className="skeleton-shimmer h-11 flex-1 rounded-lg" />
            <div className="skeleton-shimmer h-11 flex-1 rounded-lg" />
          </div>
        </div>
      </div>
    </div>
  );
}
