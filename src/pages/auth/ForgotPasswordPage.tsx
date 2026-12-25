import React, { useState } from 'react';
import { Link } from 'react-router-dom';
import { dataService } from '../../services/dataService';
import { isSupabaseConfigured } from '../../lib/supabase';
import { SeoHead } from '../../components/SeoHead';

export function ForgotPasswordPage() {
  const [email, setEmail] = useState('');
  const [sent, setSent] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);
    try {
      await dataService.requestPasswordReset(email);
      setSent(true);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Unable to send reset link.');
    }
  };

  return (
    <div className="mx-auto max-w-md px-4 py-12">
      <SeoHead title="Reset Password — AutoParts Hub" description="Request a password reset email." canonicalPath="/forgot-password" noIndex />
      <div className="rounded-xl border border-slate-200 bg-white p-6 shadow-sm sm:p-8">
        <h1 className="text-2xl font-bold text-slate-900">Forgot Password</h1>
        <p className="mt-1 text-sm text-slate-500">Enter your registered email to receive a password reset link.</p>

        {error && <div className="mt-4 rounded-lg border border-red-200 bg-red-50 p-3 text-xs font-medium text-red-700">{error}</div>}
        {sent ? (
          <div className="mt-4 rounded-lg border border-emerald-200 bg-emerald-50 p-4 text-sm text-emerald-800">
            {isSupabaseConfigured
              ? 'If an account exists for that email, a reset link has been sent via Supabase Auth.'
              : 'Email reset requires live Supabase Auth SMTP configuration.'}
          </div>
        ) : (
          <form onSubmit={handleSubmit} className="mt-5 space-y-4">
            <div>
              <label className="mb-1 block text-xs font-semibold text-slate-700">Email Address</label>
              <input
                type="email"
                required
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                className="h-10 w-full rounded-lg border border-slate-300 bg-white px-3 text-sm text-slate-900 focus:border-blue-600 focus:outline-none focus:ring-2 focus:ring-blue-600/20"
              />
            </div>
            <button type="submit" className="h-10 w-full rounded-lg bg-blue-700 text-sm font-semibold text-white transition hover:bg-blue-600">
              Send Reset Link
            </button>
          </form>
        )}
        <div className="mt-5 text-center text-xs">
          <Link to="/login" className="font-semibold text-blue-700 hover:underline">Back to Login</Link>
        </div>
      </div>
    </div>
  );
}
