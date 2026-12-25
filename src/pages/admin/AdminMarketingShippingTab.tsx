import React, { useEffect, useState } from 'react';
import { Plus, Trash2 } from 'lucide-react';
import { dataService } from '../../services/dataService';
import type { Coupon, ShippingRule } from '../../types/database';

export function AdminMarketingShippingTab() {
  const [coupons, setCoupons] = useState<Coupon[]>([]);
  const [rules, setRules] = useState<ShippingRule[]>([]);
  const [cpnForm, setCpnForm] = useState({
    code: '',
    description: '',
    discount_type: 'percentage' as 'percentage' | 'fixed',
    discount_value: 10,
    min_order_value: 999,
    max_discount: 500,
    usage_limit: 500,
    per_customer_limit: 1,
    expires_at: '',
  });
  const [ruleForm, setRuleForm] = useState({
    pin_prefix: '',
    region_name: '',
    base_charge: 99,
    free_shipping_threshold: 1999,
    estimated_days_min: 3,
    estimated_days_max: 6,
    cod_available: true,
    is_serviceable: true,
    courier_partner: 'Delhivery Surface',
  });

  const load = async () => {
    const [c, r] = await Promise.all([dataService.getCoupons(), dataService.getShippingRules()]);
    setCoupons(c);
    setRules(r);
  };

  useEffect(() => {
    load();
  }, []);

  const handleAddCoupon = async (e: React.FormEvent) => {
    e.preventDefault();
    await dataService.upsertCoupon({
      ...cpnForm,
      expires_at: cpnForm.expires_at ? new Date(cpnForm.expires_at).toISOString() : null,
      is_active: true,
    });
    setCpnForm({ code: '', description: '', discount_type: 'percentage', discount_value: 10, min_order_value: 999, max_discount: 500, usage_limit: 500, per_customer_limit: 1, expires_at: '' });
    load();
  };

  const handleAddRule = async (e: React.FormEvent) => {
    e.preventDefault();
    await dataService.upsertShippingRule(ruleForm);
    setRuleForm({ pin_prefix: '', region_name: '', base_charge: 99, free_shipping_threshold: 1999, estimated_days_min: 3, estimated_days_max: 6, cod_available: true, is_serviceable: true, courier_partner: 'Delhivery Surface' });
    load();
  };

  return (
    <div className="space-y-8">
      {/* Coupons */}
      <section className="space-y-4">
        <h2 className="text-lg font-bold text-slate-900">Coupon Management</h2>
        <form onSubmit={handleAddCoupon} className="grid grid-cols-1 gap-3 rounded-xl border border-slate-200 bg-white p-4 sm:grid-cols-4">
          <input required placeholder="Code (e.g. SWIFT15)" value={cpnForm.code} onChange={(e) => setCpnForm({ ...cpnForm, code: e.target.value.toUpperCase() })} className="h-9 rounded border border-slate-300 px-3 text-xs uppercase" />
          <select value={cpnForm.discount_type} onChange={(e) => setCpnForm({ ...cpnForm, discount_type: e.target.value as 'percentage' | 'fixed' })} className="h-9 rounded border border-slate-300 px-2.5 text-xs">
            <option value="percentage">Percentage (%)</option>
            <option value="fixed">Fixed Amount (₹)</option>
          </select>
          <input type="number" required placeholder="Discount Value" value={cpnForm.discount_value} onChange={(e) => setCpnForm({ ...cpnForm, discount_value: Number(e.target.value) })} className="h-9 rounded border border-slate-300 px-3 text-xs" />
          <input type="number" placeholder="Min Order ₹" value={cpnForm.min_order_value} onChange={(e) => setCpnForm({ ...cpnForm, min_order_value: Number(e.target.value) })} className="h-9 rounded border border-slate-300 px-3 text-xs" />
          <input type="number" placeholder="Max Discount ₹" value={cpnForm.max_discount} onChange={(e) => setCpnForm({ ...cpnForm, max_discount: Number(e.target.value) })} className="h-9 rounded border border-slate-300 px-3 text-xs" />
          <input type="number" placeholder="Usage Limit" value={cpnForm.usage_limit} onChange={(e) => setCpnForm({ ...cpnForm, usage_limit: Number(e.target.value) })} className="h-9 rounded border border-slate-300 px-3 text-xs" />
          <input type="date" value={cpnForm.expires_at} onChange={(e) => setCpnForm({ ...cpnForm, expires_at: e.target.value })} className="h-9 rounded border border-slate-300 px-3 text-xs" />
          <button type="submit" className="inline-flex h-9 items-center justify-center gap-1 rounded bg-brand-700 text-xs font-semibold text-white">
            <Plus className="h-3.5 w-3.5" /> Create Coupon
          </button>
        </form>

        <div className="overflow-x-auto rounded-xl border border-slate-200 bg-white">
          <table className="w-full text-left text-xs">
            <thead className="border-b border-slate-200 bg-slate-50 text-slate-600">
              <tr>
                <th className="p-3">Code</th>
                <th className="p-3">Discount</th>
                <th className="p-3">Min Order</th>
                <th className="p-3">Used</th>
                <th className="p-3">Status</th>
                <th className="p-3 text-right">Action</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-100">
              {coupons.map((c) => (
                <tr key={c.id}>
                  <td className="p-3 font-mono font-bold text-slate-900">{c.code}</td>
                  <td className="p-3">{c.discount_type === 'percentage' ? `${c.discount_value}%` : `₹${c.discount_value}`}</td>
                  <td className="p-3">₹{c.min_order_value}</td>
                  <td className="p-3">{c.used_count} / {c.usage_limit ?? '∞'}</td>
                  <td className="p-3">
                    <button
                      type="button"
                      onClick={async () => {
                        await dataService.upsertCoupon({ ...c, is_active: !c.is_active });
                        load();
                      }}
                      className={`rounded-full px-2 py-0.5 text-[11px] font-medium ${c.is_active ? 'bg-emerald-50 text-emerald-700' : 'bg-slate-100 text-slate-600'}`}
                    >
                      {c.is_active ? 'Active' : 'Disabled'}
                    </button>
                  </td>
                  <td className="p-3 text-right">
                    <button type="button" onClick={async () => { await dataService.deleteCoupon(c.id); load(); }} className="text-red-600">
                      <Trash2 className="h-3.5 w-3.5 inline" />
                    </button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </section>

      {/* Shipping Rules */}
      <section className="space-y-4">
        <h2 className="text-lg font-bold text-slate-900">Shipping Zones &amp; PIN Serviceability</h2>
        <form onSubmit={handleAddRule} className="grid grid-cols-1 gap-3 rounded-xl border border-slate-200 bg-white p-4 sm:grid-cols-5">
          <input required placeholder="PIN Prefix (e.g. 110)" value={ruleForm.pin_prefix} onChange={(e) => setRuleForm({ ...ruleForm, pin_prefix: e.target.value })} className="h-9 rounded border border-slate-300 px-3 text-xs" />
          <input required placeholder="Region Name" value={ruleForm.region_name} onChange={(e) => setRuleForm({ ...ruleForm, region_name: e.target.value })} className="h-9 rounded border border-slate-300 px-3 text-xs" />
          <input type="number" required placeholder="Charge ₹" value={ruleForm.base_charge} onChange={(e) => setRuleForm({ ...ruleForm, base_charge: Number(e.target.value) })} className="h-9 rounded border border-slate-300 px-3 text-xs" />
          <input type="number" required placeholder="Free Above ₹" value={ruleForm.free_shipping_threshold} onChange={(e) => setRuleForm({ ...ruleForm, free_shipping_threshold: Number(e.target.value) })} className="h-9 rounded border border-slate-300 px-3 text-xs" />
          <button type="submit" className="h-9 rounded bg-slate-900 text-xs font-semibold text-white">Add Zone Rule</button>
        </form>

        <div className="overflow-x-auto rounded-xl border border-slate-200 bg-white">
          <table className="w-full text-left text-xs">
            <thead className="border-b border-slate-200 bg-slate-50 text-slate-600">
              <tr>
                <th className="p-3">PIN Prefix</th>
                <th className="p-3">Region</th>
                <th className="p-3">Charge</th>
                <th className="p-3">Free Threshold</th>
                <th className="p-3">Est. Days</th>
                <th className="p-3">Courier</th>
                <th className="p-3">COD / Serviceable</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-100">
              {rules.map((r) => (
                <tr key={r.id}>
                  <td className="p-3 font-mono font-bold">{r.pin_prefix}</td>
                  <td className="p-3">{r.region_name}</td>
                  <td className="p-3">₹{r.base_charge}</td>
                  <td className="p-3">₹{r.free_shipping_threshold}</td>
                  <td className="p-3">{r.estimated_days_min}–{r.estimated_days_max} days</td>
                  <td className="p-3">{r.courier_partner}</td>
                  <td className="p-3">{r.cod_available ? 'COD Yes' : 'Prepaid Only'} • {r.is_serviceable ? 'Active' : 'Blocked'}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </section>
    </div>
  );
}
