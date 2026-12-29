import React from 'react';
import { Link } from 'react-router-dom';
import { LazyImage } from './LazyImage';
import {
  ArrowRight,
  Car,
  Cog,
  Disc,
  Fuel,
  GitBranch,
  LayoutGrid,
  Sliders,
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

function getCategoryIcon(iconName: string, isAllCard?: boolean) {
  if (isAllCard || iconName === 'LayoutGrid') return <LayoutGrid className="h-5 w-5 text-blue-700" />;
  switch (iconName) {
    case 'Car':
      return <Car className="h-5 w-5 text-blue-700" />;
    case 'Disc':
      return <Disc className="h-5 w-5 text-blue-700" />;
    case 'Zap':
      return <Zap className="h-5 w-5 text-blue-700" />;
    case 'Cog':
      return <Cog className="h-5 w-5 text-blue-700" />;
    case 'Wind':
      return <Wind className="h-5 w-5 text-blue-700" />;
    case 'Fuel':
      return <Fuel className="h-5 w-5 text-blue-700" />;
    case 'Sliders':
      return <Sliders className="h-5 w-5 text-blue-700" />;
    case 'GitBranch':
      return <GitBranch className="h-5 w-5 text-blue-700" />;
    case 'Sparkles':
      return <Sparkles className="h-5 w-5 text-blue-700" />;
    default:
      return <Wrench className="h-5 w-5 text-blue-700" />;
  }
}

function getCategoryFallbackImg(slug: string): string {
  switch (slug) {
    case 'abs-actuator':
      return '/images/parts/msgp/media_1e66c3d124744392957624eb0fd416208067d1555.jpg';
    case 'brake-booster-assembly':
      return '/images/parts/brake-booster.jpg';
    case 'brake-master-cylinder':
      return '/images/parts/msgp/media_1b014d785be36a9e242a3e39fc91bf5ac916c0599.jpg';
    case 'air-bag':
      return '/images/parts/airbag.jpg';
    case 'fuel-filter':
    case 'fuel-filter-assembly':
      return '/images/parts/fuel-filter.jpg';
    case 'spark-plug':
    case 'glow-plug':
      return '/images/parts/spark-plug.jpg';
    case 'water-pump-belt':
      return '/images/parts/timing-belt.jpg';
    case 'clutch-cable':
    case 'gear-cable':
      return '/images/parts/msgp/media_141face7205225b501a1c7ee0e3119c89c8b74459.jpg';
    case 'hand-brake-cable':
      return '/images/parts/msgp/media_1dbca37e5a979827cf0624b40f360f854975228e7.jpg';
    case 'hand-brake-lever':
      return '/images/parts/msgp/media_1d0dfa00dc23acf278b487f8566859b7804726803.jpg';
    case 'front-suspension-arms':
      return '/images/parts/msgp/media_1db860d9f4f852bee06ee3eff0d3c73871988b024.jpg';
    case 'repair-kits-others':
      return '/images/parts/engine-oil-care.jpg';
    default:
      return '/images/parts/oil-filter.jpg';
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
            {getCategoryIcon(category.icon_name, isAllCard)}
          </div>
          {!isAllCard ? (
            <div className="h-14 w-16 overflow-hidden rounded-lg border border-slate-100 bg-white p-1">
              <LazyImage
                src={category.image_url || getCategoryFallbackImg(category.slug)}
                fallbackSrc={getCategoryFallbackImg(category.slug)}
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
              {partCount} {partCount === 1 ? 'Part' : 'Parts'}
            </span>
          )}
        </div>

        {isAllCard || partCount !== undefined ? (
          <p className="mt-1.5 line-clamp-2 text-xs leading-relaxed text-slate-600">
            {isAllCard
              ? category.description
              : `${partCount} verified ${category.name} ${partCount === 1 ? 'part' : 'parts'} compatible with your selection.`}
          </p>
        ) : category.description ? (
          <p className="mt-1.5 line-clamp-2 text-xs leading-relaxed text-slate-600">
            {category.description}
          </p>
        ) : null}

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
