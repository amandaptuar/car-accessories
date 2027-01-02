import React, { useEffect, useMemo, useState } from 'react';
import { Download, PackageCheck, Save, TrendingUp, Upload } from 'lucide-react';
import { dataService } from '../../services/dataService';
import { formatINR } from '../../lib/pricing';
import { computeSalesSummary } from '../../lib/salesAnalytics';
import { useAuth } from '../../context/AuthContext';
import { useStore } from '../../context/StoreContext';
import { StatusBadge } from '../../components/StatusBadge';
import type { Order, Product, WebsiteSettings } from '../../types/database';

export function AdminReportsSettingsTab({ mode }: { mode: 'reports' | 'settings' }) {
  const { user } = useAuth();
  const { settings, refreshSettings } = useStore();
  const [orders, setOrders] = useState<Order[]>([]);
  const [products, setProducts] = useState<Product[]>([]);
  const [salesSearch, setSalesSearch] = useState('');
  const [periodFilter, setPeriodFilter] = useState<'all' | 'today' | '7d' | '30d'>('all');
  const [form, setForm] = useState<WebsiteSettings>(settings);
  const [savedMsg, setSavedMsg] = useState<string | null>(null);

  useEffect(() => {
    setForm(settings);
    if (mode === 'reports') {
      Promise.all([
        dataService.getAllOrdersAdmin(),
        dataService.getProducts({ includeAllStatuses: true }),
      ]).then(([o, p]) => {
        setOrders(o);
        setProducts(p);
      });
    }
  }, [mode, settings]);

  const exportCsv = (filename: string, rows: string[][]) => {
    const csv = rows.map((r) => r.map((cell) => `"${String(cell).replace(/"/g, '""')}"`).join(',')).join('\n');
    const blob = new Blob([csv], { type: 'text/csv;charset=utf-8;' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = filename;
    a.click();
    URL.revokeObjectURL(url);
  };

  const filteredPeriodOrders = useMemo(() => {
    const now = Date.now();
    const dayMs = 86_400_000;
    const startOfToday = new Date(now);
    startOfToday.setHours(0, 0, 0, 0);

    return orders.filter((o) => {
      const ms = new Date(o.created_at).getTime();
      if (periodFilter === 'today') return ms >= startOfToday.getTime();
      if (periodFilter === '7d') return now - ms <= 7 * dayMs;
      if (periodFilter === '30d') return now - ms <= 30 * dayMs;
      return true;
    });
  }, [orders, periodFilter]);

  const allSales = useMemo(() => computeSalesSummary(orders, products), [orders, products]);
  const periodSales = useMemo(
    () => computeSalesSummary(filteredPeriodOrders, products),
    [filteredPeriodOrders, products]
  );

  const searchedSoldParts = useMemo(() => {
    const q = salesSearch.trim().toLowerCase();
    if (!q) return periodSales.soldParts;
    return periodSales.soldParts.filter(
      (s) =>
        s.productName.toLowerCase().includes(q) ||
        s.partNumber.toLowerCase().includes(q) ||
        s.sku.toLowerCase().includes(q) ||
        s.categoryName.toLowerCase().includes(q)
    );
  }, [periodSales.soldParts, salesSearch]);

  if (mode === 'reports') {
    const lowStock = products.filter((p) => p.inventory.stock_quantity <= p.inventory.min_stock_level);

    return (
      <div className="space-y-6">
        <div className="flex flex-wrap items-center justify-between gap-3 border-b border-slate-100 pb-4">
          <div>
            <h2 className="text-lg font-bold text-slate-900">Sales &amp; What Sold Report</h2>
            <p className="text-xs text-slate-600">
              Track total revenue, daily/monthly sales, exact spare parts sold, and export CSV reports.
            </p>
          </div>
          <div className="flex flex-wrap gap-2">
            <button
              type="button"
              onClick={() =>
                exportCsv('autoparts-sold-items.csv', [
                  ['Part Number', 'SKU', 'Part Name', 'Category', 'Units Sold', 'Orders', 'Revenue INR', 'Last Sold'],
                  ...allSales.soldParts.map((s) => [
                    s.partNumber,
                    s.sku,
                    s.productName,
                    s.categoryName,
                    String(s.unitsSold),
                    String(s.ordersCount),
                    String(s.revenue),
                    s.lastSoldAt,
                  ]),
                ])
              }
              className="inline-flex items-center gap-1.5 rounded-lg border border-slate-300 bg-white px-3 py-1.5 text-xs font-semibold text-slate-700 hover:bg-slate-50"
            >
              <Download className="h-3.5 w-3.5" /> Export Sold Parts CSV
            </button>
            <button
              type="button"
              onClick={() =>
                exportCsv('autoparts-orders-report.csv', [
                  ['Order Number', 'Date', 'Customer', 'Phone', 'Status', 'Payment', 'Total INR'],
                  ...orders.map((o) => [
                    o.order_number,
                    o.created_at,
                    o.customer_name,
                    o.customer_phone,
                    o.order_status,
                    o.payment_status,
                    String(o.total_amount),
                  ]),
                ])
              }
              className="inline-flex items-center gap-1.5 rounded-lg border border-slate-300 bg-white px-3 py-1.5 text-xs font-semibold text-slate-700 hover:bg-slate-50"
            >
              <Download className="h-3.5 w-3.5" /> Export Orders CSV
            </button>
            <button
              type="button"
              onClick={() =>
                exportCsv('autoparts-inventory-report.csv', [
                  ['SKU', 'Part Number', 'Product', 'Stock', 'Min Stock', 'Selling Price'],
                  ...products.map((p) => [
                    p.internal_sku,
                    p.oem_number || '',
                    p.name,
                    String(p.inventory.stock_quantity),
                    String(p.inventory.min_stock_level),
                    String(p.selling_price),
                  ]),
                ])
              }
              className="inline-flex items-center gap-1.5 rounded-lg border border-slate-300 bg-white px-3 py-1.5 text-xs font-semibold text-slate-700 hover:bg-slate-50"
            >
              <Download className="h-3.5 w-3.5" /> Export Inventory CSV
            </button>
          </div>
        </div>

        {/* Sales KPI Strip */}
        <div className="grid grid-cols-2 gap-3 sm:grid-cols-3 lg:grid-cols-6">
          <div className="rounded-xl border border-slate-200 bg-slate-50 p-4">
            <div className="text-[11px] font-semibold uppercase text-slate-500">Today&apos;s Sales</div>
            <div className="mt-1 text-lg font-bold text-slate-900">{formatINR(allSales.todayRevenue)}</div>
            <div className="text-[11px] text-slate-500">{allSales.todayOrdersCount} orders today</div>
          </div>
          <div className="rounded-xl border border-slate-200 bg-slate-50 p-4">
            <div className="text-[11px] font-semibold uppercase text-slate-500">Last 7 Days</div>
            <div className="mt-1 text-lg font-bold text-slate-900">{formatINR(allSales.weekRevenue)}</div>
          </div>
          <div className="rounded-xl border border-slate-200 bg-slate-50 p-4">
            <div className="text-[11px] font-semibold uppercase text-slate-500">Last 30 Days</div>
            <div className="mt-1 text-lg font-bold text-slate-900">{formatINR(allSales.monthRevenue)}</div>
          </div>
          <div className="rounded-xl border border-blue-200 bg-blue-50/70 p-4">
            <div className="text-[11px] font-semibold uppercase text-blue-700">Total Sales</div>
            <div className="mt-1 text-lg font-bold text-blue-900">{formatINR(allSales.totalRevenue)}</div>
          </div>
          <div className="rounded-xl border border-slate-200 bg-slate-50 p-4">
            <div className="text-[11px] font-semibold uppercase text-slate-500">Units Sold</div>
            <div className="mt-1 text-lg font-bold text-slate-900">{allSales.totalUnitsSold}</div>
          </div>
          <div className="rounded-xl border border-slate-200 bg-slate-50 p-4">
            <div className="text-[11px] font-semibold uppercase text-slate-500">Avg Order Value</div>
            <div className="mt-1 text-lg font-bold text-slate-900">{formatINR(allSales.avgOrderValue)}</div>
          </div>
        </div>

        {/* Filter Bar */}
        <div className="flex flex-wrap items-center justify-between gap-3">
          <div className="flex flex-wrap gap-1.5">
            {(
              [
                { id: 'all', label: 'All Time' },
                { id: 'today', label: 'Today' },
                { id: '7d', label: 'Last 7 Days' },
                { id: '30d', label: 'Last 30 Days' },
              ] as const
            ).map((opt) => (
              <button
                key={opt.id}
                type="button"
                onClick={() => setPeriodFilter(opt.id)}
                className={`rounded-lg border px-3 py-1.5 text-xs font-semibold transition ${
                  periodFilter === opt.id
                    ? 'border-blue-700 bg-blue-700 text-white'
                    : 'border-slate-200 bg-white text-slate-700 hover:border-slate-300'
                }`}
              >
                {opt.label}
              </button>
            ))}
          </div>
          <input
            type="search"
            value={salesSearch}
            onChange={(e) => setSalesSearch(e.target.value)}
            placeholder="Search sold part name, part no, category..."
            className="h-9 w-full rounded-lg border border-slate-300 bg-white px-3 text-xs sm:w-72"
          />
        </div>

        {/* What Sold — Itemized Product Breakdown */}
        <div className="rounded-xl border border-slate-200 bg-white p-5">
          <div className="flex items-center justify-between gap-2">
            <div className="flex items-center gap-2">
              <TrendingUp className="h-4 w-4 text-blue-700" />
              <h3 className="text-sm font-bold text-slate-900">
                What Sold — Product-Wise Sales ({searchedSoldParts.length} parts)
              </h3>
            </div>
            <div className="text-xs font-semibold text-slate-600">
              Period Revenue: {formatINR(periodSales.totalRevenue)} ({periodSales.totalUnitsSold} units)
            </div>
          </div>

          {searchedSoldParts.length === 0 ? (
            <div className="mt-4 rounded-lg border border-slate-100 bg-slate-50 p-6 text-center text-xs text-slate-500">
              No parts sold in this period yet. Once customers place orders at Checkout, every sold spare part and quantity will appear here.
            </div>
          ) : (
            <div className="mt-4 overflow-x-auto">
              <table className="w-full text-left text-xs">
                <thead className="border-b border-slate-200 bg-slate-50 text-slate-600">
                  <tr>
                    <th className="p-2.5">Spare Part</th>
                    <th className="p-2.5">Part No.</th>
                    <th className="p-2.5">Category</th>
                    <th className="p-2.5">Qty Sold</th>
                    <th className="p-2.5">Orders</th>
                    <th className="p-2.5">Revenue Earned</th>
                    <th className="p-2.5">Last Sold</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-slate-100">
                  {searchedSoldParts.map((item) => (
                    <tr key={item.key} className="hover:bg-slate-50">
                      <td className="p-2.5">
                        <div className="flex items-center gap-2.5">
                          <img
                            src={item.imageUrl || '/images/parts/oil-filter.jpg'}
                            alt={item.productName}
                            className="h-9 w-9 shrink-0 rounded border border-slate-200 bg-white object-contain p-0.5"
                          />
                          <span className="font-semibold text-slate-900">{item.productName}</span>
                        </div>
                      </td>
                      <td className="p-2.5 font-mono text-slate-700">{item.partNumber}</td>
                      <td className="p-2.5 text-slate-600">{item.categoryName}</td>
                      <td className="p-2.5 font-bold text-slate-900">{item.unitsSold}</td>
                      <td className="p-2.5 text-slate-600">{item.ordersCount}</td>
                      <td className="p-2.5 font-bold text-emerald-700">{formatINR(item.revenue)}</td>
                      <td className="p-2.5 text-slate-500">
                        {new Date(item.lastSoldAt).toLocaleDateString('en-IN')}
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}
        </div>

        {/* Order-Wise Ledger */}
        <div className="rounded-xl border border-slate-200 bg-white p-5">
          <div className="flex items-center gap-2">
            <PackageCheck className="h-4 w-4 text-blue-700" />
            <h3 className="text-sm font-bold text-slate-900">
              Order Sales Ledger ({filteredPeriodOrders.length})
            </h3>
          </div>
          {filteredPeriodOrders.length === 0 ? (
            <p className="mt-3 rounded-lg bg-slate-50 p-4 text-xs text-slate-500">No orders in this time range.</p>
          ) : (
            <div className="mt-3 overflow-x-auto">
              <table className="w-full text-left text-xs">
                <thead className="border-b border-slate-200 bg-slate-50 text-slate-600">
                  <tr>
                    <th className="p-2.5">Order ID</th>
                    <th className="p-2.5">Date</th>
                    <th className="p-2.5">Customer</th>
                    <th className="p-2.5">Items Purchased</th>
                    <th className="p-2.5">Amount</th>
                    <th className="p-2.5">Status</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-slate-100">
                  {filteredPeriodOrders.slice(0, 30).map((o) => (
                    <tr key={o.id} className="hover:bg-slate-50">
                      <td className="p-2.5 font-mono font-semibold text-slate-900">{o.order_number}</td>
                      <td className="p-2.5 text-slate-500">{new Date(o.created_at).toLocaleDateString('en-IN')}</td>
                      <td className="p-2.5">
                        <div className="font-medium text-slate-900">{o.customer_name}</div>
                        <div className="text-[11px] text-slate-500">{o.customer_phone}</div>
                      </td>
                      <td className="p-2.5 text-slate-700">
                        {(o.items || []).map((it) => `${it.product_name} (${it.oem_number || it.internal_sku}) ×${it.quantity}`).join(', ')}
                      </td>
                      <td className="p-2.5 font-bold text-slate-900">{formatINR(o.total_amount)}</td>
                      <td className="p-2.5"><StatusBadge status={o.order_status} /></td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}
        </div>

        {/* Low Stock Alert Report */}
        <div className="rounded-xl border border-slate-200 bg-white p-5">
          <h3 className="text-sm font-bold text-slate-900">Low-Stock Alert Report ({lowStock.length})</h3>
          {lowStock.length === 0 ? (
            <p className="mt-2 text-xs text-slate-500">All SKUs are above minimum stock levels.</p>
          ) : (
            <ul className="mt-2 divide-y divide-slate-100 text-xs">
              {lowStock.slice(0, 20).map((p) => (
                <li key={p.id} className="flex justify-between py-2">
                  <span>{p.name} ({p.oem_number || p.internal_sku})</span>
                  <span className="font-bold text-amber-700">
                    {p.inventory.stock_quantity} left (min {p.inventory.min_stock_level})
                  </span>
                </li>
              ))}
            </ul>
          )}
        </div>
      </div>
    );
  }

  const canEditSensitive = user?.role_name === 'super_admin' || user?.role_name === 'admin';

  const handleSaveSettings = async (e: React.FormEvent) => {
    e.preventDefault();
    await dataService.updateWebsiteSettings(form);
    await refreshSettings();
    setSavedMsg('Website settings updated.');
  };

  return (
    <form onSubmit={handleSaveSettings} className="space-y-5">
      <div className="flex flex-wrap items-center justify-between gap-3 border-b border-slate-100 pb-4">
        <div>
          <h2 className="text-lg font-bold text-slate-900">Store Settings</h2>
          <p className="text-xs text-slate-600">Configure store contact, WhatsApp support phone, shipping charges, and GST settings.</p>
        </div>
        <button
          type="submit"
          disabled={!canEditSensitive}
          className="inline-flex items-center gap-1.5 rounded-lg bg-blue-700 px-4 py-2 text-xs font-semibold text-white hover:bg-blue-800 disabled:bg-slate-300"
        >
          <Save className="h-3.5 w-3.5" /> Save Settings
        </button>
      </div>

      {savedMsg && <div className="rounded-lg border border-emerald-200 bg-emerald-50 px-3 py-2 text-xs font-medium text-emerald-800">{savedMsg}</div>}

      <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
        <div>
          <label className="mb-1 block text-xs font-medium text-slate-700">Website Name</label>
          <input value={form.site_name} onChange={(e) => setForm({ ...form, site_name: e.target.value })} className="h-9 w-full rounded-lg border border-slate-300 px-3 text-xs" />
        </div>
        <div>
          <label className="mb-1 block text-xs font-medium text-slate-700">Support / WhatsApp Phone</label>
          <input value={form.support_phone} onChange={(e) => setForm({ ...form, support_phone: e.target.value })} className="h-9 w-full rounded-lg border border-slate-300 px-3 text-xs" />
        </div>
        <div>
          <label className="mb-1 block text-xs font-medium text-slate-700">Support Email</label>
          <input value={form.support_email} onChange={(e) => setForm({ ...form, support_email: e.target.value })} className="h-9 w-full rounded-lg border border-slate-300 px-3 text-xs" />
        </div>
        <div>
          <label className="mb-1 block text-xs font-medium text-slate-700">GSTIN</label>
          <input value={form.gstin} onChange={(e) => setForm({ ...form, gstin: e.target.value })} className="h-9 w-full rounded-lg border border-slate-300 px-3 text-xs" />
        </div>
        <div className="sm:col-span-2 flex gap-2 items-end">
          <div className="flex-1">
            <label className="mb-1 block text-xs font-medium text-slate-700">Logo URL</label>
            <input value={form.logo_url} onChange={(e) => setForm({ ...form, logo_url: e.target.value })} className="h-9 w-full rounded-lg border border-slate-300 px-3 text-xs" />
          </div>
          <label className="inline-flex h-9 cursor-pointer items-center gap-1 rounded-lg border border-slate-300 bg-slate-50 px-3 text-xs font-medium text-slate-700 hover:bg-slate-100">
            <Upload className="h-3.5 w-3.5" /> Upload Logo
            <input
              type="file"
              accept="image/jpeg,image/png,image/webp"
              onChange={async (e) => {
                const f = e.target.files?.[0];
                if (f) setForm({ ...form, logo_url: await dataService.uploadMediaImage(f, 'settings') });
              }}
              className="hidden"
            />
          </label>
        </div>
        <div>
          <label className="mb-1 block text-xs font-medium text-slate-700">Default Shipping Charge (₹)</label>
          <input type="number" value={form.default_shipping_charge} onChange={(e) => setForm({ ...form, default_shipping_charge: Number(e.target.value) })} className="h-9 w-full rounded-lg border border-slate-300 px-3 text-xs" />
        </div>
        <div>
          <label className="mb-1 block text-xs font-medium text-slate-700">Free Shipping Threshold (₹)</label>
          <input type="number" value={form.free_shipping_threshold} onChange={(e) => setForm({ ...form, free_shipping_threshold: Number(e.target.value) })} className="h-9 w-full rounded-lg border border-slate-300 px-3 text-xs" />
        </div>
        <div className="flex items-center gap-4 text-xs">
          <label className="flex items-center gap-1.5"><input type="checkbox" checked={form.cod_enabled} onChange={(e) => setForm({ ...form, cod_enabled: e.target.checked })} /> COD Enabled</label>
          <label className="flex items-center gap-1.5"><input type="checkbox" checked={form.razorpay_enabled} onChange={(e) => setForm({ ...form, razorpay_enabled: e.target.checked })} /> Razorpay Enabled</label>
        </div>
        <div>
          <label className="mb-1 block text-xs font-medium text-slate-700">Return Window (Days)</label>
          <input type="number" value={form.return_policy_days} onChange={(e) => setForm({ ...form, return_policy_days: Number(e.target.value) })} className="h-9 w-full rounded-lg border border-slate-300 px-3 text-xs" />
        </div>
        <div className="sm:col-span-2">
          <label className="mb-1 block text-xs font-medium text-slate-700">Homepage Hero Title</label>
          <input value={form.homepage_hero_title} onChange={(e) => setForm({ ...form, homepage_hero_title: e.target.value })} className="h-9 w-full rounded-lg border border-slate-300 px-3 text-xs" />
        </div>
        <div className="sm:col-span-2">
          <label className="mb-1 block text-xs font-medium text-slate-700">Business Address</label>
          <textarea rows={2} value={form.business_address} onChange={(e) => setForm({ ...form, business_address: e.target.value })} className="w-full rounded-lg border border-slate-300 p-2.5 text-xs" />
        </div>
        <div className="sm:col-span-2">
          <label className="mb-1 block text-xs font-medium text-slate-700">Footer Note</label>
          <textarea rows={2} value={form.footer_note} onChange={(e) => setForm({ ...form, footer_note: e.target.value })} className="w-full rounded-lg border border-slate-300 p-2.5 text-xs" />
        </div>
      </div>
    </form>
  );
}
