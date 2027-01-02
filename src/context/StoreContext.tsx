import React, { createContext, useCallback, useContext, useEffect, useMemo, useRef, useState } from 'react';
import { dataService } from '../services/dataService';
import { SEED_SETTINGS } from '../data/lightCatalog';
import type { Coupon, Product, WebsiteSettings } from '../types/database';

export interface CartEntry {
  productId: string;
  quantity: number;
}

interface StoreContextValue {
  settings: WebsiteSettings;
  refreshSettings: () => Promise<void>;
  cartEntries: CartEntry[];
  cartProducts: { product: Product; quantity: number }[];
  cartCount: number;
  cartLoading: boolean;
  appliedCoupon: Coupon | null;
  setAppliedCoupon: (coupon: Coupon | null) => void;
  addToCart: (product: Product, qty?: number) => { ok: boolean; error?: string };
  updateCartQty: (product: Product, qty: number) => { ok: boolean; error?: string };
  removeFromCart: (productId: string) => void;
  clearCart: () => void;
  wishlistIds: string[];
  toggleWishlist: (productId: string) => Promise<void>;
  recentlyViewedIds: string[];
  recordProductView: (productId: string) => void;
  recentSearches: string[];
  recordSearch: (term: string) => void;
  clearSearchHistory: () => void;
}

const StoreContext = createContext<StoreContextValue | null>(null);

const CART_KEY = 'aph_cart_v1';
const WISHLIST_KEY = 'aph_wishlist_v1';
const RECENT_VIEW_KEY = 'aph_recent_viewed_v1';
const RECENT_SEARCH_KEY = 'aph_recent_searches_v1';

