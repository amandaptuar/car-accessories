import React, { useEffect, useState } from 'react';
import { ArrowRight, CheckCircle2, MessageCircle, Printer, RefreshCw, Truck, X, XCircle } from 'lucide-react';
import { dataService } from '../../services/dataService';
import { formatINR } from '../../lib/pricing';
import { buildOrderWhatsAppUrl } from '../../lib/whatsapp';
import { useStore } from '../../context/StoreContext';
import { StatusBadge } from '../../components/StatusBadge';
import type { Order, OrderStatus, ReturnRequest } from '../../types/database';

const ORDER_STATUSES: OrderStatus[] = [
  'Order Placed',
  'Payment Confirmed',
  'Processing',
  'Packed',
  'Shipped',
  'Out for Delivery',
  'Delivered',
  'Cancelled',
  'Return Requested',
  'Refunded',
];

const NEXT_STATUS_ACTION: Partial<Record<OrderStatus, { next: OrderStatus; label: string }>> = {
  'Order Placed': { next: 'Processing', label: 'Confirm & Process' },
  'Payment Confirmed': { next: 'Processing', label: 'Start Processing' },
  Processing: { next: 'Packed', label: 'Mark Packed' },
  Packed: { next: 'Shipped', label: 'Mark Shipped' },
  Shipped: { next: 'Out for Delivery', label: 'Out for Delivery' },
  'Out for Delivery': { next: 'Delivered', label: 'Mark Delivered' },
};

