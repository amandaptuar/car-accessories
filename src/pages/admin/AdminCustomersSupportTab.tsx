import React, { useEffect, useState } from 'react';
import { dataService } from '../../services/dataService';
import { formatINR } from '../../lib/pricing';
import { StatusBadge } from '../../components/StatusBadge';
import type { SupportRequest, UserProfile } from '../../types/database';

export function AdminCustomersSupportTab() {
  const [customers, setCustomers] = useState<(UserProfile & { order_count: number; total_spent: number })[]>([]);
  const [support, setSupport] = useState<SupportRequest[]>([]);
  const [search, setSearch] = useState('');
  const [replyMap, setReplyMap] = useState<Record<string, string>>({});

  const load = async () => {
    const [c, s] = await Promise.all([
      dataService.getCustomersAdmin(),
      dataService.getSupportRequests(),
    ]);
    setCustomers(c);
    setSupport(s);
  };

  useEffect(() => {
    load();
  }, []);

  const filtered = customers.filter((c) => {
    const q = search.trim().toLowerCase();
    if (!q) return true;
    return c.full_name.toLowerCase().includes(q) || c.email.toLowerCase().includes(q) || (c.phone || '').includes(q);
  });

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div>
          <h2 className="text-lg font-bold text-slate-900">Customers &amp; Support Tickets</h2>
          <p className="text-xs text-slate-600">View customer lifetime orders and respond to support inquiries.</p>
        </div>
        <input type="search" placeholder="Search customer..." value={search} onChange={(e) => setSearch(e.target.value)} className="h-9 rounded border border-slate-300 px-3 text-xs" />
      </div>

      <div className="overflow-x-auto rounded-xl border border-slate-200 bg-white">
        <table className="w-full text-left text-xs">
          <thead className="border-b border-slate-200 bg-slate-50 text-slate-600">
            <tr>
              <th className="p-3">Name</th>
              <th className="p-3">Email</th>
              <th className="p-3">Phone</th>
              <th className="p-3">Orders</th>
              <th className="p-3">Total Purchases</th>
              <th className="p-3">Status</th>
              <th className="p-3 text-right">Action</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-slate-100">
            {filtered.length === 0 ? (
              <tr><td colSpan={7} className="p-6 text-center text-slate-500">No customers registered yet.</td></tr>
            ) : (
              filtered.map((c) => (
                <tr key={c.id}>
                  <td className="p-3 font-semibold text-slate-900">{c.full_name}</td>
                  <td className="p-3">{c.email}</td>
                  <td className="p-3">{c.phone || '—'}</td>
                  <td className="p-3">{c.order_count}</td>
                  <td className="p-3 font-semibold">{formatINR(c.total_spent)}</td>
                  <td className="p-3"><StatusBadge status={c.is_active ? 'active' : 'archived'} /></td>
                  <td className="p-3 text-right">
                    <button
                      type="button"
                      onClick={async () => {
                        await dataService.toggleCustomerActiveAdmin(c.id, !c.is_active);
                        load();
                      }}
                      className="rounded border border-slate-300 px-2.5 py-1 text-[11px] font-medium hover:bg-slate-50"
                    >
                      {c.is_active ? 'Deactivate' : 'Activate'}
                    </button>
                  </td>
                </tr>
              ))
            )}
          </tbody>
        </table>
      </div>

      {/* Support Requests */}
      <div className="rounded-xl border border-slate-200 bg-white p-5">
        <h3 className="text-sm font-bold text-slate-900">Customer Support Inquiries ({support.length})</h3>
        {support.length === 0 ? (
          <p className="mt-2 text-xs text-slate-500">No support requests submitted.</p>
        ) : (
          <div className="mt-3 space-y-3">
            {support.map((s) => (
              <div key={s.id} className="rounded-lg border border-slate-200 p-3.5 text-xs space-y-2">
                <div className="flex flex-wrap items-center justify-between gap-2">
                  <div>
                    <span className="font-bold text-slate-900">{s.subject}</span> — {s.name} ({s.email})
                  </div>
                  <StatusBadge status={s.status} />
                </div>
                <p className="text-slate-600">{s.message}</p>
                <div className="flex flex-wrap gap-2">
                  <input
                    placeholder="Admin resolution note / reply..."
                    value={replyMap[s.id] ?? s.admin_reply ?? ''}
                    onChange={(e) => setReplyMap((prev) => ({ ...prev, [s.id]: e.target.value }))}
                    className="h-8 flex-1 rounded border border-slate-300 px-2.5 text-xs"
                  />
                  <button
                    type="button"
                    onClick={async () => {
                      await dataService.updateSupportRequestAdmin(s.id, 'resolved', replyMap[s.id] || 'Resolved');
                      load();
                    }}
                    className="h-8 rounded bg-brand-700 px-3 text-xs font-semibold text-white"
                  >
                    Mark Resolved
                  </button>
                </div>
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  );
}
