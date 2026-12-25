import React, { useEffect, useMemo, useState } from 'react';
import { AlertTriangle, CheckCircle2, History, Minus, Package, Plus, RotateCcw } from 'lucide-react';
import { dataService } from '../../services/dataService';
import { formatINR, getEffectivePrice } from '../../lib/pricing';
import type { Car, Category, InventoryTransaction, Product } from '../../types/database';

export function AdminInventoryTab() {
  const [products, setProducts] = useState<Product[]>([]);
  const [cars, setCars] = useState<Car[]>([]);
  const [categories, setCategories] = useState<Category[]>([]);
  const [transactions, setTransactions] = useState<InventoryTransaction[]>([]);

  const [viewMode, setViewMode] = useState<'stock' | 'history'>('stock');
  const [selectedCarId, setSelectedCarId] = useState('');
  const [selectedCatId, setSelectedCatId] = useState('');
  const [fuelFilter, setFuelFilter] = useState('');
  const [stockFilter, setStockFilter] = useState<'all' | 'available' | 'low' | 'out'>('all');
  const [search, setSearch] = useState('');
  const [visibleLimit, setVisibleLimit] = useState(30);

  const [deltaMap, setDeltaMap] = useState<Record<string, number>>({});
  const [noteMap, setNoteMap] = useState<Record<string, string>>({});
  const [msg, setMsg] = useState<string | null>(null);

  const load = async () => {
    const [p, c, catRes, t] = await Promise.all([
      dataService.getProducts({ includeAllStatuses: true }),
      dataService.getCars(true),
      dataService.getCategories(true),
      dataService.getInventoryTransactions(),
    ]);
    setProducts(p);
    setCars(c);
    setCategories(catRes.categories);
    setTransactions(t);
  };

  useEffect(() => {
    load();
  }, []);

  const quickAdjust = async (productId: string, delta: number, label: string) => {
    setMsg(null);
    const type = delta > 0 ? 'stock_in' : 'stock_out';
    try {
      await dataService.adjustInventoryAdmin(productId, type, delta, label);
      setMsg(`Updated stock (${delta > 0 ? `+${delta}` : delta}).`);
      load();
    } catch (err) {
      setMsg(err instanceof Error ? err.message : 'Inventory adjustment failed');
    }
  };

  const handleCustomAdjust = async (productId: string, type: 'stock_in' | 'stock_out') => {
    setMsg(null);
    const qty = Number(deltaMap[productId] || 0);
    if (!qty || qty <= 0) {
      setMsg('Enter a positive quantity.');
      return;
    }
    const delta = type === 'stock_out' ? -Math.abs(qty) : Math.abs(qty);
    try {
      await dataService.adjustInventoryAdmin(
        productId,
        type,
        delta,
        noteMap[productId] || `Manual ${type.replace('_', ' ')}`
      );
      setMsg(`Inventory updated (${delta > 0 ? `+${delta}` : delta}).`);
      setDeltaMap((prev) => ({ ...prev, [productId]: 0 }));
      setNoteMap((prev) => ({ ...prev, [productId]: '' }));
      load();
    } catch (err) {
      setMsg(err instanceof Error ? err.message : 'Inventory adjustment failed');
    }
  };

  const filtered = useMemo(() => {
    return products.filter((p) => {
      if (selectedCarId) {
        const fitsCar = p.compatibility.some((c) => c.car_id === selectedCarId);
        if (!fitsCar) return false;
      }
      if (selectedCatId && p.category_id !== selectedCatId) return false;
      if (fuelFilter) {
        const fitsFuel =
          p.compatibility.length === 0 ||
          p.compatibility.some((c) => !c.fuel_type || c.fuel_type.toLowerCase() === fuelFilter.toLowerCase());
        if (!fitsFuel) return false;
      }
      const stock = p.inventory.stock_quantity;
      if (stockFilter === 'available' && stock <= 0) return false;
      if (stockFilter === 'out' && stock > 0) return false;
      if (stockFilter === 'low' && (stock <= 0 || stock > p.inventory.min_stock_level)) return false;
      if (search.trim()) {
        const q = search.trim().toLowerCase();
        const match =
          p.name.toLowerCase().includes(q) ||
          p.internal_sku.toLowerCase().includes(q) ||
          (p.oem_number || '').toLowerCase().includes(q);
        if (!match) return false;
      }
      return true;
    });
  }, [products, selectedCarId, selectedCatId, fuelFilter, stockFilter, search]);

  const inStockCount = filtered.filter((p) => p.inventory.stock_quantity > p.inventory.min_stock_level).length;
  const lowStockCount = filtered.filter(
    (p) => p.inventory.stock_quantity > 0 && p.inventory.stock_quantity <= p.inventory.min_stock_level
  ).length;
  const outStockCount = filtered.filter((p) => p.inventory.stock_quantity <= 0).length;
  const totalUnits = filtered.reduce((sum, p) => sum + p.inventory.stock_quantity, 0);

  return (
    <div className="space-y-5">
      {/* Header & Mode Switch */}
      <div className="flex flex-wrap items-center justify-between gap-3 border-b border-slate-100 pb-4">
        <div>
          <h2 className="text-lg font-bold text-slate-900">Car &amp; Category Inventory Control</h2>
          <p className="text-xs text-slate-500">
            Select any Maruti car and category to check available parts and adjust stock with one click.
          </p>
        </div>
        <div className="flex rounded-lg border border-slate-200 bg-slate-100 p-1">
          <button
            type="button"
            onClick={() => setViewMode('stock')}
            className={`inline-flex items-center gap-1.5 rounded-md px-3 py-1.5 text-xs font-semibold transition ${
              viewMode === 'stock' ? 'bg-white text-blue-700 shadow-sm' : 'text-slate-600 hover:text-slate-900'
            }`}
          >
            <Package className="h-3.5 w-3.5" /> Live Stock ({filtered.length})
          </button>
          <button
            type="button"
            onClick={() => setViewMode('history')}
            className={`inline-flex items-center gap-1.5 rounded-md px-3 py-1.5 text-xs font-semibold transition ${
              viewMode === 'history' ? 'bg-white text-blue-700 shadow-sm' : 'text-slate-600 hover:text-slate-900'
            }`}
          >
            <History className="h-3.5 w-3.5" /> Stock Ledger ({transactions.length})
          </button>
        </div>
      </div>

      {viewMode === 'stock' ? (
        <>
          {/* KPI Summary Strip for Current Selection */}
          <div className="grid grid-cols-2 gap-3 sm:grid-cols-4">
            <div className="rounded-lg border border-slate-200 bg-slate-50 p-3">
              <div className="text-[11px] font-semibold uppercase text-slate-500">Matched Parts</div>
              <div className="mt-0.5 text-lg font-bold text-slate-900">{filtered.length} SKUs</div>
            </div>
            <div className="rounded-lg border border-emerald-200 bg-emerald-50 p-3">
              <div className="text-[11px] font-semibold uppercase text-emerald-700">In Stock</div>
              <div className="mt-0.5 text-lg font-bold text-emerald-800">{inStockCount} Ready ({totalUnits} units)</div>
            </div>
            <div className="rounded-lg border border-amber-200 bg-amber-50 p-3">
              <div className="text-[11px] font-semibold uppercase text-amber-700">Low Stock</div>
              <div className="mt-0.5 text-lg font-bold text-amber-800">{lowStockCount}</div>
            </div>
            <div className="rounded-lg border border-red-200 bg-red-50 p-3">
              <div className="text-[11px] font-semibold uppercase text-red-700">Out of Stock</div>
              <div className="mt-0.5 text-lg font-bold text-red-700">{outStockCount}</div>
            </div>
          </div>

          {/* Easy Car + Category + Fuel + Stock Filter Controls */}
          <div className="rounded-xl border border-slate-200 bg-slate-50 p-3.5 space-y-3">
            <div className="grid grid-cols-1 gap-2.5 sm:grid-cols-2 lg:grid-cols-4">
              <div>
                <label className="mb-1 block text-[11px] font-semibold text-slate-600">Select Maruti Car</label>
                <select
                  value={selectedCarId}
                  onChange={(e) => {
                    setSelectedCarId(e.target.value);
                    setVisibleLimit(30);
                  }}
                  className="h-9 w-full rounded-lg border border-slate-300 bg-white px-2.5 text-xs font-medium text-slate-900"
                >
                  <option value="">All Maruti Suzuki Cars ({cars.length})</option>
                  {cars.map((c) => (
                    <option key={c.id} value={c.id}>Maruti {c.name}</option>
                  ))}
                </select>
              </div>

              <div>
                <label className="mb-1 block text-[11px] font-semibold text-slate-600">Select Part Category</label>
                <select
                  value={selectedCatId}
                  onChange={(e) => {
                    setSelectedCatId(e.target.value);
                    setVisibleLimit(30);
                  }}
                  className="h-9 w-full rounded-lg border border-slate-300 bg-white px-2.5 text-xs font-medium text-slate-900"
                >
                  <option value="">All Categories ({categories.length})</option>
                  {categories.map((cat) => (
                    <option key={cat.id} value={cat.id}>{cat.name}</option>
                  ))}
                </select>
              </div>

              <div>
                <label className="mb-1 block text-[11px] font-semibold text-slate-600">Fuel Variant</label>
                <select
                  value={fuelFilter}
                  onChange={(e) => setFuelFilter(e.target.value)}
                  className="h-9 w-full rounded-lg border border-slate-300 bg-white px-2.5 text-xs font-medium text-slate-900"
                >
                  <option value="">All Fuels</option>
                  <option value="Petrol">Petrol</option>
                  <option value="Diesel">Diesel</option>
                  <option value="CNG">CNG</option>
                  <option value="Strong Hybrid">Strong Hybrid</option>
                </select>
              </div>

              <div>
                <label className="mb-1 block text-[11px] font-semibold text-slate-600">Search Part / SKU / OEM</label>
                <input
                  type="search"
                  placeholder="Search part name or OEM..."
                  value={search}
                  onChange={(e) => setSearch(e.target.value)}
                  className="h-9 w-full rounded-lg border border-slate-300 bg-white px-3 text-xs text-slate-900 placeholder:text-slate-400"
                />
              </div>
            </div>

            <div className="flex flex-wrap items-center justify-between gap-2 pt-1">
              <div className="flex flex-wrap gap-1.5">
                {[
                  { id: 'all', label: 'All Stock' },
                  { id: 'available', label: 'Available Now' },
                  { id: 'low', label: 'Low Stock Only' },
                  { id: 'out', label: 'Out of Stock' },
                ].map((st) => (
                  <button
                    key={st.id}
                    type="button"
                    onClick={() => setStockFilter(st.id as typeof stockFilter)}
                    className={`rounded-lg border px-2.5 py-1 text-xs font-semibold transition ${
                      stockFilter === st.id
                        ? 'border-blue-700 bg-blue-700 text-white'
                        : 'border-slate-200 bg-white text-slate-700 hover:border-slate-300'
                    }`}
                  >
                    {st.label}
                  </button>
                ))}
              </div>

              {(selectedCarId || selectedCatId || fuelFilter || stockFilter !== 'all' || search) && (
                <button
                  type="button"
                  onClick={() => {
                    setSelectedCarId('');
                    setSelectedCatId('');
                    setFuelFilter('');
                    setStockFilter('all');
                    setSearch('');
                  }}
                  className="inline-flex items-center gap-1 text-xs font-semibold text-blue-700 hover:underline"
                >
                  <RotateCcw className="h-3 w-3" /> Reset Filters
                </button>
              )}
            </div>
          </div>

          {msg && (
            <div className="flex items-center gap-2 rounded-lg border border-blue-200 bg-blue-50 px-3 py-2 text-xs font-medium text-blue-800">
              <CheckCircle2 className="h-4 w-4 text-blue-700" />
              <span>{msg}</span>
            </div>
          )}

          {/* Inventory Table */}
          <div className="overflow-x-auto rounded-xl border border-slate-200 bg-white">
            <table className="w-full text-left text-xs">
              <thead className="border-b border-slate-200 bg-slate-50 text-slate-600">
                <tr>
                  <th className="p-3">Spare Part &amp; OEM</th>
                  <th className="p-3">Car Fitment</th>
                  <th className="p-3">Category &amp; Price</th>
                  <th className="p-3">Available Stock</th>
                  <th className="p-3 text-right">Quick Adjust</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {filtered.length === 0 ? (
                  <tr>
                    <td colSpan={5} className="p-8 text-center text-slate-500">
                      No spare parts matched this car, category, or stock filter.
                    </td>
                  </tr>
                ) : (
                  filtered.slice(0, visibleLimit).map((p) => {
                    const stock = p.inventory.stock_quantity;
                    const isOut = stock <= 0;
                    const isLow = stock > 0 && stock <= p.inventory.min_stock_level;
                    const carNames = Array.from(new Set(p.compatibility.map((c) => c.car_name).filter(Boolean)));
                    const fuels = Array.from(new Set(p.compatibility.map((c) => c.fuel_type).filter(Boolean)));

                    return (
                      <tr key={p.id} className="hover:bg-slate-50/70">
                        <td className="p-3">
                          <div className="flex items-center gap-2.5">
                            <img
                              src={p.images[0]?.image_url || '/images/parts/oil-filter.jpg'}
                              alt={p.name}
                              className="h-10 w-10 shrink-0 rounded-lg border border-slate-200 bg-white object-contain p-1"
                            />
                            <div className="min-w-0">
                              <div className="max-w-[230px] truncate font-semibold text-slate-900" title={p.name}>
                                {p.name}
                              </div>
                              <div className="mt-0.5 font-mono text-[11px] text-slate-500">
                                {p.internal_sku} {p.oem_number ? `• OEM: ${p.oem_number}` : ''}
                              </div>
                            </div>
                          </div>
                        </td>

                        <td className="p-3">
                          <div className="flex flex-wrap gap-1 max-w-[200px]">
                            {carNames.length === 0 ? (
                              <span className="rounded bg-slate-100 px-1.5 py-0.5 text-[10px] font-medium text-slate-600">
                                Unmapped
                              </span>
                            ) : (
                              <>
                                {carNames.slice(0, 3).map((cn) => (
                                  <span key={cn} className="rounded border border-emerald-200 bg-emerald-50 px-1.5 py-0.5 text-[10px] font-semibold text-emerald-800">
                                    {cn}
                                  </span>
                                ))}
                                {carNames.length > 3 && (
                                  <span className="rounded bg-slate-100 px-1.5 py-0.5 text-[10px] font-semibold text-slate-600">
                                    +{carNames.length - 3} more
                                  </span>
                                )}
                              </>
                            )}
                          </div>
                          {fuels.length > 0 && (
                            <div className="mt-1 text-[10px] text-slate-500">{fuels.join(' / ')}</div>
                          )}
                        </td>

                        <td className="p-3">
                          <div className="font-semibold text-slate-800">{p.category_name || '—'}</div>
                          <div className="text-[11px] text-slate-500">
                            {formatINR(getEffectivePrice(p.selling_price, p.discount_percent))}
                          </div>
                        </td>

                        <td className="p-3">
                          <span
                            className={`inline-flex items-center gap-1 rounded-full px-2.5 py-1 text-xs font-bold ${
                              isOut
                                ? 'bg-red-100 text-red-700'
                                : isLow
                                ? 'bg-amber-100 text-amber-800'
                                : 'bg-emerald-100 text-emerald-800'
                            }`}
                          >
                            {(isOut || isLow) && <AlertTriangle className="h-3 w-3" />}
                            {isOut ? 'Out of Stock (0)' : `${stock} units`}
                          </span>
                          <div className="mt-0.5 text-[10px] text-slate-400">Min alert: {p.inventory.min_stock_level}</div>
                        </td>

                        <td className="p-3 text-right">
                          <div className="inline-flex flex-wrap items-center justify-end gap-1.5">
                            <button
                              type="button"
                              onClick={() => quickAdjust(p.id, -1, 'Quick -1 deduction')}
                              disabled={stock <= 0}
                              className="inline-flex h-7 w-7 items-center justify-center rounded border border-slate-300 bg-white text-slate-700 hover:bg-slate-100 disabled:opacity-40"
                              title="Reduce 1 unit"
                            >
                              <Minus className="h-3 w-3" />
                            </button>
                            <button
                              type="button"
                              onClick={() => quickAdjust(p.id, 1, 'Quick +1 restock')}
                              className="inline-flex h-7 w-7 items-center justify-center rounded border border-slate-300 bg-white text-slate-700 hover:bg-slate-100"
                              title="Add 1 unit"
                            >
                              <Plus className="h-3 w-3" />
                            </button>
                            <button
                              type="button"
                              onClick={() => quickAdjust(p.id, 5, 'Quick +5 restock')}
                              className="h-7 rounded border border-emerald-200 bg-emerald-50 px-2 text-[11px] font-bold text-emerald-800 hover:bg-emerald-100"
                            >
                              +5
                            </button>
                            <input
                              type="number"
                              min={1}
                              value={deltaMap[p.id] || ''}
                              onChange={(e) => setDeltaMap((prev) => ({ ...prev, [p.id]: Number(e.target.value) }))}
                              placeholder="Qty"
                              className="h-7 w-14 rounded border border-slate-300 px-1.5 text-xs"
                            />
                            <button
                              type="button"
                              onClick={() => handleCustomAdjust(p.id, 'stock_in')}
                              className="h-7 rounded bg-blue-700 px-2 text-[11px] font-semibold text-white hover:bg-blue-600"
                            >
                              Add
                            </button>
                          </div>
                        </td>
                      </tr>
                    );
                  })
                )}
              </tbody>
            </table>
          </div>

          {filtered.length > visibleLimit && (
            <div className="text-center">
              <button
                type="button"
                onClick={() => setVisibleLimit((n) => n + 30)}
                className="rounded-lg border border-slate-300 bg-white px-5 py-2 text-xs font-semibold text-slate-700 hover:border-blue-600 hover:text-blue-700"
              >
                Show More Parts ({filtered.length - visibleLimit} remaining)
              </button>
            </div>
          )}
        </>
      ) : (
        /* Stock Ledger */
        <div className="rounded-xl border border-slate-200 bg-white p-4">
          {transactions.length === 0 ? (
            <p className="py-8 text-center text-xs text-slate-500">No inventory movements recorded yet.</p>
          ) : (
            <div className="overflow-x-auto">
              <table className="w-full text-left text-xs">
                <thead className="border-b border-slate-200 text-slate-500">
                  <tr>
                    <th className="py-2 pr-3">Date</th>
                    <th className="py-2 pr-3">SKU</th>
                    <th className="py-2 pr-3">Type</th>
                    <th className="py-2 pr-3">Change</th>
                    <th className="py-2 pr-3">Before → After</th>
                    <th className="py-2">Notes</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-slate-100">
                  {transactions.slice(0, 50).map((tx) => (
                    <tr key={tx.id}>
                      <td className="py-2.5 pr-3 text-slate-500">{new Date(tx.created_at).toLocaleString('en-IN')}</td>
                      <td className="py-2.5 pr-3 font-mono font-semibold">{tx.internal_sku || tx.product_id}</td>
                      <td className="py-2.5 pr-3">{tx.transaction_type}</td>
                      <td className={`py-2.5 pr-3 font-bold ${tx.quantity_change >= 0 ? 'text-emerald-700' : 'text-red-600'}`}>
                        {tx.quantity_change >= 0 ? `+${tx.quantity_change}` : tx.quantity_change}
                      </td>
                      <td className="py-2.5 pr-3">{tx.stock_before} → {tx.stock_after}</td>
                      <td className="py-2.5 text-slate-600">{tx.notes}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}
        </div>
      )}
    </div>
  );
}
