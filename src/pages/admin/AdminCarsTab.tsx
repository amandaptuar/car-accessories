import React, { useEffect, useState } from 'react';
import { Edit2, Plus, Trash2, Upload } from 'lucide-react';
import { dataService } from '../../services/dataService';
import { slugify } from '../../lib/imageValidation';
import type { Car, CarGeneration, CarVariant } from '../../types/database';

export function AdminCarsTab() {
  const [cars, setCars] = useState<Car[]>([]);
  const [generations, setGenerations] = useState<CarGeneration[]>([]);
  const [variants, setVariants] = useState<CarVariant[]>([]);
  const [editing, setEditing] = useState<Car | null>(null);
  const [showForm, setShowForm] = useState(false);
  const [statusMsg, setStatusMsg] = useState<string | null>(null);

  const [form, setForm] = useState({
    name: '',
    slug: '',
    body_type: 'Hatchback',
    image_url: '',
    summary: '',
    year_start: 2020,
    year_end: '' as string,
    is_discontinued: false,
    is_active: true,
    display_order: 1,
  });

  // Generation & Variant quick add
  const [selectedCarForConfig, setSelectedCarForConfig] = useState('');
  const [genForm, setGenForm] = useState({ name: '', code: '', year_from: 2022, year_to: '' });
  const [varForm, setVarForm] = useState({
    generation_id: '',
    name: '',
    fuel_type: 'Petrol',
    engine_spec: '',
    transmission: 'Manual',
  });

  const loadAll = async () => {
    const [c, gv] = await Promise.all([
      dataService.getCars(true),
      dataService.getAllGenerationsAndVariants(),
    ]);
    setCars(c);
    setGenerations(gv.generations);
    setVariants(gv.variants);
    if (!selectedCarForConfig && c[0]) setSelectedCarForConfig(c[0].id);
  };

  useEffect(() => {
    loadAll();
  }, []);

  const handleEdit = (car: Car) => {
    setEditing(car);
    setForm({
      name: car.name,
      slug: car.slug,
      body_type: car.body_type,
      image_url: car.image_url,
      summary: car.summary || '',
      year_start: car.year_start,
      year_end: car.year_end ? String(car.year_end) : '',
      is_discontinued: car.is_discontinued,
      is_active: car.is_active,
      display_order: car.display_order,
    });
    setShowForm(true);
  };

  const handleUploadImage = async (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (!file) return;
    try {
      const url = await dataService.uploadMediaImage(file, 'cars');
      setForm((f) => ({ ...f, image_url: url }));
      setStatusMsg('Car image uploaded and validated.');
    } catch (err) {
      setStatusMsg(err instanceof Error ? err.message : 'Image upload failed');
    }
  };

  const handleSubmitCar = async (e: React.FormEvent) => {
    e.preventDefault();
    try {
      await dataService.upsertCar({
        id: editing?.id,
        name: form.name,
        slug: form.slug || slugify(form.name),
        body_type: form.body_type,
        image_url: form.image_url,
        summary: form.summary,
        year_start: Number(form.year_start),
        year_end: form.year_end ? Number(form.year_end) : null,
        is_discontinued: form.is_discontinued,
        is_active: form.is_active,
        display_order: Number(form.display_order),
      });
      setShowForm(false);
      setEditing(null);
      setStatusMsg('Car saved successfully.');
      loadAll();
    } catch (err) {
      setStatusMsg(err instanceof Error ? err.message : 'Failed to save car');
    }
  };

  const handleAddGeneration = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!selectedCarForConfig) return;
    await dataService.addGeneration({
      car_id: selectedCarForConfig,
      name: genForm.name,
      code: genForm.code || null,
      year_from: Number(genForm.year_from),
      year_to: genForm.year_to ? Number(genForm.year_to) : null,
      is_active: true,
    });
    setGenForm({ name: '', code: '', year_from: 2022, year_to: '' });
    setStatusMsg('Generation added.');
    loadAll();
  };

  const handleAddVariant = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!selectedCarForConfig) return;
    await dataService.addVariant({
      car_id: selectedCarForConfig,
      generation_id: varForm.generation_id || null,
      name: varForm.name,
      fuel_type: varForm.fuel_type,
      engine_spec: varForm.engine_spec,
      transmission: varForm.transmission,
      is_active: true,
    });
    setVarForm({ generation_id: '', name: '', fuel_type: 'Petrol', engine_spec: '', transmission: 'Manual' });
    setStatusMsg('Variant added.');
    loadAll();
  };

  const carGens = generations.filter((g) => g.car_id === selectedCarForConfig);
  const carVars = variants.filter((v) => v.car_id === selectedCarForConfig);

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div>
          <h2 className="text-lg font-bold text-slate-900">Car Catalogue Management ({cars.length})</h2>
          <p className="text-xs text-slate-600">Add, edit, reorder, or archive Maruti Suzuki models, generations, and variants.</p>
        </div>
        <button
          type="button"
          onClick={() => {
            setEditing(null);
            setForm({
              name: '',
              slug: '',
              body_type: 'Hatchback',
              image_url: '',
              summary: '',
              year_start: 2024,
              year_end: '',
              is_discontinued: false,
              is_active: true,
              display_order: cars.length + 1,
            });
            setShowForm(true);
          }}
          className="inline-flex items-center gap-1.5 rounded-md bg-brand-700 px-3.5 py-2 text-xs font-semibold text-white"
        >
          <Plus className="h-4 w-4" /> Add New Car
        </button>
      </div>

      {statusMsg && <div className="rounded-md border border-brand-200 bg-brand-50 px-3 py-2 text-xs text-brand-800">{statusMsg}</div>}

      {showForm && (
        <form onSubmit={handleSubmitCar} className="grid grid-cols-1 gap-3 rounded-xl border border-slate-200 bg-white p-5 sm:grid-cols-3">
          <input required placeholder="Car Name (e.g. Baleno)" value={form.name} onChange={(e) => setForm({ ...form, name: e.target.value, slug: editing ? form.slug : slugify(e.target.value) })} className="h-9 rounded border border-slate-300 px-3 text-xs" />
          <input required placeholder="Slug (e.g. baleno)" value={form.slug} onChange={(e) => setForm({ ...form, slug: e.target.value })} className="h-9 rounded border border-slate-300 px-3 text-xs" />
          <select value={form.body_type} onChange={(e) => setForm({ ...form, body_type: e.target.value })} className="h-9 rounded border border-slate-300 px-2.5 text-xs">
            {['Hatchback', 'Sedan', 'Compact SUV', 'SUV', 'MPV', 'Van', 'Utility', 'Commercial'].map((b) => (
              <option key={b} value={b}>{b}</option>
            ))}
          </select>
          <input type="number" required placeholder="Year Start" value={form.year_start} onChange={(e) => setForm({ ...form, year_start: Number(e.target.value) })} className="h-9 rounded border border-slate-300 px-3 text-xs" />
          <input type="number" placeholder="Year End (blank if active)" value={form.year_end} onChange={(e) => setForm({ ...form, year_end: e.target.value })} className="h-9 rounded border border-slate-300 px-3 text-xs" />
          <input type="number" placeholder="Display Order" value={form.display_order} onChange={(e) => setForm({ ...form, display_order: Number(e.target.value) })} className="h-9 rounded border border-slate-300 px-3 text-xs" />
          <div className="sm:col-span-2 flex gap-2">
            <input required placeholder="Image URL (HTTPS or uploaded)" value={form.image_url} onChange={(e) => setForm({ ...form, image_url: e.target.value })} className="h-9 flex-1 rounded border border-slate-300 px-3 text-xs" />
            <label className="inline-flex h-9 cursor-pointer items-center gap-1 rounded border border-slate-300 bg-slate-50 px-3 text-xs font-medium hover:bg-slate-100">
              <Upload className="h-3.5 w-3.5" /> Upload
              <input type="file" accept="image/jpeg,image/png,image/webp" onChange={handleUploadImage} className="hidden" />
            </label>
          </div>
          <div className="flex items-center gap-4 text-xs">
            <label className="flex items-center gap-1.5">
              <input type="checkbox" checked={form.is_discontinued} onChange={(e) => setForm({ ...form, is_discontinued: e.target.checked })} /> Discontinued
            </label>
            <label className="flex items-center gap-1.5">
              <input type="checkbox" checked={form.is_active} onChange={(e) => setForm({ ...form, is_active: e.target.checked })} /> Active
            </label>
          </div>
          <textarea rows={2} placeholder="Vehicle summary" value={form.summary} onChange={(e) => setForm({ ...form, summary: e.target.value })} className="sm:col-span-3 rounded border border-slate-300 p-2 text-xs" />
          <div className="sm:col-span-3 flex justify-end gap-2">
            <button type="button" onClick={() => setShowForm(false)} className="rounded border border-slate-300 px-4 py-1.5 text-xs">Cancel</button>
            <button type="submit" className="rounded bg-brand-700 px-4 py-1.5 text-xs font-semibold text-white">Save Car</button>
          </div>
        </form>
      )}

      {/* Cars Table */}
      <div className="overflow-x-auto rounded-xl border border-slate-200 bg-white">
        <table className="w-full text-left text-xs">
          <thead className="border-b border-slate-200 bg-slate-50 text-slate-600">
            <tr>
              <th className="p-3">Order</th>
              <th className="p-3">Photo</th>
              <th className="p-3">Car Name</th>
              <th className="p-3">Body</th>
              <th className="p-3">Years</th>
              <th className="p-3">Status</th>
              <th className="p-3 text-right">Actions</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-slate-100">
            {cars.map((car) => (
              <tr key={car.id}>
                <td className="p-3 font-mono">{car.display_order}</td>
                <td className="p-3"><img src={car.image_url} alt={car.name} className="h-9 w-14 rounded object-cover" /></td>
                <td className="p-3 font-semibold text-slate-900">Maruti {car.name}</td>
                <td className="p-3">{car.body_type}</td>
                <td className="p-3">{car.year_start}–{car.year_end ?? 'Present'}</td>
                <td className="p-3">
                  <button
                    type="button"
                    onClick={async () => {
                      await dataService.upsertCar({ ...car, is_active: !car.is_active });
                      loadAll();
                    }}
                    className={`rounded-full px-2 py-0.5 text-[11px] font-medium ${car.is_active ? 'bg-emerald-50 text-emerald-700' : 'bg-slate-100 text-slate-600'}`}
                  >
                    {car.is_active ? 'Active' : 'Hidden'}
                  </button>
                </td>
                <td className="p-3 text-right space-x-2">
                  <button type="button" onClick={() => handleEdit(car)} className="text-brand-700 hover:underline inline-flex items-center gap-1"><Edit2 className="h-3.5 w-3.5" /> Edit</button>
                  <button type="button" onClick={async () => { await dataService.deleteCar(car.id); loadAll(); }} className="text-red-600 hover:underline inline-flex items-center gap-1"><Trash2 className="h-3.5 w-3.5" /> Delete</button>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>

      {/* Generations & Variants Editor */}
      <div className="rounded-xl border border-slate-200 bg-white p-5 space-y-4">
        <div className="flex flex-wrap items-center justify-between gap-3">
          <h3 className="text-sm font-bold text-slate-900">Manage Generations &amp; Variants per Vehicle</h3>
          <select value={selectedCarForConfig} onChange={(e) => setSelectedCarForConfig(e.target.value)} className="h-9 rounded border border-slate-300 px-3 text-xs">
            {cars.map((c) => <option key={c.id} value={c.id}>Maruti {c.name}</option>)}
          </select>
        </div>

        <div className="grid grid-cols-1 gap-6 md:grid-cols-2">
          <div>
            <h4 className="text-xs font-semibold uppercase text-slate-500">Generations ({carGens.length})</h4>
            <ul className="mt-2 space-y-1 text-xs">
              {carGens.map((g) => (
                <li key={g.id} className="rounded border border-slate-100 bg-slate-50 px-3 py-1.5">
                  <strong>{g.name}</strong> ({g.year_from}–{g.year_to ?? 'Present'})
                </li>
              ))}
            </ul>
            <form onSubmit={handleAddGeneration} className="mt-3 grid grid-cols-2 gap-2">
              <input required placeholder="Generation Name" value={genForm.name} onChange={(e) => setGenForm({ ...genForm, name: e.target.value })} className="col-span-2 h-8 rounded border border-slate-300 px-2.5 text-xs" />
              <input type="number" required placeholder="From Year" value={genForm.year_from} onChange={(e) => setGenForm({ ...genForm, year_from: Number(e.target.value) })} className="h-8 rounded border border-slate-300 px-2.5 text-xs" />
              <input type="number" placeholder="To Year (optional)" value={genForm.year_to} onChange={(e) => setGenForm({ ...genForm, year_to: e.target.value })} className="h-8 rounded border border-slate-300 px-2.5 text-xs" />
              <button type="submit" className="col-span-2 h-8 rounded bg-slate-900 text-xs font-semibold text-white">Add Generation</button>
            </form>
          </div>

          <div>
            <h4 className="text-xs font-semibold uppercase text-slate-500">Variants ({carVars.length})</h4>
            <ul className="mt-2 space-y-1 text-xs">
              {carVars.map((v) => (
                <li key={v.id} className="rounded border border-slate-100 bg-slate-50 px-3 py-1.5">
                  <strong>{v.name}</strong> • {v.fuel_type} • {v.engine_spec} ({v.transmission})
                </li>
              ))}
            </ul>
            <form onSubmit={handleAddVariant} className="mt-3 grid grid-cols-2 gap-2">
              <input required placeholder="Variant Name (e.g. Zeta+)" value={varForm.name} onChange={(e) => setVarForm({ ...varForm, name: e.target.value })} className="h-8 rounded border border-slate-300 px-2.5 text-xs" />
              <select value={varForm.generation_id} onChange={(e) => setVarForm({ ...varForm, generation_id: e.target.value })} className="h-8 rounded border border-slate-300 px-2 text-xs">
                <option value="">Any Generation</option>
                {carGens.map((g) => <option key={g.id} value={g.id}>{g.name}</option>)}
              </select>
              <select value={varForm.fuel_type} onChange={(e) => setVarForm({ ...varForm, fuel_type: e.target.value })} className="h-8 rounded border border-slate-300 px-2 text-xs">
                {['Petrol', 'CNG', 'Diesel', 'Mild Hybrid', 'Strong Hybrid'].map((f) => <option key={f}>{f}</option>)}
              </select>
              <select value={varForm.transmission} onChange={(e) => setVarForm({ ...varForm, transmission: e.target.value })} className="h-8 rounded border border-slate-300 px-2 text-xs">
                {['Manual', 'AMT', 'Automatic', 'CVT'].map((t) => <option key={t}>{t}</option>)}
              </select>
              <input required placeholder="Engine Spec (e.g. 1.2L K12N)" value={varForm.engine_spec} onChange={(e) => setVarForm({ ...varForm, engine_spec: e.target.value })} className="col-span-2 h-8 rounded border border-slate-300 px-2.5 text-xs" />
              <button type="submit" className="col-span-2 h-8 rounded bg-slate-900 text-xs font-semibold text-white">Add Variant</button>
            </form>
          </div>
        </div>
      </div>
    </div>
  );
}
