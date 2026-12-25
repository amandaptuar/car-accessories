import React, { useEffect, useRef, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { Clock, Search, X } from 'lucide-react';
import { dataService } from '../services/dataService';
import { useStore } from '../context/StoreContext';
import type { Car, Product } from '../types/database';

interface GlobalSearchBarProps {
  initialQuery?: string;
  placeholder?: string;
  className?: string;
  large?: boolean;
}

export function GlobalSearchBar({
  initialQuery = '',
  placeholder = 'Search part name, part number, or car...',
  className = '',
  large = false,
}: GlobalSearchBarProps) {
  const navigate = useNavigate();
  const { recentSearches, recordSearch, clearSearchHistory } = useStore();
  const [query, setQuery] = useState(initialQuery);
  const [open, setOpen] = useState(false);
  const [carMatches, setCarMatches] = useState<Car[]>([]);
  const [partMatches, setPartMatches] = useState<Product[]>([]);
  const containerRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    setQuery(initialQuery);
  }, [initialQuery]);

  useEffect(() => {
    const handleClickOutside = (e: MouseEvent) => {
      if (containerRef.current && !containerRef.current.contains(e.target as Node)) {
        setOpen(false);
      }
    };
    document.addEventListener('mousedown', handleClickOutside);
    return () => document.removeEventListener('mousedown', handleClickOutside);
  }, []);

  useEffect(() => {
    const q = query.trim();
    if (!q) {
      setCarMatches([]);
      setPartMatches([]);
      return;
    }
    let active = true;
    const timer = setTimeout(async () => {
      try {
        const [cars, products] = await Promise.all([
          dataService.getCars(),
          dataService.getProducts({ searchQuery: q }),
        ]);
        if (!active) return;
        const lower = q.toLowerCase();
        setCarMatches(cars.filter((c) => c.name.toLowerCase().includes(lower)).slice(0, 3));
        // Diversify across models when many match unless query starts with a part-number match
        const picked: Product[] = [];
        const seenNames = new Set<string>();
        for (const p of products) {
          const baseName = p.name.replace(/\s*\([^)]*\)\s*$/, '');
          const carId = p.compatibility[0]?.car_id || p.id;
          const key = `${carId}:${baseName}`;
          if (!seenNames.has(key) || picked.length < 2) {
            picked.push(p);
            seenNames.add(key);
          }
          if (picked.length >= 6) break;
        }
        setPartMatches(picked.length > 0 ? picked : products.slice(0, 6));
      } catch {
        // Ignore transient lookup error
      }
    }, 180);
    return () => {
      active = false;
      clearTimeout(timer);
    };
  }, [query]);

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    const clean = query.trim();
    if (!clean) return;
    recordSearch(clean);
    setOpen(false);
    navigate(`/search?q=${encodeURIComponent(clean)}`);
  };

  const handleQuickSelect = (term: string, path?: string) => {
    recordSearch(term);
    setOpen(false);
    if (path) {
      navigate(path);
    } else {
      setQuery(term);
      navigate(`/search?q=${encodeURIComponent(term)}`);
    }
  };

  const showDropdown = open && (query.trim().length > 0 || recentSearches.length > 0);

  return (
    <div ref={containerRef} className={`relative ${className}`}>
      <form onSubmit={handleSubmit} className="relative flex items-center">
        <Search
          className={`pointer-events-none absolute left-3.5 text-slate-400 ${large ? 'h-5 w-5' : 'h-4 w-4'}`}
          aria-hidden="true"
        />
        <input
          type="search"
          value={query}
          onFocus={() => setOpen(true)}
          onChange={(e) => {
            setQuery(e.target.value);
            setOpen(true);
          }}
          placeholder={placeholder}
          aria-label="Search spare parts, cars, or part numbers"
          className={`w-full rounded-lg border border-slate-300 bg-white text-slate-900 placeholder:text-slate-400 focus:border-blue-600 focus:outline-none focus:ring-2 focus:ring-blue-600/20 ${
            large ? 'h-12 pl-11 pr-24 text-sm sm:text-base shadow-sm' : 'h-9 sm:h-10 pl-9 sm:pl-10 pr-20 text-xs sm:text-sm'
          }`}
        />
        {query && (
          <button
            type="button"
            onClick={() => {
              setQuery('');
              setCarMatches([]);
              setPartMatches([]);
            }}
            aria-label="Clear search"
            className="absolute right-20 rounded p-1 text-slate-400 hover:text-slate-700"
          >
            <X className="h-4 w-4" />
          </button>
        )}
        <button
          type="submit"
          className={`absolute right-1.5 rounded-md bg-blue-700 font-semibold text-white transition hover:bg-blue-800 ${
            large ? 'h-9 px-4 text-sm' : 'h-7 px-3 text-xs'
          }`}
        >
          Search
        </button>
      </form>

      {showDropdown && (
        <div className="absolute left-0 right-0 top-full z-50 mt-1.5 overflow-hidden rounded-xl border border-slate-200 bg-white text-left shadow-xl">
          {!query.trim() && recentSearches.length > 0 && (
            <div className="p-3">
              <div className="mb-2 flex items-center justify-between text-xs font-medium text-slate-500">
                <span>Recent Searches</span>
                <button
                  type="button"
                  onClick={clearSearchHistory}
                  className="font-semibold text-blue-700 hover:underline"
                >
                  Clear
                </button>
              </div>
              <div className="flex flex-wrap gap-1.5">
                {recentSearches.map((term) => (
                  <button
                    key={term}
                    type="button"
                    onClick={() => handleQuickSelect(term)}
                    className="inline-flex items-center gap-1 rounded-md border border-slate-200 bg-slate-50 px-2.5 py-1 text-xs text-slate-700 hover:border-blue-600"
                  >
                    <Clock className="h-3 w-3 text-slate-400" />
                    {term}
                  </button>
                ))}
              </div>
            </div>
          )}

          {query.trim() && (
            <div className="max-h-[420px] overflow-y-auto divide-y divide-slate-100">
              {partMatches.length > 0 && (
                <div className="p-2">
                  <div className="px-2 py-1 text-[11px] font-semibold uppercase tracking-wide text-slate-500">
                    Matching Spare Parts
                  </div>
                  {partMatches.map((part) => (
                    <button
                      key={part.id}
                      type="button"
                      onClick={() => handleQuickSelect(part.name, `/products/${part.slug}`)}
                      className="flex w-full items-center justify-between gap-3 rounded-lg px-2 py-2 text-left text-sm hover:bg-slate-50"
                    >
                      <div className="min-w-0">
                        <div className="truncate font-semibold text-slate-900">{part.name}</div>
                        {part.oem_number && (
                          <div className="font-mono text-xs text-slate-500">
                            Part Number: {part.oem_number}
                          </div>
                        )}
                      </div>
                      <span className="shrink-0 text-xs font-bold text-blue-700">
                        ₹{Math.round(part.selling_price * (1 - part.discount_percent / 100))}
                      </span>
                    </button>
                  ))}
                </div>
              )}

              {carMatches.length > 0 && (
                <div className="p-2">
                  <div className="px-2 py-1 text-[11px] font-semibold uppercase tracking-wide text-slate-500">
                    Maruti Suzuki Models
                  </div>
                  {carMatches.map((car) => (
                    <button
                      key={car.id}
                      type="button"
                      onClick={() => handleQuickSelect(car.name, `/cars/${car.slug}`)}
                      className="flex w-full items-center gap-3 rounded-lg px-2 py-2 text-left text-sm hover:bg-slate-50"
                    >
                      <img src={car.image_url} alt={car.name} className="h-8 w-12 rounded object-cover" />
                      <div>
                        <div className="font-semibold text-slate-900">Maruti Suzuki {car.name}</div>
                        <div className="text-xs text-slate-500">{car.body_type} • View compatible parts</div>
                      </div>
                    </button>
                  ))}
                </div>
              )}

              {carMatches.length === 0 && partMatches.length === 0 && (
                <div className="p-4 text-center text-sm text-slate-500">
                  No direct matches for &ldquo;{query}&rdquo;. Press Enter to view full search results.
                </div>
              )}
            </div>
          )}
        </div>
      )}
    </div>
  );
}
