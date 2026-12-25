import React, { useState } from 'react';
import { Link, NavLink } from 'react-router-dom';
import {
  Heart,
  Menu,
  ShoppingCart,
  X,
} from 'lucide-react';
import { useStore } from '../context/StoreContext';

export function Header() {
  const { cartCount, wishlistIds } = useStore();
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false);

  const navLinkClass = ({ isActive }: { isActive: boolean }) =>
    `relative py-1.5 text-sm font-semibold transition ${
      isActive
        ? 'text-blue-700 after:absolute after:bottom-0 after:left-0 after:right-0 after:h-0.5 after:bg-blue-700'
        : 'text-slate-600 hover:text-slate-900'
    }`;

  return (
    <header className="sticky top-0 z-40 border-b border-slate-200 bg-white/95 backdrop-blur-sm">
      <div className="mx-auto max-w-7xl px-3 py-3 sm:px-6">
        {/* Mobile Bar: Menu on left, Wishlist & Cart on right */}
        <div className="flex items-center justify-between gap-2 md:hidden">
          <button
            type="button"
            onClick={() => setMobileMenuOpen((v) => !v)}
            className="flex h-9 w-9 shrink-0 items-center justify-center rounded-lg border border-slate-200 bg-white text-slate-700 hover:bg-slate-50"
            aria-label="Toggle navigation menu"
          >
            {mobileMenuOpen ? <X className="h-5 w-5" /> : <Menu className="h-5 w-5" />}
          </button>

          <div className="flex shrink-0 items-center gap-2">
            <Link
              to="/wishlist"
              className="relative flex h-9 items-center gap-1.5 rounded-lg border border-slate-200 bg-slate-50 px-2.5 text-xs font-semibold text-slate-700"
              aria-label="Wishlist"
            >
              <Heart className="h-4 w-4 text-slate-600" />
              <span>Wishlist</span>
              {wishlistIds.length > 0 && (
                <span className="inline-flex h-4 min-w-[16px] items-center justify-center rounded-full bg-slate-200 px-1 text-[10px] font-bold text-slate-800">
                  {wishlistIds.length}
                </span>
              )}
            </Link>

            <Link
              to="/cart"
              className="relative flex h-9 items-center gap-1.5 rounded-lg bg-blue-700 px-3 text-xs font-semibold text-white"
              aria-label="Shopping Cart"
            >
              <ShoppingCart className="h-4 w-4" />
              <span>Cart</span>
              <span className="inline-flex h-4 min-w-[16px] items-center justify-center rounded-full bg-white/20 px-1 text-[10px] font-bold text-white">
                {cartCount}
              </span>
            </Link>
          </div>
        </div>

        {/* Desktop Single-Row Navbar: Links on Left, Wishlist & Cart on Right */}
        <nav className="hidden items-center justify-between md:flex">
          <div className="flex items-center gap-7">
            <NavLink to="/" end className={navLinkClass}>
              Home
            </NavLink>
            <NavLink to="/cars" className={navLinkClass}>
              All Cars
            </NavLink>
            <NavLink to="/contact" className={navLinkClass}>
              Contact Us
            </NavLink>
          </div>

          <div className="flex items-center gap-2.5">
            <Link
              to="/wishlist"
              className="inline-flex h-9 items-center gap-1.5 rounded-lg border border-slate-200 bg-slate-50 px-3 text-xs font-semibold text-slate-700 transition hover:border-slate-300 hover:bg-slate-100"
              aria-label="Wishlist"
            >
              <Heart className="h-4 w-4 text-slate-600" />
              <span>Wishlist</span>
              {wishlistIds.length > 0 && (
                <span className="inline-flex h-5 min-w-[20px] items-center justify-center rounded-full bg-slate-200 px-1.5 text-[11px] font-bold text-slate-800">
                  {wishlistIds.length}
                </span>
              )}
            </Link>

            <Link
              to="/cart"
              className="inline-flex h-9 items-center gap-1.5 rounded-lg bg-blue-700 px-3.5 text-xs font-semibold text-white transition hover:bg-blue-800"
              aria-label="Shopping Cart"
            >
              <ShoppingCart className="h-4 w-4" />
              <span>Cart</span>
              <span className="inline-flex h-5 min-w-[20px] items-center justify-center rounded-full bg-white/20 px-1.5 text-[11px] font-bold text-white">
                {cartCount}
              </span>
            </Link>
          </div>
        </nav>
      </div>

      {/* Mobile Navigation Drawer */}
      {mobileMenuOpen && (
        <div className="border-t border-slate-200 bg-white px-4 py-3 shadow-lg md:hidden">
          <nav className="flex flex-col space-y-1">
            {[
              { to: '/', label: 'Home' },
              { to: '/cars', label: 'All Cars' },
              { to: '/contact', label: 'Contact Us' },
              { to: '/about', label: 'About Us' },
            ].map((item) => (
              <Link
                key={item.to}
                to={item.to}
                onClick={() => setMobileMenuOpen(false)}
                className="rounded-lg px-3 py-2.5 text-sm font-medium text-slate-700 hover:bg-slate-50 hover:text-blue-700"
              >
                {item.label}
              </Link>
            ))}
          </nav>
        </div>
      )}
    </header>
  );
}
