import React, { useEffect, useMemo, useState } from 'react';
import { Link, useParams, useSearchParams } from 'react-router-dom';
import { ChevronRight, Fuel, Info } from 'lucide-react';
import { dataService } from '../services/dataService';
import { SeoHead } from '../components/SeoHead';
import { CategoryCard } from '../components/CategoryCard';
import { ProductCard } from '../components/ProductCard';
import { LazyImage } from '../components/LazyImage';
import { CarDetailsSkeleton } from '../components/Skeletons';
import type {
  Car,
  CarGeneration,
  CarVariant,
  Category,
  Product,
  Subcategory,
  VehicleConfiguration,
} from '../types/database';

export function CarDetailsPage() {
  const { carSlug } = useParams<{ carSlug: string }>();
  const [searchParams] = useSearchParams();
  const [car, setCar] = useState<Car | null>(null);
  const [generations, setGenerations] = useState<CarGeneration[]>([]);
  const [variants, setVariants] = useState<CarVariant[]>([]);
  const [configurations, setConfigurations] = useState<VehicleConfiguration[]>([]);
  const [categories, setCategories] = useState<Category[]>([]);
  const [subcategories, setSubcategories] = useState<Subcategory[]>([]);
  const [products, setProducts] = useState<Product[]>([]);
  const [loading, setLoading] = useState(true);

  const [selectedGenId, setSelectedGenId] = useState('');
  const [selectedYear, setSelectedYear] = useState<string>('');
  const [selectedFuel, setSelectedFuel] = useState(searchParams.get('fuel') || '');
  const [activeCatFilter, setActiveCatFilter] = useState<string>('all');
  const [visibleLimit, setVisibleLimit] = useState(24);

  useEffect(() => {
    if (!carSlug) return;
    let active = true;
    setLoading(true);
    Promise.all([dataService.getCarDetailsBySlug(carSlug), dataService.getCategories()])
      .then(async ([details, catRes]) => {
        if (!active) return;
        if (!details) {
          setCar(null);
          setLoading(false);
          return;
        }
        setCar(details.car);
        setGenerations(details.generations);
        setVariants(details.variants);
        setConfigurations(details.configurations);
        setCategories(catRes.categories);
        setSubcategories(catRes.subcategories);
        setSelectedGenId(details.generations[0]?.id || '');
        setSelectedYear('');
        setSelectedFuel(searchParams.get('fuel') || '');
        setActiveCatFilter('all');
        setLoading(false);
      })
      .catch(() => {
        if (active) setLoading(false);
      });
    return () => {
      active = false;
    };
  }, [carSlug, searchParams]);

  useEffect(() => {
    if (!car) return;
    let active = true;
    dataService
      .getProducts({
        vehicle: {
          carId: car.id,
          generationId: selectedGenId || undefined,
          modelYear: selectedYear ? Number(selectedYear) : undefined,
          fuelType: selectedFuel || undefined,
        },
      })
      .then((res) => {
        if (active) setProducts(res);
      });
    return () => {
      active = false;
    };
  }, [car, selectedGenId, selectedYear, selectedFuel]);

  const availableYears = useMemo(() => {
    const gen = generations.find((g) => g.id === selectedGenId);
    const from = gen?.year_from ?? car?.year_start ?? 2010;
    const to = gen?.year_to ?? car?.year_end ?? new Date().getFullYear();
    const years: number[] = [];
    for (let y = to; y >= from; y--) years.push(y);
    return years;
  }, [generations, selectedGenId, car]);

  const availableFuels = useMemo(() => {
    const set = new Set<string>();
    variants
      .filter((v) => !selectedGenId || !v.generation_id || v.generation_id === selectedGenId)
      .forEach((v) => set.add(v.fuel_type));
    configurations
      .filter((c) => !selectedGenId || c.generation_id === selectedGenId)
      .forEach((c) => set.add(c.fuel_type));
    return Array.from(set);
  }, [variants, configurations, selectedGenId]);

  const configQueryString = useMemo(() => {
    const params = new URLSearchParams();
    if (selectedGenId) params.set('gen', selectedGenId);
    if (selectedYear) params.set('year', selectedYear);
    if (selectedFuel) params.set('fuel', selectedFuel);
    const str = params.toString();
    return str ? `?${str}` : '';
  }, [selectedGenId, selectedYear, selectedFuel]);

  const categoryCounts = useMemo(() => {
    const map = new Map<string, number>();
    for (const p of products) {
      map.set(p.category_id, (map.get(p.category_id) || 0) + 1);
    }
    return map;
  }, [products]);

  const subcategoriesByCat = useMemo(() => {
    const map = new Map<string, string[]>();
    for (const s of subcategories) {
      const arr = map.get(s.category_id) || [];
      arr.push(s.name);
      map.set(s.category_id, arr);
    }
    return map;
  }, [subcategories]);

  const visibleProducts = useMemo(() => {
    if (activeCatFilter === 'all') return products;
    return products.filter((p) => p.category_id === activeCatFilter);
  }, [products, activeCatFilter]);

  if (loading) {
    return <CarDetailsSkeleton />;
  }

  if (!car) {
    return (
      <div className="mx-auto max-w-3xl px-4 py-16 text-center">
        <h1 className="text-2xl font-bold text-slate-900">Vehicle Not Found</h1>
        <p className="mt-2 text-sm text-slate-600">This Maruti Suzuki model could not be located in our catalogue.</p>
        <Link to="/cars" className="mt-5 inline-block rounded-lg bg-blue-700 px-5 py-2.5 text-sm font-semibold text-white">
          Browse All Cars
        </Link>
      </div>
    );
  }

  return (
    <div className="mx-auto max-w-7xl px-3 py-6 sm:px-6 sm:py-8">
      <SeoHead
        title={`Maruti Suzuki ${car.name} Spare Parts — AutoParts Hub`}
        description={`Browse generation-verified spare parts for Maruti Suzuki ${car.name}. Select fuel type and model year for exact fitment.`}
        canonicalPath={`/cars/${car.slug}`}
        ogImage={car.image_url}
        structuredData={{
          '@context': 'https://schema.org',
          '@type': 'BreadcrumbList',
          itemListElement: [
            { '@type': 'ListItem', position: 1, name: 'Home', item: window.location.origin },
            { '@type': 'ListItem', position: 2, name: 'Cars', item: `${window.location.origin}/cars` },
            { '@type': 'ListItem', position: 3, name: `Maruti ${car.name}`, item: window.location.href },
          ],
        }}
      />

      {/* Breadcrumb */}
      <nav className="mb-4 flex items-center gap-1.5 text-xs text-slate-500">
        <Link to="/" className="hover:text-blue-700">Home</Link>
        <ChevronRight className="h-3.5 w-3.5" />
        <Link to="/cars" className="hover:text-blue-700">All Cars</Link>
        <ChevronRight className="h-3.5 w-3.5" />
        <span className="font-semibold text-slate-900">Maruti {car.name}</span>
      </nav>

      {/* Vehicle Hero Overview */}
      <div className="animate-fade-in-up grid grid-cols-1 gap-6 rounded-xl border border-slate-200 bg-white p-4 shadow-sm lg:grid-cols-12 sm:p-6">
        <div className="lg:col-span-5">
          <div className="aspect-[16/10] overflow-hidden rounded-lg border border-slate-200 bg-slate-100">
            <LazyImage eager src={car.image_url} alt={`Maruti Suzuki ${car.name}`} className="h-full w-full object-cover" />
          </div>
        </div>
        <div className="flex flex-col justify-between lg:col-span-7">
          <div>
            <div className="flex flex-wrap items-center gap-2">
              <span className="rounded border border-blue-200 bg-blue-50 px-2.5 py-0.5 text-xs font-semibold text-blue-700">
                {car.body_type}
              </span>
              <span className="rounded bg-slate-100 px-2.5 py-0.5 text-xs font-medium text-slate-700">
                {car.year_start}–{car.year_end ?? 'Present'}
              </span>
              {car.is_discontinued && (
                <span className="rounded border border-amber-200 bg-amber-50 px-2.5 py-0.5 text-xs font-medium text-amber-800">
                  Discontinued Model
                </span>
              )}
            </div>
            <h1 className="mt-2.5 text-2xl font-bold text-slate-900 sm:text-3xl">
              Maruti Suzuki {car.name} Spare Parts
            </h1>
            <p className="mt-2 text-sm text-slate-600">{car.summary}</p>

            <div className="mt-4 grid grid-cols-3 gap-2.5 sm:gap-3">
              <div className="rounded-lg border border-slate-200 bg-slate-50 p-3">
                <div className="text-[11px] font-semibold uppercase text-slate-500">Generations</div>
                <div className="mt-1 text-sm font-semibold text-slate-900">{generations.length}</div>
              </div>
              <div className="rounded-lg border border-slate-200 bg-slate-50 p-3">
                <div className="text-[11px] font-semibold uppercase text-slate-500">Fuel Variants</div>
                <div className="mt-1 text-sm font-semibold text-slate-900">
                  {availableFuels.join(', ') || 'Petrol'}
                </div>
              </div>
              <div className="rounded-lg border border-emerald-200 bg-emerald-50 p-3">
                <div className="text-[11px] font-semibold uppercase text-emerald-700">Verified Parts</div>
                <div className="mt-1 text-sm font-bold text-emerald-800">{products.length}</div>
              </div>
            </div>
          </div>
        </div>
      </div>

      {/* Simplified Vehicle Configuration Bar */}
      <section className="mt-6 rounded-xl border border-blue-200 bg-white p-4 shadow-sm sm:p-5">
        <div className="flex flex-col gap-3 lg:flex-row lg:items-center lg:justify-between">
          <div className="flex flex-wrap items-center gap-2">
            <span className="mr-1 inline-flex items-center gap-1.5 text-xs font-bold uppercase tracking-wider text-slate-700">
              <Fuel className="h-4 w-4 text-blue-700" /> Fuel:
            </span>
            <button
              type="button"
              onClick={() => setSelectedFuel('')}
              className={`rounded-lg border px-3 py-1.5 text-xs font-bold transition ${
                selectedFuel === ''
                  ? 'border-blue-700 bg-blue-700 text-white'
                  : 'border-slate-200 bg-slate-50 text-slate-700 hover:border-slate-300'
              }`}
            >
              All
            </button>
            {availableFuels.map((fuel) => (
              <button
                key={fuel}
                type="button"
                onClick={() => setSelectedFuel(fuel)}
                className={`rounded-lg border px-3 py-1.5 text-xs font-bold transition ${
                  selectedFuel === fuel
                    ? 'border-blue-700 bg-blue-700 text-white'
                    : 'border-slate-200 bg-slate-50 text-slate-700 hover:border-blue-600 hover:text-blue-700'
                }`}
              >
                {fuel}
              </button>
            ))}
          </div>

          <div className="flex flex-wrap items-center gap-2">
            {generations.length > 1 && (
              <select
                value={selectedGenId}
                onChange={(e) => {
                  setSelectedGenId(e.target.value);
                  setSelectedYear('');
                }}
                aria-label="Select Generation"
                className="h-9 rounded-lg border border-slate-300 bg-white px-2.5 text-xs font-medium text-slate-900 focus:border-blue-600 focus:outline-none"
              >
                <option value="">All Generations</option>
                {generations.map((g) => (
                  <option key={g.id} value={g.id}>{g.name}</option>
                ))}
              </select>
            )}

            <select
              value={selectedYear}
              onChange={(e) => setSelectedYear(e.target.value)}
              aria-label="Select Model Year"
              className="h-9 rounded-lg border border-slate-300 bg-white px-2.5 text-xs font-medium text-slate-900 focus:border-blue-600 focus:outline-none"
            >
              <option value="">All Years</option>
              {availableYears.map((y) => (
                <option key={y} value={String(y)}>{y}</option>
              ))}
            </select>

            {(selectedFuel || selectedYear || (generations.length > 1 && selectedGenId)) && (
              <button
                type="button"
                onClick={() => {
                  setSelectedGenId('');
                  setSelectedYear('');
                  setSelectedFuel('');
                }}
                className="h-9 px-2 text-xs font-semibold text-blue-700 hover:underline"
              >
                Reset
              </button>
            )}
          </div>
        </div>

        {selectedFuel && (
          <div className="mt-3 rounded-lg border border-emerald-200 bg-emerald-50 px-3 py-2 text-xs text-emerald-800">
            Showing verified parts for <strong>Maruti {car.name} ({selectedFuel})</strong> — {products.length} parts ready.
          </div>
        )}
      </section>

      {/* 14 Primary Categories + All Categories for this Car */}
      <section className="mt-8">
        <div className="flex items-center gap-2">
          <span className="h-5 w-1 rounded-full bg-blue-700" />
          <h2 className="text-lg font-bold text-slate-900 sm:text-xl">
            Browse Maruti {car.name} Spare Part Categories
          </h2>
        </div>
        <div className="mt-4 grid grid-cols-1 gap-3 sm:grid-cols-2 sm:gap-4 lg:grid-cols-3 xl:grid-cols-4">
          <CategoryCard
            isAllCard
            category={{
              id: 'cat-all',
              name: 'All Categories',
              slug: 'all',
              description: `All compatible spare parts for Maruti Suzuki ${car.name} across every system.`,
              image_url: null,
              icon_name: 'LayoutGrid',
              display_order: 0,
              is_active: true,
            }}
            to={`/cars/${car.slug}/all${configQueryString}`}
            partCount={products.length}
            subHighlights={['AC / Heater', 'Brakes', 'Engine', 'Wheel Drive']}
          />
          {categories.map((cat) => (
            <CategoryCard
              key={cat.id}
              category={cat}
              to={`/cars/${car.slug}/${cat.slug}${configQueryString}`}
              partCount={categoryCounts.get(cat.id) || 0}
              subHighlights={subcategoriesByCat.get(cat.id) || []}
            />
          ))}
        </div>
      </section>

      {/* Compatible Products Grid with Quick Category Tabs */}
      <section className="mt-10">
        <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
          <div className="flex items-center gap-2">
            <span className="h-5 w-1 rounded-full bg-blue-700" />
            <h2 className="text-lg font-bold text-slate-900 sm:text-xl">
              Compatible Parts for Maruti {car.name} ({visibleProducts.length})
            </h2>
          </div>

          <div className="flex gap-1.5 overflow-x-auto pb-1">
            <button
              type="button"
              onClick={() => setActiveCatFilter('all')}
              className={`shrink-0 rounded-lg border px-3 py-1.5 text-xs font-semibold ${
                activeCatFilter === 'all'
                  ? 'border-blue-700 bg-blue-700 text-white'
                  : 'border-slate-200 bg-white text-slate-700 hover:border-slate-300'
              }`}
            >
              All ({products.length})
            </button>
            {categories.map((cat) => (
              <button
                key={cat.id}
                type="button"
                onClick={() => setActiveCatFilter(cat.id)}
                className={`shrink-0 rounded-lg border px-3 py-1.5 text-xs font-semibold ${
                  activeCatFilter === cat.id
                    ? 'border-blue-700 bg-blue-700 text-white'
                    : 'border-slate-200 bg-white text-slate-700 hover:border-slate-300'
                }`}
              >
                {cat.name} ({categoryCounts.get(cat.id) || 0})
              </button>
            ))}
          </div>
        </div>

        {visibleProducts.length === 0 ? (
          <div className="mt-4 flex items-start gap-3 rounded-xl border border-slate-200 bg-white p-6 text-sm text-slate-700">
            <Info className="mt-0.5 h-5 w-5 shrink-0 text-blue-700" />
            <div>
              <p className="font-semibold text-slate-900">No verified parts matched this exact configuration yet.</p>
              <p className="mt-1 text-slate-600">
                We never display unverified or unrelated parts under Maruti {car.name}. Try clearing the year/fuel filter above.
              </p>
            </div>
          </div>
        ) : (
          <>
            <div className="mt-4 grid grid-cols-2 gap-2.5 sm:grid-cols-3 lg:grid-cols-4 sm:gap-4">
              {visibleProducts.slice(0, visibleLimit).map((p) => (
                <ProductCard
                  key={p.id}
                  product={p}
                  carName={car.name}
                  fuelLabel={selectedFuel || undefined}
                />
              ))}
            </div>
            {visibleProducts.length > visibleLimit && (
              <div className="mt-6 text-center">
                <button
                  type="button"
                  onClick={() => setVisibleLimit((n) => n + 24)}
                  className="inline-flex min-h-[42px] items-center justify-center rounded-lg border border-slate-300 bg-white px-6 py-2 text-sm font-semibold text-slate-800 shadow-sm transition hover:border-blue-700 hover:text-blue-700"
                >
                  Load More Parts ({visibleProducts.length - visibleLimit} remaining)
                </button>
              </div>
            )}
          </>
        )}
      </section>
    </div>
  );
}
