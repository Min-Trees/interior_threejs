import React, { useMemo, useState } from 'react';
import { ChevronDown, Table2 } from 'lucide-react';

/**
 * Hiển thị bảng thông số kỹ thuật, gom nhóm theo specGroup.
 */
const ProductSpecs = ({ specifications = [] }) => {
  const [expanded, setExpanded] = useState(false);

  const groups = useMemo(() => {
    const map = new Map();
    (specifications || []).forEach((s) => {
      const key = s.specGroup || 'Thông số';
      if (!map.has(key)) map.set(key, []);
      map.get(key).push(s);
    });
    return [...map.entries()];
  }, [specifications]);

  if (!groups.length) return null;

  const total = specifications.length;
  const isLong = total > 6;

  return (
    <div className="rounded-2xl border border-stone-200/80 bg-white overflow-hidden">
      <div className="flex items-center justify-between px-4 py-3 border-b border-stone-100">
        <span className="flex items-center gap-2 text-sm font-bold text-stone-800">
          <Table2 size={16} className="text-brand-600" />
          Thông số kỹ thuật
          <span className="text-[11px] font-normal text-stone-500">({total} mục)</span>
        </span>
        {isLong && (
          <button
            type="button"
            onClick={() => setExpanded((v) => !v)}
            className="flex items-center gap-1 text-[11px] font-bold text-brand-600 hover:text-brand-700 transition"
          >
            {expanded ? 'Thu gọn' : 'Xem tất cả'}
            <ChevronDown
              size={13}
              className={`transition-transform ${expanded ? 'rotate-180' : ''}`}
            />
          </button>
        )}
      </div>

      <div className="divide-y divide-stone-100">
        {groups.map(([groupName, items]) => {
          const visible = expanded || !isLong ? items : items.slice(0, 3);
          return (
            <div key={groupName} className="px-4 py-3">
              {groupName && (
                <p className="text-[11px] font-bold uppercase tracking-wide text-brand-700 mb-2">
                  {groupName}
                </p>
              )}
              <dl className="space-y-1.5">
                {visible.map((s) => (
                  <div
                    key={s.id ?? `${s.specKey}-${s.specValue}`}
                    className="flex items-start justify-between gap-4 text-xs"
                  >
                    <dt className="text-stone-500 shrink-0">{s.specKey}</dt>
                    <dd className="text-stone-800 font-medium text-right">{s.specValue}</dd>
                  </div>
                ))}
              </dl>
            </div>
          );
        })}
      </div>
    </div>
  );
};

export default ProductSpecs;
