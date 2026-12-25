import React, { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { ShieldCheck } from 'lucide-react';
import { isSupabaseConfigured } from '../../lib/supabase';
import { useAuth } from '../../context/AuthContext';
import { SeoHead } from '../../components/SeoHead';

export function AdminLoginPage() {
  const navigate = useNavigate();
  const { signIn, initPreviewAdmin } = useAuth();
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(false);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);
    setLoading(true);
    try {
      const profile = await signIn(email, password);
      if (!['admin', 'super_admin', 'inventory_manager', 'order_manager'].includes(profile.role_name)) {
        throw new Error('Access denied: This account does not have administrator privileges.');
      }
      navigate('/admin');
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Admin login failed.');
    } finally {
      setLoading(false);
    }
  };

  const handlePreviewAdmin = async () => {
    setError(null);
    await initPreviewAdmin(email || 'admin@autopartshub.in', 'Store Administrator');
    navigate('/admin');
  };

  return (
    <div className="mx-auto max-w-md px-4 py-14">
      <SeoHead title="Admin Login — AutoParts Hub" description="Administrator portal" canonicalPath="/admin/login" noIndex />
      <div className="rounded-xl border border-slate-200 bg-white p-6 shadow-sm sm:p-8">
        <div className="flex items-center gap-2 text-blue-700">
          <ShieldCheck className="h-6 w-6" />
          <h1 className="text-xl font-bold text-slate-900">Admin Portal Sign In</h1>
        </div>
        <p className="mt-1 text-xs text-slate-500">
          Authorized personnel only. Customer accounts are blocked by server-side RBAC.
        </p>

        {error && <div className="mt-4 rounded-lg border border-red-200 bg-red-50 p-3 text-xs font-medium text-red-700">{error}</div>}

        <form onSubmit={handleSubmit} className="mt-5 space-y-4">
          <div>
            <label className="mb-1 block text-xs font-semibold text-slate-700">Admin Email</label>
            <input
              type="email"
              required
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              className="h-10 w-full rounded-lg border border-slate-300 bg-white px-3 text-sm text-slate-900 focus:border-blue-600 focus:outline-none focus:ring-2 focus:ring-blue-600/20"
            />
          </div>
          <div>
            <label className="mb-1 block text-xs font-semibold text-slate-700">Password</label>
            <input
              type="password"
              required
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              className="h-10 w-full rounded-lg border border-slate-300 bg-white px-3 text-sm text-slate-900 focus:border-blue-600 focus:outline-none focus:ring-2 focus:ring-blue-600/20"
            />
          </div>
          <button
            type="submit"
            disabled={loading}
            className="h-10 w-full rounded-lg bg-blue-700 text-sm font-semibold text-white transition hover:bg-blue-600 disabled:bg-slate-300"
          >
            {loading ? 'Verifying Role...' : 'Sign In to Admin'}
          </button>
        </form>

        {!isSupabaseConfigured && (
          <div className="mt-6 border-t border-slate-200 pt-4">
            <button
              type="button"
              onClick={handlePreviewAdmin}
              className="h-9 w-full rounded-lg border border-blue-200 bg-blue-50 text-xs font-semibold text-blue-700 transition hover:bg-blue-700 hover:text-white"
            >
              Enter Admin Console (Preview Session)
            </button>
          </div>
        )}
      </div>
    </div>
  );
}
