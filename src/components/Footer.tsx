import React from 'react';
import { Link } from 'react-router-dom';
import { Mail, MapPin, Phone, Wrench } from 'lucide-react';
import { useStore } from '../context/StoreContext';

export function Footer() {
  const { settings } = useStore();

  return (
    <footer className="mt-16 border-t border-slate-800 bg-slate-900 text-slate-300">
      <div className="mx-auto max-w-7xl px-4 py-12 sm:px-6">
        <div className="grid grid-cols-1 gap-8 sm:grid-cols-2 lg:grid-cols-4">
          <div>
            <div className="flex items-center gap-2 text-white">
              <span className="flex h-7 w-7 items-center justify-center rounded bg-blue-600">
                <Wrench className="h-4 w-4 text-white" />
              </span>
              <span className="text-lg font-bold tracking-tight">{settings.site_name}</span>
            </div>
            <p className="mt-3 text-sm leading-relaxed text-slate-400">
              {settings.tagline}
            </p>
            <div className="mt-4 space-y-2 text-xs text-slate-400">
              <div className="flex items-start gap-2">
                <MapPin className="mt-0.5 h-4 w-4 shrink-0 text-blue-400" />
                <span>{settings.business_address}</span>
              </div>
              <div className="flex items-center gap-2">
                <Phone className="h-4 w-4 shrink-0 text-blue-400" />
                <span>{settings.support_phone}</span>
              </div>
              <div className="flex items-center gap-2">
                <Mail className="h-4 w-4 shrink-0 text-blue-400" />
                <span>{settings.support_email}</span>
              </div>
            </div>
          </div>

          <div>
            <h3 className="text-xs font-bold uppercase tracking-wider text-white">Shop</h3>
            <ul className="mt-3 space-y-2 text-sm">
              <li><Link to="/cars" className="hover:text-white">All Maruti Suzuki Cars</Link></li>
              <li><Link to="/categories" className="hover:text-white">Spare Part Categories</Link></li>
              <li><Link to="/search" className="hover:text-white">Search by OEM Number</Link></li>
              <li><Link to="/wishlist" className="hover:text-white">Wishlist</Link></li>
              <li><Link to="/cart" className="hover:text-white">Shopping Cart</Link></li>
            </ul>
          </div>

          <div>
            <h3 className="text-xs font-bold uppercase tracking-wider text-white">Customer Service</h3>
            <ul className="mt-3 space-y-2 text-sm">
              <li><Link to="/account" className="hover:text-white">My Account</Link></li>
              <li><Link to="/account/orders" className="hover:text-white">Track Order</Link></li>
              <li><Link to="/contact" className="hover:text-white">Contact Us</Link></li>
              <li><Link to="/about" className="hover:text-white">About Us</Link></li>
              <li><Link to="/admin/login" className="hover:text-white">Admin Portal</Link></li>
            </ul>
          </div>

          <div>
            <h3 className="text-xs font-bold uppercase tracking-wider text-white">Policies</h3>
            <ul className="mt-3 space-y-2 text-sm">
              <li><Link to="/shipping-policy" className="hover:text-white">Shipping Policy</Link></li>
              <li><Link to="/return-policy" className="hover:text-white">Return &amp; Refund Policy</Link></li>
              <li><Link to="/privacy-policy" className="hover:text-white">Privacy Policy</Link></li>
              <li><Link to="/terms" className="hover:text-white">Terms &amp; Conditions</Link></li>
            </ul>
            <p className="mt-4 text-xs text-slate-500">GSTIN: {settings.gstin}</p>
          </div>
        </div>

        <div className="mt-10 flex flex-col gap-2 border-t border-slate-800 pt-6 text-xs text-slate-400 sm:flex-row sm:items-center sm:justify-between">
          <p>{settings.footer_note}</p>
          <p className="shrink-0 text-slate-300">&copy; {new Date().getFullYear()} {settings.site_name}</p>
        </div>
      </div>
    </footer>
  );
}