export function AdminOrdersTab() {
  const { settings, refreshSettings } = useStore();
  const [orders, setOrders] = useState<Order[]>([]);
  const [returns, setReturns] = useState<ReturnRequest[]>([]);
  const [search, setSearch] = useState('');
  const [statusFilter, setStatusFilter] = useState('All');
  const [selectedOrder, setSelectedOrder] = useState<Order | null>(null);
  const [newStatus, setNewStatus] = useState<OrderStatus>('Processing');
  const [statusNote, setStatusNote] = useState('');
  const [courier, setCourier] = useState('');
  const [tracking, setTracking] = useState('');
  const [internalNotes, setInternalNotes] = useState('');
  const [whatsappNumber, setWhatsappNumber] = useState(settings.support_phone || '');
  const [msg, setMsg] = useState<string | null>(null);

  useEffect(() => {
    setWhatsappNumber(settings.support_phone || '');
  }, [settings.support_phone]);

  const handleSaveWhatsAppNumber = async (e: React.FormEvent) => {
    e.preventDefault();
    await dataService.updateWebsiteSettings({ support_phone: whatsappNumber.trim() });
    await refreshSettings();
    setMsg('Store WhatsApp number updated for checkout order messages.');
  };

  const load = async () => {
    const [o, r] = await Promise.all([
      dataService.getAllOrdersAdmin(),
      dataService.getReturnsAdmin(),
    ]);
    setOrders(o);
    setReturns(r);
    return o;
  };

  useEffect(() => {
    load();
  }, []);

  const openOrder = (ord: Order) => {
    setSelectedOrder(ord);
    setNewStatus(ord.order_status);
    setStatusNote('');
    setCourier(ord.shipment?.courier_name || '');
    setTracking(ord.shipment?.tracking_number || '');
    setInternalNotes(ord.internal_notes || '');
  };

  const applyStatusUpdate = async (orderId: string, orderNum: string, targetStatus: OrderStatus, note?: string) => {
    await dataService.updateOrderStatusAdmin(orderId, targetStatus, note || `Moved to ${targetStatus}`);
    setMsg(`Order ${orderNum} updated to ${targetStatus}.`);
    const freshOrders = await load();
    setSelectedOrder(freshOrders.find((o) => o.id === orderId) || null);
    setNewStatus(targetStatus);
    setStatusNote('');
  };

  const handleSaveShipment = async () => {
    if (!selectedOrder) return;
    await dataService.updateShipmentAdmin(selectedOrder.id, {
      courier_name: courier,
      tracking_number: tracking,
      shipped_at: new Date().toISOString(),
    });
    await dataService.updateOrderNotesAdmin(selectedOrder.id, internalNotes);
    setMsg('Courier tracking and internal notes saved.');
    const freshOrders = await load();
    setSelectedOrder(freshOrders.find((o) => o.id === selectedOrder.id) || null);
  };

  const filtered = orders.filter((o) => {
    if (statusFilter !== 'All' && o.order_status !== statusFilter) return false;
    if (search.trim()) {
      const q = search.trim().toLowerCase();
      return (
        o.order_number.toLowerCase().includes(q) ||
        o.customer_name.toLowerCase().includes(q) ||
        o.customer_phone.includes(q)
      );
    }
    return true;
  });

  const quickTabs = ['All', 'Order Placed', 'Processing', 'Packed', 'Shipped', 'Delivered', 'Cancelled'];

  return (
    <div className="space-y-5">
      <div className="flex flex-wrap items-center justify-between gap-3 border-b border-slate-100 pb-4">
        <div>
          <h2 className="text-lg font-bold text-slate-900">Order &amp; Dispatch Management ({orders.length})</h2>
          <p className="text-xs text-slate-500">
            Track COD orders, advance dispatch stages in one click, add courier details, and print GST invoices.
          </p>
        </div>
        <div className="flex flex-wrap items-center gap-2">
          <input
            type="search"
            placeholder="Search Order ID, customer, mobile..."
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            className="h-9 w-full rounded-lg border border-slate-300 bg-white px-3 text-xs text-slate-900 placeholder:text-slate-400 sm:w-60"
          />
          <button
            type="button"
            onClick={() => load()}
            className="inline-flex h-9 items-center gap-1.5 rounded-lg border border-slate-300 bg-white px-3 text-xs font-semibold text-slate-700 hover:bg-slate-50"
          >
            <RefreshCw className="h-3.5 w-3.5" /> Refresh
          </button>
        </div>
      </div>

      {/* Store WhatsApp Receiving Number Bar */}
      <form
        onSubmit={handleSaveWhatsAppNumber}
        className="flex flex-col gap-2 rounded-xl border border-emerald-200 bg-emerald-50/70 p-3 text-xs sm:flex-row sm:items-center sm:justify-between"
      >
        <div className="flex items-center gap-2 font-medium text-emerald-900">
          <MessageCircle className="h-4 w-4 shrink-0 text-emerald-700" />
          <span>Store WhatsApp Number (orders with part numbers go here):</span>
        </div>
        <div className="flex gap-2">
          <input
            type="text"
            value={whatsappNumber}
            onChange={(e) => setWhatsappNumber(e.target.value)}
            placeholder="e.g. +91 9876543210"
            className="h-8 w-44 rounded-lg border border-emerald-300 bg-white px-2.5 text-xs text-slate-900"
          />
          <button
            type="submit"
            className="h-8 rounded-lg bg-emerald-600 px-3 font-semibold text-white hover:bg-emerald-700"
          >
            Save WhatsApp
          </button>
        </div>
      </form>

      {/* Status Filter Pills */}
      <div className="flex gap-1.5 overflow-x-auto pb-1">
        {quickTabs.map((st) => {
          const count = st === 'All' ? orders.length : orders.filter((o) => o.order_status === st).length;
          return (
            <button
              key={st}
              type="button"
              onClick={() => setStatusFilter(st)}
              className={`shrink-0 rounded-lg border px-3 py-1.5 text-xs font-semibold transition ${
                statusFilter === st
                  ? 'border-blue-700 bg-blue-700 text-white'
                  : 'border-slate-200 bg-slate-50 text-slate-700 hover:border-slate-300'
              }`}
            >
              {st} ({count})
            </button>
          );
        })}
      </div>

      {msg && (
        <div className="flex items-center gap-2 rounded-lg border border-blue-200 bg-blue-50 px-3 py-2 text-xs font-medium text-blue-800">
          <CheckCircle2 className="h-4 w-4 text-blue-700" />
          <span>{msg}</span>
        </div>
      )}

      {/* Orders Table */}
      <div className="overflow-x-auto rounded-xl border border-slate-200 bg-white">
        <table className="w-full text-left text-xs">
          <thead className="border-b border-slate-200 bg-slate-50 text-slate-600">
            <tr>
              <th className="p-3">Order ID &amp; Date</th>
              <th className="p-3">Customer</th>
              <th className="p-3">Items</th>
              <th className="p-3">Total (COD)</th>
              <th className="p-3">Status</th>
              <th className="p-3 text-right">Quick Action</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-slate-100">
            {filtered.length === 0 ? (
              <tr>
                <td colSpan={6} className="p-8 text-center text-slate-500">
                  No orders matched this status or search filter.
                </td>
              </tr>
            ) : (
              filtered.map((ord) => {
                const nextAction = NEXT_STATUS_ACTION[ord.order_status];
                return (
                  <tr key={ord.id} className="hover:bg-slate-50/70">
                    <td className="p-3">
                      <div className="font-mono font-bold text-slate-900">{ord.order_number}</div>
                      <div className="text-[11px] text-slate-500">
                        {new Date(ord.created_at).toLocaleDateString('en-IN', { dateStyle: 'medium' })}
                      </div>
                    </td>
                    <td className="p-3">
                      <div className="font-semibold text-slate-900">{ord.customer_name}</div>
                      <div className="text-[11px] text-slate-500">
                        {ord.customer_phone} • {ord.shipping_address.city}
                      </div>
                    </td>
                    <td className="p-3">
                      <div className="max-w-[200px] truncate font-medium text-slate-800">
                        {(ord.items || []).map((i) => `${i.product_name} (×${i.quantity})`).join(', ') || '—'}
                      </div>
                      <div className="text-[11px] text-slate-500">{(ord.items || []).length} line item(s)</div>
                    </td>
                    <td className="p-3">
                      <div className="font-bold text-slate-900">{formatINR(ord.total_amount)}</div>
                      <div className="text-[10px] font-semibold uppercase text-slate-500">
                        {ord.payment_method} ({ord.payment_status})
                      </div>
                    </td>
                    <td className="p-3"><StatusBadge status={ord.order_status} /></td>
                    <td className="p-3 text-right whitespace-nowrap space-x-1.5">
                      {nextAction && (
                        <button
                          type="button"
                          onClick={() => applyStatusUpdate(ord.id, ord.order_number, nextAction.next)}
                          className="inline-flex items-center gap-1 rounded-lg bg-emerald-600 px-2.5 py-1.5 text-[11px] font-semibold text-white hover:bg-emerald-700"
                        >
                          {nextAction.label} <ArrowRight className="h-3 w-3" />
                        </button>
                      )}
                      <button
                        type="button"
                        onClick={() => openOrder(ord)}
                        className="rounded-lg border border-blue-200 bg-blue-50 px-2.5 py-1.5 text-[11px] font-semibold text-blue-700 hover:bg-blue-700 hover:text-white"
                      >
                        Manage
                      </button>
                    </td>
                  </tr>
                );
              })
            )}
          </tbody>
        </table>
      </div>

      {/* Selected Order Management Panel */}
      {selectedOrder && (
        <div className="space-y-5 rounded-xl border-2 border-blue-200 bg-white p-5 shadow-sm">
          <div className="flex flex-wrap items-center justify-between gap-3 border-b border-slate-100 pb-3">
            <div>
              <h3 className="text-base font-bold text-slate-900">Order Details &amp; Invoice — {selectedOrder.order_number}</h3>
              <p className="text-xs text-slate-500">
                {selectedOrder.customer_name} • {selectedOrder.customer_email} • {selectedOrder.customer_phone}
              </p>
            </div>
            <div className="no-print flex items-center gap-2">
              <a
                href={buildOrderWhatsAppUrl(selectedOrder, settings)}
                target="_blank"
                rel="noopener noreferrer"
                className="inline-flex items-center gap-1.5 rounded-lg bg-emerald-600 px-3 py-1.5 text-xs font-semibold text-white hover:bg-emerald-700"
              >
                <MessageCircle className="h-3.5 w-3.5" /> WhatsApp Order
              </a>
              <button
                type="button"
                onClick={() => window.print()}
                className="inline-flex items-center gap-1.5 rounded-lg border border-slate-300 bg-white px-3 py-1.5 text-xs font-semibold text-slate-700 hover:bg-slate-50"
              >
                <Printer className="h-3.5 w-3.5" /> Print Invoice
              </button>
              <button
                type="button"
                onClick={() => setSelectedOrder(null)}
                className="rounded-lg p-1.5 text-slate-500 hover:bg-slate-100 hover:text-slate-800"
              >
                <X className="h-4 w-4" />
              </button>
            </div>
          </div>

          <div className="grid grid-cols-1 gap-6 md:grid-cols-2">
            <div>
              <h4 className="text-xs font-bold uppercase text-slate-500">Shipping Address</h4>
              <p className="mt-1 rounded-lg bg-slate-50 p-3 text-xs text-slate-700">
                {selectedOrder.shipping_address.house_flat}, {selectedOrder.shipping_address.street}, {selectedOrder.shipping_address.area},{' '}
                {selectedOrder.shipping_address.city}, {selectedOrder.shipping_address.state} - {selectedOrder.shipping_address.pin_code}
              </p>

              <h4 className="mt-4 text-xs font-bold uppercase text-slate-500">Ordered Spare Parts</h4>
              <div className="mt-1 divide-y divide-slate-100 text-xs">
                {(selectedOrder.items || []).map((i) => (
                  <div key={i.id} className="flex justify-between py-2">
                    <div>
                      <div className="font-semibold text-slate-900">{i.product_name}</div>
                      <div className="font-mono text-[11px] text-slate-500">
                        Part Number: {i.oem_number || '—'} • Qty: {i.quantity} (GST {i.gst_rate}%)
                      </div>
                    </div>
                    <span className="font-semibold text-slate-900">{formatINR(i.line_total)}</span>
                  </div>
                ))}
              </div>
              <div className="mt-2 flex justify-between border-t border-slate-200 pt-2 text-xs font-bold text-slate-900">
                <span>Total (Incl. GST ₹{selectedOrder.tax_amount})</span>
                <span>{formatINR(selectedOrder.total_amount)}</span>
              </div>
            </div>

            <div className="no-print space-y-4">
              <div className="space-y-2.5 rounded-lg border border-slate-200 bg-slate-50 p-3.5">
                <h4 className="text-xs font-bold text-slate-900">Update Order Stage</h4>
                <div className="flex flex-wrap gap-2">
                  {NEXT_STATUS_ACTION[selectedOrder.order_status] && (
                    <button
                      type="button"
                      onClick={() =>
                        applyStatusUpdate(
                          selectedOrder.id,
                          selectedOrder.order_number,
                          NEXT_STATUS_ACTION[selectedOrder.order_status]!.next
                        )
                      }
                      className="inline-flex items-center gap-1 rounded-lg bg-emerald-600 px-3 py-1.5 text-xs font-semibold text-white hover:bg-emerald-700"
                    >
                      {NEXT_STATUS_ACTION[selectedOrder.order_status]!.label} <ArrowRight className="h-3.5 w-3.5" />
                    </button>
                  )}
                  {!['Cancelled', 'Delivered', 'Refunded'].includes(selectedOrder.order_status) && (
                    <button
                      type="button"
                      onClick={() =>
                        applyStatusUpdate(selectedOrder.id, selectedOrder.order_number, 'Cancelled', 'Cancelled by Admin')
                      }
                      className="inline-flex items-center gap-1 rounded-lg border border-red-200 bg-red-50 px-3 py-1.5 text-xs font-semibold text-red-700 hover:bg-red-100"
                    >
                      <XCircle className="h-3.5 w-3.5" /> Cancel &amp; Restore Stock
                    </button>
                  )}
                </div>

                <div className="flex gap-2 pt-1">
                  <select
                    value={newStatus}
                    onChange={(e) => setNewStatus(e.target.value as OrderStatus)}
                    className="h-8 flex-1 rounded-lg border border-slate-300 bg-white px-2 text-xs"
                  >
                    {ORDER_STATUSES.map((s) => (
                      <option key={s}>{s}</option>
                    ))}
                  </select>
                  <button
                    type="button"
                    onClick={() => applyStatusUpdate(selectedOrder.id, selectedOrder.order_number, newStatus, statusNote)}
                    className="h-8 rounded-lg bg-blue-700 px-3 text-xs font-semibold text-white hover:bg-blue-600"
                  >
                    Set Status
                  </button>
                </div>
                <input
                  placeholder="Optional customer timeline note..."
                  value={statusNote}
                  onChange={(e) => setStatusNote(e.target.value)}
                  className="h-8 w-full rounded-lg border border-slate-300 bg-white px-2.5 text-xs"
                />
              </div>

              <div className="space-y-2 rounded-lg border border-slate-200 bg-slate-50 p-3.5">
                <h4 className="flex items-center gap-1.5 text-xs font-bold text-slate-900">
                  <Truck className="h-3.5 w-3.5 text-blue-700" /> Courier Tracking &amp; Internal Notes
                </h4>
                <div className="grid grid-cols-2 gap-2">
                  <input
                    placeholder="Courier (e.g. Delhivery)"
                    value={courier}
                    onChange={(e) => setCourier(e.target.value)}
                    className="h-8 rounded-lg border border-slate-300 bg-white px-2.5 text-xs"
                  />
                  <input
                    placeholder="Tracking Number"
                    value={tracking}
                    onChange={(e) => setTracking(e.target.value)}
                    className="h-8 rounded-lg border border-slate-300 bg-white px-2.5 text-xs"
                  />
                </div>
                <textarea
                  rows={2}
                  placeholder="Internal admin notes..."
                  value={internalNotes}
                  onChange={(e) => setInternalNotes(e.target.value)}
                  className="w-full rounded-lg border border-slate-300 bg-white p-2 text-xs"
                />
                <button
                  type="button"
                  onClick={handleSaveShipment}
                  className="h-8 rounded-lg bg-slate-900 px-3 text-xs font-semibold text-white hover:bg-slate-800"
                >
                  Save Dispatch &amp; Notes
                </button>
              </div>
            </div>
          </div>
        </div>
      )}

      {/* Return Requests */}
      <div className="rounded-xl border border-slate-200 bg-white p-5">
        <h3 className="text-sm font-bold text-slate-900">Return Requests ({returns.length})</h3>
        {returns.length === 0 ? (
          <p className="mt-2 text-xs text-slate-500">No return requests submitted.</p>
        ) : (
          <div className="mt-3 space-y-2">
            {returns.map((r) => (
              <div key={r.id} className="flex flex-wrap items-center justify-between gap-2 rounded-lg border border-slate-200 p-3 text-xs">
                <div>
                  <span className="font-mono font-bold text-slate-900">{r.order_number || r.order_id}</span> — {r.reason}
                </div>
                <div className="flex items-center gap-2">
                  <StatusBadge status={r.status} />
                  <select
                    value={r.status}
                    onChange={async (e) => {
                      await dataService.updateReturnAdmin(r.id, e.target.value as ReturnRequest['status'], 'Updated by admin');
                      load();
                    }}
                    className="h-7 rounded border border-slate-300 px-2 text-xs"
                  >
                    {['requested', 'approved', 'rejected', 'received', 'completed'].map((st) => (
                      <option key={st}>{st}</option>
                    ))}
                  </select>
                </div>
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  );
}
