import React, { useEffect, useState } from 'react';
import { Link, useSearchParams } from 'react-router-dom';
import {
  ArrowRight,
  CheckCircle2,
  Mail,
  MapPin,
  Phone,
  Search,
  Send,
  Truck,
} from 'lucide-react';
import { dataService } from '../services/dataService';
import { formatINR } from '../lib/pricing';
import { useAuth } from '../context/AuthContext';
import { useStore } from '../context/StoreContext';
import { SeoHead } from '../components/SeoHead';
import { StatusBadge } from '../components/StatusBadge';
import type { Order } from '../types/database';

export function ContactPage() {
  const { user } = useAuth();
  const { settings } = useStore();
  const [searchParams] = useSearchParams();

  const [name, setName] = useState(user?.full_name || '');
  const [email, setEmail] = useState(user?.email || '');
  const [phone, setPhone] = useState(user?.phone || '');
  const [subject, setSubject] = useState('');
  const [message, setMessage] = useState('');
  const [submitting, setSubmitting] = useState(false);
  const [submitted, setSubmitted] = useState(false);

  const [trackOrderInput, setTrackOrderInput] = useState(searchParams.get('track') || '');
  const [trackingLoading, setTrackingLoading] = useState(false);
  const [trackedOrder, setTrackedOrder] = useState<Order | null>(null);
  const [trackNotFound, setTrackNotFound] = useState<string | null>(null);

  useEffect(() => {
    const initialTrack = (searchParams.get('track') || '').trim();
    if (!initialTrack) return;
    setTrackOrderInput(initialTrack);
    setTrackingLoading(true);
    dataService
      .getOrderByNumber(initialTrack)
      .then((found) => {
        if (!found) setTrackNotFound(`No order found for "${initialTrack}".`);
        else setTrackedOrder(found);
      })
      .finally(() => setTrackingLoading(false));
  }, [searchParams]);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setSubmitting(true);
    try {
      await dataService.submitSupportRequest({
        user_id: user?.id || null,
        name,
        email,
        phone,
        subject,
        message,
      });
      setSubmitted(true);
      setSubject('');
      setMessage('');
    } finally {
      setSubmitting(false);
    }
  };

  const handleTrackOrder = async (e: React.FormEvent) => {
    e.preventDefault();
    const trimmed = trackOrderInput.trim();
    if (!trimmed) return;
    setTrackingLoading(true);
    setTrackNotFound(null);
    setTrackedOrder(null);
    try {
      const found = await dataService.getOrderByNumber(trimmed);
      if (!found) {
        setTrackNotFound(`No order found for "${trimmed}".`);
      } else {
        setTrackedOrder(found);
      }
    } finally {
      setTrackingLoading(false);
    }
  };

  const inputClass =
    'h-10 w-full rounded-lg border border-slate-300 bg-white px-3 text-sm text-slate-900 placeholder:text-slate-400 focus:border-blue-600 focus:outline-none focus:ring-2 focus:ring-blue-600/20';

  return (
    <div className="bg-[#f4f6f9]">
      <SeoHead
        title={`Contact Us — ${settings.site_name}`}
        description="Contact AutoParts Hub or track your spare parts order."
        canonicalPath="/contact"
      />

      {/* Clean Hero Banner */}
      <section className="relative overflow-hidden border-b border-slate-800 bg-slate-900">
        <img
          src="/images/contact-hero-bg.svg"
          alt=""
          aria-hidden="true"
          className="absolute inset-0 h-full w-full object-cover opacity-85"
        />
        <div className="absolute inset-0 bg-gradient-to-r from-slate-950/90 via-slate-900/75 to-slate-900/60" />

        <div className="relative mx-auto max-w-6xl px-4 py-10 sm:px-6 sm:py-14">
          <h1 className="text-2xl font-bold tracking-tight text-white sm:text-4xl">Contact Us</h1>
          <p className="mt-2 max-w-xl text-sm text-slate-300 sm:text-base">
            Part fitment help or order tracking — reach our team directly below.
          </p>
        </div>
      </section>

      {/* Clean 2-Column Workspace */}
      <div className="mx-auto max-w-6xl px-4 py-8 sm:px-6 sm:py-10">
        <div className="grid grid-cols-1 gap-6 lg:grid-cols-12">
          {/* Left Column: Track Your Order + Direct Info */}
          <div className="space-y-6 lg:col-span-5">
            {/* Track Your Order */}
            <div className="rounded-xl border border-slate-200 bg-white p-5 shadow-sm">
              <div className="flex items-center gap-2">
                <Truck className="h-4 w-4 text-blue-700" />
                <h2 className="text-sm font-bold text-slate-900">Track Your Order</h2>
              </div>
              <form onSubmit={handleTrackOrder} className="mt-3 flex gap-2">
                <input
                  type="text"
                  required
                  value={trackOrderInput}
                  onChange={(e) => setTrackOrderInput(e.target.value)}
                  placeholder="Enter Order ID (e.g. APH-...)"
                  className="h-10 flex-1 rounded-lg border border-slate-300 bg-slate-50 px-3 font-mono text-xs text-slate-900 placeholder:font-sans placeholder:text-slate-400 focus:border-blue-600 focus:bg-white focus:outline-none"
                />
                <button
                  type="submit"
                  disabled={trackingLoading}
                  className="inline-flex h-10 shrink-0 items-center gap-1.5 rounded-lg bg-blue-700 px-3.5 text-xs font-semibold text-white hover:bg-blue-600 disabled:bg-slate-400"
                >
                  <Search className="h-3.5 w-3.5" />
                  <span>{trackingLoading ? '...' : 'Track'}</span>
                </button>
              </form>

              {trackNotFound && (
                <p className="mt-3 rounded-lg border border-amber-200 bg-amber-50 p-2.5 text-xs text-amber-800">
                  {trackNotFound}{' '}
                  <Link to="/account/orders" className="font-semibold text-blue-700 underline">
                    My Orders
                  </Link>
                </p>
              )}

              {trackedOrder && (
                <div className="mt-3 space-y-2 rounded-lg border border-emerald-200 bg-emerald-50/70 p-3 text-xs">
                  <div className="flex items-center justify-between gap-2">
                    <span className="font-mono font-bold text-slate-900">{trackedOrder.order_number}</span>
                    <StatusBadge status={trackedOrder.order_status} />
                  </div>
                  <div className="text-slate-600">
                    {formatINR(trackedOrder.total_amount)} • {trackedOrder.payment_method.toUpperCase()}
                    {trackedOrder.shipment?.tracking_number && ` • AWB: ${trackedOrder.shipment.tracking_number}`}
                  </div>
                  <Link
                    to={`/account/orders/${trackedOrder.order_number}`}
                    className="inline-flex items-center gap-1 font-semibold text-blue-700 hover:underline"
                  >
                    View Order Details <ArrowRight className="h-3.5 w-3.5" />
                  </Link>
                </div>
              )}
            </div>

            {/* Clean Contact Info */}
            <div className="space-y-4 rounded-xl border border-slate-200 bg-white p-5 shadow-sm">
              <div className="flex items-start gap-3">
                <Phone className="mt-0.5 h-4 w-4 shrink-0 text-blue-700" />
                <div>
                  <div className="text-xs font-semibold text-slate-500">Phone</div>
                  <div className="text-sm font-semibold text-slate-900">{settings.support_phone}</div>
                </div>
              </div>
              <div className="flex items-start gap-3">
                <Mail className="mt-0.5 h-4 w-4 shrink-0 text-blue-700" />
                <div>
                  <div className="text-xs font-semibold text-slate-500">Email</div>
                  <div className="break-all text-sm font-semibold text-slate-900">{settings.support_email}</div>
                </div>
              </div>
              <div className="flex items-start gap-3">
                <MapPin className="mt-0.5 h-4 w-4 shrink-0 text-blue-700" />
                <div>
                  <div className="text-xs font-semibold text-slate-500">Address</div>
                  <div className="text-xs leading-relaxed text-slate-600">{settings.business_address}</div>
                </div>
              </div>
            </div>
          </div>

          {/* Right Column: Clean Contact Form */}
          <div className="rounded-xl border border-slate-200 bg-white p-5 shadow-sm sm:p-6 lg:col-span-7">
            <h2 className="text-base font-bold text-slate-900">Send a Message</h2>

            {submitted ? (
              <div className="mt-5 rounded-xl border border-emerald-200 bg-emerald-50 p-6 text-center">
                <CheckCircle2 className="mx-auto h-8 w-8 text-emerald-600" />
                <p className="mt-2 text-sm font-bold text-emerald-900">Message Sent</p>
                <p className="mt-1 text-xs text-emerald-800">Our support team will get back to you shortly.</p>
                <button
                  type="button"
                  onClick={() => setSubmitted(false)}
                  className="mt-4 rounded-lg bg-emerald-700 px-4 py-2 text-xs font-semibold text-white hover:bg-emerald-800"
                >
                  Send Another
                </button>
              </div>
            ) : (
              <form onSubmit={handleSubmit} className="mt-4 space-y-4">
                <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
                  <div>
                    <label className="mb-1 block text-xs font-semibold text-slate-700">Full Name *</label>
                    <input
                      required
                      placeholder="Your name"
                      value={name}
                      onChange={(e) => setName(e.target.value)}
                      className={inputClass}
                    />
                  </div>
                  <div>
                    <label className="mb-1 block text-xs font-semibold text-slate-700">Email *</label>
                    <input
                      type="email"
                      required
                      placeholder="you@example.com"
                      value={email}
                      onChange={(e) => setEmail(e.target.value)}
                      className={inputClass}
                    />
                  </div>
                </div>

                <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
                  <div>
                    <label className="mb-1 block text-xs font-semibold text-slate-700">Mobile Number</label>
                    <input
                      type="tel"
                      placeholder="10-digit mobile"
                      value={phone}
                      onChange={(e) => setPhone(e.target.value)}
                      className={inputClass}
                    />
                  </div>
                  <div>
                    <label className="mb-1 block text-xs font-semibold text-slate-700">Car Model / Subject *</label>
                    <input
                      required
                      placeholder="e.g. Baleno 2022 Petrol Oil Filter"
                      value={subject}
                      onChange={(e) => setSubject(e.target.value)}
                      className={inputClass}
                    />
                  </div>
                </div>

                <div>
                  <label className="mb-1 block text-xs font-semibold text-slate-700">Message *</label>
                  <textarea
                    required
                    rows={4}
                    placeholder="Write your question or OEM part number..."
                    value={message}
                    onChange={(e) => setMessage(e.target.value)}
                    className="w-full rounded-lg border border-slate-300 bg-white p-3 text-sm text-slate-900 placeholder:text-slate-400 focus:border-blue-600 focus:outline-none focus:ring-2 focus:ring-blue-600/20"
                  />
                </div>

                <div className="flex justify-end">
                  <button
                    type="submit"
                    disabled={submitting}
                    className="inline-flex h-10 items-center gap-2 rounded-lg bg-blue-700 px-5 text-sm font-semibold text-white transition hover:bg-blue-600 disabled:bg-slate-400"
                  >
                    <Send className="h-4 w-4" />
                    <span>{submitting ? 'Sending...' : 'Send Message'}</span>
                  </button>
                </div>
              </form>
            )}
          </div>
        </div>
      </div>
    </div>
  );
}

