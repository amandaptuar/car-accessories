import React, { useEffect, useState } from 'react';
import { Download, Save, Upload } from 'lucide-react';
import { dataService } from '../../services/dataService';
import { formatINR } from '../../lib/pricing';
import { useAuth } from '../../context/AuthContext';
import { useStore } from '../../context/StoreContext';
import type { Order, Product, WebsiteSettings } from '../../types/database';

export function AdminReportsSettingsTab({ mode }: { mode: 'reports' | 'settings' }) {
  const { user } = useAuth();
  const { settings, refreshSettings } = useStore();
  const [orders, setOrders] = useState<Order[]>([]);
  const [products, setProducts] = useState<Product[]>([]);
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

  if (mode === 'reports') {
    const now = Date.now();
    const validOrders = orders.filter((o) => o.order_status !== 'Cancelled' && o.order_status !== 'Refunded');
    const sumSince = (ms: number) =>
      validOrders
        .filter((o) => now - new Date(o.created_at).getTime() <= ms)
        .reduce((s, o) => s + Number(o.total_amount), 0);

    const dayMs = 86400000;
    const lowStock = products.filter((p) => p.inventory.stock_quantity <= p.inventory.min_stock_level);

    return (
      <div className="space-y-6">
        <div className="flex flex-wrap items-center justify-between gap-3">
          <div>
            <h2 className="text-lg font-bold text-slate-900">Reports &amp; Analytics</h2>
            <p className="text-xs text-slate-600">Calculated exclusively from real database order and inventory rows.</p>
          </div>
          <div className="flex flex-wrap gap-2">
            <button
              type="button"
              onClick={() =>
                exportCsv('autoparts-orders-report.csv', [
                  ['Order Number', 'Date', 'Customer', 'Status', 'Payment', 'Total INR'],
                  ...orders.map((o) => [o.order_number, o.created_at, o.customer_name, o.order_status, o.payment_status, String(o.total_amount)]),
                ])
              }
              className="inline-flex items-center gap-1.5 rounded border border-slate-300 bg-white px-3 py-1.5 text-xs font-semibold hover:bg-slate-50"
            >
              <Download className="h-3.5 w-3.5" /> Export Orders CSV
            </button>
            <button
              type="button"
              onClick={() =>
                exportCsv('autoparts-inventory-report.csv', [
                  ['SKU', 'Product', 'Stock', 'Min Stock', 'Selling Price'],
                  ...products.map((p) => [p.internal_sku, p.name, String(p.inventory.stock_quantity), String(p.inventory.min_stock_level), String(p.selling_price)]),
                ])
              }
              className="inline-flex items-center gap-1.5 rounded border border-slate-300 bg-white px-3 py-1.5 text-xs font-semibold hover:bg-slate-50"
            >
              <Download className="h-3.5 w-3.5" /> Export Inventory CSV
            </button>
          </div>
        </div>

        <div className="grid grid-cols-2 gap-4 sm:grid-cols-4">
          <div className="rounded-xl border border-slate-200 bg-white p-4">
            <div className="text-xs text-slate-500">Daily Sales (24h)</div>
            <div className="mt-1 text-xl font-bold text-slate-900">{formatINR(sumSince(dayMs))}</div>
          </div>
          <div className="rounded-xl border border-slate-200 bg-white p-4">
            <div className="text-xs text-slate-500">Weekly Sales (7d)</div>
            <div className="mt-1 text-xl font-bold text-slate-900">{formatINR(sumSince(dayMs * 7))}</div>
          </div>
          <div className="rounded-xl border border-slate-200 bg-white p-4">
            <div className="text-xs text-slate-500">Monthly Sales (30d)</div>
            <div className="mt-1 text-xl font-bold text-slate-900">{formatINR(sumSince(dayMs * 30))}</div>
          </div>
          <div className="rounded-xl border border-slate-200 bg-white p-4">
            <div className="text-xs text-slate-500">Yearly Sales (365d)</div>
            <div className="mt-1 text-xl font-bold text-slate-900">{formatINR(sumSince(dayMs * 365))}</div>
          </div>
        </div>

        <div className="rounded-xl border border-slate-200 bg-white p-5">
          <h3 className="text-sm font-bold text-slate-900">Low-Stock Alert Report ({lowStock.length})</h3>
          {lowStock.length === 0 ? (
            <p className="mt-2 text-xs text-slate-500">All SKUs are above minimum stock levels.</p>
          ) : (
            <ul className="mt-2 divide-y divide-slate-100 text-xs">
              {lowStock.map((p) => (
                <li key={p.id} className="flex justify-between py-2">
                  <span>{p.name} ({p.internal_sku})</span>
                  <span className="font-bold text-amber-700">{p.inventory.stock_quantity} left (min {p.inventory.min_stock_level})</span>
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
    <form onSubmit={handleSaveSettings} className="space-y-5 rounded-xl border border-slate-200 bg-white p-5">
      <div className="flex items-center justify-between border-b border-slate-100 pb-3">
        <div>
          <h2 className="text-lg font-bold text-slate-900">Admin &amp; Website Settings</h2>
          <p className="text-xs text-slate-600">Configure brand details, GST, shipping thresholds, payment options, and hero copy.</p>
        </div>
        <button type="submit" disabled={!canEditSensitive} className="inline-flex items-center gap-1.5 rounded bg-brand-700 px-4 py-2 text-xs font-semibold text-white disabled:bg-slate-300">
          <Save className="h-3.5 w-3.5" /> Save Settings
        </button>
      </div>

      {savedMsg && <div className="rounded bg-emerald-50 px-3 py-2 text-xs text-emerald-800">{savedMsg}</div>}

      <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
        <div>
          <label className="mb-1 block text-xs font-medium">Website Name</label>
          <input value={form.site_name} onChange={(e) => setForm({ ...form, site_name: e.target.value })} className="h-9 w-full rounded border border-slate-300 px-3 text-xs" />
        </div>
        <div>
          <label className="mb-1 block text-xs font-medium">Support Phone</label>
          <input value={form.support_phone} onChange={(e) => setForm({ ...form, support_phone: e.target.value })} className="h-9 w-full rounded border border-slate-300 px-3 text-xs" />
        </div>
        <div>
          <label className="mb-1 block text-xs font-medium">Support Email</label>
          <input value={form.support_email} onChange={(e) => setForm({ ...form, support_email: e.target.value })} className="h-9 w-full rounded border border-slate-300 px-3 text-xs" />
        </div>
        <div>
          <label className="mb-1 block text-xs font-medium">GSTIN</label>
          <input value={form.gstin} onChange={(e) => setForm({ ...form, gstin: e.target.value })} className="h-9 w-full rounded border border-slate-300 px-3 text-xs" />
        </div>
        <div className="sm:col-span-2 flex gap-2 items-end">
          <div className="flex-1">
            <label className="mb-1 block text-xs font-medium">Logo URL</label>
            <input value={form.logo_url} onChange={(e) => setForm({ ...form, logo_url: e.target.value })} className="h-9 w-full rounded border border-slate-300 px-3 text-xs" />
          </div>
          <label className="inline-flex h-9 cursor-pointer items-center gap-1 rounded border border-slate-300 bg-slate-50 px-3 text-xs font-medium">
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
          <label className="mb-1 block text-xs font-medium">Default Shipping Charge (₹)</label>
          <input type="number" value={form.default_shipping_charge} onChange={(e) => setForm({ ...form, default_shipping_charge: Number(e.target.value) })} className="h-9 w-full rounded border border-slate-300 px-3 text-xs" />
        </div>
        <div>
          <label className="mb-1 block text-xs font-medium">Free Shipping Threshold (₹)</label>
          <input type="number" value={form.free_shipping_threshold} onChange={(e) => setForm({ ...form, free_shipping_threshold: Number(e.target.value) })} className="h-9 w-full rounded border border-slate-300 px-3 text-xs" />
        </div>
        <div className="flex items-center gap-4 text-xs">
          <label className="flex items-center gap-1.5"><input type="checkbox" checked={form.razorpay_enabled} onChange={(e) => setForm({ ...form, razorpay_enabled: e.target.checked })} /> Razorpay Enabled</label>
          <label className="flex items-center gap-1.5"><input type="checkbox" checked={form.cod_enabled} onChange={(e) => setForm({ ...form, cod_enabled: e.target.checked })} /> COD Enabled</label>
        </div>
        <div>
          <label className="mb-1 block text-xs font-medium">Return Window (Days)</label>
          <input type="number" value={form.return_policy_days} onChange={(e) => setForm({ ...form, return_policy_days: Number(e.target.value) })} className="h-9 w-full rounded border border-slate-300 px-3 text-xs" />
        </div>
        <div className="sm:col-span-2">
          <label className="mb-1 block text-xs font-medium">Homepage Hero Title</label>
          <input value={form.homepage_hero_title} onChange={(e) => setForm({ ...form, homepage_hero_title: e.target.value })} className="h-9 w-full rounded border border-slate-300 px-3 text-xs" />
        </div>
        <div className="sm:col-span-2">
          <label className="mb-1 block text-xs font-medium">Business Address</label>
          <textarea rows={2} value={form.business_address} onChange={(e) => setForm({ ...form, business_address: e.target.value })} className="w-full rounded border border-slate-300 p-2.5 text-xs" />
        </div>
        <div className="sm:col-span-2">
          <label className="mb-1 block text-xs font-medium">Footer Disclaimer Note</label>
          <textarea rows={2} value={form.footer_note} onChange={(e) => setForm({ ...form, footer_note: e.target.value })} className="w-full rounded border border-slate-300 p-2.5 text-xs" />
        </div>
      </div>
    </form>
  );
}
