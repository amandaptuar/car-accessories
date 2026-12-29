import React, { useEffect, useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { Heart, LogOut, MapPin, Package, Plus, Trash2, User } from 'lucide-react';
import { dataService } from '../../services/dataService';
import { getSupabase, isSupabaseConfigured } from '../../lib/supabase';
import { useAuth } from '../../context/AuthContext';
import { useStore } from '../../context/StoreContext';
import { SeoHead } from '../../components/SeoHead';
import { ProductCard } from '../../components/ProductCard';
import type { Address, Product } from '../../types/database';

export function CustomerDashboardPage() {
  const navigate = useNavigate();
  const { user, signOut, refreshUser } = useAuth();
  const { recentlyViewedIds, wishlistIds } = useStore();

  const [fullName, setFullName] = useState(user?.full_name || '');
  const [phone, setPhone] = useState(user?.phone || '');
  const [profileMsg, setProfileMsg] = useState<string | null>(null);
  const [newPassword, setNewPassword] = useState('');
  const [pwdMsg, setPwdMsg] = useState<string | null>(null);
  const [addresses, setAddresses] = useState<Address[]>([]);
  const [recentProducts, setRecentProducts] = useState<Product[]>([]);
  const [showAddrForm, setShowAddrForm] = useState(false);

  const [addrForm, setAddrForm] = useState({
    full_name: '',
    phone: '',
    house_flat: '',
    street: '',
    area: '',
    city: '',
    state: '',
    pin_code: '',
    country: 'India',
    is_default: true,
  });

  useEffect(() => {
    if (!user) return;
    setFullName(user.full_name);
    setPhone(user.phone || '');
    dataService.getAddresses(user.id).then(setAddresses);
    dataService.getProducts().then((all) => {
      setRecentProducts(
        recentlyViewedIds
          .map((id) => all.find((p) => p.id === id))
          .filter((x): x is Product => Boolean(x))
          .slice(0, 4)
      );
    });
  }, [user, recentlyViewedIds]);

  if (!user) {
    return (
      <div className="mx-auto max-w-xl px-4 py-16 text-center">
        <div className="rounded-xl border border-slate-200 bg-white p-8 shadow-sm">
          <h1 className="text-2xl font-bold text-slate-900">Sign In Required</h1>
          <p className="mt-2 text-sm text-slate-500">Sign in to manage your profile, saved addresses, and orders.</p>
          <Link to="/login" className="mt-5 inline-block rounded-lg bg-blue-700 px-5 py-2.5 text-sm font-semibold text-white hover:bg-blue-600">
            Customer Login
          </Link>
        </div>
      </div>
    );
  }

  const handleSaveProfile = async (e: React.FormEvent) => {
    e.preventDefault();
    await dataService.updateProfile(user.id, fullName, phone);
    await refreshUser();
    setProfileMsg('Profile updated.');
  };

  const handleChangePassword = async (e: React.FormEvent) => {
    e.preventDefault();
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) {
      setPwdMsg('Password updates require live Supabase Auth.');
      return;
    }
    const { error } = await supabase.auth.updateUser({ password: newPassword });
    setPwdMsg(error ? error.message : 'Password changed successfully.');
    if (!error) setNewPassword('');
  };

  const handleSaveAddress = async (e: React.FormEvent) => {
    e.preventDefault();
    await dataService.saveAddress({ ...addrForm, user_id: user.id });
    const next = await dataService.getAddresses(user.id);
    setAddresses(next);
    setShowAddrForm(false);
    setAddrForm({
      full_name: '',
      phone: '',
      house_flat: '',
      street: '',
      area: '',
      city: '',
      state: '',
      pin_code: '',
      country: 'India',
      is_default: false,
    });
  };

  return (
    <div className="mx-auto max-w-7xl px-4 py-8 sm:px-6">
      <SeoHead title="My Account — AutoParts Hub" description="Customer dashboard" canonicalPath="/account" noIndex />

      <div className="flex flex-col gap-3 border-b border-slate-200 pb-5 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <h1 className="text-2xl font-bold text-slate-900">Welcome, {user.full_name}</h1>
          <p className="text-sm text-slate-500">{user.email}</p>
        </div>
        <div className="flex flex-wrap gap-2">
          <Link to="/account/orders" className="inline-flex items-center gap-1.5 rounded-lg border border-slate-200 bg-white px-3.5 py-2 text-xs font-semibold text-slate-700 shadow-sm hover:border-blue-600 hover:text-blue-700">
            <Package className="h-4 w-4 text-blue-700" /> My Orders
          </Link>
          <Link to="/wishlist" className="inline-flex items-center gap-1.5 rounded-lg border border-slate-200 bg-white px-3.5 py-2 text-xs font-semibold text-slate-700 shadow-sm hover:border-blue-600 hover:text-blue-700">
            <Heart className="h-4 w-4 text-rose-500" /> Wishlist ({wishlistIds.length})
          </Link>
          <button
            type="button"
            onClick={async () => {
              await signOut();
              navigate('/');
            }}
            className="inline-flex items-center gap-1.5 rounded-lg border border-red-200 bg-red-50 px-3.5 py-2 text-xs font-semibold text-red-700 hover:bg-red-100"
          >
            <LogOut className="h-4 w-4" /> Logout
          </button>
        </div>
      </div>

      <div className="mt-6 grid grid-cols-1 gap-6 lg:grid-cols-12">
        <div className="space-y-6 lg:col-span-5">
          <form onSubmit={handleSaveProfile} className="space-y-3 rounded-xl border border-slate-200 bg-white p-5 shadow-sm">
            <h2 className="flex items-center gap-2 text-base font-bold text-slate-900">
              <User className="h-4 w-4 text-blue-700" /> Profile Information
            </h2>
            <div>
              <label className="mb-1 block text-xs font-semibold text-slate-700">Full Name</label>
              <input value={fullName} onChange={(e) => setFullName(e.target.value)} required className="h-10 w-full rounded-lg border border-slate-300 bg-white px-3 text-sm text-slate-900" />
            </div>
            <div>
              <label className="mb-1 block text-xs font-semibold text-slate-700">Phone</label>
              <input value={phone} onChange={(e) => setPhone(e.target.value)} className="h-10 w-full rounded-lg border border-slate-300 bg-white px-3 text-sm text-slate-900" />
            </div>
            <button type="submit" className="rounded-lg bg-blue-700 px-4 py-2 text-xs font-semibold text-white hover:bg-blue-600">
              Save Profile
            </button>
            {profileMsg && <p className="text-xs font-medium text-emerald-700">{profileMsg}</p>}
          </form>

          <form onSubmit={handleChangePassword} className="space-y-3 rounded-xl border border-slate-200 bg-white p-5 shadow-sm">
            <h2 className="text-base font-bold text-slate-900">Change Password</h2>
            <input
              type="password"
              minLength={8}
              required
              value={newPassword}
              onChange={(e) => setNewPassword(e.target.value)}
              placeholder="New password (min 8 chars)"
              className="h-10 w-full rounded-lg border border-slate-300 bg-white px-3 text-sm text-slate-900 placeholder:text-slate-400"
            />
            <button type="submit" className="rounded-lg border border-slate-300 bg-slate-50 px-4 py-2 text-xs font-semibold text-slate-700 hover:border-blue-600 hover:text-blue-700">
              Update Password
            </button>
            {pwdMsg && <p className="text-xs text-slate-500">{pwdMsg}</p>}
          </form>
        </div>

        <div className="lg:col-span-7">
          <div className="rounded-xl border border-slate-200 bg-white p-5 shadow-sm">
            <div className="flex items-center justify-between">
              <h2 className="flex items-center gap-2 text-base font-bold text-slate-900">
                <MapPin className="h-4 w-4 text-blue-700" /> Saved Addresses
              </h2>
              <button
                type="button"
                onClick={() => setShowAddrForm((v) => !v)}
                className="inline-flex items-center gap-1 rounded-lg bg-blue-700 px-3 py-1.5 text-xs font-semibold text-white hover:bg-blue-600"
              >
                <Plus className="h-3.5 w-3.5" /> Add Address
              </button>
            </div>

            {showAddrForm && (
              <form onSubmit={handleSaveAddress} className="mt-4 grid grid-cols-1 gap-3 rounded-lg border border-slate-200 bg-slate-50 p-4 sm:grid-cols-2">
                <input required placeholder="Full Name" value={addrForm.full_name} onChange={(e) => setAddrForm({ ...addrForm, full_name: e.target.value })} className="h-9 rounded-lg border border-slate-300 bg-white px-2.5 text-xs text-slate-900" />
                <input required placeholder="Phone" value={addrForm.phone} onChange={(e) => setAddrForm({ ...addrForm, phone: e.target.value })} className="h-9 rounded-lg border border-slate-300 bg-white px-2.5 text-xs text-slate-900" />
                <input required placeholder="House / Flat No" value={addrForm.house_flat} onChange={(e) => setAddrForm({ ...addrForm, house_flat: e.target.value })} className="h-9 rounded-lg border border-slate-300 bg-white px-2.5 text-xs text-slate-900" />
                <input required placeholder="Street" value={addrForm.street} onChange={(e) => setAddrForm({ ...addrForm, street: e.target.value })} className="h-9 rounded-lg border border-slate-300 bg-white px-2.5 text-xs text-slate-900" />
                <input required placeholder="Area" value={addrForm.area} onChange={(e) => setAddrForm({ ...addrForm, area: e.target.value })} className="h-9 rounded-lg border border-slate-300 bg-white px-2.5 text-xs text-slate-900" />
                <input required placeholder="City" value={addrForm.city} onChange={(e) => setAddrForm({ ...addrForm, city: e.target.value })} className="h-9 rounded-lg border border-slate-300 bg-white px-2.5 text-xs text-slate-900" />
                <input required placeholder="State" value={addrForm.state} onChange={(e) => setAddrForm({ ...addrForm, state: e.target.value })} className="h-9 rounded-lg border border-slate-300 bg-white px-2.5 text-xs text-slate-900" />
                <input required placeholder="PIN Code" value={addrForm.pin_code} onChange={(e) => setAddrForm({ ...addrForm, pin_code: e.target.value })} className="h-9 rounded-lg border border-slate-300 bg-white px-2.5 text-xs text-slate-900" />
                <div className="flex justify-end gap-2 sm:col-span-2">
                  <button type="button" onClick={() => setShowAddrForm(false)} className="rounded-lg border border-slate-300 bg-white px-3 py-1.5 text-xs font-medium text-slate-700">Cancel</button>
                  <button type="submit" className="rounded-lg bg-blue-700 px-3 py-1.5 text-xs font-semibold text-white">Save Address</button>
                </div>
              </form>
            )}

            <div className="mt-4 space-y-3">
              {addresses.length === 0 ? (
                <p className="text-sm text-slate-500">No saved addresses yet.</p>
              ) : (
                addresses.map((a) => (
                  <div key={a.id} className="flex items-start justify-between rounded-lg border border-slate-200 bg-slate-50 p-3.5 text-xs">
                    <div>
                      <div className="font-semibold text-slate-900">
                        {a.full_name} • {a.phone}
                      </div>
                      <div className="mt-1 text-slate-600">
                        {a.house_flat}, {a.street}, {a.area}, {a.city}, {a.state} - {a.pin_code}
                      </div>
                    </div>
                    <button
                      type="button"
                      onClick={async () => {
                        await dataService.deleteAddress(a.id);
                        setAddresses(await dataService.getAddresses(user.id));
                      }}
                      className="text-red-600 hover:text-red-700"
                    >
                      <Trash2 className="h-4 w-4" />
                    </button>
                  </div>
                ))
              )}
            </div>
          </div>
        </div>
      </div>

      {recentProducts.length > 0 && (
        <section className="mt-10">
          <h2 className="text-lg font-bold text-slate-900">Recently Viewed Products</h2>
          <div className="mt-4 grid grid-cols-2 gap-3 sm:grid-cols-4 sm:gap-4">
            {recentProducts.map((p) => (
              <ProductCard key={p.id} product={p} />
            ))}
          </div>
        </section>
      )}
    </div>
  );
}
