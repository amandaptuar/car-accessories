import { getSupabase, hasSupabaseSessionToken, isSupabaseConfigured, STORAGE_BUCKET } from '../lib/supabase';
import { validateImageFile } from '../lib/imageValidation';
import { filterProductsByVehicle, type VehicleSelectionFilter } from '../lib/compatibility';
import { calculateCouponDiscount } from '../lib/pricing';
import { searchProducts } from '../lib/search';
import {
  adjustInventoryLocal,
  loadCarsLight,
  loadCategoriesLight,
  loadCurrentUserLight,
  loadPreviewDb,
  loadSettingsLight,
  newId,
  placeOrderLocal,
  savePreviewDb,
  updateOrderStatusLocal,
  updateShipmentLocal,
} from './localStore';
import type {
  Address,
  Car,
  CarGeneration,
  CarVariant,
  Category,
  Coupon,
  InventoryTransaction,
  Order,
  OrderStatus,
  Product,
  ProductCompatibility,
  ReturnRequest,
  Review,
  Shipment,
  ShippingRule,
  Subcategory,
  SupportRequest,
  UserProfile,
  VehicleConfiguration,
  WebsiteSettings,
} from '../types/database';

const PRODUCT_LIST_SELECT: string =
  'id,name,slug,description,internal_sku,oem_number,manufacturer_part_number,category_id,subcategory_id,brand,purchase_price,selling_price,discount_percent,gst_rate,return_eligible,return_window_days,product_type,status,is_featured,is_demo,popularity_score,created_at,categories(name,slug),subcategories(name),product_images(id,product_id,image_url,alt_text,is_primary,sort_order),inventory(id,product_id,stock_quantity,reserved_quantity,min_stock_level,warehouse_location,updated_at)';
const PRODUCT_COMPAT_CAR_SELECT: string = `${PRODUCT_LIST_SELECT},product_compatibility!inner(id,product_id,car_id,generation_id,variant_id,year_from,year_to,fuel_type,engine_spec,notes,is_verified,cars(name,slug),car_generations(name),car_variants(name))`;
const PRODUCT_COMPAT_ALL_SELECT: string = `${PRODUCT_LIST_SELECT},product_compatibility(id,product_id,car_id,generation_id,variant_id,year_from,year_to,fuel_type,is_verified,cars(name,slug),car_variants(name))`;
const PRODUCT_FULL_SELECT: string =
  '*,categories(name,slug),subcategories(name),product_images(*),inventory(*),product_compatibility(*,cars(name,slug),car_generations(name),car_variants(name))';

const CACHE_TTL_MS = 120_000;
const queryCache = {
  settings: null as { ts: number; data: WebsiteSettings } | null,
  cars: new Map<string, { ts: number; data: Car[] }>(),
  carDetails: new Map<string, { ts: number; data: { car: Car; generations: CarGeneration[]; variants: CarVariant[]; configurations: VehicleConfiguration[] } | null }>(),
  categories: new Map<string, { ts: number; data: { categories: Category[]; subcategories: Subcategory[] } }>(),
  categoryCounts: null as { ts: number; data: { total: number; counts: Record<string, number> } } | null,
  productsAll: new Map<string, { ts: number; data: Product[] }>(),
  productsByCar: new Map<string, { ts: number; data: Product[] }>(),
  productBySlug: new Map<string, { ts: number; data: Product | null }>(),
};

function isFresh(entry: { ts: number } | null | undefined): boolean {
  return Boolean(entry && Date.now() - entry.ts < CACHE_TTL_MS);
}

export function invalidateCatalogCache(): void {
  queryCache.settings = null;
  queryCache.cars.clear();
  queryCache.carDetails.clear();
  queryCache.categories.clear();
  queryCache.categoryCounts = null;
  queryCache.productsAll.clear();
  queryCache.productsByCar.clear();
  queryCache.productBySlug.clear();
}

function mapProductRow(row: Record<string, unknown>): Product {
  const imgs = Array.isArray(row.product_images) ? row.product_images : [];
  const invRaw = Array.isArray(row.inventory) ? row.inventory[0] : row.inventory;
  const compRaw = Array.isArray(row.product_compatibility) ? row.product_compatibility : [];
  const catRaw = row.categories as { name?: string; slug?: string } | undefined;
  const subRaw = row.subcategories as { name?: string } | undefined;

  return {
    id: String(row.id),
    name: String(row.name),
    slug: String(row.slug),
    description: String(row.description || ''),
    internal_sku: String(row.internal_sku),
    oem_number: (row.oem_number as string) || null,
    manufacturer_part_number: (row.manufacturer_part_number as string) || null,
    category_id: String(row.category_id),
    category_name: catRaw?.name,
    category_slug: catRaw?.slug,
    subcategory_id: (row.subcategory_id as string) || null,
    subcategory_name: subRaw?.name || null,
    brand: String(row.brand),
    purchase_price: Number(row.purchase_price || 0),
    selling_price: Number(row.selling_price || 0),
    discount_percent: Number(row.discount_percent || 0),
    gst_rate: Number(row.gst_rate ?? 18),
    weight_grams: row.weight_grams ? Number(row.weight_grams) : null,
    dimensions_cm: (row.dimensions_cm as string) || null,
    material: (row.material as string) || null,
    warranty_info: (row.warranty_info as string) || null,
    return_eligible: Boolean(row.return_eligible),
    return_window_days: Number(row.return_window_days ?? 7),
    product_type: String(row.product_type || 'OEM Equivalent'),
    specifications: (row.specifications as Record<string, string>) || {},
    status: (row.status as Product['status']) || 'active',
    is_featured: Boolean(row.is_featured),
    is_demo: Boolean(row.is_demo),
    popularity_score: Number(row.popularity_score || 0),
    created_at: String(row.created_at || new Date().toISOString()),
    images: imgs
      .map((im: Record<string, unknown>) => ({
        id: String(im.id),
        product_id: String(im.product_id),
        image_url: String(im.image_url),
        alt_text: (im.alt_text as string) || null,
        is_primary: Boolean(im.is_primary),
        sort_order: Number(im.sort_order || 0),
      }))
      .sort((a, b) => Number(b.is_primary) - Number(a.is_primary) || a.sort_order - b.sort_order),
    inventory: invRaw
      ? {
          id: String((invRaw as Record<string, unknown>).id),
          product_id: String((invRaw as Record<string, unknown>).product_id),
          stock_quantity: Number((invRaw as Record<string, unknown>).stock_quantity ?? 0),
          reserved_quantity: Number((invRaw as Record<string, unknown>).reserved_quantity ?? 0),
          min_stock_level: Number((invRaw as Record<string, unknown>).min_stock_level ?? 5),
          warehouse_location: ((invRaw as Record<string, unknown>).warehouse_location as string) || 'Main Warehouse',
          updated_at: String((invRaw as Record<string, unknown>).updated_at || ''),
        }
      : {
          id: '',
          product_id: String(row.id),
          stock_quantity: 0,
          reserved_quantity: 0,
          min_stock_level: 5,
          warehouse_location: 'Main Warehouse',
          updated_at: '',
        },
    compatibility: (() => {
      const seen = new Set<string>();
      const out: ProductCompatibility[] = [];
      for (const c of compRaw as Record<string, unknown>[]) {
        const mapped: ProductCompatibility = {
          id: String(c.id),
          product_id: String(c.product_id),
          car_id: String(c.car_id),
          car_name: (c.cars as { name?: string } | undefined)?.name,
          car_slug: (c.cars as { slug?: string } | undefined)?.slug,
          generation_id: (c.generation_id as string) || null,
          generation_name: (c.car_generations as { name?: string } | undefined)?.name || null,
          variant_id: (c.variant_id as string) || null,
          variant_name: (c.car_variants as { name?: string } | undefined)?.name || null,
          year_from: c.year_from ? Number(c.year_from) : null,
          year_to: c.year_to ? Number(c.year_to) : null,
          fuel_type: (c.fuel_type as string) || null,
          engine_spec: (c.engine_spec as string) || null,
          notes: (c.notes as string) || null,
          is_verified: Boolean(c.is_verified),
        };
        const dedupKey = `${mapped.car_id}|${mapped.variant_id || ''}|${mapped.year_from || ''}|${mapped.year_to || ''}|${mapped.notes || ''}`;
        if (!seen.has(dedupKey)) {
          seen.add(dedupKey);
          out.push(mapped);
        }
      }
      return out;
    })(),
  };
}

