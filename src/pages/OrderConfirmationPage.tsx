import React, { useEffect, useState } from 'react';
import { Link, useParams } from 'react-router-dom';
import { CheckCircle2, MessageCircle, Package } from 'lucide-react';
import { dataService } from '../services/dataService';
import { formatINR } from '../lib/pricing';
import { buildOrderWhatsAppUrl } from '../lib/whatsapp';
import { useStore } from '../context/StoreContext';
import { SeoHead } from '../components/SeoHead';
import { StatusBadge } from '../components/StatusBadge';
import type { Order } from '../types/database';

export function OrderConfirmationPage() {
  const { orderNumber } = useParams<{ orderNumber: string }>();
  const { settings } = useStore();
  const [order, setOrder] = useState<Order | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    if (!orderNumber) return;
    dataService
      .getOrderByNumber(orderNumber)
      .then(setOrder)
      .finally(() => setLoading(false));
  }, [orderNumber]);

  if (loading) {
    return <div className="mx-auto max-w-4xl px-4 py-12"><div className="h-64 animate-pulse rounded-xl border border-slate-200 bg-white" /></div>;
  }

  if (!order) {
    return (
      <div className="mx-auto max-w-3xl px-4 py-16 text-center">
        <h1 className="text-2xl font-bold text-slate-900">Order Not Found</h1>
        <Link to="/account/orders" className="mt-4 inline-block rounded-lg bg-blue-700 px-4 py-2 text-sm font-semibold text-white">
          Go to My Orders
        </Link>
      </div>
    );
  }

  return (
    <div className="mx-auto max-w-4xl px-3 py-8 sm:px-6">
      <SeoHead
        title={`Order ${order.order_number} Confirmed — AutoParts Hub`}
        description="Order confirmation and summary."
        canonicalPath={`/order-confirmation/${order.order_number}`}
        noIndex
      />

      <div className="rounded-xl border border-slate-200 bg-white p-6 shadow-sm sm:p-8">
        <div className="flex flex-col gap-3 border-b border-slate-200 pb-6 sm:flex-row sm:items-center sm:justify-between">
          <div className="flex items-start gap-3">
            <CheckCircle2 className="mt-0.5 h-8 w-8 shrink-0 text-emerald-600" />
            <div>
              <h1 className="text-xl font-bold text-slate-900 sm:text-2xl">Order Placed Successfully</h1>
              <p className="mt-0.5 text-sm text-slate-600">
                Order ID: <span className="font-mono font-bold text-slate-900">{order.order_number}</span>
              </p>
            </div>
          </div>
          <div className="flex items-center gap-2">
            <StatusBadge status={order.order_status} />
            <StatusBadge status={`Payment: ${order.payment_status}`} />
          </div>
        </div>

        <div className="mt-6 grid grid-cols-1 gap-6 sm:grid-cols-2">
          <div>
            <h2 className="text-xs font-semibold uppercase tracking-wide text-slate-500">Shipping Address</h2>
            <p className="mt-2 text-sm font-semibold text-slate-900">{order.customer_name}</p>
            <p className="text-sm text-slate-600">
              {order.shipping_address.house_flat}, {order.shipping_address.street}, {order.shipping_address.area}
              <br />
              {order.shipping_address.city}, {order.shipping_address.state} - {order.shipping_address.pin_code}
              <br />
              Phone: {order.customer_phone}
            </p>
          </div>
          <div>
            <h2 className="text-xs font-semibold uppercase tracking-wide text-slate-500">Payment &amp; Totals</h2>
            <dl className="mt-2 space-y-1 text-sm text-slate-700">
              <div className="flex justify-between">
                <dt className="text-slate-500">Method</dt>
                <dd className="font-medium uppercase">{order.payment_method}</dd>
              </div>
              <div className="flex justify-between">
                <dt className="text-slate-500">Subtotal</dt>
                <dd>{formatINR(order.subtotal)}</dd>
              </div>
              <div className="flex justify-between">
                <dt className="text-slate-500">Shipping</dt>
                <dd>{order.shipping_charge === 0 ? 'FREE' : formatINR(order.shipping_charge)}</dd>
              </div>
              <div className="flex justify-between font-bold text-slate-900">
                <dt>Total</dt>
                <dd>{formatINR(order.total_amount)}</dd>
              </div>
            </dl>
          </div>
        </div>

        <div className="mt-6 border-t border-slate-200 pt-5">
          <h2 className="text-sm font-bold text-slate-900">Ordered Spare Parts</h2>
          <div className="mt-3 divide-y divide-slate-100">
            {(order.items || []).map((item) => (
              <div key={item.id} className="flex items-center justify-between py-3 text-sm">
                <div>
                  <div className="font-medium text-slate-900">{item.product_name}</div>
                  <div className="font-mono text-xs text-slate-500">
                    Part Number: {item.oem_number || '—'} • Qty: {item.quantity}
                  </div>
                </div>
                <div className="font-semibold text-slate-900">{formatINR(item.line_total)}</div>
              </div>
            ))}
          </div>
        </div>

        <div className="mt-6 flex flex-wrap gap-3">
          <a
            href={buildOrderWhatsAppUrl(order, settings)}
            target="_blank"
            rel="noopener noreferrer"
            className="inline-flex items-center gap-2 rounded-lg bg-emerald-600 px-5 py-2.5 text-sm font-bold text-white hover:bg-emerald-700"
          >
            <MessageCircle className="h-4 w-4" /> Send Order on WhatsApp
          </a>
          <Link
            to={`/account/orders/${order.order_number}`}
            className="inline-flex items-center gap-2 rounded-lg bg-blue-700 px-5 py-2.5 text-sm font-semibold text-white hover:bg-blue-800"
          >
            <Package className="h-4 w-4" /> Track Order
          </Link>
          <Link
            to="/"
            className="inline-flex items-center rounded-lg border border-slate-300 bg-white px-5 py-2.5 text-sm font-medium text-slate-700 hover:bg-slate-50"
          >
            Continue Shopping
          </Link>
        </div>
      </div>
    </div>
  );
}
