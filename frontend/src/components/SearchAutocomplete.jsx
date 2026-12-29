import React, { useEffect, useRef, useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { Search, Clock, X, Loader2 } from 'lucide-react';
import api from '../api/client';
import { FALLBACK_PRODUCT_IMAGE, handleProductImageError } from '../utils/imageFallback';

const RECENT_KEY = 'phuquy_recent_searches';
const readRecent = () => {
  try { return JSON.parse(localStorage.getItem(RECENT_KEY) || '[]').slice(0, 5); } catch { return []; }
};

/** Thanh tìm kiếm có gợi ý sản phẩm实时 + lịch sử truy vấn. */
const SearchAutocomplete = ({ mobile = false, onDone }) => {
  const navigate = useNavigate();
  const [keyword, setKeyword] = useState('');
  const [results, setResults] = useState([]);
  const [open, setOpen] = useState(false);
  const [loading, setLoading] = useState(false);
  const [recent, setRecent] = useState(readRecent);
  const boxRef = useRef(null);

  useEffect(() => {
    const onClickOutside = (e) => { if (boxRef.current && !boxRef.current.contains(e.target)) setOpen(false); };
    document.addEventListener('mousedown', onClickOutside);
    return () => document.removeEventListener('mousedown', onClickOutside);
  }, []);

  useEffect(() => {
    const q = keyword.trim();
    if (q.length < 2) { setResults([]); return; }
    const timer = setTimeout(() => {
      setLoading(true);
      api.get('/products', { params: { keyword: q, size: 6, sortBy: 'createdAt', sortDir: 'desc' } })
        .then((res) => setResults(res?.data?.content || []))
        .catch(() => setResults([]))
        .finally(() => setLoading(false));
    }, 280);
    return () => clearTimeout(timer);
  }, [keyword]);

  const saveRecent = (q) => {
    const next = [q, ...readRecent().filter((x) => x !== q)].slice(0, 5);
    localStorage.setItem(RECENT_KEY, JSON.stringify(next));
    setRecent(next);
  };

  const submit = (e, forced) => {
    e.preventDefault();
    const q = (forced || keyword).trim();
    if (!q) return;
    saveRecent(q);
    navigate(`/products?keyword=${encodeURIComponent(q)}`);
    setKeyword('');
    setOpen(false);
    if (onDone) onDone();
  };

  const inputClass = mobile
    ? 'w-full pl-9 pr-9 py-2 text-xs bg-stone-100 border border-stone-200 rounded-xl focus:outline-none focus:ring-2 focus:ring-brand-500/20'
    : 'w-full pl-8 pr-8 py-1.5 text-xs bg-stone-100 border border-stone-200 rounded-full focus:outline-none focus:ring-2 focus:ring-brand-500/30 focus:border-brand-500 transition';

  return (
    <div ref={boxRef} className={`relative ${mobile ? 'w-full' : 'w-44 2xl:w-60'}`}>
      <form onSubmit={submit}>
        <input
          type="text"
          placeholder={mobile ? 'Tìm kiếm nội thất (sofa, bàn ăn...)...' : 'Tìm sofa, bàn ăn...'}
          value={keyword}
          onFocus={() => setOpen(true)}
          onChange={(e) => { setKeyword(e.target.value); setOpen(true); }}
          className={inputClass}
        />
        <Search className={`${mobile ? 'w-4 h-4 left-3 top-2.5' : 'w-3.5 h-3.5 left-2.5 top-2'} text-stone-400 absolute pointer-events-none`} />
        {keyword && (
          <button type="button" onClick={() => { setKeyword(''); setResults([]); }} className="absolute right-2.5 top-1.5 text-stone-400 hover:text-stone-700">
            <X className="w-3.5 h-3.5" />
          </button>
        )}
      </form>

      {open && (
        <div className="absolute top-full left-0 right-0 mt-2 bg-white rounded-2xl shadow-2xl border border-stone-200 overflow-hidden z-50 max-h-96 overflow-y-auto text-xs">
          {loading && <div className="px-4 py-3 text-stone-400 flex items-center gap-2"><Loader2 className="w-3.5 h-3.5 animate-spin" /> Đang tìm...</div>}

          {!loading && keyword.trim().length >= 2 && results.length === 0 && (
            <div className="px-4 py-3 text-stone-400">Không tìm thấy sản phẩm phù hợp.</div>
          )}

          {results.length > 0 && (
            <>
              <p className="px-3 py-1.5 text-[10px] uppercase font-bold text-stone-400 bg-stone-50">Gợi ý sản phẩm</p>
              {results.map((p) => (
                <Link key={p.id} to={`/products/${p.slug}`} onClick={() => { saveRecent(p.name); setOpen(false); if (onDone) onDone(); }}
                  className="flex items-center gap-2 px-3 py-2 hover:bg-brand-50 transition border-b border-stone-100 last:border-0">
                  <img src={p.thumbnail || FALLBACK_PRODUCT_IMAGE} alt="" onError={handleProductImageError} className="w-9 h-9 rounded-lg object-cover bg-stone-100 shrink-0" />
                  <span className="flex-1 min-w-0">
                    <span className="block font-bold text-stone-800 truncate">{p.name}</span>
                    <span className="text-[10px] text-brand-700 font-mono">
                      {new Intl.NumberFormat('vi-VN').format(p.discountPrice || p.price)} đ
                    </span>
                  </span>
                </Link>
              ))}
              <button onClick={(e) => submit(e)} className="w-full py-2 bg-stone-50 hover:bg-stone-100 text-brand-700 font-bold text-[11px]">
                Xem tất cả kết quả cho “{keyword}”
              </button>
            </>
          )}

          {keyword.trim().length < 2 && recent.length > 0 && (
            <>
              <p className="px-3 py-1.5 text-[10px] uppercase font-bold text-stone-400 bg-stone-50 flex items-center gap-1"><Clock className="w-3 h-3" /> Tìm kiếm gần đây</p>
              {recent.map((q) => (
                <button key={q} onClick={(e) => submit(e, q)} className="w-full text-left px-3 py-2 hover:bg-stone-50 text-stone-700 flex items-center justify-between">
                  <span className="truncate">{q}</span>
                  <button type="button" onClick={(e) => {
                    e.stopPropagation();
                    const next = recent.filter((x) => x !== q);
                    localStorage.setItem(RECENT_KEY, JSON.stringify(next));
                    setRecent(next);
                  }} className="text-stone-300 hover:text-red-500"><X className="w-3 h-3" /></button>
                </button>
              ))}
            </>
          )}
        </div>
      )}
    </div>
  );
};

export default SearchAutocomplete;
