import React, { useEffect, useMemo, useState } from 'react';
import { Edit2, Plus, Trash2, Upload, X } from 'lucide-react';
import { dataService } from '../../services/dataService';
import { formatINR } from '../../lib/pricing';
import { slugify } from '../../lib/imageValidation';
import type { Car, CarGeneration, Category, Product, ProductCompatibility, Subcategory } from '../../types/database';

const PAGE_SIZE = 25;

export function AdminProductsTab() {
  const [products, setProducts] = useState<Product[]>([]);
  const [cars, setCars] = useState<Car[]>([]);
  const [generations, setGenerations] = useState<CarGeneration[]>([]);
  const [categories, setCategories] = useState<Category[]>([]);
  const [subcategories, setSubcategories] = useState<Subcategory[]>([]);
  const [showForm, setShowForm] = useState(false);
  const [editingId, setEditingId] = useState<string | null>(null);
  const [msg, setMsg] = useState<string | null>(null);
  const [search, setSearch] = useState('');
  const [catFilter, setCatFilter] = useState('ALL');
  const [page, setPage] = useState(1);

  const [form, setForm] = useState({
    name: '',
    slug: '',
    description: '',
    internal_sku: '',
    oem_number: '',
    manufacturer_part_number: '',
    category_id: '',
    subcategory_id: '',
    brand: 'Maruti Suzuki Genuine Parts',
    purchase_price: 0,
    selling_price: 0,
    discount_percent: 0,
    gst_rate: 18,
    initial_stock: 20,
    min_stock_level: 5,
    weight_grams: 0,
    dimensions_cm: '',
    material: '',
    warranty_info: '',
    return_eligible: true,
    return_window_days: 7,
    product_type: 'Genuine OEM',
    specifications_text: '{}',
    status: 'active' as Product['status'],
    is_featured: false,
    is_demo: false,
  });

  const [images, setImages] = useState<{ image_url: string; is_primary: boolean }[]>([]);
  const [newImgUrl, setNewImgUrl] = useState('');
  const [compatList, setCompatList] = useState<Omit<ProductCompatibility, 'id' | 'product_id'>[]>([]);

  const [cmpCarId, setCmpCarId] = useState('');
  const [cmpGenId, setCmpGenId] = useState('');
  const [cmpYearFrom, setCmpYearFrom] = useState('');
  const [cmpYearTo, setCmpYearTo] = useState('');
  const [cmpFuel, setCmpFuel] = useState('');

  const loadAll = async () => {
    const [p, c, gv, cats] = await Promise.all([
      dataService.getProducts({ includeAllStatuses: true }),
      dataService.getCars(true),
      dataService.getAllGenerationsAndVariants(),
      dataService.getCategories(true),
    ]);
    setProducts(p);
    setCars(c);
    setGenerations(gv.generations);
    setCategories(cats.categories);
    setSubcategories(cats.subcategories);
    if (!cmpCarId && c[0]) setCmpCarId(c[0].id);
  };

  useEffect(() => {
    loadAll();
  }, []);

  const openNew = () => {
    setEditingId(null);
    setForm({
      name: '',
      slug: '',
      description: '',
      internal_sku: '',
      oem_number: '',
      manufacturer_part_number: '',
      category_id: categories[0]?.id || '',
      subcategory_id: '',
      brand: 'Maruti Suzuki Genuine Parts',
      purchase_price: 0,
      selling_price: 0,
      discount_percent: 0,
      gst_rate: 18,
      initial_stock: 20,
      min_stock_level: 5,
      weight_grams: 0,
      dimensions_cm: '',
      material: '',
      warranty_info: 'Genuine Maruti Suzuki Spare Part Specification',
      return_eligible: true,
      return_window_days: 7,
      product_type: categories[0]?.name || 'Genuine OEM',
      specifications_text: '{}',
      status: 'active',
      is_featured: false,
      is_demo: false,
    });
    setImages([]);
    setCompatList([]);
    setShowForm(true);
    window.scrollTo({ top: 0, behavior: 'smooth' });
  };

  const openEdit = (p: Product) => {
    setEditingId(p.id);
    setForm({
      name: p.name,
      slug: p.slug,
      description: p.description,
      internal_sku: p.internal_sku,
      oem_number: p.oem_number || '',
      manufacturer_part_number: p.manufacturer_part_number || '',
      category_id: p.category_id,
      subcategory_id: p.subcategory_id || '',
      brand: p.brand,
      purchase_price: p.purchase_price,
      selling_price: p.selling_price,
      discount_percent: p.discount_percent,
      gst_rate: p.gst_rate,
      initial_stock: p.inventory.stock_quantity,
      min_stock_level: p.inventory.min_stock_level,
      weight_grams: p.weight_grams || 0,
      dimensions_cm: p.dimensions_cm || '',
      material: p.material || '',
      warranty_info: p.warranty_info || '',
      return_eligible: p.return_eligible,
      return_window_days: p.return_window_days,
      product_type: p.product_type,
      specifications_text: JSON.stringify(p.specifications || {}, null, 2),
      status: p.status,
      is_featured: p.is_featured,
      is_demo: p.is_demo,
    });
    setImages(p.images.map((im) => ({ image_url: im.image_url, is_primary: im.is_primary })));
    setCompatList(
      p.compatibility.map((c) => ({
        car_id: c.car_id,
        car_name: c.car_name,
        car_slug: c.car_slug,
        generation_id: c.generation_id,
        generation_name: c.generation_name,
        variant_id: c.variant_id,
        variant_name: c.variant_name,
        year_from: c.year_from,
        year_to: c.year_to,
        fuel_type: c.fuel_type,
        engine_spec: c.engine_spec,
        notes: c.notes,
        is_verified: c.is_verified,
      }))
    );
    setShowForm(true);
    window.scrollTo({ top: 0, behavior: 'smooth' });
  };

  const handleUploadProductImage = async (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (!file) return;
    try {
      const url = await dataService.uploadMediaImage(file, 'products');
      setImages((prev) => [...prev, { image_url: url, is_primary: prev.length === 0 }]);
    } catch (err) {
      setMsg(err instanceof Error ? err.message : 'Image upload failed');
    }
  };

  const addCompatibilityRow = () => {
    if (!cmpCarId) return;
    const car = cars.find((c) => c.id === cmpCarId);
    const gen = generations.find((g) => g.id === cmpGenId);
    setCompatList((prev) => [
      ...prev,
      {
        car_id: cmpCarId,
        car_name: car?.name,
        car_slug: car?.slug,
        generation_id: cmpGenId || null,
        generation_name: gen?.name || null,
        variant_id: null,
        year_from: cmpYearFrom ? Number(cmpYearFrom) : null,
        year_to: cmpYearTo ? Number(cmpYearTo) : null,
        fuel_type: cmpFuel || null,
        engine_spec: null,
        notes: null,
        is_verified: true,
      },
    ]);
  };

  const handleSave = async (e: React.FormEvent) => {
    e.preventDefault();
    setMsg(null);
    let specs: Record<string, string> = {};
    try {
      specs = JSON.parse(form.specifications_text || '{}');
    } catch {
      setMsg('Invalid JSON in specifications.');
      return;
    }

    try {
      await dataService.upsertProduct({
        id: editingId || undefined,
        name: form.name,
        slug: form.slug || slugify(form.name),
        description: form.description,
        internal_sku: form.internal_sku,
        oem_number: form.oem_number || null,
        manufacturer_part_number: form.manufacturer_part_number || null,
        category_id: form.category_id,
        subcategory_id: form.subcategory_id || null,
        brand: form.brand,
        purchase_price: Number(form.purchase_price),
        selling_price: Number(form.selling_price),
        discount_percent: Number(form.discount_percent),
        gst_rate: Number(form.gst_rate),
        weight_grams: form.weight_grams ? Number(form.weight_grams) : null,
        dimensions_cm: form.dimensions_cm || null,
        material: form.material || null,
        warranty_info: form.warranty_info || null,
        return_eligible: form.return_eligible,
        return_window_days: Number(form.return_window_days),
        product_type: form.product_type,
        specifications: specs,
        status: form.status,
        is_featured: form.is_featured,
        is_demo: form.is_demo,
        initial_stock: Number(form.initial_stock),
        min_stock_level: Number(form.min_stock_level),
        images: images.length > 0 ? images : [{ image_url: '/images/parts/oil-filter.jpg', is_primary: true }],
        compatibility: compatList,
      });
      setShowForm(false);
      setMsg('Spare part details, stock, and compatibility saved.');
      await loadAll();
    } catch (err) {
      setMsg(err instanceof Error ? err.message : 'Save failed');
    }
  };

  const filtered = useMemo(() => {
    const q = search.trim().toLowerCase();
    return products.filter((p) => {
      if (catFilter !== 'ALL' && p.category_id !== catFilter) return false;
      if (!q) return true;
      return (
        p.name.toLowerCase().includes(q) ||
        p.internal_sku.toLowerCase().includes(q) ||
        (p.oem_number || '').toLowerCase().includes(q) ||
        p.compatibility.some((c) => (c.car_name || '').toLowerCase().includes(q))
      );
    });
  }, [products, catFilter, search]);

  const totalPages = Math.max(1, Math.ceil(filtered.length / PAGE_SIZE));
  const safePage = Math.min(page, totalPages);
  const pageItems = filtered.slice((safePage - 1) * PAGE_SIZE, safePage * PAGE_SIZE);

  const catSubcategories = subcategories.filter((s) => s.category_id === form.category_id);
  const cmpCarGens = generations.filter((g) => g.car_id === cmpCarId);

  const compatSummaryByCar = useMemo(() => {
    const map = new Map<string, number>();
    for (const c of compatList) {
      const label = c.car_name || c.car_id;
      map.set(label, (map.get(label) || 0) + 1);
    }
    return Array.from(map.entries());
  }, [compatList]);

  return (
    <div className="space-y-5">
      <div className="flex flex-wrap items-center justify-between gap-3 border-b border-slate-100 pb-4">
        <div>
          <h2 className="text-lg font-bold text-slate-900">Products &amp; Spare Parts ({products.length})</h2>
          <p className="text-xs text-slate-600">Edit product name, MRP price, discount, stock quantity, photos, or compatible Maruti models.</p>
        </div>
        <div className="flex flex-wrap gap-2">
          <select
            value={catFilter}
            onChange={(e) => {
              setCatFilter(e.target.value);
              setPage(1);
            }}
            className="h-9 rounded-lg border border-slate-300 bg-white px-2.5 text-xs"
            aria-label="Filter products by category"
          >
            <option value="ALL">All Categories ({categories.length})</option>
            {categories.map((c) => (
              <option key={c.id} value={c.id}>{c.name}</option>
            ))}
          </select>
          <input
            type="search"
            value={search}
            onChange={(e) => {
              setSearch(e.target.value);
              setPage(1);
            }}
            placeholder="Search Part Name, Part No, Car..."
            className="h-9 w-56 rounded-lg border border-slate-300 bg-white px-3 text-xs"
          />
          <button
            type="button"
            onClick={openNew}
            className="inline-flex h-9 items-center gap-1.5 rounded-lg bg-blue-700 px-3.5 text-xs font-semibold text-white hover:bg-blue-800"
          >
            <Plus className="h-4 w-4" /> Add Product
          </button>
        </div>
      </div>

      {msg && (
        <div className="rounded-lg border border-emerald-200 bg-emerald-50 px-3 py-2 text-xs font-medium text-emerald-800">
          {msg}
        </div>
      )}

      {showForm && (
        <form onSubmit={handleSave} className="space-y-5 rounded-xl border border-blue-200 bg-slate-50/50 p-5">
          <div className="flex items-center justify-between border-b border-slate-200 pb-3">
            <h3 className="text-sm font-bold text-slate-900">
              {editingId ? `Edit Spare Part — ${form.oem_number || form.name}` : 'Add New Spare Part'}
            </h3>
            <button type="button" onClick={() => setShowForm(false)} className="text-slate-500 hover:text-slate-800">
              <X className="h-4 w-4" />
            </button>
          </div>

          <div className="grid grid-cols-1 gap-3 sm:grid-cols-3">
            <div>
              <label className="mb-1 block text-[11px] font-semibold text-slate-600">Product Name *</label>
              <input
                required
                value={form.name}
                onChange={(e) => setForm({ ...form, name: e.target.value, slug: editingId ? form.slug : slugify(e.target.value) })}
                className="h-9 w-full rounded-lg border border-slate-300 bg-white px-3 text-xs"
              />
            </div>
            <div>
              <label className="mb-1 block text-[11px] font-semibold text-slate-600">Part Number (OEM) *</label>
              <input
                value={form.oem_number}
                onChange={(e) => setForm({ ...form, oem_number: e.target.value })}
                className="h-9 w-full rounded-lg border border-slate-300 bg-white px-3 text-xs"
              />
            </div>
            <div>
              <label className="mb-1 block text-[11px] font-semibold text-slate-600">Internal SKU *</label>
              <input
                required
                value={form.internal_sku}
                onChange={(e) => setForm({ ...form, internal_sku: e.target.value })}
                className="h-9 w-full rounded-lg border border-slate-300 bg-white px-3 text-xs"
              />
            </div>

            <div>
              <label className="mb-1 block text-[11px] font-semibold text-slate-600">Category *</label>
              <select
                required
                value={form.category_id}
                onChange={(e) => setForm({ ...form, category_id: e.target.value, subcategory_id: '' })}
                className="h-9 w-full rounded-lg border border-slate-300 bg-white px-2.5 text-xs"
              >
                <option value="">Select Category *</option>
                {categories.map((c) => (
                  <option key={c.id} value={c.id}>{c.name}</option>
                ))}
              </select>
            </div>
            <div>
              <label className="mb-1 block text-[11px] font-semibold text-slate-600">Selling Price / MRP (₹) *</label>
              <input
                type="number"
                step="0.01"
                required
                value={form.selling_price}
                onChange={(e) => setForm({ ...form, selling_price: Number(e.target.value) })}
                className="h-9 w-full rounded-lg border border-slate-300 bg-white px-3 text-xs"
              />
            </div>
            <div>
              <label className="mb-1 block text-[11px] font-semibold text-slate-600">Discount %</label>
              <input
                type="number"
                min={0}
                max={95}
                value={form.discount_percent}
                onChange={(e) => setForm({ ...form, discount_percent: Number(e.target.value) })}
                className="h-9 w-full rounded-lg border border-slate-300 bg-white px-3 text-xs"
              />
            </div>

            <div>
              <label className="mb-1 block text-[11px] font-semibold text-slate-600">Stock Quantity *</label>
              <input
                type="number"
                min={0}
                value={form.initial_stock}
                onChange={(e) => setForm({ ...form, initial_stock: Number(e.target.value) })}
                className="h-9 w-full rounded-lg border border-slate-300 bg-white px-3 text-xs"
              />
            </div>
            <div>
              <label className="mb-1 block text-[11px] font-semibold text-slate-600">Min Stock Alert</label>
              <input
                type="number"
                min={0}
                value={form.min_stock_level}
                onChange={(e) => setForm({ ...form, min_stock_level: Number(e.target.value) })}
                className="h-9 w-full rounded-lg border border-slate-300 bg-white px-3 text-xs"
              />
            </div>
            <div>
              <label className="mb-1 block text-[11px] font-semibold text-slate-600">Listing Status</label>
              <select
                value={form.status}
                onChange={(e) => setForm({ ...form, status: e.target.value as Product['status'] })}
                className="h-9 w-full rounded-lg border border-slate-300 bg-white px-2.5 text-xs"
              >
                <option value="active">Active (Visible in Store)</option>
                <option value="draft">Draft (Hidden)</option>
                <option value="archived">Archived</option>
              </select>
            </div>

            <div>
              <label className="mb-1 block text-[11px] font-semibold text-slate-600">Brand *</label>
              <input
                required
                value={form.brand}
                onChange={(e) => setForm({ ...form, brand: e.target.value })}
                className="h-9 w-full rounded-lg border border-slate-300 bg-white px-3 text-xs"
              />
            </div>
            <div>
              <label className="mb-1 block text-[11px] font-semibold text-slate-600">URL Slug *</label>
              <input
                required
                value={form.slug}
                onChange={(e) => setForm({ ...form, slug: e.target.value })}
                className="h-9 w-full rounded-lg border border-slate-300 bg-white px-3 text-xs"
              />
            </div>
            <div>
              <label className="mb-1 block text-[11px] font-semibold text-slate-600">GST Rate %</label>
              <input
                type="number"
                value={form.gst_rate}
                onChange={(e) => setForm({ ...form, gst_rate: Number(e.target.value) })}
                className="h-9 w-full rounded-lg border border-slate-300 bg-white px-3 text-xs"
              />
            </div>

            {catSubcategories.length > 0 && (
              <div>
                <label className="mb-1 block text-[11px] font-semibold text-slate-600">Subcategory</label>
                <select
                  value={form.subcategory_id}
                  onChange={(e) => setForm({ ...form, subcategory_id: e.target.value })}
                  className="h-9 w-full rounded-lg border border-slate-300 bg-white px-2.5 text-xs"
                >
                  <option value="">None</option>
                  {catSubcategories.map((s) => (
                    <option key={s.id} value={s.id}>{s.name}</option>
                  ))}
                </select>
              </div>
            )}

            <div className="sm:col-span-3 flex flex-wrap items-center gap-4 pt-1 text-xs">
              <label className="flex items-center gap-1.5">
                <input type="checkbox" checked={form.is_featured} onChange={(e) => setForm({ ...form, is_featured: e.target.checked })} />
                Featured Part
              </label>
              <label className="flex items-center gap-1.5">
                <input type="checkbox" checked={form.return_eligible} onChange={(e) => setForm({ ...form, return_eligible: e.target.checked })} />
                Return Eligible
              </label>
            </div>

            <div className="sm:col-span-3">
              <label className="mb-1 block text-[11px] font-semibold text-slate-600">Product Description *</label>
              <textarea
                required
                rows={2}
                value={form.description}
                onChange={(e) => setForm({ ...form, description: e.target.value })}
                className="w-full rounded-lg border border-slate-300 bg-white p-2.5 text-xs"
              />
            </div>
          </div>

          {/* Image Manager */}
          <div className="border-t border-slate-200 pt-4">
            <h4 className="text-xs font-bold text-slate-900">Product Images</h4>
            <div className="mt-2 flex flex-wrap gap-3">
              {images.map((im, idx) => (
                <div key={idx} className="relative rounded-lg border border-slate-200 bg-white p-1.5 text-center">
                  <img src={im.image_url} alt="" className="h-16 w-16 object-contain" />
                  <div className="mt-1 flex justify-center gap-1 text-[10px]">
                    <button
                      type="button"
                      onClick={() => setImages((prev) => prev.map((x, i) => ({ ...x, is_primary: i === idx })))}
                      className={`rounded px-1.5 py-0.5 ${im.is_primary ? 'bg-blue-700 text-white' : 'bg-slate-100 text-slate-700'}`}
                    >
                      {im.is_primary ? 'Primary' : 'Set Primary'}
                    </button>
                    <button type="button" onClick={() => setImages((prev) => prev.filter((_, i) => i !== idx))} className="px-1 text-red-600 font-bold">
                      ×
                    </button>
                  </div>
                </div>
              ))}
            </div>
            <div className="mt-2 flex flex-wrap gap-2">
              <input
                value={newImgUrl}
                onChange={(e) => setNewImgUrl(e.target.value)}
                placeholder="Paste HTTPS image URL"
                className="h-8 flex-1 rounded-lg border border-slate-300 bg-white px-2.5 text-xs"
              />
              <button
                type="button"
                onClick={() => {
                  if (!newImgUrl.trim()) return;
                  setImages((prev) => [...prev, { image_url: newImgUrl.trim(), is_primary: prev.length === 0 }]);
                  setNewImgUrl('');
                }}
                className="h-8 rounded-lg border border-slate-300 bg-white px-3 text-xs font-medium hover:bg-slate-50"
              >
                Add URL
              </button>
              <label className="inline-flex h-8 cursor-pointer items-center gap-1 rounded-lg border border-slate-300 bg-white px-3 text-xs font-medium hover:bg-slate-50">
                <Upload className="h-3.5 w-3.5" /> Upload Image
                <input type="file" accept="image/jpeg,image/png,image/webp" onChange={handleUploadProductImage} className="hidden" />
              </label>
            </div>
          </div>

          {/* Vehicle Compatibility Matrix Builder */}
          <div className="border-t border-slate-200 pt-4">
            <div className="flex items-center justify-between">
              <h4 className="text-xs font-bold text-slate-900">
                Compatible Cars ({compatSummaryByCar.length} models, {compatList.length} fitment rows)
              </h4>
            </div>
            {compatSummaryByCar.length > 0 && (
              <div className="mt-2 flex flex-wrap gap-1.5">
                {compatSummaryByCar.map(([carLabel, count]) => (
                  <span key={carLabel} className="inline-flex items-center gap-1 rounded-full border border-blue-200 bg-blue-50 px-2.5 py-0.5 text-[11px] font-medium text-blue-800">
                    {carLabel} ({count})
                    <button
                      type="button"
                      onClick={() => setCompatList((prev) => prev.filter((c) => (c.car_name || c.car_id) !== carLabel))}
                      className="font-bold text-red-600 hover:text-red-800"
                      title={`Remove all ${carLabel} rules`}
                    >
                      ×
                    </button>
                  </span>
                ))}
              </div>
            )}

            <div className="mt-3 grid grid-cols-2 gap-2 sm:grid-cols-6">
              <select value={cmpCarId} onChange={(e) => { setCmpCarId(e.target.value); setCmpGenId(''); }} className="h-8 rounded-lg border border-slate-300 bg-white px-2 text-xs">
                {cars.map((c) => <option key={c.id} value={c.id}>{c.name}</option>)}
              </select>
              <select value={cmpGenId} onChange={(e) => setCmpGenId(e.target.value)} className="h-8 rounded-lg border border-slate-300 bg-white px-2 text-xs">
                <option value="">All Generations</option>
                {cmpCarGens.map((g) => <option key={g.id} value={g.id}>{g.name}</option>)}
              </select>
              <input type="number" placeholder="Year From" value={cmpYearFrom} onChange={(e) => setCmpYearFrom(e.target.value)} className="h-8 rounded-lg border border-slate-300 bg-white px-2 text-xs" />
              <input type="number" placeholder="Year To" value={cmpYearTo} onChange={(e) => setCmpYearTo(e.target.value)} className="h-8 rounded-lg border border-slate-300 bg-white px-2 text-xs" />
              <select value={cmpFuel} onChange={(e) => setCmpFuel(e.target.value)} className="h-8 rounded-lg border border-slate-300 bg-white px-2 text-xs">
                <option value="">All Fuels</option>
                {['Petrol', 'CNG', 'Diesel', 'Strong Hybrid'].map((f) => <option key={f}>{f}</option>)}
              </select>
              <button type="button" onClick={addCompatibilityRow} className="h-8 rounded-lg bg-slate-900 text-xs font-semibold text-white hover:bg-slate-800">
                Add Fitment
              </button>
            </div>
          </div>

          <div className="flex justify-end gap-2 border-t border-slate-200 pt-3">
            <button type="button" onClick={() => setShowForm(false)} className="rounded-lg border border-slate-300 bg-white px-4 py-2 text-xs font-semibold text-slate-700 hover:bg-slate-50">
              Cancel
            </button>
            <button type="submit" className="rounded-lg bg-blue-700 px-5 py-2 text-xs font-semibold text-white hover:bg-blue-800">
              Save Product
            </button>
          </div>
        </form>
      )}

      {/* Clean Products Table */}
      <div className="overflow-x-auto rounded-xl border border-slate-200 bg-white">
        <table className="w-full text-left text-xs">
          <thead className="border-b border-slate-200 bg-slate-50 text-slate-600">
            <tr>
              <th className="p-3">Part</th>
              <th className="p-3">Part No.</th>
              <th className="p-3">Category</th>
              <th className="p-3">Price</th>
              <th className="p-3">Stock</th>
              <th className="p-3">Compatible Cars</th>
              <th className="p-3 text-right">Actions</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-slate-100">
            {pageItems.map((p) => {
              const carList = Array.from(new Set(p.compatibility.map((c) => c.car_name).filter(Boolean)));
              const thumb = p.images.find((i) => i.is_primary)?.image_url || p.images[0]?.image_url || '/images/parts/oil-filter.jpg';
              const stockQty = p.inventory.stock_quantity;
              return (
                <tr key={p.id} className="hover:bg-slate-50">
                  <td className="p-3">
                    <div className="flex items-center gap-2.5">
                      <img src={thumb} alt={p.name} className="h-9 w-9 shrink-0 rounded border border-slate-200 bg-white object-contain p-0.5" />
                      <div>
                        <div className="font-semibold text-slate-900">{p.name}</div>
                        {p.status !== 'active' && (
                          <span className="rounded bg-slate-100 px-1.5 py-0.5 text-[10px] font-semibold uppercase text-slate-600">
                            {p.status}
                          </span>
                        )}
                      </div>
                    </div>
                  </td>
                  <td className="p-3 font-mono text-slate-700">{p.oem_number || p.internal_sku}</td>
                  <td className="p-3 text-slate-600">{p.category_name}</td>
                  <td className="p-3 font-semibold text-slate-900">
                    {formatINR(p.selling_price)}
                    {p.discount_percent > 0 && (
                      <span className="ml-1 text-[11px] font-medium text-emerald-700">({p.discount_percent}% off)</span>
                    )}
                  </td>
                  <td className="p-3">
                    <span
                      className={`inline-block rounded-full px-2 py-0.5 text-[11px] font-bold ${
                        stockQty <= 0
                          ? 'bg-red-50 text-red-700'
                          : stockQty <= p.inventory.min_stock_level
                          ? 'bg-amber-50 text-amber-700'
                          : 'bg-emerald-50 text-emerald-700'
                      }`}
                    >
                      {stockQty}
                    </span>
                  </td>
                  <td className="p-3 text-slate-600">
                    {carList.length === 0
                      ? 'Unmapped'
                      : carList.length <= 3
                      ? carList.join(', ')
                      : `${carList.slice(0, 3).join(', ')} +${carList.length - 3}`}
                  </td>
                  <td className="p-3 text-right whitespace-nowrap">
                    <button
                      type="button"
                      onClick={() => openEdit(p)}
                      className="mr-3 inline-flex items-center gap-1 rounded-md border border-blue-200 bg-blue-50 px-2.5 py-1 font-semibold text-blue-700 hover:bg-blue-700 hover:text-white"
                    >
                      <Edit2 className="h-3 w-3" /> Edit
                    </button>
                    <button
                      type="button"
                      onClick={async () => {
                        await dataService.deleteProduct(p.id);
                        await loadAll();
                      }}
                      className="inline-flex items-center text-red-600 hover:text-red-800"
                      title="Delete product"
                    >
                      <Trash2 className="h-3.5 w-3.5" />
                    </button>
                  </td>
                </tr>
              );
            })}
          </tbody>
        </table>
      </div>

      {/* Pagination */}
      {filtered.length > PAGE_SIZE && (
        <div className="flex flex-wrap items-center justify-between gap-2 text-xs text-slate-600">
          <span>
            Showing {(safePage - 1) * PAGE_SIZE + 1}–{Math.min(safePage * PAGE_SIZE, filtered.length)} of {filtered.length} parts
          </span>
          <div className="flex items-center gap-2">
            <button
              type="button"
              disabled={safePage <= 1}
              onClick={() => setPage((p) => Math.max(1, p - 1))}
              className="rounded-lg border border-slate-300 bg-white px-3 py-1.5 font-semibold disabled:opacity-40"
            >
              Previous
            </button>
            <span className="font-semibold text-slate-900">
              Page {safePage} of {totalPages}
            </span>
            <button
              type="button"
              disabled={safePage >= totalPages}
              onClick={() => setPage((p) => Math.min(totalPages, p + 1))}
              className="rounded-lg border border-slate-300 bg-white px-3 py-1.5 font-semibold disabled:opacity-40"
            >
              Next
            </button>
          </div>
        </div>
      )}
    </div>
  );
}
