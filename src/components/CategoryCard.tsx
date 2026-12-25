import React from 'react';
import { Link } from 'react-router-dom';
import { LazyImage } from './LazyImage';
import {
  Armchair,
  ArrowRight,
  Car,
  CircleDot,
  Cog,
  Disc,
  Fuel,
  GitBranch,
  LayoutGrid,
  Layers,
  Navigation,
  Package,
  Sliders,
  Snowflake,
  Sparkles,
  Wind,
  Wrench,
  Zap,
} from 'lucide-react';
import type { Category } from '../types/database';

interface CategoryCardProps {
  category: Category;
  to: string;
  partCount?: number;
  subHighlights?: string[];
  isAllCard?: boolean;
}

function getCategoryIcon(slug: string, isAllCard?: boolean) {
  if (isAllCard || slug === 'all') return <LayoutGrid className="h-5 w-5 text-blue-700" />;
  switch (slug) {
    case 'air-conditioning':
    case 'ac-heater':
      return <Snowflake className="h-5 w-5 text-blue-700" />;
    case 'body':
      return <Car className="h-5 w-5 text-blue-700" />;
    case 'car-care':
      return <Sparkles className="h-5 w-5 text-blue-700" />;
    case 'do-it-yourself':
      return <Wrench className="h-5 w-5 text-blue-700" />;
    case 'electrical':
    case 'electric-components':
      return <Zap className="h-5 w-5 text-blue-700" />;
    case 'engine':
      return <Cog className="h-5 w-5 text-blue-700" />;
    case 'service-combo-packs':
      return <Package className="h-5 w-5 text-blue-700" />;
    case 'suspension-braking':
    case 'brakes':
      return <Disc className="h-5 w-5 text-blue-700" />;
    case 'transmission':
      return <GitBranch className="h-5 w-5 text-blue-700" />;
    case 'exhaust-system':
      return <Wind className="h-5 w-5 text-blue-700" />;
    case 'fuel-supply':
      return <Fuel className="h-5 w-5 text-blue-700" />;
    case 'interior':
      return <Armchair className="h-5 w-5 text-blue-700" />;
    case 'steering':
      return <Navigation className="h-5 w-5 text-blue-700" />;
    case 'suspensions':
      return <Sliders className="h-5 w-5 text-blue-700" />;
    case 'trims':
      return <Layers className="h-5 w-5 text-blue-700" />;
    case 'wheel-drive':
      return <CircleDot className="h-5 w-5 text-blue-700" />;
    default:
      return <Wrench className="h-5 w-5 text-blue-700" />;
  }
}

export function CategoryCard({ category, to, partCount, subHighlights, isAllCard }: CategoryCardProps) {
  return (
    <Link
      to={to}
      className={`group relative flex flex-col justify-between overflow-hidden rounded-xl border p-4 shadow-sm transition hover:shadow-md ${
        isAllCard
          ? 'border-blue-300 bg-blue-50/60 hover:border-blue-700'
          : 'border-slate-200 bg-white hover:border-blue-600'
      }`}
    >
      <div className={`absolute inset-x-0 top-0 h-1 transition ${isAllCard ? 'bg-blue-700' : 'bg-transparent group-hover:bg-blue-700'}`} />

      <div>
        <div className="flex items-start justify-between gap-3">
          <div className="flex h-11 w-11 shrink-0 items-center justify-center rounded-lg border border-blue-100 bg-blue-50">
            {getCategoryIcon(category.slug, isAllCard)}
          </div>
          {!isAllCard ? (
            <div className="h-14 w-16 overflow-hidden rounded-lg border border-slate-100 bg-white p-1">
              <LazyImage
                src={category.image_url || '/images/parts/oil-filter.jpg'}
                alt={category.name}
                className="h-full w-full object-contain transition duration-300 group-hover:scale-105"
              />
            </div>
          ) : (
            <span className="rounded-md bg-blue-700 px-2.5 py-1 text-[11px] font-bold uppercase tracking-wider text-white">
              Full Catalog
            </span>
          )}
        </div>

        <div className="mt-3 flex items-center justify-between gap-2">
          <h3 className="text-sm font-bold text-slate-900 transition group-hover:text-blue-700 sm:text-base">
            {category.name}
          </h3>
          {partCount !== undefined && (
            <span className="shrink-0 rounded-full border border-blue-200 bg-blue-50 px-2.5 py-0.5 text-[11px] font-semibold text-blue-700">
              {partCount} Parts
            </span>
          )}
        </div>

        {category.description && (
          <p className="mt-1.5 line-clamp-2 text-xs leading-relaxed text-slate-600">
            {category.description}
          </p>
        )}

        {subHighlights && subHighlights.length > 0 && (
          <div className="mt-3 flex flex-wrap gap-1">
            {subHighlights.slice(0, 3).map((sub) => (
              <span
                key={sub}
                className="rounded border border-slate-200 bg-slate-50 px-1.5 py-0.5 text-[10px] font-medium text-slate-600"
              >
                {sub}
              </span>
            ))}
          </div>
        )}
      </div>

      <div className="mt-4 flex items-center justify-between border-t border-slate-100 pt-3 text-xs font-semibold text-blue-700">
        <span>{isAllCard ? 'View All Categories' : `Browse ${category.name}`}</span>
        <ArrowRight className="h-3.5 w-3.5 transition group-hover:translate-x-0.5" />
      </div>
    </Link>
  );
}
