import React, { useEffect, useMemo, useState } from 'react';
import { Palette, Layers, Ruler, Sparkles, Check, ChevronDown } from 'lucide-react';

/**
 * Hiển thị bảng option cấu hình (màu sắc / chất liệu / kích thước) của sản phẩm.
 * Mỗi option có thể có mã màu HEX để render swatch.
 */
const ProductOptions = ({ options = [], onSelectionChange }) => {
  // Chọn giá trị đầu tiên của mỗi option làm mặc định
  const [selected, setSelected] = useState(() => {
    const init = {};
    (options || []).forEach((o) => {
      if (o?.values?.length) init[o.id] = o.values[0].id;
    });
    return init;
  });

  const [openGroups, setOpenGroups] = useState({});

  const grouped = useMemo(() => {
    const order = { COLOR: 0, MATERIAL: 1, SIZE: 2, STYLE: 3, FINISH: 4, FEATURE: 5 };
    return [...(options || [])]
      .filter((o) => o?.values?.length)
      .sort((a, b) => (order[a.optionType] ?? 99) - (order[b.optionType] ?? 99));
  }, [options]);

  // Phát lựa chọn hiện tại lên component cha (ids để gửi API, labels để hiển thị, delta để tính giá)
  const emitSelection = (selectionMap) => {
    if (!onSelectionChange) return;
    const ids = [];
    const labels = [];
    let totalDelta = 0;
    Object.entries(selectionMap).forEach(([oid, vid]) => {
      const opt = grouped.find((g) => String(g.id) === String(oid));
      const val = opt?.values?.find((v) => String(v.id) === String(vid));
      if (opt && val) {
        ids.push(val.id);
        labels.push(val.name);
        totalDelta += Number(val.priceDelta || 0);
      }
    });
    onSelectionChange({ ids, labels, totalDelta });
  };

  // Phát lựa chọn mặc định ngay khi có options (component cha cần biết giá khởi tạo)
  useEffect(() => {
    if (grouped.length) emitSelection(selected);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [options]);

  if (!grouped.length) return null;

  const iconFor = (type) => {
    switch (type) {
      case 'COLOR': return Palette;
      case 'MATERIAL': return Layers;
      case 'SIZE': return Ruler;
      default: return Sparkles;
    }
  };

  const toggleGroup = (id) => {
    setOpenGroups((prev) => ({ ...prev, [id]: !prev[id] }));
  };

  const handleSelect = (optionId, valueId) => {
    const next = { ...selected, [optionId]: valueId };
    setSelected(next);
    emitSelection(next);
  };

  return (
    <div className="space-y-3">
      {grouped.map((option) => {
        const Icon = iconFor(option.optionType);
        const isColor = option.optionType === 'COLOR';
        const selectedValueId = selected[option.id];
        const isOpen = openGroups[option.id] ?? option.values.length <= 6;

        return (
          <div
            key={option.id}
            className="rounded-2xl border border-stone-200/80 bg-white overflow-hidden"
          >
            <button
              type="button"
              onClick={() => toggleGroup(option.id)}
              className="w-full flex items-center justify-between px-4 py-3 hover:bg-stone-50 transition"
            >
              <span className="flex items-center gap-2 text-sm font-bold text-stone-800">
                <Icon size={16} className="text-brand-600" />
                {option.name}
                {option.description && (
                  <span className="text-[11px] font-normal text-stone-500">
                    ({option.description})
                  </span>
                )}
              </span>
              <ChevronDown
                size={16}
                className={`text-stone-400 transition-transform ${isOpen ? 'rotate-180' : ''}`}
              />
            </button>

            {isOpen && (
              <div className="px-4 pb-4">
                <div className="flex flex-wrap gap-2">
                  {option.values.map((v) => {
                    const isSel = String(selectedValueId) === String(v.id);
                    const delta = v.priceDelta ? Number(v.priceDelta) : 0;

                    return (
                      <button
                        key={v.id}
                        type="button"
                        onClick={() => handleSelect(option.id, v.id)}
                        title={delta !== 0
                          ? `${v.name} (${delta > 0 ? '+' : ''}${delta.toLocaleString('vi-VN')} đ)`
                          : v.name}
                        className={`relative flex items-center gap-2 px-3 py-2 rounded-xl border text-xs transition ${
                          isSel
                            ? 'border-brand-600 bg-brand-50 text-brand-900 font-bold ring-2 ring-brand-500/20'
                            : 'border-stone-200 bg-white hover:bg-stone-50 text-stone-700'
                        }`}
                      >
                        {isColor && v.swatchHex && (
                          <span
                            className="w-4 h-4 rounded-full border border-stone-300 shrink-0"
                            style={{ backgroundColor: v.swatchHex }}
                          />
                        )}
                        <span>{v.name}</span>
                        {delta !== 0 && (
                          <span className="text-[10px] font-normal text-stone-500">
                            {delta > 0 ? '+' : ''}
                            {(delta / 1000000).toFixed(1)}tr
                          </span>
                        )}
                        {isSel && <Check size={12} className="text-brand-600 shrink-0" />}
                      </button>
                    );
                  })}
                </div>
              </div>
            )}
          </div>
        );
      })}
    </div>
  );
};

export default ProductOptions;
