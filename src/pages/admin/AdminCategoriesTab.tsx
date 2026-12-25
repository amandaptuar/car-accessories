import React, { useEffect, useState } from 'react';
import { Edit2, Plus, Trash2, Upload } from 'lucide-react';
import { dataService } from '../../services/dataService';
import { slugify } from '../../lib/imageValidation';
import type { Category, Subcategory } from '../../types/database';

export function AdminCategoriesTab() {
  const [categories, setCategories] = useState<Category[]>([]);
  const [subcategories, setSubcategories] = useState<Subcategory[]>([]);
  const [editing, setEditing] = useState<Category | null>(null);
  const [form, setForm] = useState({ name: '', slug: '', description: '', image_url: '', display_order: 1, is_active: true });
  const [subName, setSubName] = useState('');
  const [selectedCatId, setSelectedCatId] = useState('');
  const [msg, setMsg] = useState<string | null>(null);

  const load = async () => {
    const res = await dataService.getCategories(true);
    setCategories(res.categories);
    setSubcategories(res.subcategories);
    if (!selectedCatId && res.categories[0]) setSelectedCatId(res.categories[0].id);
  };

  useEffect(() => {
    load();
  }, []);

  const handleSave = async (e: React.FormEvent) => {
    e.preventDefault();
    await dataService.upsertCategory({
      id: editing?.id,
      name: form.name,
      slug: form.slug || slugify(form.name),
      description: form.description,
      image_url: form.image_url || null,
      display_order: Number(form.display_order),
      is_active: form.is_active,
    });
    setEditing(null);
    setForm({ name: '', slug: '', description: '', image_url: '', display_order: categories.length + 1, is_active: true });
    setMsg('Category saved.');
    load();
  };

  const handleImageUpload = async (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (!file) return;
    try {
      const url = await dataService.uploadMediaImage(file, 'categories');
      setForm((f) => ({ ...f, image_url: url }));
    } catch (err) {
      setMsg(err instanceof Error ? err.message : 'Upload failed');
    }
  };

  const handleAddSub = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!selectedCatId || !subName.trim()) return;
    await dataService.addSubcategory({
      category_id: selectedCatId,
      name: subName.trim(),
      slug: slugify(subName),
      display_order: subcategories.filter((s) => s.category_id === selectedCatId).length + 1,
      is_active: true,
    });
    setSubName('');
    setMsg('Subcategory added.');
    load();
  };

  return (
    <div className="space-y-6">
      <div>
        <h2 className="text-lg font-bold text-slate-900">Categories &amp; Subcategories ({categories.length})</h2>
        <p className="text-xs text-slate-600">All 6 core categories and their subcategories are editable here.</p>
      </div>

      {msg && <div className="rounded bg-brand-50 px-3 py-2 text-xs text-brand-800">{msg}</div>}

      <form onSubmit={handleSave} className="grid grid-cols-1 gap-3 rounded-xl border border-slate-200 bg-white p-5 sm:grid-cols-3">
        <input required placeholder="Category Name" value={form.name} onChange={(e) => setForm({ ...form, name: e.target.value, slug: editing ? form.slug : slugify(e.target.value) })} className="h-9 rounded border border-slate-300 px-3 text-xs" />
        <input required placeholder="Slug" value={form.slug} onChange={(e) => setForm({ ...form, slug: e.target.value })} className="h-9 rounded border border-slate-300 px-3 text-xs" />
        <input type="number" placeholder="Order" value={form.display_order} onChange={(e) => setForm({ ...form, display_order: Number(e.target.value) })} className="h-9 rounded border border-slate-300 px-3 text-xs" />
        <div className="sm:col-span-2 flex gap-2">
          <input placeholder="Category Image URL" value={form.image_url} onChange={(e) => setForm({ ...form, image_url: e.target.value })} className="h-9 flex-1 rounded border border-slate-300 px-3 text-xs" />
          <label className="inline-flex h-9 cursor-pointer items-center gap-1 rounded border border-slate-300 bg-slate-50 px-3 text-xs font-medium">
            <Upload className="h-3.5 w-3.5" /> Upload
            <input type="file" accept="image/jpeg,image/png,image/webp" onChange={handleImageUpload} className="hidden" />
          </label>
        </div>
        <label className="flex items-center gap-2 text-xs">
          <input type="checkbox" checked={form.is_active} onChange={(e) => setForm({ ...form, is_active: e.target.checked })} /> Active
        </label>
        <input placeholder="Description" value={form.description} onChange={(e) => setForm({ ...form, description: e.target.value })} className="sm:col-span-3 h-9 rounded border border-slate-300 px-3 text-xs" />
        <div className="sm:col-span-3 flex justify-end gap-2">
          {editing && (
            <button type="button" onClick={() => { setEditing(null); setForm({ name: '', slug: '', description: '', image_url: '', display_order: categories.length + 1, is_active: true }); }} className="rounded border border-slate-300 px-3 py-1.5 text-xs">
              Cancel Edit
            </button>
          )}
          <button type="submit" className="inline-flex items-center gap-1 rounded bg-brand-700 px-4 py-1.5 text-xs font-semibold text-white">
            <Plus className="h-3.5 w-3.5" /> {editing ? 'Update Category' : 'Add Category'}
          </button>
        </div>
      </form>

      <div className="grid grid-cols-1 gap-4 md:grid-cols-2">
        {categories.map((cat) => {
          const subs = subcategories.filter((s) => s.category_id === cat.id);
          return (
            <div key={cat.id} className="rounded-xl border border-slate-200 bg-white p-4">
              <div className="flex items-center justify-between">
                <div className="flex items-center gap-3">
                  <img src={cat.image_url || '/images/parts/oil-filter.jpg'} alt={cat.name} className="h-10 w-10 rounded border border-slate-100 object-contain" />
                  <div>
                    <div className="text-sm font-bold text-slate-900">#{cat.display_order} {cat.name}</div>
                    <div className="text-xs text-slate-500">{subs.length} subcategories • {cat.is_active ? 'Active' : 'Inactive'}</div>
                  </div>
                </div>
                <div className="flex gap-2 text-xs">
                  <button
                    type="button"
                    onClick={() => {
                      setEditing(cat);
                      setForm({
                        name: cat.name,
                        slug: cat.slug,
                        description: cat.description || '',
                        image_url: cat.image_url || '',
                        display_order: cat.display_order,
                        is_active: cat.is_active,
                      });
                    }}
                    className="text-brand-700 hover:underline inline-flex items-center gap-1"
                  >
                    <Edit2 className="h-3.5 w-3.5" /> Edit
                  </button>
                  <button type="button" onClick={async () => { await dataService.deleteCategory(cat.id); load(); }} className="text-red-600 hover:underline inline-flex items-center gap-1">
                    <Trash2 className="h-3.5 w-3.5" />
                  </button>
                </div>
              </div>
              <div className="mt-3 flex flex-wrap gap-1">
                {subs.map((s) => (
                  <span key={s.id} className="rounded bg-slate-100 px-2 py-0.5 text-[11px] text-slate-700">{s.name}</span>
                ))}
              </div>
            </div>
          );
        })}
      </div>

      {/* Quick Subcategory Adder */}
      <form onSubmit={handleAddSub} className="flex flex-wrap items-center gap-2 rounded-xl border border-slate-200 bg-white p-4">
        <span className="text-xs font-bold text-slate-900">Add Subcategory:</span>
        <select value={selectedCatId} onChange={(e) => setSelectedCatId(e.target.value)} className="h-9 rounded border border-slate-300 px-2.5 text-xs">
          {categories.map((c) => <option key={c.id} value={c.id}>{c.name}</option>)}
        </select>
        <input required placeholder="Subcategory Name" value={subName} onChange={(e) => setSubName(e.target.value)} className="h-9 flex-1 min-w-[180px] rounded border border-slate-300 px-3 text-xs" />
        <button type="submit" className="h-9 rounded bg-slate-900 px-4 text-xs font-semibold text-white">Add</button>
      </form>
    </div>
  );
}
