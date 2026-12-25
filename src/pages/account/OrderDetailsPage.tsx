import React, { useEffect, useState } from 'react';
import { Link, useParams } from 'react-router-dom';
import { CheckCircle2, MessageCircle, Truck } from 'lucide-react';
import { dataService } from '../../services/dataService';
import { formatINR } from '../../lib/pricing';
import { buildOrderWhatsAppUrl } from '../../lib/whatsapp';
import { useAuth } from '../../context/AuthContext';
import { useStore } from '../../context/StoreContext';
import { SeoHead } from '../../components/SeoHead';
import { StatusBadge } from '../../components/StatusBadge';
import type { Order } from '../../types/database';

const TRACKING_STEPS = [
  'Order Placed',
  'Payment Confirmed',
  'Processing',
  'Packed',
  'Shipped',
  'Out for Delivery',
  'Delivered',
];

export function OrderDetailsPage() {
  const { orderNumber } = useParams<{ orderNumber: string }>();
  const { user } = useAuth();
  const { settings } = useStore();
  const [order, setOrder] = useState<Order | null>(null);
  const [loading, setLoading] = useState(true);
  const [returnReason, setReturnReason] = useState('');
  const [returnMsg, setReturnMsg] = useState<string | null>(null);

  const loadOrder = () => {
    if (!orderNumber) return;
    dataService
      .getOrderByNumber(orderNumber)
      .then(setOrder)
      .finally(() => setLoading(false));
  };

  useEffect(() => {
    loadOrder();
  }, [orderNumber]);

  const handleReturnRequest = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!order || !user) return;
    try {
      await dataService.requestReturn(order.id, user.id, returnReason);
      setReturnMsg('Return request submitted and logged.');
      setReturnReason('');
      loadOrder();
    } catch (err) {
      setReturnMsg(err instanceof Error ? err.message : 'Unable to submit return request.');
    }
  };

  if (loading) return <div className="mx-auto max-w-4xl px-4 py-12"><div className="h-64 animate-pulse rounded-xl bg-slate-200" /></div>;

  if (!order) {
    return (
      <div className="mx-auto max-w-3xl px-4 py-16 text-center">
        <div className="rounded-xl border border-slate-200 bg-white p-8 shadow-sm">
          <h1 className="text-2xl font-bold text-slate-900">Order Not Found</h1>
          <Link to="/account/orders" className="mt-4 inline-block rounded-lg bg-blue-700 px-4 py-2 text-sm font-semibold text-white">
            Back to My Orders
          </Link>
        </div>
      </div>
    );
  }

  const currentIdx = TRACKING_STEPS.indexOf(order.order_status);

  return (
    <div className="mx-auto max-w-5xl px-4 py-8 sm:px-6">
      <SeoHead title={`Order ${order.order_number} — AutoParts Hub`} description="Order details and tracking." canonicalPath={`/account/orders/${order.order_number}`} noIndex />

      <div className="flex flex-wrap items-center justify-between gap-3 border-b border-slate-200 pb-4">
        <div>
          <h1 className="text-xl font-bold text-slate-900 sm:text-2xl">Order {order.order_number}</h1>
          <p className="text-xs text-slate-500">
            Placed on {new Date(order.created_at).toLocaleString('en-IN')}
          </p>
        </div>
        <div className="flex flex-wrap items-center gap-2">
          <a
            href={buildOrderWhatsAppUrl(order, settings)}
            target="_blank"
            rel="noopener noreferrer"
            className="inline-flex items-center gap-1.5 rounded-lg bg-emerald-600 px-3 py-1.5 text-xs font-bold text-white hover:bg-emerald-700"
          >
            <MessageCircle className="h-3.5 w-3.5" /> WhatsApp Order
          </a>
          <StatusBadge status={order.order_status} />
          <StatusBadge status={`Payment: ${order.payment_status}`} />
        </div>
      </div>

      {!['Cancelled', 'Return Requested', 'Refunded'].includes(order.order_status) && (
        <div className="mt-6 rounded-xl border border-slate-200 bg-white p-5 shadow-sm">
          <h2 className="text-sm font-bold text-slate-900">Delivery Progress</h2>
          <div className="mt-4 grid grid-cols-2 gap-3 sm:grid-cols-7">
            {TRACKING_STEPS.map((step, idx) => {
              const reached = currentIdx >= idx;
              return (
                <div key={step} className="flex items-center gap-2 sm:flex-col sm:text-center">
                  <div className={`flex h-7 w-7 shrink-0 items-center justify-center rounded-full border text-xs font-bold ${
                    reached ? 'border-emerald-600 bg-emerald-600 text-white' : 'border-slate-300 bg-slate-50 text-slate-400'
                  }`}>
                    {reached ? <CheckCircle2 className="h-4 w-4" /> : idx + 1}
                  </div>
                  <span className={`text-[11px] font-medium ${reached ? 'font-semibold text-slate-900' : 'text-slate-400'}`}>
                    {step}
                  </span>
                </div>
              );
            })}
          </div>
        </div>
      )}

      <div className="mt-6 grid grid-cols-1 gap-6 lg:grid-cols-2">
        <div className="rounded-xl border border-slate-200 bg-white p-5 shadow-sm">
          <h2 className="flex items-center gap-2 text-sm font-bold text-slate-900">
            <Truck className="h-4 w-4 text-blue-700" /> Courier &amp; Shipment
          </h2>
          {order.shipment?.tracking_number ? (
            <dl className="mt-3 space-y-1.5 text-sm text-slate-700">
              <div className="flex justify-between">
                <dt className="text-slate-500">Courier</dt>
                <dd className="font-semibold text-slate-900">{order.shipment.courier_name}</dd>
              </div>
              <div className="flex justify-between">
                <dt className="text-slate-500">Tracking Number</dt>
                <dd className="font-mono font-semibold text-slate-900">{order.shipment.tracking_number}</dd>
              </div>
            </dl>
          ) : (
            <p className="mt-3 text-xs text-slate-500">Courier tracking details will appear once dispatched.</p>
          )}

          <h3 className="mt-5 text-xs font-bold uppercase tracking-wide text-slate-500">Activity Timeline</h3>
          <div className="mt-2 space-y-2.5">
            {(order.history || []).map((h) => (
              <div key={h.id} className="border-l-2 border-blue-600 pl-3 text-xs">
                <div className="font-semibold text-slate-900">{h.status}</div>
                {h.note && <div className="text-slate-600">{h.note}</div>}
                <div className="text-[11px] text-slate-400">{new Date(h.created_at).toLocaleString('en-IN')}</div>
              </div>
            ))}
          </div>
        </div>

        <div className="rounded-xl border border-slate-200 bg-white p-5 shadow-sm">
          <h2 className="text-sm font-bold text-slate-900">Order Items &amp; Summary</h2>
          <div className="mt-3 divide-y divide-slate-100">
            {(order.items || []).map((item) => (
              <div key={item.id} className="flex justify-between py-2.5 text-xs">
                <div>
                  <div className="font-semibold text-slate-900">{item.product_name}</div>
                  <div className="font-mono text-slate-500">Part Number: {item.oem_number || '—'} • Qty: {item.quantity}</div>
                </div>
                <div className="font-semibold text-slate-900">{formatINR(item.line_total)}</div>
              </div>
            ))}
          </div>
          <dl className="mt-4 space-y-1.5 border-t border-slate-200 pt-3 text-xs text-slate-600">
            <div className="flex justify-between"><dt>Subtotal</dt><dd>{formatINR(order.subtotal)}</dd></div>
            {order.discount_amount > 0 && <div className="flex justify-between text-emerald-700"><dt>Discount</dt><dd>-{formatINR(order.discount_amount)}</dd></div>}
            <div className="flex justify-between"><dt>Shipping</dt><dd>{formatINR(order.shipping_charge)}</dd></div>
            <div className="flex justify-between border-t border-slate-200 pt-1 text-sm font-bold text-slate-900"><dt>Total</dt><dd>{formatINR(order.total_amount)}</dd></div>
          </dl>

          {user && order.order_status === 'Delivered' && (
            <form onSubmit={handleReturnRequest} className="mt-5 space-y-2 border-t border-slate-200 pt-4">
              <h3 className="text-xs font-bold text-slate-900">Request Return / Refund</h3>
              <textarea
                required
                rows={2}
                value={returnReason}
                onChange={(e) => setReturnReason(e.target.value)}
                placeholder="Reason for return..."
                className="w-full rounded-lg border border-slate-300 bg-white p-2 text-xs text-slate-900"
              />
              <button type="submit" className="rounded-lg bg-blue-700 px-3 py-1.5 text-xs font-semibold text-white hover:bg-blue-600">
                Submit Return Request
              </button>
              {returnMsg && <p className="text-xs font-medium text-emerald-700">{returnMsg}</p>}
            </form>
          )}
        </div>
      </div>
    </div>
  );
}