export function AboutPage() {
  const { settings } = useStore();
  return (
    <div className="mx-auto max-w-4xl px-4 py-8 sm:px-6">
      <SeoHead title={`About Us — ${settings.site_name}`} description="About AutoParts Hub." canonicalPath="/about" />
      <div className="space-y-4 rounded-xl border border-slate-200 bg-white p-6 shadow-sm sm:p-8">
        <h1 className="text-2xl font-bold text-slate-900 sm:text-3xl">About {settings.site_name}</h1>
        <p className="text-sm leading-relaxed text-slate-600">
          {settings.site_name} is a dedicated spare parts marketplace built exclusively for Maruti Suzuki vehicles—from current NEXA and Arena lineups like Baleno, Fronx, Grand Vitara, Brezza, Swift, and Ertiga to legacy models such as Maruti 800, Gypsy, Omni, Zen, and Esteem.
        </p>
        <p className="text-sm leading-relaxed text-slate-600">
          Every spare part listing is mapped structurally by vehicle generation, model year, variant, and fuel type so customers never risk ordering mismatched components.
        </p>
      </div>
    </div>
  );
}

export function PolicyPage({ kind }: { kind: 'shipping' | 'return' | 'privacy' | 'terms' }) {
  const { settings } = useStore();
  const contentMap = {
    shipping: {
      title: 'Shipping Policy',
      path: '/shipping-policy',
      body: [
        `Standard shipping fee is ₹${settings.default_shipping_charge}, with free shipping available on qualifying orders above ₹${settings.free_shipping_threshold} (PIN code rules may vary).`,
        'Delivery timelines are calculated dynamically at checkout based on your configured PIN code serviceability zone.',
        'Tracking numbers and courier partner names are updated directly in your Customer Order Details page upon dispatch.',
      ],
    },
    return: {
      title: 'Return & Refund Policy',
      path: '/return-policy',
      body: [
        `Eligible spare parts can be requested for return within ${settings.return_policy_days} days of delivery if unused, uninstalled, and in original packaging.`,
        'Electrical components, fluids, and opened seals are subject to product-level return eligibility displayed on each product page.',
        'Approved refunds are processed back to your bank account for Cash on Delivery orders and inventory stock is reconciled automatically.',
      ],
    },
    privacy: {
      title: 'Privacy Policy',
      path: '/privacy-policy',
      body: [
        'We collect only the customer contact, address, and order details strictly required to fulfill spare part orders and verify delivery serviceability.',
        'Authentication sessions and role-based permissions are enforced through Supabase Auth and PostgreSQL Row Level Security.',
      ],
    },
    terms: {
      title: 'Terms & Conditions',
      path: '/terms',
      body: [
        'All orders are subject to real-time inventory availability verified atomically during checkout.',
        'Vehicle model names and OEM part numbers are displayed strictly to help customers identify compatible replacement parts.',
        `For billing, GST invoices, or dispute resolution, contact ${settings.support_email} or ${settings.support_phone}.`,
      ],
    },
  }[kind];

  return (
    <div className="mx-auto max-w-4xl px-4 py-8 sm:px-6">
      <SeoHead title={`${contentMap.title} — ${settings.site_name}`} description={contentMap.title} canonicalPath={contentMap.path} />
      <div className="space-y-4 rounded-xl border border-slate-200 bg-white p-6 shadow-sm sm:p-8">
        <h1 className="text-2xl font-bold text-slate-900 sm:text-3xl">{contentMap.title}</h1>
        {contentMap.body.map((p, idx) => (
          <p key={idx} className="text-sm leading-relaxed text-slate-600">{p}</p>
        ))}
      </div>
    </div>
  );
}
