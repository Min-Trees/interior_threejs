import React, { useEffect, useState } from 'react';
import { Layers, ListTree, SlidersHorizontal, Sparkles, Trash2, Plus, RefreshCw, X, Wand2, FileText } from 'lucide-react';
import api from '../api/client';
import useToast from '../context/ToastContext';

const formatPrice = (n) => n ? new Intl.NumberFormat('vi-VN').format(n) + ' đ' : '—';

const TABS = [
  { key: 'variants', label: 'Biến thể SKU', icon: Layers },
  { key: 'options', label: 'Nhóm Option', icon: ListTree },
  { key: 'specs', label: 'Thông số', icon: SlidersHorizontal },
  { key: 'ai', label: 'AI Studio', icon: Sparkles },
];

/**
 * Quản lý thuộc tính sản phẩm (biến thể / option / thông số) + sinh nội dung AI.
 * Dùng chung trong modal quản lý sản phẩm của admin.
 */
const ProductAttributeManager = ({ product, onClose, onChanged, onApplyDescription }) => {
  const { toast, confirm: confirmDialog } = useToast();
  const [tab, setTab] = useState('variants');
  const [busy, setBusy] = useState(null);
  const [error, setError] = useState('');

  const [variants, setVariants] = useState([]);
  const [options, setOptions] = useState([]);
  const [specs, setSpecs] = useState([]);

  const [variantForm, setVariantForm] = useState({ sku: '', colorName: '', materialName: '', dimensions: '', price: '', discountPrice: '', stockQuantity: 5, imageUrl: '' });
  const [optionForm, setOptionForm] = useState({ optionType: 'COLOR', name: '', description: '', values: [{ name: '', swatchHex: '', imageUrl: '', priceDelta: 0 }] });
  const [specForm, setSpecForm] = useState({ specKey: '', specValue: '', specGroup: '' });

  const [aiVariantCount, setAiVariantCount] = useState(4);
  const [aiTone, setAiTone] = useState('STORY');
  const [aiResult, setAiResult] = useState(null);

  const notifyChanged = () => { if (onChanged) onChanged(); };

  const loadAll = async () => {
    try {
      const [vR, oR, sR] = await Promise.all([
        api.get(`/products/${product.id}/variants`),
        api.get(`/products/${product.id}/options`),
        api.get(`/products/${product.id}/specifications`),
      ]);
      if (vR.success && vR.data) setVariants(vR.data);
      if (oR.success && oR.data) setOptions(oR.data);
      if (sR.success && sR.data) setSpecs(sR.data);
    } catch (err) {
      setError(err.message || 'Không tải được thuộc tính sản phẩm');
    }
  };

  useEffect(() => { loadAll(); }, [product.id]);

  const runAi = async (key, path, body, onSuccess) => {
    setBusy(key); setError(''); setAiResult(null);
    try {
      const res = await api.post(`/products/${product.id}/ai/${path}`, body);
      if (onSuccess) onSuccess(res.data);
      setAiResult({ key, data: res.data });
      notifyChanged();
    } catch (err) {
      setError(err.message || 'AI xử lý thất bại');
    } finally {
      setBusy(null);
    }
  };

  const handleAddVariant = async (e) => {
    e.preventDefault();
    try {
      const res = await api.post(`/products/${product.id}/variants`, {
        ...variantForm,
        price: Number(variantForm.price),
        discountPrice: variantForm.discountPrice ? Number(variantForm.discountPrice) : null,
        stockQuantity: Number(variantForm.stockQuantity),
      });
      if (res.success && res.data) {
        setVariants((prev) => [...prev, res.data]);
        setVariantForm({ sku: '', colorName: '', materialName: product.material || '', dimensions: product.dimensions || '', price: product.price || '', discountPrice: '', stockQuantity: 5, imageUrl: '' });
      }
    } catch (err) { setError(err.message || 'Không thể thêm biến thể'); }
  };

  const handleAddOption = async (e) => {
    e.preventDefault();
    try {
      const res = await api.post(`/products/${product.id}/options`, {
        ...optionForm,
        values: optionForm.values.filter((v) => v.name.trim()),
      });
      if (res.success && res.data) {
        setOptions((prev) => [...prev, res.data]);
        setOptionForm({ optionType: 'COLOR', name: '', description: '', values: [{ name: '', swatchHex: '', imageUrl: '', priceDelta: 0 }] });
      }
    } catch (err) { setError(err.message || 'Không thể thêm nhóm option'); }
  };

  const handleAddSpec = async (e) => {
    e.preventDefault();
    try {
      const res = await api.post(`/products/${product.id}/specifications`, specForm);
      if (res.success && res.data) {
        setSpecs((prev) => [...prev, res.data]);
        setSpecForm({ specKey: '', specValue: '', specGroup: '' });
      }
    } catch (err) { setError(err.message || 'Không thể thêm thông số'); }
  };

  const handleDelete = async (kind, id) => {
    if (!await confirmDialog('Xóa mục này?')) return;
    try {
      const path = kind === 'variants' ? `/products/variants/${id}`
        : kind === 'options' ? `/products/options/${id}` : `/products/specifications/${id}`;
      await api.delete(path);
      if (kind === 'variants') setVariants((prev) => prev.filter((i) => i.id !== id));
      if (kind === 'options') setOptions((prev) => prev.filter((i) => i.id !== id));
      if (kind === 'specs') setSpecs((prev) => prev.filter((i) => i.id !== id));
      notifyChanged();
    } catch (err) { setError(err.message || 'Không thể xóa'); }
  };

  return (
    <div className="fixed inset-0 z-50 bg-black/50 backdrop-blur-sm flex items-center justify-center p-4 overflow-y-auto">
      <div className="bg-white rounded-3xl max-w-4xl w-full p-6 space-y-5 my-8 shadow-2xl">
        <div className="flex items-center justify-between border-b pb-3">
          <div>
            <h2 className="text-base font-bold text-stone-900 font-serif">Thuộc Tính & AI — {product.name}</h2>
            <p className="text-[11px] text-stone-500">Quản lý biến thể, tùy chọn cấu hình, thông số; sinh nội dung bằng Groq AI</p>
          </div>
          <button onClick={onClose} className="text-stone-400 hover:text-stone-700"><X className="w-5 h-5" /></button>
        </div>

        {error && <div className="p-2.5 rounded-xl bg-rose-50 border border-rose-200 text-xs text-rose-700">{error}</div>}

        <div className="flex flex-wrap gap-1.5">
          {TABS.map((t) => (
            <button key={t.key} onClick={() => setTab(t.key)}
              className={`px-3 py-1.5 rounded-xl text-xs font-bold flex items-center gap-1.5 border transition ${
                tab === t.key ? 'bg-brand-600 text-white border-brand-600' : 'bg-stone-50 text-stone-700 border-stone-200 hover:bg-stone-100'
              }`}>
              <t.icon className="w-3.5 h-3.5" /> {t.label}
            </button>
          ))}
        </div>

        {/* BIẾN THỂ */}
        {tab === 'variants' && (
          <div className="space-y-3">
            <div className="space-y-2 max-h-52 overflow-y-auto pr-1">
              {variants.length === 0 && <p className="text-xs text-stone-400 italic">Chưa có biến thể SKU nào.</p>}
              {variants.map((v) => (
                <div key={v.id} className="flex items-center justify-between p-3 bg-stone-50 rounded-2xl border border-stone-200/70 text-xs">
                  <div><span className="font-mono font-bold text-brand-700 mr-2">{v.sku}</span>
                    <span className="font-bold">{v.colorName}</span>
                    <span className="text-stone-500 ml-2">{[v.materialName, v.dimensions].filter(Boolean).join(' • ')}</span></div>
                  <div className="flex items-center gap-3">
                    <span className="font-mono font-bold">{formatPrice(v.discountPrice || v.price)}</span>
                    <span className="px-2 py-0.5 rounded-full bg-stone-200 font-mono text-[10px] font-bold">Kho: {v.stockQuantity}</span>
                    <button onClick={() => handleDelete('variants', v.id)} className="text-rose-500 hover:text-rose-700"><Trash2 className="w-3.5 h-3.5" /></button>
                  </div>
                </div>
              ))}
            </div>
            <form onSubmit={handleAddVariant} className="grid grid-cols-2 sm:grid-cols-4 gap-3 pt-3 border-t text-xs">
              {[
                ['sku', 'Mã SKU *'], ['colorName', 'Màu sắc *'], ['materialName', 'Chất liệu'], ['dimensions', 'Kích thước'],
                ['price', 'Giá bán *'], ['discountPrice', 'Giá KM'], ['stockQuantity', 'Tồn kho *'], ['imageUrl', 'Ảnh URL'],
              ].map(([key, label]) => (
                <div key={key}>
                  <label className="font-semibold text-stone-700 block mb-1">{label}</label>
                  <input type={['price', 'discountPrice', 'stockQuantity'].includes(key) ? 'number' : 'text'} required={['sku', 'colorName', 'price'].includes(key)}
                    value={variantForm[key]} onChange={(e) => setVariantForm({ ...variantForm, [key]: e.target.value })}
                    className="w-full px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl" />
                </div>
              ))}
              <div className="col-span-2 sm:col-span-4 flex justify-end">
                <button type="submit" className="px-4 py-2 bg-brand-600 hover:bg-brand-700 text-white font-bold rounded-xl flex items-center gap-1"><Plus className="w-3.5 h-3.5" /> Thêm biến thể</button>
              </div>
            </form>
          </div>
        )}

        {/* OPTIONS */}
        {tab === 'options' && (
          <div className="space-y-3">
            <div className="space-y-2 max-h-52 overflow-y-auto pr-1">
              {options.length === 0 && <p className="text-xs text-stone-400 italic">Chưa có nhóm option nào.</p>}
              {options.map((o) => (
                <div key={o.id} className="p-3 bg-stone-50 rounded-2xl border border-stone-200/70 text-xs">
                  <div className="flex items-center justify-between">
                    <span className="font-bold text-stone-900">{o.name} <span className="text-[10px] font-mono text-brand-600 ml-1">{o.optionType}</span></span>
                    <button onClick={() => handleDelete('options', o.id)} className="text-rose-500 hover:text-rose-700"><Trash2 className="w-3.5 h-3.5" /></button>
                  </div>
                  <p className="text-stone-500 mt-1">
                    {(o.values || []).map((v) => `${v.name}${v.priceDelta ? ` (+${formatPrice(v.priceDelta)})` : ''}`).join(' • ') || '—'}
                  </p>
                </div>
              ))}
            </div>
            <form onSubmit={handleAddOption} className="space-y-3 pt-3 border-t text-xs">
              <div className="grid grid-cols-1 sm:grid-cols-3 gap-3">
                <div>
                  <label className="font-semibold block mb-1">Loại *</label>
                  <select value={optionForm.optionType} onChange={(e) => setOptionForm({ ...optionForm, optionType: e.target.value })}
                    className="w-full px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl">
                    {['COLOR', 'MATERIAL', 'SIZE', 'STYLE', 'FINISH', 'FEATURE'].map((t) => <option key={t}>{t}</option>)}
                  </select>
                </div>
                <div className="sm:col-span-2">
                  <label className="font-semibold block mb-1">Tên nhóm *</label>
                  <input required value={optionForm.name} onChange={(e) => setOptionForm({ ...optionForm, name: e.target.value })}
                    className="w-full px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl" placeholder="Màu sắc ghế" />
                </div>
              </div>
              <div>
                <label className="font-semibold block mb-1">Các giá trị (tên / hex / chênh giá)</label>
                {optionForm.values.map((v, i) => (
                  <div key={i} className="flex flex-wrap gap-2 mb-1.5">
                    <input value={v.name} onChange={(e) => setOptionForm((p) => ({ ...p, values: p.values.map((x, j) => j === i ? { ...x, name: e.target.value } : x) }))}
                      placeholder="Tên giá trị" className="flex-1 min-w-[110px] px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl" />
                    <input value={v.swatchHex} onChange={(e) => setOptionForm((p) => ({ ...p, values: p.values.map((x, j) => j === i ? { ...x, swatchHex: e.target.value } : x) }))}
                      placeholder="#B87333" className="w-28 px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl font-mono" />
                    <input type="number" value={v.priceDelta} onChange={(e) => setOptionForm((p) => ({ ...p, values: p.values.map((x, j) => j === i ? { ...x, priceDelta: Number(e.target.value) } : x) }))}
                      placeholder="Chênh giá" className="w-28 px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl" />
                    <button type="button" onClick={() => setOptionForm((p) => ({ ...p, values: p.values.filter((_, j) => j !== i) }))}
                      className="p-2 text-rose-500"><X className="w-3.5 h-3.5" /></button>
                  </div>
                ))}
                <button type="button" onClick={() => setOptionForm((p) => ({ ...p, values: [...p.values, { name: '', swatchHex: '', imageUrl: '', priceDelta: 0 }] }))}
                  className="text-[11px] font-bold text-brand-600 hover:underline flex items-center gap-1"><Plus className="w-3 h-3" /> Thêm giá trị</button>
              </div>
              <div className="flex justify-end">
                <button type="submit" className="px-4 py-2 bg-brand-600 hover:bg-brand-700 text-white font-bold rounded-xl flex items-center gap-1"><Plus className="w-3.5 h-3.5" /> Thêm nhóm option</button>
              </div>
            </form>
          </div>
        )}

        {/* SPECS */}
        {tab === 'specs' && (
          <div className="space-y-3">
            <div className="space-y-2 max-h-52 overflow-y-auto pr-1">
              {specs.length === 0 && <p className="text-xs text-stone-400 italic">Chưa có thông số nào.</p>}
              {specs.map((s) => (
                <div key={s.id} className="flex items-center justify-between p-3 bg-stone-50 rounded-2xl border border-stone-200/70 text-xs">
                  <span><span className="font-bold text-stone-900">{s.specKey}</span>: <span className="text-stone-600">{s.specValue}</span>
                    {s.specGroup && <span className="ml-2 text-[10px] text-brand-600">[{s.specGroup}]</span>}</span>
                  <button onClick={() => handleDelete('specs', s.id)} className="text-rose-500 hover:text-rose-700"><Trash2 className="w-3.5 h-3.5" /></button>
                </div>
              ))}
            </div>
            <form onSubmit={handleAddSpec} className="grid grid-cols-1 sm:grid-cols-3 gap-3 pt-3 border-t text-xs">
              <input required value={specForm.specKey} onChange={(e) => setSpecForm({ ...specForm, specKey: e.target.value })} placeholder="Tên thông số *" className="px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl" />
              <input required value={specForm.specValue} onChange={(e) => setSpecForm({ ...specForm, specValue: e.target.value })} placeholder="Giá trị *" className="px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl" />
              <div className="flex gap-2">
                <input value={specForm.specGroup} onChange={(e) => setSpecForm({ ...specForm, specGroup: e.target.value })} placeholder="Nhóm" className="flex-1 px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl" />
                <button type="submit" className="px-3 py-2 bg-brand-600 hover:bg-brand-700 text-white font-bold rounded-xl"><Plus className="w-3.5 h-3.5" /></button>
              </div>
            </form>
          </div>
        )}

        {/* AI STUDIO */}
        {tab === 'ai' && (
          <div className="space-y-4">
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
              <div className="p-4 rounded-2xl border border-stone-200 bg-stone-50 space-y-2">
                <h3 className="text-xs font-bold flex items-center gap-1"><Wand2 className="w-3.5 h-3.5 text-amber-600" /> Sinh biến thể SKU</h3>
                <div className="flex items-center gap-2 text-xs">
                  <span>Số lượng:</span>
                  <input type="number" min="1" max="10" value={aiVariantCount} onChange={(e) => setAiVariantCount(Number(e.target.value))} className="w-16 px-2 py-1 border border-stone-200 rounded-lg" />
                  <button disabled={busy === 'variants'} onClick={() => runAi('variants', 'variants', { variantCount: aiVariantCount }, (data) => setVariants(data || []))}
                    className="px-3 py-1.5 bg-amber-500 hover:bg-amber-600 text-white font-bold rounded-lg text-[11px] disabled:opacity-50">
                    {busy === 'variants' ? 'Đang sinh...' : 'Sinh AI'}
                  </button>
                </div>
              </div>
              <div className="p-4 rounded-2xl border border-stone-200 bg-stone-50 space-y-2">
                <h3 className="text-xs font-bold flex items-center gap-1"><Sparkles className="w-3.5 h-3.5 text-purple-600" /> Sinh option & thông số</h3>
                <div className="flex flex-wrap gap-2">
                  <button disabled={busy === 'options'} onClick={() => runAi('options', 'options', null, (data) => setOptions(data || []))}
                    className="px-3 py-1.5 bg-purple-600 hover:bg-purple-700 text-white font-bold rounded-lg text-[11px] disabled:opacity-50">Option</button>
                  <button disabled={busy === 'specs'} onClick={() => runAi('specs', 'specifications', null, (data) => setSpecs(data || []))}
                    className="px-3 py-1.5 bg-indigo-600 hover:bg-indigo-700 text-white font-bold rounded-lg text-[11px] disabled:opacity-50">Thông số</button>
                </div>
              </div>
              <div className="p-4 rounded-2xl border border-stone-200 bg-stone-50 space-y-2 sm:col-span-2">
                <h3 className="text-xs font-bold flex items-center gap-1"><FileText className="w-3.5 h-3.5 text-brand-600" /> Viết lại mô tả theo giọng văn</h3>
                <div className="flex flex-wrap items-center gap-2">
                  <select value={aiTone} onChange={(e) => setAiTone(e.target.value)} className="px-3 py-1.5 border border-stone-200 rounded-lg text-xs bg-white">
                    {['STORY', 'TECHNICAL', 'LUXURY', 'CONCISE', 'YOUNG'].map((t) => <option key={t}>{t}</option>)}
                  </select>
                  <button disabled={busy === 'description'} onClick={() => runAi('description', 'description', { tone: aiTone })}
                    className="px-3 py-1.5 bg-brand-600 hover:bg-brand-700 text-white font-bold rounded-lg text-[11px] disabled:opacity-50">Sinh mô tả</button>
                  {onApplyDescription && aiResult?.key === 'description' && aiResult.data?.description && (
                    <button onClick={() => { onApplyDescription(aiResult.data.description); onClose(); }}
                      className="px-3 py-1.5 bg-emerald-600 hover:bg-emerald-700 text-white font-bold rounded-lg text-[11px]">
                      Áp dụng vào form & lưu
                    </button>
                  )}
                  <button disabled={busy === 'marketing'} onClick={() => runAi('marketing', 'marketing', null)}
                    className="px-3 py-1.5 bg-emerald-600 hover:bg-emerald-700 text-white font-bold rounded-lg text-[11px] disabled:opacity-50">Nội dung Marketing</button>
                </div>
              </div>
            </div>

            {aiResult && (
              <div className="p-4 rounded-2xl bg-stone-900 text-stone-100 text-xs whitespace-pre-wrap max-h-72 overflow-y-auto font-mono">
                {JSON.stringify(aiResult.data, null, 2)}
              </div>
            )}

            <div className="p-4 rounded-2xl border border-amber-200 bg-amber-50 text-xs flex items-center justify-between gap-3">
              <span>Đã cập nhật thuộc tính? Nạp lại embedding để chatbot RAG tư vấn đúng thông tin mới.</span>
              <button disabled={busy === 'embeddings'} onClick={async () => {
                setBusy('embeddings'); setError('');
                try { const res = await api.post('/chat/admin/rag/regenerate-embeddings'); toast.success(`Đã nạp lại ${res.data?.count ?? 0} embedding.`) }
                catch (err) { setError(err.message || 'Không nạp được embedding'); }
                finally { setBusy(null); }
              }} className="shrink-0 px-3 py-1.5 bg-amber-600 hover:bg-amber-700 text-white font-bold rounded-lg flex items-center gap-1 disabled:opacity-50">
                <RefreshCw className={`w-3.5 h-3.5 ${busy === 'embeddings' ? 'animate-spin' : ''}`} /> Nạp RAG
              </button>
            </div>
          </div>
        )}
      </div>
    </div>
  );
};

export default ProductAttributeManager;