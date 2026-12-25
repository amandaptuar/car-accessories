import React, { useEffect, useState } from 'react';
import { Edit2, Plus, Trash2, Upload, X } from 'lucide-react';
import { dataService } from '../../services/dataService';
import { formatINR } from '../../lib/pricing';
import { slugify } from '../../lib/imageValidation';
import type { Car, CarGeneration, Category, Product, ProductCompatibility, Subcategory } from '../../types/database';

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

  const [form, setForm] = useState({
    name: '',
    slug: '',
    description: '',
    internal_sku: '',
    oem_number: '',
    manufacturer_part_number: '',
    category_id: '',
    subcategory_id: '',
    brand: '',
    purchase_price: 0,
    selling_price: 0,
    discount_percent: 0,
    gst_rate: 18,
    initial_stock: 10,
    min_stock_level: 5,
    weight_grams: 0,
    dimensions_cm: '',
    material: '',
    warranty_info: '',
    return_eligible: true,
    return_window_days: 7,
    product_type: 'OEM Equivalent',
    specifications_text: '{}',
    status: 'active' as Product['status'],
    is_featured: false,
    is_demo: false,
  });

  const [images, setImages] = useState<{ image_url: string; is_primary: boolean }[]>([]);
  const [newImgUrl, setNewImgUrl] = useState('');
  const [compatList, setCompatList] = useState<Omit<ProductCompatibility, 'id' | 'product_id'>[]>([]);

  // Compatibility row builder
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
      brand: '',
      purchase_price: 0,
      selling_price: 0,
      discount_percent: 0,
      gst_rate: 18,
      initial_stock: 10,
      min_stock_level: 5,
      weight_grams: 0,
      dimensions_cm: '',
      material: '',
      warranty_info: '',
      return_eligible: true,
      return_window_days: 7,
      product_type: 'OEM Equivalent',
      specifications_text: '{}',
      status: 'active',
      is_featured: false,
      is_demo: false,
    });
    setImages([]);
    setCompatList([]);
    setShowForm(true);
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
      setMsg('Product and vehicle compatibility saved.');
      loadAll();
    } catch (err) {
      setMsg(err instanceof Error ? err.message : 'Save failed');
    }
  };

  const filtered = products.filter((p) => {
    const q = search.trim().toLowerCase();
    if (!q) return true;
    return (
      p.name.toLowerCase().includes(q) ||
      p.internal_sku.toLowerCase().includes(q) ||
      (p.oem_number || '').toLowerCase().includes(q)
    );
  });

  const catSubcategories = subcategories.filter((s) => s.category_id === form.category_id);
  const cmpCarGens = generations.filter((g) => g.car_id === cmpCarId);

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div>
          <h2 className="text-lg font-bold text-slate-900">Product &amp; Compatibility Management ({products.length})</h2>
          <p className="text-xs text-slate-600">Manage SKUs, OEM numbers, pricing, images, and vehicle fitment rules.</p>
        </div>
        <div className="flex gap-2">
          <input
            type="search"
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            placeholder="Search SKU, OEM, name..."
            className="h-9 rounded-md border border-slate-300 px-3 text-xs"
          />
          <button
            type="button"
            onClick={openNew}
            className="inline-flex h-9 items-center gap-1.5 rounded-md bg-brand-700 px-3.5 text-xs font-semibold text-white"
          >
            <Plus className="h-4 w-4" /> Add Product
          </button>
        </div>
      </div>

      {msg && <div className="rounded bg-brand-50 px-3 py-2 text-xs text-brand-800">{msg}</div>}

      {showForm && (
        <form onSubmit={handleSave} className="space-y-5 rounded-xl border border-slate-200 bg-white p-5">
          <div className="flex items-center justify-between border-b border-slate-100 pb-3">
            <h3 className="text-sm font-bold text-slate-900">{editingId ? 'Edit Product' : 'Create New Spare Part'}</h3>
            <button type="button" onClick={() => setShowForm(false)} className="text-slate-500 hover:text-slate-800"><X className="h-4 w-4" /></button>
          </div>

          <div className="grid grid-cols-1 gap-3 sm:grid-cols-3">
            <input required placeholder="Product Name *" value={form.name} onChange={(e) => setForm({ ...form, name: e.target.value, slug: editingId ? form.slug : slugify(e.target.value) })} className="h-9 rounded border border-slate-300 px-3 text-xs" />
            <input required placeholder="Slug *" value={form.slug} onChange={(e) => setForm({ ...form, slug: e.target.value })} className="h-9 rounded border border-slate-300 px-3 text-xs" />
            <input required placeholder="Internal SKU *" value={form.internal_sku} onChange={(e) => setForm({ ...form, internal_sku: e.target.value })} className="h-9 rounded border border-slate-300 px-3 text-xs" />

            <input placeholder="OEM Part Number" value={form.oem_number} onChange={(e) => setForm({ ...form, oem_number: e.target.value })} className="h-9 rounded border border-slate-300 px-3 text-xs" />
            <input placeholder="Manufacturer Part Number" value={form.manufacturer_part_number} onChange={(e) => setForm({ ...form, manufacturer_part_number: e.target.value })} className="h-9 rounded border border-slate-300 px-3 text-xs" />
            <input required placeholder="Brand *" value={form.brand} onChange={(e) => setForm({ ...form, brand: e.target.value })} className="h-9 rounded border border-slate-300 px-3 text-xs" />

            <select required value={form.category_id} onChange={(e) => setForm({ ...form, category_id: e.target.value, subcategory_id: '' })} className="h-9 rounded border border-slate-300 px-2.5 text-xs">
              <option value="">Select Category *</option>
              {categories.map((c) => <option key={c.id} value={c.id}>{c.name}</option>)}
            </select>
            <select value={form.subcategory_id} onChange={(e) => setForm({ ...form, subcategory_id: e.target.value })} className="h-9 rounded border border-slate-300 px-2.5 text-xs">
              <option value="">Select Subcategory</option>
              {catSubcategories.map((s) => <option key={s.id} value={s.id}>{s.name}</option>)}
            </select>
            <select value={form.product_type} onChange={(e) => setForm({ ...form, product_type: e.target.value })} className="h-9 rounded border border-slate-300 px-2.5 text-xs">
              {['Genuine OEM', 'OEM Equivalent', 'Aftermarket', 'Maintenance Fluid'].map((t) => <option key={t}>{t}</option>)}
            </select>

            <div>
              <label className="block text-[10px] text-slate-500">Purchase Price (₹)</label>
              <input type="number" step="0.01" value={form.purchase_price} onChange={(e) => setForm({ ...form, purchase_price: Number(e.target.value) })} className="h-9 w-full rounded border border-slate-300 px-3 text-xs" />
            </div>
            <div>
              <label className="block text-[10px] text-slate-500">Selling Price (₹) *</label>
              <input type="number" step="0.01" required value={form.selling_price} onChange={(e) => setForm({ ...form, selling_price: Number(e.target.value) })} className="h-9 w-full rounded border border-slate-300 px-3 text-xs" />
            </div>
            <div>
              <label className="block text-[10px] text-slate-500">Discount %</label>
              <input type="number" min={0} max={95} value={form.discount_percent} onChange={(e) => setForm({ ...form, discount_percent: Number(e.target.value) })} className="h-9 w-full rounded border border-slate-300 px-3 text-xs" />
            </div>

            <div>
              <label className="block text-[10px] text-slate-500">GST Rate %</label>
              <input type="number" value={form.gst_rate} onChange={(e) => setForm({ ...form, gst_rate: Number(e.target.value) })} className="h-9 w-full rounded border border-slate-300 px-3 text-xs" />
            </div>
            {!editingId && (
              <div>
                <label className="block text-[10px] text-slate-500">Initial Stock</label>
                <input type="number" min={0} value={form.initial_stock} onChange={(e) => setForm({ ...form, initial_stock: Number(e.target.value) })} className="h-9 w-full rounded border border-slate-300 px-3 text-xs" />
              </div>
            )}
            <div>
              <label className="block text-[10px] text-slate-500">Min Stock Alert</label>
              <input type="number" min={0} value={form.min_stock_level} onChange={(e) => setForm({ ...form, min_stock_level: Number(e.target.value) })} className="h-9 w-full rounded border border-slate-300 px-3 text-xs" />
            </div>

            <input placeholder="Material" value={form.material} onChange={(e) => setForm({ ...form, material: e.target.value })} className="h-9 rounded border border-slate-300 px-3 text-xs" />
            <input placeholder="Dimensions (cm)" value={form.dimensions_cm} onChange={(e) => setForm({ ...form, dimensions_cm: e.target.value })} className="h-9 rounded border border-slate-300 px-3 text-xs" />
            <input placeholder="Warranty Info" value={form.warranty_info} onChange={(e) => setForm({ ...form, warranty_info: e.target.value })} className="h-9 rounded border border-slate-300 px-3 text-xs" />

            <select value={form.status} onChange={(e) => setForm({ ...form, status: e.target.value as Product['status'] })} className="h-9 rounded border border-slate-300 px-2.5 text-xs">
              <option value="active">Active</option>
              <option value="draft">Draft</option>
              <option value="archived">Archived</option>
            </select>

            <div className="sm:col-span-2 flex flex-wrap items-center gap-4 text-xs">
              <label className="flex items-center gap-1.5"><input type="checkbox" checked={form.is_featured} onChange={(e) => setForm({ ...form, is_featured: e.target.checked })} /> Featured</label>
              <label className="flex items-center gap-1.5"><input type="checkbox" checked={form.return_eligible} onChange={(e) => setForm({ ...form, return_eligible: e.target.checked })} /> Return Eligible</label>
              <label className="flex items-center gap-1.5"><input type="checkbox" checked={form.is_demo} onChange={(e) => setForm({ ...form, is_demo: e.target.checked })} /> Demo Sample Flag</label>
            </div>

            <textarea required rows={3} placeholder="Product Description *" value={form.description} onChange={(e) => setForm({ ...form, description: e.target.value })} className="sm:col-span-3 rounded border border-slate-300 p-2.5 text-xs" />
            <textarea rows={2} placeholder='Specifications JSON e.g. {"Thread":"3/4-16"}' value={form.specifications_text} onChange={(e) => setForm({ ...form, specifications_text: e.target.value })} className="sm:col-span-3 rounded border border-slate-300 p-2.5 font-mono text-xs" />
          </div>

          {/* Image Manager */}
          <div className="border-t border-slate-100 pt-4">
            <h4 className="text-xs font-bold text-slate-900">Product Images</h4>
            <div className="mt-2 flex flex-wrap gap-3">
              {images.map((im, idx) => (
                <div key={idx} className="relative rounded border border-slate-200 p-1.5 text-center">
                  <img src={im.image_url} alt="" className="h-16 w-16 object-contain" />
                  <div className="mt-1 flex justify-center gap-1 text-[10px]">
                    <button
                      type="button"
                      onClick={() => setImages((prev) => prev.map((x, i) => ({ ...x, is_primary: i === idx })))}
                      className={`rounded px-1 ${im.is_primary ? 'bg-brand-700 text-white' : 'bg-slate-100'}`}
                    >
                      {im.is_primary ? 'Primary' : 'Set Primary'}
                    </button>
                    <button type="button" onClick={() => setImages((prev) => prev.filter((_, i) => i !== idx))} className="text-red-600">×</button>
                  </div>
                </div>
              ))}
            </div>
            <div className="mt-2 flex flex-wrap gap-2">
              <input value={newImgUrl} onChange={(e) => setNewImgUrl(e.target.value)} placeholder="Paste HTTPS image URL" className="h-8 flex-1 rounded border border-slate-300 px-2.5 text-xs" />
              <button
                type="button"
                onClick={() => {
                  if (!newImgUrl.trim()) return;
                  setImages((prev) => [...prev, { image_url: newImgUrl.trim(), is_primary: prev.length === 0 }]);
                  setNewImgUrl('');
                }}
                className="h-8 rounded border border-slate-300 px-3 text-xs font-medium"
              >
                Add URL
              </button>
              <label className="inline-flex h-8 cursor-pointer items-center gap-1 rounded border border-slate-300 bg-slate-50 px-3 text-xs font-medium">
                <Upload className="h-3.5 w-3.5" /> Upload Image
                <input type="file" accept="image/jpeg,image/png,image/webp" onChange={handleUploadProductImage} className="hidden" />
              </label>
            </div>
          </div>

          {/* Compatibility Matrix Builder */}
          <div className="border-t border-slate-100 pt-4">
            <h4 className="text-xs font-bold text-slate-900">Vehicle Compatibility Assignment</h4>
            <div className="mt-2 grid grid-cols-2 gap-2 sm:grid-cols-6">
              <select value={cmpCarId} onChange={(e) => { setCmpCarId(e.target.value); setCmpGenId(''); }} className="h-8 rounded border border-slate-300 px-2 text-xs">
                {cars.map((c) => <option key={c.id} value={c.id}>Maruti {c.name}</option>)}
              </select>
              <select value={cmpGenId} onChange={(e) => setCmpGenId(e.target.value)} className="h-8 rounded border border-slate-300 px-2 text-xs">
                <option value="">All Generations</option>
                {cmpCarGens.map((g) => <option key={g.id} value={g.id}>{g.name}</option>)}
              </select>
              <input type="number" placeholder="Year From" value={cmpYearFrom} onChange={(e) => setCmpYearFrom(e.target.value)} className="h-8 rounded border border-slate-300 px-2 text-xs" />
              <input type="number" placeholder="Year To" value={cmpYearTo} onChange={(e) => setCmpYearTo(e.target.value)} className="h-8 rounded border border-slate-300 px-2 text-xs" />
              <select value={cmpFuel} onChange={(e) => setCmpFuel(e.target.value)} className="h-8 rounded border border-slate-300 px-2 text-xs">
                <option value="">All Fuels</option>
                {['Petrol', 'CNG', 'Diesel', 'Mild Hybrid', 'Strong Hybrid'].map((f) => <option key={f}>{f}</option>)}
              </select>
              <button type="button" onClick={addCompatibilityRow} className="h-8 rounded bg-slate-900 text-xs font-semibold text-white">Add Fitment</button>
            </div>

            {compatList.length > 0 && (
              <div className="mt-2 flex flex-wrap gap-2">
                {compatList.map((c, idx) => (
                  <span key={idx} className="inline-flex items-center gap-1.5 rounded-full border border-brand-200 bg-brand-50 px-3 py-1 text-[11px] text-brand-800">
                    Maruti {c.car_name} {c.generation_name ? `(${c.generation_name})` : ''} {c.year_from || ''}-{c.year_to || ''} {c.fuel_type || ''}
                    <button type="button" onClick={() => setCompatList((prev) => prev.filter((_, i) => i !== idx))} className="text-red-600 font-bold">×</button>
                  </span>
                ))}
              </div>
            )}
          </div>

          <div className="flex justify-end gap-2">
            <button type="button" onClick={() => setShowForm(false)} className="rounded border border-slate-300 px-4 py-2 text-xs">Cancel</button>
            <button type="submit" className="rounded bg-brand-700 px-5 py-2 text-xs font-semibold text-white">Save Product</button>
          </div>
        </form>
      )}

      {/* Products Table */}
      <div className="overflow-x-auto rounded-xl border border-slate-200 bg-white">
        <table className="w-full text-left text-xs">
          <thead className="border-b border-slate-200 bg-slate-50 text-slate-600">
            <tr>
              <th className="p-3">Part</th>
              <th className="p-3">SKU / OEM</th>
              <th className="p-3">Category</th>
              <th className="p-3">Price</th>
              <th className="p-3">Stock</th>
              <th className="p-3">Fits</th>
              <th className="p-3 text-right">Actions</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-slate-100">
            {filtered.map((p) => (
              <tr key={p.id}>
                <td className="p-3 font-semibold text-slate-900">
                  {p.name}
                  {p.is_demo && <span className="ml-1.5 rounded bg-amber-100 px-1.5 py-0.5 text-[10px] text-amber-800">Demo</span>}
                </td>
                <td className="p-3 font-mono">{p.internal_sku}<br /><span className="text-slate-500">{p.oem_number || '—'}</span></td>
                <td className="p-3">{p.category_name}</td>
                <td className="p-3">{formatINR(p.selling_price)} ({p.discount_percent}% off)</td>
                <td className="p-3 font-semibold">{p.inventory.stock_quantity}</td>
                <td className="p-3">{[...new Set(p.compatibility.map((c) => c.car_name).filter(Boolean))].join(', ') || 'Unmapped'}</td>
                <td className="p-3 text-right space-x-2">
                  <button type="button" onClick={() => openEdit(p)} className="text-brand-700 hover:underline inline-flex items-center gap-1"><Edit2 className="h-3.5 w-3.5" /> Edit</button>
                  <button type="button" onClick={async () => { await dataService.deleteProduct(p.id); loadAll(); }} className="text-red-600 hover:underline inline-flex items-center gap-1"><Trash2 className="h-3.5 w-3.5" /></button>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}
