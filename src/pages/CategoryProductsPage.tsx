import React, { useEffect, useMemo, useState } from 'react';
import { Link, useParams, useSearchParams } from 'react-router-dom';
import { ChevronRight, Info } from 'lucide-react';
import { dataService } from '../services/dataService';
import { getEffectivePrice } from '../lib/pricing';
import { SeoHead } from '../components/SeoHead';
import { ProductCard } from '../components/ProductCard';
import { ProductGridSkeleton } from '../components/Skeletons';
import type { Car, CarVariant, Category, Product, Subcategory } from '../types/database';

export function CategoryProductsPage() {
  const { carSlug, categorySlug } = useParams<{ carSlug?: string; categorySlug: string }>();
  const [searchParams] = useSearchParams();

  const [car, setCar] = useState<Car | null>(null);
  const [carVariants, setCarVariants] = useState<CarVariant[]>([]);
  const [category, setCategory] = useState<Category | null>(null);
  const [allCategories, setAllCategories] = useState<Category[]>([]);
  const [subcategories, setSubcategories] = useState<Subcategory[]>([]);
  const [products, setProducts] = useState<Product[]>([]);
  const [loading, setLoading] = useState(true);

  const [selectedCatFilter, setSelectedCatFilter] = useState('');
  const [selectedSubSlug, setSelectedSubSlug] = useState(searchParams.get('sub') || '');
  const [inStockOnly, setInStockOnly] = useState(false);
  const [fuelFilter, setFuelFilter] = useState(searchParams.get('fuel') || '');
  const [selectedYear, setSelectedYear] = useState(searchParams.get('year') || '');
  const [selectedVariant, setSelectedVariant] = useState(searchParams.get('variant') || '');
  const [sortBy, setSortBy] = useState<'recommended' | 'price_asc' | 'price_desc' | 'newest'>('recommended');
  const [visibleLimit, setVisibleLimit] = useState(8);

  const isAllCategories = categorySlug === 'all';
  const genParam = searchParams.get('gen') || '';

  useEffect(() => {
    let active = true;
    setLoading(true);
    setVisibleLimit(8);
    Promise.all([
      carSlug ? dataService.getCarDetailsBySlug(carSlug) : Promise.resolve(null),
      dataService.getCategories(),
    ])
      .then(async ([carRes, catRes]) => {
        if (!active) return;
        const foundCar = carRes?.car || null;
        setCar(foundCar);
        setCarVariants(carRes?.variants || []);
        setAllCategories(catRes.categories);
        const foundCat = isAllCategories
          ? {
              id: 'cat-all',
              name: 'All Categories',
              slug: 'all',
              description: 'All spare part divisions combined.',
              image_url: null,
              icon_name: 'LayoutGrid',
              display_order: 0,
              is_active: true,
            }
          : catRes.categories.find((c) => c.slug === categorySlug) || null;
        setCategory(foundCat);
        setSubcategories(
          isAllCategories
            ? catRes.subcategories
            : foundCat
            ? catRes.subcategories.filter((s) => s.category_id === foundCat.id)
            : []
        );

        const prods = await dataService.getProducts({
          categorySlug: isAllCategories ? undefined : categorySlug,
          vehicle: foundCar
            ? {
                carId: foundCar.id,
                generationId: genParam || undefined,
                variantName: selectedVariant || undefined,
                modelYear: selectedYear ? Number(selectedYear) : undefined,
                fuelType: fuelFilter || undefined,
              }
            : undefined,
        });
        if (active) setProducts(prods);
      })
      .finally(() => {
        if (active) setLoading(false);
      });
    return () => {
      active = false;
    };
  }, [carSlug, categorySlug, isAllCategories, genParam, selectedYear, selectedVariant, fuelFilter]);

  const carYearOptions = useMemo(() => {
    if (!car) return [];
    const from = car.year_start;
    const to = car.year_end ?? new Date().getFullYear();
    const yrs: number[] = [];
    for (let y = to; y >= from; y--) yrs.push(y);
    return yrs;
  }, [car]);

  const carVariantNames = useMemo(() => {
    const filtered = fuelFilter
      ? carVariants.filter((v) => v.fuel_type.toLowerCase() === fuelFilter.toLowerCase())
      : carVariants;
    return Array.from(new Set(filtered.map((v) => v.name))).sort();
  }, [carVariants, fuelFilter]);

  const filteredProducts = useMemo(() => {
    let list = [...products];
    if (selectedCatFilter) {
      list = list.filter((p) => p.category_id === selectedCatFilter);
    }
    if (selectedSubSlug) {
      const sub = subcategories.find((s) => s.slug === selectedSubSlug);
      if (sub) list = list.filter((p) => p.subcategory_id === sub.id);
    }
    if (inStockOnly) {
      list = list.filter((p) => p.inventory.stock_quantity > 0);
    }
    if (!car && fuelFilter) {
      list = list.filter((p) =>
        p.compatibility.some((c) => !c.fuel_type || c.fuel_type.toLowerCase() === fuelFilter.toLowerCase())
      );
    }

    switch (sortBy) {
      case 'price_asc':
        list.sort(
          (a, b) =>
            getEffectivePrice(a.selling_price, a.discount_percent) -
            getEffectivePrice(b.selling_price, b.discount_percent)
        );
        break;
      case 'price_desc':
        list.sort(
          (a, b) =>
            getEffectivePrice(b.selling_price, b.discount_percent) -
            getEffectivePrice(a.selling_price, a.discount_percent)
        );
        break;
      case 'newest':
        list.sort((a, b) => new Date(b.created_at).getTime() - new Date(a.created_at).getTime());
        break;
      default:
        list.sort((a, b) => Number(b.is_featured) - Number(a.is_featured) || b.popularity_score - a.popularity_score);
    }
    return list;
  }, [products, selectedCatFilter, selectedSubSlug, subcategories, inStockOnly, fuelFilter, car, sortBy]);

  const pageTitle = car
    ? `Maruti ${car.name} ${category?.name || ''} Spare Parts`
    : `${category?.name || 'Category'} Spare Parts`;

  const hasActiveFilter = Boolean(selectedCatFilter || selectedSubSlug || inStockOnly || fuelFilter || selectedYear || selectedVariant);

  return (
    <div className="mx-auto max-w-7xl px-3 py-6 sm:px-6 sm:py-8">
      <SeoHead
        title={`${pageTitle} — AutoParts Hub`}
        description={`Shop compatible ${pageTitle} with verified OEM numbers and transparent pricing.`}
        canonicalPath={carSlug ? `/cars/${carSlug}/${categorySlug}` : `/categories/${categorySlug}`}
      />

      <nav className="mb-4 flex flex-wrap items-center gap-1.5 text-xs text-slate-500">
        <Link to="/" className="hover:text-blue-700">Home</Link>
        <ChevronRight className="h-3.5 w-3.5" />
        {car ? (
          <>
            <Link to={`/cars/${car.slug}`} className="hover:text-blue-700">Maruti {car.name}</Link>
            <ChevronRight className="h-3.5 w-3.5" />
          </>
        ) : (
          <>
            <Link to="/categories" className="hover:text-blue-700">Categories</Link>
            <ChevronRight className="h-3.5 w-3.5" />
          </>
        )}
        <span className="font-semibold text-slate-900">{category?.name || categorySlug}</span>
      </nav>

      <div className="flex flex-col gap-3 border-b border-slate-200 pb-5 sm:flex-row sm:items-end sm:justify-between">
        <div>
          <div className="flex items-center gap-2">
            <span className="h-6 w-1 rounded-full bg-blue-700" />
            <h1 className="text-2xl font-bold text-slate-900 sm:text-3xl">{pageTitle}</h1>
          </div>
          <p className="mt-1 text-sm text-slate-600">
            {car
              ? `Showing ${filteredProducts.length} spare parts compatible with Maruti Suzuki ${car.name}${fuelFilter ? ` (${fuelFilter})` : ''}.`
              : `${filteredProducts.length} parts — ${category?.description || ''}`}
          </p>
        </div>

        <div className="flex items-center gap-2">
          <label className="text-xs font-medium text-slate-600">Sort:</label>
          <select
            value={sortBy}
            onChange={(e) => setSortBy(e.target.value as typeof sortBy)}
            className="h-9 rounded-lg border border-slate-300 bg-white px-2.5 text-sm text-slate-900 focus:border-blue-600 focus:outline-none"
          >
            <option value="recommended">Recommended</option>
            <option value="price_asc">Price: Low to High</option>
            <option value="price_desc">Price: High to Low</option>
            <option value="newest">Newest</option>
          </select>
        </div>
      </div>

      {/* Simplified Horizontal Filter Bar */}
      <div className="mt-5 flex flex-col gap-3 rounded-xl border border-slate-200 bg-white p-3.5 shadow-sm lg:flex-row lg:items-center lg:justify-between">
        <div className="flex flex-wrap items-center gap-1.5">
          <span className="mr-1 text-xs font-semibold text-slate-600">Fuel:</span>
          {['', 'Petrol', 'Diesel', 'CNG', 'Strong Hybrid'].map((fuel) => (
            <button
              key={fuel || 'all'}
              type="button"
              onClick={() => setFuelFilter(fuel)}
              className={`rounded-lg border px-3 py-1.5 text-xs font-semibold transition ${
                fuelFilter === fuel
                  ? 'border-blue-700 bg-blue-700 text-white'
                  : 'border-slate-200 bg-slate-50 text-slate-700 hover:border-slate-300'
              }`}
            >
              {fuel || 'All Fuels'}
            </button>
          ))}
        </div>

        <div className="flex flex-wrap items-center gap-2">
          {car && carVariantNames.length > 0 && (
            <select
              value={selectedVariant}
              onChange={(e) => setSelectedVariant(e.target.value)}
              aria-label="Filter by vehicle variant"
              className="h-9 max-w-[210px] rounded-lg border border-slate-300 bg-white px-2.5 text-xs font-medium text-slate-900 focus:border-blue-600 focus:outline-none"
            >
              <option value="">All Variants ({carVariantNames.length})</option>
              {carVariantNames.map((v) => (
                <option key={v} value={v}>{v}</option>
              ))}
            </select>
          )}

          {car && carYearOptions.length > 0 && (
            <select
              value={selectedYear}
              onChange={(e) => setSelectedYear(e.target.value)}
              aria-label="Filter by model year"
              className="h-9 rounded-lg border border-slate-300 bg-white px-2.5 text-xs font-medium text-slate-900 focus:border-blue-600 focus:outline-none"
            >
              <option value="">All Years</option>
              {carYearOptions.map((y) => (
                <option key={y} value={String(y)}>{y}</option>
              ))}
            </select>
          )}

          {isAllCategories && allCategories.length > 0 && (
            <select
              value={selectedCatFilter}
              onChange={(e) => {
                setSelectedCatFilter(e.target.value);
                setSelectedSubSlug('');
              }}
              aria-label="Filter by category"
              className="h-9 rounded-lg border border-slate-300 bg-white px-2.5 text-xs font-medium text-slate-900 focus:border-blue-600 focus:outline-none"
            >
              <option value="">All Categories</option>
              {allCategories.map((c) => (
                <option key={c.id} value={c.id}>{c.name}</option>
              ))}
            </select>
          )}

          {subcategories.length > 0 && !isAllCategories && (
            <select
              value={selectedSubSlug}
              onChange={(e) => setSelectedSubSlug(e.target.value)}
              aria-label="Filter by part type"
              className="h-9 rounded-lg border border-slate-300 bg-white px-2.5 text-xs font-medium text-slate-900 focus:border-blue-600 focus:outline-none"
            >
              <option value="">All Part Types</option>
              {subcategories.map((s) => (
                <option key={s.id} value={s.slug}>{s.name}</option>
              ))}
            </select>
          )}

          <button
            type="button"
            onClick={() => setInStockOnly((v) => !v)}
            className={`h-9 rounded-lg border px-3 text-xs font-semibold transition ${
              inStockOnly
                ? 'border-emerald-600 bg-emerald-50 text-emerald-800'
                : 'border-slate-200 bg-slate-50 text-slate-700 hover:border-slate-300'
            }`}
          >
            {inStockOnly ? '✓ In Stock Only' : 'In Stock Only'}
          </button>

          {hasActiveFilter && (
            <button
              type="button"
              onClick={() => {
                setSelectedCatFilter('');
                setSelectedSubSlug('');
                setInStockOnly(false);
                setFuelFilter('');
                setSelectedYear('');
                setSelectedVariant('');
              }}
              className="h-9 px-2 text-xs font-semibold text-blue-700 hover:underline"
            >
              Clear
            </button>
          )}
        </div>
      </div>

      {/* Full-Width Product Grid */}
      <div className="mt-6">
        {loading ? (
          <ProductGridSkeleton count={8} />
        ) : filteredProducts.length === 0 ? (
          <div className="flex items-start gap-3 rounded-xl border border-slate-200 bg-white p-6 text-sm text-slate-700">
            <Info className="mt-0.5 h-5 w-5 shrink-0 text-blue-700" />
            <div>
              <p className="font-semibold text-slate-900">No compatible spare parts matched your selection.</p>
              <p className="mt-1 text-slate-600">Try selecting All Fuels or clearing filters.</p>
            </div>
          </div>
        ) : (
          <>
            <div className="grid grid-cols-2 gap-2.5 sm:grid-cols-3 lg:grid-cols-4 sm:gap-4">
              {filteredProducts.slice(0, visibleLimit).map((p) => (
                <ProductCard key={p.id} product={p} carName={car?.name} />
              ))}
            </div>
            {filteredProducts.length > visibleLimit && (
              <div className="mt-6 text-center">
                <button
                  type="button"
                  onClick={() => setVisibleLimit((n) => n + 12)}
                  className="inline-flex min-h-[42px] items-center justify-center rounded-lg bg-blue-700 px-6 py-2 text-sm font-semibold text-white shadow-sm transition hover:bg-blue-800 active:scale-95"
                >
                  Load More Parts ({filteredProducts.length - visibleLimit} remaining)
                </button>
              </div>
            )}
          </>
        )}
      </div>
    </div>
  );
}
