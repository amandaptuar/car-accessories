import React, { useEffect, useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { Search } from 'lucide-react';
import { dataService } from '../../services/dataService';
import { formatINR } from '../../lib/pricing';
import { useAuth } from '../../context/AuthContext';
import { SeoHead } from '../../components/SeoHead';
import { StatusBadge } from '../../components/StatusBadge';
import type { Order } from '../../types/database';

export function MyOrdersPage() {
  const navigate = useNavigate();
  const { user } = useAuth();
  const [orders, setOrders] = useState<Order[]>([]);
  const [trackNumber, setTrackNumber] = useState('');
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    if (!user) {
      setLoading(false);
      return;
    }
    dataService
      .getUserOrders(user.id)
      .then(setOrders)
      .finally(() => setLoading(false));
  }, [user]);

  const handleTrackLookup = (e: React.FormEvent) => {
    e.preventDefault();
    if (!trackNumber.trim()) return;
    navigate(`/account/orders/${encodeURIComponent(trackNumber.trim())}`);
  };

  return (
    <div className="mx-auto max-w-5xl px-4 py-8 sm:px-6">
      <SeoHead title="My Orders & Tracking — AutoParts Hub" description="Track your AutoParts Hub spare part orders." canonicalPath="/account/orders" noIndex />

      <div className="flex flex-col gap-4 border-b border-slate-200 pb-5 sm:flex-row sm:items-end sm:justify-between">
        <div>
          <h1 className="text-2xl font-bold text-slate-900">My Orders &amp; Tracking</h1>
          <p className="mt-1 text-sm text-slate-500">Track delivery milestones, courier details, and returns.</p>
        </div>

        <form onSubmit={handleTrackLookup} className="flex gap-2">
          <input
            type="text"
            value={trackNumber}
            onChange={(e) => setTrackNumber(e.target.value)}
            placeholder="Enter Order ID (e.g. APH-...)"
            className="h-10 rounded-lg border border-slate-300 bg-white px-3 text-sm text-slate-900 placeholder:text-slate-400 focus:border-blue-600 focus:outline-none"
          />
          <button type="submit" className="inline-flex h-10 items-center gap-1.5 rounded-lg bg-blue-700 px-4 text-xs font-semibold text-white hover:bg-blue-600">
            <Search className="h-3.5 w-3.5" /> Track
          </button>
        </form>
      </div>

      {!user ? (
        <div className="mt-6 rounded-xl border border-slate-200 bg-white p-8 text-center text-sm text-slate-600 shadow-sm">
          <p>Sign in to view your full order history, or enter your Order ID above to track a specific order.</p>
          <Link to="/login" className="mt-4 inline-block rounded-lg bg-blue-700 px-4 py-2 text-xs font-semibold text-white hover:bg-blue-600">
            Customer Login
          </Link>
        </div>
      ) : loading ? (
        <div className="mt-6 h-48 animate-pulse rounded-xl bg-slate-200" />
      ) : orders.length === 0 ? (
        <div className="mt-6 rounded-xl border border-slate-200 bg-white p-8 text-center text-sm text-slate-500 shadow-sm">
          You have not placed any orders yet.
        </div>
      ) : (
        <div className="mt-6 space-y-4">
          {orders.map((ord) => (
            <div key={ord.id} className="rounded-xl border border-slate-200 bg-white p-5 shadow-sm">
              <div className="flex flex-wrap items-center justify-between gap-3 border-b border-slate-100 pb-3">
                <div>
                  <span className="font-mono text-sm font-bold text-slate-900">{ord.order_number}</span>
                  <span className="ml-3 text-xs text-slate-500">
                    {new Date(ord.created_at).toLocaleDateString('en-IN', { dateStyle: 'medium' })}
                  </span>
                </div>
                <div className="flex items-center gap-2">
                  <StatusBadge status={ord.order_status} />
                  <Link
                    to={`/account/orders/${ord.order_number}`}
                    className="rounded-lg border border-blue-200 bg-blue-50 px-3 py-1 text-xs font-semibold text-blue-700 hover:bg-blue-700 hover:text-white"
                  >
                    View &amp; Track
                  </Link>
                </div>
              </div>
              <div className="mt-3 flex flex-wrap items-center justify-between gap-2 text-xs text-slate-500">
                <span>{(ord.items || []).length} item(s) • {ord.payment_method.toUpperCase()}</span>
                <span className="text-sm font-bold text-slate-900">{formatINR(ord.total_amount)}</span>
              </div>
            </div>
          ))}
        </div>
      )}
    </div>
  );
}
