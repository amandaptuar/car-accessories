import React, { createContext, useCallback, useContext, useEffect, useState } from 'react';
import { dataService } from '../services/dataService';
import { getSupabase, hasSupabaseSessionToken, isSupabaseConfigured } from '../lib/supabase';
import type { UserProfile } from '../types/database';

interface AuthContextValue {
  user: UserProfile | null;
  loading: boolean;
  isAdmin: boolean;
  refreshUser: () => Promise<void>;
  signIn: (email: string, password: string) => Promise<UserProfile>;
  signUp: (fullName: string, email: string, password: string, phone: string) => Promise<UserProfile>;
  initPreviewAdmin: (email: string, fullName: string) => Promise<UserProfile>;
  signOut: () => Promise<void>;
}

const AuthContext = createContext<AuthContextValue | null>(null);

const ADMIN_ROLES = new Set(['admin', 'super_admin', 'inventory_manager', 'order_manager']);

export function AuthProvider({ children }: { children: React.ReactNode }) {
  const [user, setUser] = useState<UserProfile | null>(null);
  const [loading, setLoading] = useState(() => !isSupabaseConfigured || hasSupabaseSessionToken());

  const refreshUser = useCallback(async () => {
    try {
      const profile = await dataService.getCurrentUser();
      setUser(profile);
    } catch {
      setUser(null);
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    if (!isSupabaseConfigured || hasSupabaseSessionToken()) {
      refreshUser();
    }
    if (!isSupabaseConfigured || !hasSupabaseSessionToken()) return;
    let unsub: (() => void) | undefined;
    getSupabase().then((sb) => {
      if (!sb) return;
      const { data } = sb.auth.onAuthStateChange(() => {
        refreshUser();
      });
      unsub = () => data.subscription.unsubscribe();
    });
    return () => {
      unsub?.();
    };
  }, [refreshUser]);

  const signIn = async (email: string, password: string) => {
    const profile = await dataService.signIn(email, password);
    setUser(profile);
    return profile;
  };

  const signUp = async (fullName: string, email: string, password: string, phone: string) => {
    const profile = await dataService.signUp(fullName, email, password, phone);
    setUser(profile);
    return profile;
  };

  const initPreviewAdmin = async (email: string, fullName: string) => {
    const profile = await dataService.initLocalPreviewAdminSession(email, fullName);
    setUser(profile);
    return profile;
  };

  const signOut = async () => {
    await dataService.signOut();
    setUser(null);
  };

  const isAdmin = Boolean(user && ADMIN_ROLES.has(user.role_name));

  return (
    <AuthContext.Provider
      value={{ user, loading, isAdmin, refreshUser, signIn, signUp, initPreviewAdmin, signOut }}
    >
      {children}
    </AuthContext.Provider>
  );
}

export function useAuth() {
  const ctx = useContext(AuthContext);
  if (!ctx) throw new Error('useAuth must be used within AuthProvider');
  return ctx;
}