export const dataService = {
  // ---------------- AUTH ----------------
  async getCurrentUser(): Promise<UserProfile | null> {
    if (!isSupabaseConfigured) {
      return loadCurrentUserLight();
    }
    if (!hasSupabaseSessionToken()) {
      return null;
    }
    const supabase = await getSupabase();
    if (!supabase) return null;
    const { data: sessionData } = await supabase.auth.getUser();
    if (!sessionData.user) return null;
    const { data: profile } = await supabase
      .from('users')
      .select('*, roles(name)')
      .eq('id', sessionData.user.id)
      .single();
    if (!profile) return null;
    return {
      id: profile.id,
      role_id: profile.role_id,
      role_name: (profile.roles as { name: UserProfile['role_name'] })?.name || 'customer',
      full_name: profile.full_name,
      email: profile.email,
      phone: profile.phone,
      is_active: profile.is_active,
      created_at: profile.created_at,
    };
  },

  async signIn(email: string, password: string): Promise<UserProfile> {
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) {
      const db = await loadPreviewDb();
      const user = db.users.find((u) => u.email.toLowerCase() === email.trim().toLowerCase());
      if (!user || user.passwordHash !== btoa(password)) {
        throw new Error('Invalid email or password.');
      }
      if (!user.is_active) throw new Error('Account has been deactivated.');
      db.currentUserId = user.id;
      savePreviewDb(db);
      return user;
    }
    const { data, error } = await supabase.auth.signInWithPassword({ email, password });
    if (error) throw error;
    const profile = await this.getCurrentUser();
    if (!profile) throw new Error('User profile missing.');
    if (!profile.is_active) {
      await supabase.auth.signOut();
      throw new Error('Account is deactivated. Contact support.');
    }
    return profile;
  },

  async signUp(fullName: string, email: string, password: string, phone: string): Promise<UserProfile> {
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) {
      const db = await loadPreviewDb();
      if (db.users.some((u) => u.email.toLowerCase() === email.trim().toLowerCase())) {
        throw new Error('An account with this email already exists.');
      }
      const user: UserProfile & { passwordHash?: string } = {
        id: newId('usr'),
        role_id: 1,
        role_name: 'customer',
        full_name: fullName.trim(),
        email: email.trim().toLowerCase(),
        phone: phone.trim() || null,
        is_active: true,
        created_at: new Date().toISOString(),
        passwordHash: btoa(password),
      };
      db.users.push(user);
      db.currentUserId = user.id;
      savePreviewDb(db);
      return user;
    }
    const { error } = await supabase.auth.signUp({
      email: email.trim(),
      password,
      options: { data: { full_name: fullName.trim(), phone: phone.trim() } },
    });
    if (error) throw error;
    const profile = await this.getCurrentUser();
    if (!profile) {
      throw new Error('Registration succeeded. Please verify your email if confirmation is enabled.');
    }
    return profile;
  },

  async initLocalPreviewAdminSession(email: string, fullName: string): Promise<UserProfile> {
    if (isSupabaseConfigured) {
      throw new Error('Preview admin session is only available when Supabase env vars are not configured.');
    }
    const db = await loadPreviewDb();
    let admin = db.users.find((u) => u.role_name === 'super_admin');
    if (!admin) {
      admin = {
        id: newId('adm'),
        role_id: 3,
        role_name: 'super_admin',
        full_name: fullName.trim() || 'Store Administrator',
        email: email.trim().toLowerCase() || 'admin@autopartshub.in',
        phone: null,
        is_active: true,
        created_at: new Date().toISOString(),
      };
      db.users.push(admin);
    }
    db.currentUserId = admin.id;
    savePreviewDb(db);
    return admin;
  },

  async signOut(): Promise<void> {
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) {
      const db = await loadPreviewDb();
      db.currentUserId = null;
      savePreviewDb(db);
      return;
    }
    await supabase.auth.signOut();
  },

  async requestPasswordReset(email: string): Promise<void> {
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) {
      return; // Preview mode displays clear info banner
    }
    const { error } = await supabase.auth.resetPasswordForEmail(email, {
      redirectTo: `${window.location.origin}/login`,
    });
    if (error) throw error;
  },

  async updateProfile(userId: string, fullName: string, phone: string): Promise<void> {
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) {
      const db = await loadPreviewDb();
      const user = db.users.find((u) => u.id === userId);
      if (user) {
        user.full_name = fullName;
        user.phone = phone;
        savePreviewDb(db);
      }
      return;
    }
    const { error } = await supabase.from('users').update({ full_name: fullName, phone }).eq('id', userId);
    if (error) throw error;
  },

  // ---------------- SETTINGS ----------------
  async getWebsiteSettings(): Promise<WebsiteSettings> {
    if (!isSupabaseConfigured) {
      return loadSettingsLight();
    }
    if (isFresh(queryCache.settings)) return queryCache.settings!.data;
    const supabase = await getSupabase();
    if (!supabase) return loadSettingsLight();
    const { data, error } = await supabase.from('website_settings').select('*').eq('id', 1).single();
    if (error || !data) return loadSettingsLight();
    const result = data as WebsiteSettings;
    queryCache.settings = { ts: Date.now(), data: result };
    return result;
  },

  async updateWebsiteSettings(updates: Partial<WebsiteSettings>): Promise<WebsiteSettings> {
    invalidateCatalogCache();
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) {
      const db = await loadPreviewDb();
      db.settings = { ...db.settings, ...updates };
      savePreviewDb(db);
      return db.settings;
    }
    const { data, error } = await supabase
      .from('website_settings')
      .update({ ...updates, updated_at: new Date().toISOString() })
      .eq('id', 1)
      .select()
      .single();
    if (error) throw error;
    return data as WebsiteSettings;
  },

  // ---------------- CARS & CONFIGURATIONS ----------------
  async getCars(includeInactive = false): Promise<Car[]> {
    const cacheKey = includeInactive ? 'all' : 'active';
    const cached = queryCache.cars.get(cacheKey);
    if (isSupabaseConfigured && isFresh(cached)) return cached!.data;

    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) {
      const cars = loadCarsLight();
      return (includeInactive ? cars : cars.filter((c) => c.is_active)).sort(
        (a, b) => a.display_order - b.display_order
      );
    }
    let query = supabase.from('cars').select('*').order('display_order', { ascending: true });
    if (!includeInactive) query = query.eq('is_active', true);
    const { data, error } = await query;
    if (error) throw error;
    const result = (data || []) as Car[];
    queryCache.cars.set(cacheKey, { ts: Date.now(), data: result });
    return result;
  },

  async getCarDetailsBySlug(slug: string): Promise<{
    car: Car;
    generations: CarGeneration[];
    variants: CarVariant[];
    configurations: VehicleConfiguration[];
  } | null> {
    if (isSupabaseConfigured) {
      const cached = queryCache.carDetails.get(slug);
      if (isFresh(cached)) return cached!.data;
    }
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) {
      const db = await loadPreviewDb();
      const car = db.cars.find((c) => c.slug === slug && c.is_active);
      if (!car) return null;
      return {
        car,
        generations: db.generations.filter((g) => g.car_id === car.id && g.is_active),
        variants: db.variants.filter((v) => v.car_id === car.id && v.is_active),
        configurations: db.configurations.filter((cfg) => cfg.car_id === car.id && cfg.is_active),
      };
    }
    const { data: car, error } = await supabase.from('cars').select('*').eq('slug', slug).single();
    if (error || !car) return null;
    const [gens, vars, cfgs] = await Promise.all([
      supabase.from('car_generations').select('*').eq('car_id', car.id).order('year_from', { ascending: true }),
      supabase.from('car_variants').select('*').eq('car_id', car.id).order('name', { ascending: true }),
      supabase.from('vehicle_configurations').select('*').eq('car_id', car.id).order('model_year', { ascending: false }),
    ]);
    const result = {
      car: car as Car,
      generations: (gens.data || []) as CarGeneration[],
      variants: (vars.data || []) as CarVariant[],
      configurations: (cfgs.data || []) as VehicleConfiguration[],
    };
    queryCache.carDetails.set(slug, { ts: Date.now(), data: result });
    return result;
  },

  async upsertCar(carInput: Partial<Car> & { name: string; slug: string; image_url: string; year_start: number }): Promise<Car> {
    invalidateCatalogCache();
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) {
      const db = await loadPreviewDb();
      if (carInput.id) {
        const idx = db.cars.findIndex((c) => c.id === carInput.id);
        if (idx >= 0) {
          db.cars[idx] = { ...db.cars[idx], ...carInput };
          savePreviewDb(db);
          return db.cars[idx];
        }
      }
      const created: Car = {
        id: newId('car'),
        name: carInput.name,
        slug: carInput.slug,
        body_type: carInput.body_type || 'Hatchback',
        image_url: carInput.image_url,
        summary: carInput.summary || null,
        year_start: carInput.year_start,
        year_end: carInput.year_end ?? null,
        is_discontinued: Boolean(carInput.is_discontinued),
        is_active: carInput.is_active ?? true,
        display_order: carInput.display_order ?? db.cars.length + 1,
      };
      db.cars.push(created);
      savePreviewDb(db);
      return created;
    }
    if (carInput.id) {
      const { data, error } = await supabase.from('cars').update(carInput).eq('id', carInput.id).select().single();
      if (error) throw error;
      return data as Car;
    }
    const { data, error } = await supabase.from('cars').insert(carInput).select().single();
    if (error) throw error;
    return data as Car;
  },

  async deleteCar(carId: string): Promise<void> {
    invalidateCatalogCache();
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) {
      const db = await loadPreviewDb();
      db.cars = db.cars.filter((c) => c.id !== carId);
      savePreviewDb(db);
      return;
    }
    const { error } = await supabase.from('cars').delete().eq('id', carId);
    if (error) throw error;
  },

  async addGeneration(gen: Omit<CarGeneration, 'id'>): Promise<CarGeneration> {
    invalidateCatalogCache();
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) {
      const db = await loadPreviewDb();
      const created: CarGeneration = { id: newId('gen'), ...gen };
      db.generations.push(created);
      savePreviewDb(db);
      return created;
    }
    const { data, error } = await supabase.from('car_generations').insert(gen).select().single();
    if (error) throw error;
    return data as CarGeneration;
  },

  async addVariant(variant: Omit<CarVariant, 'id'>): Promise<CarVariant> {
    invalidateCatalogCache();
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) {
      const db = await loadPreviewDb();
      const created: CarVariant = { id: newId('var'), ...variant };
      db.variants.push(created);
      savePreviewDb(db);
      return created;
    }
    const { data, error } = await supabase.from('car_variants').insert(variant).select().single();
    if (error) throw error;
    return data as CarVariant;
  },

  async getAllGenerationsAndVariants(): Promise<{ generations: CarGeneration[]; variants: CarVariant[] }> {
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) {
      const db = await loadPreviewDb();
      return { generations: db.generations, variants: db.variants };
    }
    const [g, v] = await Promise.all([
      supabase.from('car_generations').select('*').order('year_from', { ascending: true }),
      supabase.from('car_variants').select('*').order('name', { ascending: true }),
    ]);
    return {
      generations: (g.data || []) as CarGeneration[],
      variants: (v.data || []) as CarVariant[],
    };
  },

  // ---------------- CATEGORIES & SUBCATEGORIES ----------------
  async getCategories(includeInactive = false): Promise<{ categories: Category[]; subcategories: Subcategory[] }> {
    const cacheKey = includeInactive ? 'all' : 'active';
    const cached = queryCache.categories.get(cacheKey);
    if (isSupabaseConfigured && isFresh(cached)) return cached!.data;

    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) {
      const db = loadCategoriesLight();
      const cats = (includeInactive ? db.categories : db.categories.filter((c) => c.is_active)).sort(
        (a, b) => a.display_order - b.display_order
      );
      const subs = (includeInactive ? db.subcategories : db.subcategories.filter((s) => s.is_active)).sort(
        (a, b) => a.display_order - b.display_order
      );
      return { categories: cats, subcategories: subs };
    }
    let catQ = supabase.from('categories').select('*').order('display_order', { ascending: true });
    let subQ = supabase.from('subcategories').select('*').order('display_order', { ascending: true });
    if (!includeInactive) {
      catQ = catQ.eq('is_active', true);
      subQ = subQ.eq('is_active', true);
    }
    const [cats, subs] = await Promise.all([catQ, subQ]);
    const result = {
      categories: (cats.data || []) as Category[],
      subcategories: (subs.data || []) as Subcategory[],
    };
    queryCache.categories.set(cacheKey, { ts: Date.now(), data: result });
    return result;
  },

  async getCategoryCounts(): Promise<{ total: number; counts: Record<string, number> }> {
    if (isSupabaseConfigured && isFresh(queryCache.categoryCounts)) {
      return queryCache.categoryCounts!.data;
    }
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) {
      const db = await loadPreviewDb();
      const counts: Record<string, number> = {};
      const active = db.products.filter((p) => p.status === 'active');
      for (const p of active) counts[p.category_id] = (counts[p.category_id] || 0) + 1;
      return { total: active.length, counts };
    }
    const { data, error } = await supabase
      .from('products')
      .select('id, category_id')
      .eq('status', 'active')
      .range(0, 1999);
    if (error) throw error;
    const counts: Record<string, number> = {};
    for (const r of data || []) {
      const cid = String(r.category_id);
      counts[cid] = (counts[cid] || 0) + 1;
    }
    const result = { total: (data || []).length, counts };
    queryCache.categoryCounts = { ts: Date.now(), data: result };
    return result;
  },

  async upsertCategory(cat: Partial<Category> & { name: string; slug: string }): Promise<Category> {
    invalidateCatalogCache();
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) {
      const db = await loadPreviewDb();
      if (cat.id) {
        const idx = db.categories.findIndex((c) => c.id === cat.id);
        if (idx >= 0) {
          db.categories[idx] = { ...db.categories[idx], ...cat };
          savePreviewDb(db);
          return db.categories[idx];
        }
      }
      const created: Category = {
        id: newId('cat'),
        name: cat.name,
        slug: cat.slug,
        description: cat.description || null,
        image_url: cat.image_url || null,
        icon_name: cat.icon_name || 'Wrench',
        display_order: cat.display_order ?? db.categories.length + 1,
        is_active: cat.is_active ?? true,
      };
      db.categories.push(created);
      savePreviewDb(db);
      return created;
    }
    if (cat.id) {
      const { data, error } = await supabase.from('categories').update(cat).eq('id', cat.id).select().single();
      if (error) throw error;
      return data as Category;
    }
    const { data, error } = await supabase.from('categories').insert(cat).select().single();
    if (error) throw error;
    return data as Category;
  },

  async deleteCategory(catId: string): Promise<void> {
    invalidateCatalogCache();
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) {
      const db = await loadPreviewDb();
      db.categories = db.categories.filter((c) => c.id !== catId);
      db.subcategories = db.subcategories.filter((s) => s.category_id !== catId);
      savePreviewDb(db);
      return;
    }
    const { error } = await supabase.from('categories').delete().eq('id', catId);
    if (error) throw error;
  },

  async addSubcategory(sub: Omit<Subcategory, 'id'>): Promise<Subcategory> {
    invalidateCatalogCache();
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) {
      const db = await loadPreviewDb();
      const created: Subcategory = { id: newId('sub'), ...sub };
      db.subcategories.push(created);
      savePreviewDb(db);
      return created;
    }
    const { data, error } = await supabase.from('subcategories').insert(sub).select().single();
    if (error) throw error;
    return data as Subcategory;
  },

  // ---------------- PRODUCTS & SEARCH ----------------
  async getProducts(options?: {
    includeAllStatuses?: boolean;
    categoryId?: string;
    categorySlug?: string;
    vehicle?: VehicleSelectionFilter;
    searchQuery?: string;
  }): Promise<Product[]> {
    let list: Product[] = [];
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) {
      const db = await loadPreviewDb();
      list = db.products.map((p) => {
        const cat = db.categories.find((c) => c.id === p.category_id);
        const sub = db.subcategories.find((s) => s.id === p.subcategory_id);
        return {
          ...p,
          category_name: cat?.name || p.category_name,
          category_slug: cat?.slug || p.category_slug,
          subcategory_name: sub?.name || p.subcategory_name,
          compatibility: p.compatibility.map((cmp) => {
            const car = db.cars.find((c) => c.id === cmp.car_id);
            const gen = db.generations.find((g) => g.id === cmp.generation_id);
            const varnt = db.variants.find((v) => v.id === cmp.variant_id);
            return {
              ...cmp,
              car_name: car?.name || cmp.car_name,
              car_slug: car?.slug || cmp.car_slug,
              generation_name: gen?.name || cmp.generation_name || null,
              variant_name: varnt?.name || cmp.variant_name || null,
            };
          }),
        };
      });
    } else if (options?.vehicle?.carId && !options?.includeAllStatuses) {
      const carKey = options.vehicle.carId;
      const cachedCar = queryCache.productsByCar.get(carKey);
      if (isFresh(cachedCar)) {
        list = cachedCar!.data;
      } else {
        const { data, error } = await supabase
          .from('products')
          .select(PRODUCT_COMPAT_CAR_SELECT)
          .eq('status', 'active')
          .eq('product_compatibility.car_id', carKey)
          .range(0, 1999);
        if (error) throw error;
        list = ((data || []) as unknown as Record<string, unknown>[]).map((row) => mapProductRow(row));
        queryCache.productsByCar.set(carKey, { ts: Date.now(), data: list });
      }
    } else {
      const cacheKey = options?.includeAllStatuses ? 'all' : 'active';
      const cachedAll = queryCache.productsAll.get(cacheKey);
      if (isFresh(cachedAll)) {
        list = cachedAll!.data;
      } else {
        let query = supabase
          .from('products')
          .select(options?.includeAllStatuses ? PRODUCT_FULL_SELECT : PRODUCT_COMPAT_ALL_SELECT)
          .range(0, 1999);
        if (!options?.includeAllStatuses) {
          query = query.eq('status', 'active');
        }
        const { data, error } = await query;
        if (error) throw error;
        list = ((data || []) as unknown as Record<string, unknown>[]).map((row) => mapProductRow(row));
        queryCache.productsAll.set(cacheKey, { ts: Date.now(), data: list });
      }
    }

    if (!options?.includeAllStatuses) {
      list = list.filter((p) => p.status === 'active');
    }
    if (options?.categoryId) {
      list = list.filter((p) => p.category_id === options.categoryId);
    }
    if (options?.categorySlug) {
      list = list.filter((p) => p.category_slug === options.categorySlug);
    }
    if (options?.vehicle) {
      list = filterProductsByVehicle(list, options.vehicle);
    }
    if (options?.searchQuery && options.searchQuery.trim()) {
      list = searchProducts(list, options.searchQuery);
    }
    return list;
  },

  async getProductBySlug(slug: string): Promise<Product | null> {
    if (isSupabaseConfigured) {
      const cached = queryCache.productBySlug.get(slug);
      if (isFresh(cached)) return cached!.data;
    }
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) {
      const all = await this.getProducts({ includeAllStatuses: false });
      return all.find((p) => p.slug === slug) || null;
    }
    const { data, error } = await supabase
      .from('products')
      .select(PRODUCT_FULL_SELECT)
      .eq('status', 'active')
      .eq('slug', slug)
      .maybeSingle();
    if (error || !data) return null;
    const mapped = mapProductRow(data as unknown as Record<string, unknown>);
    queryCache.productBySlug.set(slug, { ts: Date.now(), data: mapped });
    return mapped;
  },

  async getRelatedProducts(categoryId: string, excludeId: string, limit = 4): Promise<Product[]> {
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) {
      const all = await this.getProducts({ includeAllStatuses: false });
      return all.filter((p) => p.id !== excludeId && p.category_id === categoryId).slice(0, limit);
    }
    const { data, error } = await supabase
      .from('products')
      .select(PRODUCT_LIST_SELECT)
      .eq('status', 'active')
      .eq('category_id', categoryId)
      .neq('id', excludeId)
      .order('popularity_score', { ascending: false })
      .limit(limit);
    if (error) return [];
    return ((data || []) as unknown as Record<string, unknown>[]).map((row) => mapProductRow(row));
  },

  async getProductsByIds(ids: string[]): Promise<Product[]> {
    if (!ids.length) return [];
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) {
      const all = await this.getProducts({ includeAllStatuses: false });
      const byId = new Map(all.map((p) => [p.id, p]));
      return ids.map((id) => byId.get(id)).filter((x): x is Product => Boolean(x));
    }
    const { data, error } = await supabase
      .from('products')
      .select(PRODUCT_LIST_SELECT)
      .eq('status', 'active')
      .in('id', ids);
    if (error) return [];
    const byId = new Map(
      ((data || []) as unknown as Record<string, unknown>[]).map((row) => {
        const mapped = mapProductRow(row);
        return [mapped.id, mapped];
      })
    );
    return ids.map((id) => byId.get(id)).filter((x): x is Product => Boolean(x));
  },

  async upsertProduct(payload: {
    id?: string;
    name: string;
    slug: string;
    description: string;
    internal_sku: string;
    oem_number: string | null;
    manufacturer_part_number: string | null;
    category_id: string;
    subcategory_id: string | null;
    brand: string;
    purchase_price: number;
    selling_price: number;
    discount_percent: number;
    gst_rate: number;
    weight_grams: number | null;
    dimensions_cm: string | null;
    material: string | null;
    warranty_info: string | null;
    return_eligible: boolean;
    return_window_days: number;
    product_type: string;
    specifications: Record<string, string>;
    status: Product['status'];
    is_featured: boolean;
    is_demo: boolean;
    initial_stock?: number;
    min_stock_level?: number;
    images: { image_url: string; alt_text?: string | null; is_primary: boolean }[];
    compatibility: Omit<ProductCompatibility, 'id' | 'product_id'>[];
  }): Promise<Product> {
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) {
      const db = await loadPreviewDb();
      const now = new Date().toISOString();
      const cat = db.categories.find((c) => c.id === payload.category_id);
      const sub = db.subcategories.find((s) => s.id === payload.subcategory_id);

      const productId = payload.id || newId('prod');
      const existing = db.products.find((p) => p.id === productId);

      const record: Product = {
        id: productId,
        name: payload.name,
        slug: payload.slug,
        description: payload.description,
        internal_sku: payload.internal_sku,
        oem_number: payload.oem_number,
        manufacturer_part_number: payload.manufacturer_part_number,
        category_id: payload.category_id,
        category_name: cat?.name,
        category_slug: cat?.slug,
        subcategory_id: payload.subcategory_id,
        subcategory_name: sub?.name || null,
        brand: payload.brand,
        purchase_price: payload.purchase_price,
        selling_price: payload.selling_price,
        discount_percent: payload.discount_percent,
        gst_rate: payload.gst_rate,
        weight_grams: payload.weight_grams,
        dimensions_cm: payload.dimensions_cm,
        material: payload.material,
        warranty_info: payload.warranty_info,
        return_eligible: payload.return_eligible,
        return_window_days: payload.return_window_days,
        product_type: payload.product_type,
        specifications: payload.specifications,
        status: payload.status,
        is_featured: payload.is_featured,
        is_demo: payload.is_demo,
        popularity_score: existing?.popularity_score || 50,
        created_at: existing?.created_at || now,
        images: payload.images.map((im, idx) => ({
          id: newId('img'),
          product_id: productId,
          image_url: im.image_url,
          alt_text: im.alt_text || payload.name,
          is_primary: im.is_primary,
          sort_order: idx + 1,
        })),
        inventory: existing?.inventory
          ? {
              ...existing.inventory,
              stock_quantity:
                payload.initial_stock !== undefined
                  ? Math.max(0, payload.initial_stock)
                  : existing.inventory.stock_quantity,
              min_stock_level:
                payload.min_stock_level !== undefined
                  ? Math.max(0, payload.min_stock_level)
                  : existing.inventory.min_stock_level,
              updated_at: now,
            }
          : {
              id: newId('inv'),
              product_id: productId,
              stock_quantity: Math.max(0, payload.initial_stock ?? 0),
              reserved_quantity: 0,
              min_stock_level: Math.max(0, payload.min_stock_level ?? 5),
              warehouse_location: 'Main Warehouse',
              updated_at: now,
            },
        compatibility: payload.compatibility.map((c) => ({
          ...c,
          id: newId('cmp'),
          product_id: productId,
        })),
      };

      if (existing) {
        const idx = db.products.findIndex((p) => p.id === productId);
        db.products[idx] = record;
      } else {
        db.products.unshift(record);
      }
      savePreviewDb(db, true);
      return record;
    }

    const baseFields = {
      name: payload.name,
      slug: payload.slug,
      description: payload.description,
      internal_sku: payload.internal_sku,
      oem_number: payload.oem_number,
      manufacturer_part_number: payload.manufacturer_part_number,
      category_id: payload.category_id,
      subcategory_id: payload.subcategory_id,
      brand: payload.brand,
      purchase_price: payload.purchase_price,
      selling_price: payload.selling_price,
      discount_percent: payload.discount_percent,
      gst_rate: payload.gst_rate,
      weight_grams: payload.weight_grams,
      dimensions_cm: payload.dimensions_cm,
      material: payload.material,
      warranty_info: payload.warranty_info,
      return_eligible: payload.return_eligible,
      return_window_days: payload.return_window_days,
      product_type: payload.product_type,
      specifications: payload.specifications,
      status: payload.status,
      is_featured: payload.is_featured,
      is_demo: payload.is_demo,
      updated_at: new Date().toISOString(),
    };

    let productId = payload.id;
    if (productId) {
      const { error } = await supabase.from('products').update(baseFields).eq('id', productId);
      if (error) throw error;
      await supabase.from('product_images').delete().eq('product_id', productId);
      await supabase.from('product_compatibility').delete().eq('product_id', productId);
      if (payload.min_stock_level !== undefined || payload.initial_stock !== undefined) {
        const invUpdates: Record<string, unknown> = { updated_at: new Date().toISOString() };
        if (payload.min_stock_level !== undefined) invUpdates.min_stock_level = Math.max(0, payload.min_stock_level);
        if (payload.initial_stock !== undefined) invUpdates.stock_quantity = Math.max(0, payload.initial_stock);
        await supabase.from('inventory').update(invUpdates).eq('product_id', productId);
      }
    } else {
      const { data, error } = await supabase.from('products').insert(baseFields).select().single();
      if (error) throw error;
      productId = data.id;
      await supabase.from('inventory').insert({
        product_id: productId,
        stock_quantity: Math.max(0, payload.initial_stock ?? 0),
        min_stock_level: Math.max(0, payload.min_stock_level ?? 5),
      });
    }

    if (payload.images.length) {
      await supabase.from('product_images').insert(
        payload.images.map((im, idx) => ({
          product_id: productId,
          image_url: im.image_url,
          alt_text: im.alt_text || payload.name,
          is_primary: im.is_primary,
          sort_order: idx + 1,
        }))
      );
    }

    if (payload.compatibility.length) {
      await supabase.from('product_compatibility').insert(
        payload.compatibility.map((c) => ({
          product_id: productId,
          car_id: c.car_id,
          generation_id: c.generation_id || null,
          variant_id: c.variant_id || null,
          year_from: c.year_from || null,
          year_to: c.year_to || null,
          fuel_type: c.fuel_type || null,
          engine_spec: c.engine_spec || null,
          notes: c.notes || null,
          is_verified: c.is_verified,
        }))
      );
    }

    invalidateCatalogCache();
    const all = await this.getProducts({ includeAllStatuses: true });
    return all.find((p) => p.id === productId)!;
  },

  async deleteProduct(productId: string): Promise<void> {
    invalidateCatalogCache();
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) {
      const db = await loadPreviewDb();
      db.products = db.products.filter((p) => p.id !== productId);
      savePreviewDb(db);
      return;
    }
    const { error } = await supabase.from('products').delete().eq('id', productId);
    if (error) throw error;
  },

  // ---------------- MEDIA UPLOAD ----------------
  async uploadMediaImage(file: File, folder: 'products' | 'cars' | 'categories' | 'settings'): Promise<string> {
    const check = validateImageFile(file);
    if (!check.valid) throw new Error(check.error);

    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) {
      return await new Promise<string>((resolve, reject) => {
        const reader = new FileReader();
        reader.onload = () => resolve(String(reader.result));
        reader.onerror = () => reject(new Error('Failed to read image file.'));
        reader.readAsDataURL(file);
      });
    }

    const ext = file.name.split('.').pop()?.toLowerCase() || 'jpg';
    const path = `${folder}/${Date.now()}-${Math.random().toString(36).slice(2, 8)}.${ext}`;
    const { error } = await supabase.storage.from(STORAGE_BUCKET).upload(path, file, {
      contentType: file.type,
      upsert: false,
    });
    if (error) throw error;
    const { data } = supabase.storage.from(STORAGE_BUCKET).getPublicUrl(path);
    return data.publicUrl;
  },

  // ---------------- WISHLIST & ADDRESSES (Browser localStorage) ----------------
  async getWishlistProductIds(_userId: string): Promise<string[]> {
    try {
      const raw = localStorage.getItem('aph_wishlist_v1');
      if (raw) return JSON.parse(raw) as string[];
    } catch {
      // Ignore parse error
    }
    return [];
  },

  async toggleWishlist(_userId: string, productId: string): Promise<boolean> {
    try {
      const list = JSON.parse(localStorage.getItem('aph_wishlist_v1') || '[]') as string[];
      const exists = list.includes(productId);
      const next = exists ? list.filter((id) => id !== productId) : [...list, productId];
      localStorage.setItem('aph_wishlist_v1', JSON.stringify(next));
      return !exists;
    } catch {
      return false;
    }
  },

  async getAddresses(userId: string): Promise<Address[]> {
    try {
      const all = JSON.parse(localStorage.getItem('aph_saved_addresses_v1') || '[]') as Address[];
      return all.filter((a) => a.user_id === userId);
    } catch {
      return [];
    }
  },

  async saveAddress(addr: Omit<Address, 'id'> & { id?: string }): Promise<Address> {
    const all = JSON.parse(localStorage.getItem('aph_saved_addresses_v1') || '[]') as Address[];
    if (addr.is_default) {
      all.forEach((a) => {
        if (a.user_id === addr.user_id) a.is_default = false;
      });
    }
    if (addr.id) {
      const idx = all.findIndex((a) => a.id === addr.id);
      if (idx >= 0) {
        all[idx] = { ...all[idx], ...addr };
        localStorage.setItem('aph_saved_addresses_v1', JSON.stringify(all));
        return all[idx];
      }
    }
    const created: Address = { ...addr, id: newId('addr') };
    all.push(created);
    localStorage.setItem('aph_saved_addresses_v1', JSON.stringify(all));
    return created;
  },

  async deleteAddress(id: string): Promise<void> {
    try {
      const all = JSON.parse(localStorage.getItem('aph_saved_addresses_v1') || '[]') as Address[];
      localStorage.setItem('aph_saved_addresses_v1', JSON.stringify(all.filter((a) => a.id !== id)));
    } catch {
      // Ignore storage error
    }
  },

  // ---------------- COUPONS & SHIPPING ----------------
  async validateCoupon(code: string, subtotal: number, userId?: string | null): Promise<{ valid: boolean; coupon?: Coupon; discount?: number; error?: string }> {
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) {
      const db = await loadPreviewDb();
      const cpn = db.coupons.find((c) => c.code.toUpperCase() === code.trim().toUpperCase() && c.is_active);
      if (!cpn) return { valid: false, error: 'Invalid or inactive coupon code.' };
      if (subtotal < cpn.min_order_value) {
        return { valid: false, error: `Minimum order value of ₹${cpn.min_order_value} required.` };
      }
      const discount = calculateCouponDiscount(subtotal, cpn);
      return { valid: true, coupon: cpn, discount };
    }

    const { data, error } = await supabase.rpc('validate_coupon', {
      p_code: code,
      p_subtotal: subtotal,
      p_user_id: userId || null,
    });
    if (error) return { valid: false, error: error.message };
    if (!data?.valid) return { valid: false, error: data?.error || 'Invalid coupon' };
    return {
      valid: true,
      discount: Number(data.discount_amount),
      coupon: {
        id: code,
        code: data.code,
        description: null,
        discount_type: data.discount_type,
        discount_value: Number(data.discount_value),
        min_order_value: 0,
        max_discount: null,
        usage_limit: null,
        used_count: 0,
        per_customer_limit: 1,
        starts_at: '',
        expires_at: null,
        is_active: true,
      },
    };
  },

  async getCoupons(): Promise<Coupon[]> {
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) return (await loadPreviewDb()).coupons;
    const { data } = await supabase.from('coupons').select('*').order('created_at', { ascending: false });
    return (data || []) as Coupon[];
  },

  async upsertCoupon(coupon: Partial<Coupon> & { code: string; discount_type: 'percentage' | 'fixed'; discount_value: number }): Promise<void> {
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) {
      const db = await loadPreviewDb();
      if (coupon.id) {
        const idx = db.coupons.findIndex((c) => c.id === coupon.id);
        if (idx >= 0) {
          db.coupons[idx] = { ...db.coupons[idx], ...coupon };
          savePreviewDb(db);
          return;
        }
      }
      db.coupons.unshift({
        id: newId('cpn'),
        code: coupon.code.toUpperCase(),
        description: coupon.description || null,
        discount_type: coupon.discount_type,
        discount_value: coupon.discount_value,
        min_order_value: coupon.min_order_value ?? 0,
        max_discount: coupon.max_discount ?? null,
        usage_limit: coupon.usage_limit ?? null,
        used_count: 0,
        per_customer_limit: coupon.per_customer_limit ?? 1,
        starts_at: coupon.starts_at || new Date().toISOString(),
        expires_at: coupon.expires_at ?? null,
        is_active: coupon.is_active ?? true,
      });
      savePreviewDb(db);
      return;
    }
    if (coupon.id) {
      const { error } = await supabase.from('coupons').update(coupon).eq('id', coupon.id);
      if (error) throw error;
    } else {
      const { error } = await supabase.from('coupons').insert({ ...coupon, code: coupon.code.toUpperCase() });
      if (error) throw error;
    }
  },

  async deleteCoupon(id: string): Promise<void> {
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) {
      const db = await loadPreviewDb();
      db.coupons = db.coupons.filter((c) => c.id !== id);
      savePreviewDb(db);
      return;
    }
    await supabase.from('coupons').delete().eq('id', id);
  },

  async getShippingRules(): Promise<ShippingRule[]> {
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) return (await loadPreviewDb()).shippingRules;
    const { data } = await supabase.from('shipping_rules').select('*').order('pin_prefix', { ascending: true });
    return (data || []) as ShippingRule[];
  },

  async upsertShippingRule(rule: Partial<ShippingRule> & { pin_prefix: string; region_name: string }): Promise<void> {
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) {
      const db = await loadPreviewDb();
      if (rule.id) {
        const idx = db.shippingRules.findIndex((r) => r.id === rule.id);
        if (idx >= 0) {
          db.shippingRules[idx] = { ...db.shippingRules[idx], ...rule };
          savePreviewDb(db);
          return;
        }
      }
      db.shippingRules.push({
        id: newId('sr'),
        pin_prefix: rule.pin_prefix,
        region_name: rule.region_name,
        base_charge: rule.base_charge ?? 99,
        free_shipping_threshold: rule.free_shipping_threshold ?? 1999,
        estimated_days_min: rule.estimated_days_min ?? 3,
        estimated_days_max: rule.estimated_days_max ?? 6,
        cod_available: rule.cod_available ?? true,
        is_serviceable: rule.is_serviceable ?? true,
        courier_partner: rule.courier_partner ?? 'Delhivery Surface',
      });
      savePreviewDb(db);
      return;
    }
    if (rule.id) {
      const { error } = await supabase.from('shipping_rules').update(rule).eq('id', rule.id);
      if (error) throw error;
    } else {
      const { error } = await supabase.from('shipping_rules').insert(rule);
      if (error) throw error;
    }
  },

  // ---------------- ORDERS & RAZORPAY ----------------
  async placeOrder(payload: {
    customer_name: string;
    customer_email: string;
    customer_phone: string;
    shipping_address: Order['shipping_address'];
    items: { product_id: string; quantity: number }[];
    payment_method: 'cod' | 'razorpay';
    coupon_code?: string | null;
  }): Promise<{ order_id: string; order_number: string; total_amount: number }> {
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) {
      const db = await loadPreviewDb();
      const order = placeOrderLocal(db, payload);
      return { order_id: order.id, order_number: order.order_number, total_amount: order.total_amount };
    }
    const { data, error } = await supabase.rpc('place_order_atomic', {
      p_customer_name: payload.customer_name,
      p_customer_email: payload.customer_email,
      p_customer_phone: payload.customer_phone,
      p_shipping_address: payload.shipping_address,
      p_items: payload.items,
      p_payment_method: payload.payment_method,
      p_coupon_code: payload.coupon_code || null,
    });
    if (error) throw new Error(error.message);
    invalidateCatalogCache();
    return data as { order_id: string; order_number: string; total_amount: number };
  },

  async createRazorpayOrder(orderId: string): Promise<{
    razorpay_order_id?: string;
    amount?: number;
    currency?: string;
    key_id?: string;
    order_number?: string;
    pendingCredentials?: boolean;
    error?: string;
  }> {
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) {
      return {
        pendingCredentials: true,
        error:
          'Razorpay payment verification requires live Supabase Edge Functions and Razorpay API keys in .env. Please place via Cash on Delivery in Local Preview Mode or configure live credentials.',
      };
    }
    const { data, error } = await supabase.functions.invoke('razorpay-create-order', {
      body: { order_id: orderId },
    });
    if (error) {
      return { pendingCredentials: true, error: error.message };
    }
    return data;
  },

  async verifyRazorpayPayment(payload: {
    order_id: string;
    razorpay_order_id?: string;
    razorpay_payment_id?: string;
    razorpay_signature?: string;
    status?: 'failed';
  }): Promise<{ verified: boolean; error?: string }> {
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) {
      return { verified: false, error: 'Live verification unavailable without Supabase Edge Functions.' };
    }
    const { data, error } = await supabase.functions.invoke('razorpay-verify-payment', {
      body: payload,
    });
    if (error) return { verified: false, error: error.message };
    return data as { verified: boolean; error?: string };
  },

  async getUserOrders(userId: string): Promise<Order[]> {
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) {
      return (await loadPreviewDb()).orders.filter((o) => o.user_id === userId);
    }
    const { data, error } = await supabase
      .from('orders')
      .select('*, order_items(*), order_status_history(*), shipments(*)')
      .eq('user_id', userId)
      .order('created_at', { ascending: false });
    if (error) throw error;
    return (data || []).map((o: Record<string, unknown>) => ({
      ...(o as unknown as Order),
      items: (o.order_items as Order['items']) || [],
      history: (o.order_status_history as Order['history']) || [],
      shipment: Array.isArray(o.shipments) ? o.shipments[0] || null : (o.shipments as Shipment | null),
      payment: null,
    }));
  },

  async getOrderByNumber(orderNumber: string): Promise<Order | null> {
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) {
      return (await loadPreviewDb()).orders.find((o) => o.order_number.toLowerCase() === orderNumber.trim().toLowerCase()) || null;
    }
    const { data: rpcData, error: rpcError } = await supabase.rpc('get_order_tracking_by_number', {
      p_order_number: orderNumber.trim(),
    });
    if (!rpcError && rpcData) {
      return rpcData as Order;
    }
    const { data, error } = await supabase
      .from('orders')
      .select('*, order_items(*), order_status_history(*), shipments(*)')
      .ilike('order_number', orderNumber.trim())
      .maybeSingle();
    if (error || !data) return null;
    return {
      ...(data as unknown as Order),
      items: (data.order_items as Order['items']) || [],
      history: (data.order_status_history as Order['history']) || [],
      shipment: Array.isArray(data.shipments) ? data.shipments[0] || null : (data.shipments as Shipment | null),
      payment: null,
    };
  },

  async getAllOrdersAdmin(): Promise<Order[]> {
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) {
      return (await loadPreviewDb()).orders;
    }
    const { data, error } = await supabase
      .from('orders')
      .select('*, order_items(*), order_status_history(*), shipments(*)')
      .order('created_at', { ascending: false });
    if (error) throw error;
    return (data || []).map((o: Record<string, unknown>) => ({
      ...(o as unknown as Order),
      items: (o.order_items as Order['items']) || [],
      history: (o.order_status_history as Order['history']) || [],
      shipment: Array.isArray(o.shipments) ? o.shipments[0] || null : (o.shipments as Shipment | null),
      payment: null,
    }));
  },

  async updateOrderStatusAdmin(orderId: string, status: OrderStatus, note?: string): Promise<void> {
    invalidateCatalogCache();
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) {
      const db = await loadPreviewDb();
      updateOrderStatusLocal(db, orderId, status, note);
      return;
    }
    const { error } = await supabase.rpc('update_order_status_admin', {
      p_order_id: orderId,
      p_new_status: status,
      p_note: note || null,
    });
    if (error) throw new Error(error.message);
  },

  async updateShipmentAdmin(orderId: string, shipment: Partial<Shipment>): Promise<void> {
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) {
      const db = await loadPreviewDb();
      updateShipmentLocal(db, orderId, shipment);
      return;
    }
    const { error } = await supabase.from('shipments').upsert({ order_id: orderId, ...shipment, updated_at: new Date().toISOString() }, { onConflict: 'order_id' });
    if (error) throw error;
  },

  async updateOrderNotesAdmin(orderId: string, notes: string): Promise<void> {
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) {
      const db = await loadPreviewDb();
      const ord = db.orders.find((o) => o.id === orderId);
      if (ord) {
        ord.internal_notes = notes;
        savePreviewDb(db);
      }
      return;
    }
    const { error } = await supabase.from('orders').update({ internal_notes: notes }).eq('id', orderId);
    if (error) throw error;
  },

  // ---------------- INVENTORY ----------------
  async adjustInventoryAdmin(productId: string, type: InventoryTransaction['transaction_type'], delta: number, notes: string): Promise<void> {
    invalidateCatalogCache();
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) {
      const db = await loadPreviewDb();
      adjustInventoryLocal(db, productId, type, delta, notes);
      return;
    }
    const { error } = await supabase.rpc('adjust_inventory_admin', {
      p_product_id: productId,
      p_transaction_type: type,
      p_quantity_delta: delta,
      p_notes: notes,
    });
    if (error) throw new Error(error.message);
  },

  async getInventoryTransactions(): Promise<InventoryTransaction[]> {
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) {
      return (await loadPreviewDb()).inventoryTransactions;
    }
    const { data } = await supabase
      .from('inventory_transactions')
      .select('*, products(name, internal_sku)')
      .order('created_at', { ascending: false })
      .limit(100);
    return (data || []).map((t: Record<string, unknown>) => ({
      id: String(t.id),
      product_id: String(t.product_id),
      product_name: (t.products as { name?: string } | undefined)?.name,
      internal_sku: (t.products as { internal_sku?: string } | undefined)?.internal_sku,
      transaction_type: t.transaction_type as InventoryTransaction['transaction_type'],
      quantity_change: Number(t.quantity_change),
      stock_before: Number(t.stock_before),
      stock_after: Number(t.stock_after),
      notes: (t.notes as string) || null,
      created_at: String(t.created_at),
    }));
  },

  // ---------------- REVIEWS, RETURNS, SUPPORT, CUSTOMERS ----------------
  async getProductReviews(productId: string): Promise<Review[]> {
    const supabase = await getSupabase();
    if (isSupabaseConfigured && supabase) {
      const { data, error } = await supabase
        .from('reviews')
        .select('*')
        .eq('product_id', productId)
        .eq('is_approved', true)
        .order('created_at', { ascending: false });
      if (!error && data) {
        return data as Review[];
      }
    }
    try {
      const localList = JSON.parse(localStorage.getItem('aph_product_reviews_v1') || '[]') as Review[];
      const fromKey = localList.filter((r) => r.product_id === productId && r.is_approved);
      if (fromKey.length > 0) return fromKey;
    } catch {
      // Ignore storage parse error
    }
    return (await loadPreviewDb()).reviews.filter((r) => r.product_id === productId && r.is_approved);
  },

  async submitReview(review: { product_id: string; user_id?: string | null; user_name: string; rating: number; title: string; comment: string }): Promise<void> {
    const supabase = await getSupabase();
    if (isSupabaseConfigured && supabase) {
      const { error } = await supabase.from('reviews').insert({
        product_id: review.product_id,
        user_id: review.user_id || null,
        user_name: review.user_name.trim() || 'Verified Customer',
        rating: review.rating,
        title: review.title.trim(),
        comment: review.comment.trim(),
        is_verified_purchase: false,
        is_approved: true,
      });
      if (error) throw error;
      return;
    }

    const newRev: Review = {
      id: newId('rev'),
      product_id: review.product_id,
      user_id: review.user_id || 'guest',
      user_name: review.user_name.trim() || 'Verified Customer',
      rating: review.rating,
      title: review.title.trim(),
      comment: review.comment.trim(),
      is_verified_purchase: false,
      is_approved: true,
      created_at: new Date().toISOString(),
    };

    try {
      const existing = JSON.parse(localStorage.getItem('aph_product_reviews_v1') || '[]') as Review[];
      localStorage.setItem('aph_product_reviews_v1', JSON.stringify([newRev, ...existing]));
    } catch {
      // Ignore storage error
    }

    const db = await loadPreviewDb();
    db.reviews.unshift(newRev);
    savePreviewDb(db);
  },

  async requestReturn(orderId: string, userId: string, reason: string): Promise<void> {
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) {
      const db = await loadPreviewDb();
      const ord = db.orders.find((o) => o.id === orderId);
      db.returns.unshift({
        id: newId('ret'),
        order_id: orderId,
        order_number: ord?.order_number,
        user_id: userId,
        reason,
        status: 'requested',
        admin_notes: null,
        created_at: new Date().toISOString(),
      });
      if (ord) {
        updateOrderStatusLocal(db, orderId, 'Return Requested', `Return requested: ${reason}`);
      }
      savePreviewDb(db);
      return;
    }
    const { error } = await supabase.from('returns').insert({ order_id: orderId, user_id: userId, reason });
    if (error) throw error;
  },

  async getReturnsAdmin(): Promise<ReturnRequest[]> {
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) return (await loadPreviewDb()).returns;
    const { data } = await supabase.from('returns').select('*, orders(order_number)').order('created_at', { ascending: false });
    return (data || []).map((r: Record<string, unknown>) => ({
      ...(r as unknown as ReturnRequest),
      order_number: (r.orders as { order_number?: string } | undefined)?.order_number,
    }));
  },

  async updateReturnAdmin(returnId: string, status: ReturnRequest['status'], adminNotes: string): Promise<void> {
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) {
      const db = await loadPreviewDb();
      const ret = db.returns.find((r) => r.id === returnId);
      if (ret) {
        ret.status = status;
        ret.admin_notes = adminNotes;
        if (status === 'completed') {
          updateOrderStatusLocal(db, ret.order_id, 'Refunded', adminNotes || 'Return completed and refunded');
        }
        savePreviewDb(db);
      }
      return;
    }
    const { error } = await supabase.from('returns').update({ status, admin_notes: adminNotes }).eq('id', returnId);
    if (error) throw error;
  },

  async submitSupportRequest(req: { user_id: string | null; name: string; email: string; phone: string; subject: string; message: string }): Promise<void> {
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) {
      const db = await loadPreviewDb();
      db.supportRequests.unshift({
        id: newId('sup'),
        ...req,
        status: 'open',
        admin_reply: null,
        created_at: new Date().toISOString(),
      });
      savePreviewDb(db);
      return;
    }
    const { error } = await supabase.from('support_requests').insert(req);
    if (error) throw error;
  },

  async getSupportRequests(): Promise<SupportRequest[]> {
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) return (await loadPreviewDb()).supportRequests;
    const { data } = await supabase.from('support_requests').select('*').order('created_at', { ascending: false });
    return (data || []) as SupportRequest[];
  },

  async updateSupportRequestAdmin(id: string, status: SupportRequest['status'], reply: string): Promise<void> {
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) {
      const db = await loadPreviewDb();
      const req = db.supportRequests.find((s) => s.id === id);
      if (req) {
        req.status = status;
        req.admin_reply = reply;
        savePreviewDb(db);
      }
      return;
    }
    const { error } = await supabase.from('support_requests').update({ status, admin_reply: reply }).eq('id', id);
    if (error) throw error;
  },

  async getCustomersAdmin(): Promise<(UserProfile & { order_count: number; total_spent: number })[]> {
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) {
      const db = await loadPreviewDb();
      return db.users
        .filter((u) => u.role_name === 'customer')
        .map((u) => {
          const userOrders = db.orders.filter((o) => o.user_id === u.id && o.order_status !== 'Cancelled');
          return {
            ...u,
            order_count: userOrders.length,
            total_spent: userOrders.reduce((acc, o) => acc + o.total_amount, 0),
          };
        });
    }
    const [{ data: users }, { data: orders }] = await Promise.all([
      supabase.from('users').select('*, roles(name)').order('created_at', { ascending: false }),
      supabase.from('orders').select('user_id, total_amount, order_status'),
    ]);
    return (users || []).map((u: Record<string, unknown>) => {
      const uOrders = (orders || []).filter((o) => o.user_id === u.id && o.order_status !== 'Cancelled');
      return {
        id: String(u.id),
        role_id: Number(u.role_id),
        role_name: ((u.roles as { name?: string } | undefined)?.name || 'customer') as UserProfile['role_name'],
        full_name: String(u.full_name),
        email: String(u.email),
        phone: (u.phone as string) || null,
        is_active: Boolean(u.is_active),
        created_at: String(u.created_at),
        order_count: uOrders.length,
        total_spent: uOrders.reduce((acc, o) => acc + Number(o.total_amount), 0),
      };
    });
  },

  async toggleCustomerActiveAdmin(userId: string, isActive: boolean): Promise<void> {
    const supabase = await getSupabase();
    if (!isSupabaseConfigured || !supabase) {
      const db = await loadPreviewDb();
      const u = db.users.find((x) => x.id === userId);
      if (u) {
        u.is_active = isActive;
        savePreviewDb(db);
      }
      return;
    }
    const { error } = await supabase.from('users').update({ is_active: isActive }).eq('id', userId);
    if (error) throw error;
  },
};
