import React from 'react';

export function StatusBadge({ status }: { status: string }) {
  const s = status.toLowerCase();
  let cls = 'bg-slate-100 text-slate-700 border-slate-200';
  if (['delivered', 'confirmed', 'verified', 'active', 'resolved', 'completed', 'approved'].includes(s)) {
    cls = 'bg-emerald-50 text-emerald-800 border-emerald-200';
  } else if (['shipped', 'out for delivery', 'packed', 'processing', 'payment confirmed', 'in_progress'].includes(s)) {
    cls = 'bg-blue-50 text-blue-800 border-blue-200';
  } else if (['pending', 'order placed', 'requested', 'open'].includes(s)) {
    cls = 'bg-amber-50 text-amber-800 border-amber-200';
  } else if (['cancelled', 'failed', 'rejected', 'refunded', 'archived'].includes(s)) {
    cls = 'bg-red-50 text-red-800 border-red-200';
  }

  return (
    <span className={`inline-flex items-center rounded-full border px-2.5 py-0.5 text-xs font-medium ${cls}`}>
      {status}
    </span>
  );
}