export function StoreProvider({ children }: { children: React.ReactNode }) {
  const [settings, setSettings] = useState<WebsiteSettings>(SEED_SETTINGS);
  const [productMap, setProductMap] = useState<Map<string, Product>>(() => new Map());
  const loadedFullCatalogRef = useRef(false);
  const [appliedCoupon, setAppliedCoupon] = useState<Coupon | null>(null);

  // Strictly localStorage-backed Cart & Wishlist (never persisted to Supabase)
  const [cartEntries, setCartEntries] = useState<CartEntry[]>(() => {
    try {
      return JSON.parse(localStorage.getItem(CART_KEY) || '[]');
    } catch {
      return [];
    }
  });
  const [cartLoading, setCartLoading] = useState<boolean>(() => {
    try {
      const saved = JSON.parse(localStorage.getItem(CART_KEY) || '[]');
      return Array.isArray(saved) && saved.length > 0;
    } catch {
      return false;
    }
  });

  const [wishlistIds, setWishlistIds] = useState<string[]>(() => {
    try {
      return JSON.parse(localStorage.getItem(WISHLIST_KEY) || localStorage.getItem('aph_guest_wishlist_v1') || '[]');
    } catch {
      return [];
    }
  });

  const [recentlyViewedIds, setRecentlyViewedIds] = useState<string[]>(() => {
    try {
      return JSON.parse(localStorage.getItem(RECENT_VIEW_KEY) || '[]');
    } catch {
      return [];
    }
  });

  const [recentSearches, setRecentSearches] = useState<string[]>(() => {
    try {
      return JSON.parse(localStorage.getItem(RECENT_SEARCH_KEY) || '[]');
    } catch {
      return [];
    }
  });

  const loadProductsIntoCache = useCallback(async () => {
    try {
      const ids = Array.from(new Set(cartEntriesRef.current.map((c) => c.productId)));
      if (ids.length === 0) return;
      const prods = await dataService.getProductsByIds(ids);
      loadedFullCatalogRef.current = true;
      setProductMap((prev) => {
        const next = new Map(prev);
        for (const p of prods) next.set(p.id, p);
        return next;
      });
    } finally {
      setCartLoading(false);
    }
  }, []);

  const refreshSettings = useCallback(async () => {
    try {
      const s = await dataService.getWebsiteSettings();
      setSettings(s);
      if (loadedFullCatalogRef.current) {
        await loadProductsIntoCache();
      }
    } catch {
      // Keep defaults
    }
  }, [loadProductsIntoCache]);

  // Only fetch settings on mount; only load catalog when cart already has saved items
  useEffect(() => {
    refreshSettings();
    if (cartEntries.length > 0 && !loadedFullCatalogRef.current) {
      loadProductsIntoCache();
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  const cartEntriesRef = useRef<CartEntry[]>(cartEntries);
  useEffect(() => {
    cartEntriesRef.current = cartEntries;
    localStorage.setItem(CART_KEY, JSON.stringify(cartEntries));
  }, [cartEntries]);

  useEffect(() => {
    localStorage.setItem(WISHLIST_KEY, JSON.stringify(wishlistIds));
  }, [wishlistIds]);

  const addToCart = useCallback(
    (product: Product, qty = 1): { ok: boolean; error?: string } => {
      const stock = product.inventory.stock_quantity;
      if (stock <= 0) {
        return { ok: false, error: 'This part is currently out of stock.' };
      }
      const existing = cartEntriesRef.current.find((c) => c.productId === product.id);
      const nextQty = (existing?.quantity || 0) + qty;
      if (nextQty > stock) {
        return { ok: false, error: `Only ${stock} unit(s) available in stock.` };
      }

      setProductMap((prev) => {
        if (prev.get(product.id) === product) return prev;
        const next = new Map(prev);
        next.set(product.id, product);
        return next;
      });

      setCartEntries((prev) => {
        const cur = prev.find((c) => c.productId === product.id);
        const qtyToSet = (cur?.quantity || 0) + qty;
        if (cur) {
          return prev.map((c) => (c.productId === product.id ? { ...c, quantity: Math.min(stock, qtyToSet) } : c));
        }
        return [...prev, { productId: product.id, quantity: qty }];
      });
      return { ok: true };
    },
    []
  );

  const updateCartQty = useCallback((product: Product, qty: number): { ok: boolean; error?: string } => {
    if (qty <= 0) {
      setCartEntries((prev) => prev.filter((c) => c.productId !== product.id));
      return { ok: true };
    }
    const stock = product.inventory.stock_quantity;
    if (qty > stock) {
      return { ok: false, error: `Maximum available quantity is ${stock}.` };
    }
    setProductMap((prev) => {
      const next = new Map(prev);
      next.set(product.id, product);
      return next;
    });
    setCartEntries((prev) => prev.map((c) => (c.productId === product.id ? { ...c, quantity: qty } : c)));
    return { ok: true };
  }, []);

  const removeFromCart = useCallback((productId: string) => {
    setCartEntries((prev) => prev.filter((c) => c.productId !== productId));
  }, []);

  const clearCart = useCallback(() => {
    setCartEntries([]);
    setAppliedCoupon(null);
  }, []);

  const toggleWishlist = useCallback(async (productId: string) => {
    setWishlistIds((prev) =>
      prev.includes(productId) ? prev.filter((id) => id !== productId) : [...prev, productId]
    );
  }, []);

  const recordProductView = useCallback((productId: string) => {
    setRecentlyViewedIds((prev) => {
      const next = [productId, ...prev.filter((id) => id !== productId)].slice(0, 8);
      localStorage.setItem(RECENT_VIEW_KEY, JSON.stringify(next));
      return next;
    });
  }, []);

  const recordSearch = useCallback((term: string) => {
    const clean = term.trim();
    if (!clean) return;
    setRecentSearches((prev) => {
      const next = [clean, ...prev.filter((s) => s.toLowerCase() !== clean.toLowerCase())].slice(0, 6);
      localStorage.setItem(RECENT_SEARCH_KEY, JSON.stringify(next));
      return next;
    });
  }, []);

  const clearSearchHistory = useCallback(() => {
    setRecentSearches([]);
    localStorage.removeItem(RECENT_SEARCH_KEY);
  }, []);

  const cartProducts = useMemo(
    () =>
      cartEntries
        .map((entry) => {
          const product = productMap.get(entry.productId);
          return product ? { product, quantity: entry.quantity } : null;
        })
        .filter((x): x is { product: Product; quantity: number } => Boolean(x)),
    [cartEntries, productMap]
  );

  const cartCount = useMemo(
    () => cartEntries.reduce((sum, c) => sum + c.quantity, 0),
    [cartEntries]
  );

  const value = useMemo<StoreContextValue>(
    () => ({
      settings,
      refreshSettings,
      cartEntries,
      cartProducts,
      cartCount,
      cartLoading,
      appliedCoupon,
      setAppliedCoupon,
      addToCart,
      updateCartQty,
      removeFromCart,
      clearCart,
      wishlistIds,
      toggleWishlist,
      recentlyViewedIds,
      recordProductView,
      recentSearches,
      recordSearch,
      clearSearchHistory,
    }),
    [
      settings,
      refreshSettings,
      cartEntries,
      cartProducts,
      cartCount,
      cartLoading,
      appliedCoupon,
      addToCart,
      updateCartQty,
      removeFromCart,
      clearCart,
      wishlistIds,
      toggleWishlist,
      recentlyViewedIds,
      recordProductView,
      recentSearches,
      recordSearch,
      clearSearchHistory,
    ]
  );

  return <StoreContext.Provider value={value}>{children}</StoreContext.Provider>;
}

export function useStore() {
  const ctx = useContext(StoreContext);
  if (!ctx) throw new Error('useStore must be used inside StoreProvider');
  return ctx;
}
