import React from 'react';
import { Link } from 'react-router-dom';
import { Clock } from 'lucide-react';
import { FALLBACK_PRODUCT_IMAGE, handleProductImageError } from '../utils/imageFallback';

const KEY = 'phuquy_recent_products';

export const readRecentlyViewed = () => {
  try {
    const list = JSON.parse(localStorage.getItem(KEY) || '[]');
    return Array.isArray(list) ? list.slice(0, 12) : [];
  } catch { return []; }
};

/** Gọi khi mở trang chi tiết sản phẩm. */
export const trackProductView = (product) => {
  if (!product?.id) return;
  const current = readRecentlyViewed().filter((p) => p.id !== product.id);
  const entry = {
    id: product.id,
    name: product.name,
    slug: product.slug,
    thumbnail: product.thumbnail,
    price: product.discountPrice || product.price,
  };
  localStorage.setItem(KEY, JSON.stringify([entry, ...current].slice(0, 12)));
};

/** Carousel sản phẩm đã xem gần đây. Tự ẩn khi chưa có dữ liệu. */
const RecentlyViewed = () => {
  const items = readRecentlyViewed();
  if (items.length === 0) return null;

  return (
    <section className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
      <h2 className="text-lg sm:text-xl font-extrabold text-stone-900 font-serif mb-4 flex items-center gap-2">
        <Clock className="w-5 h-5 text-brand-600" /> Sản Phẩm Bạn Đã Xem Gần Đây
      </h2>
      <div className="flex gap-3 overflow-x-auto pb-2 scrollbar-thin">
        {items.map((p) => (
          <Link key={p.id} to={`/products/${p.slug}`}
            className="w-40 sm:w-48 shrink-0 bg-white rounded-2xl border border-stone-200/80 overflow-hidden hover:shadow-lg hover:border-brand-300 transition">
            <img src={p.thumbnail || FALLBACK_PRODUCT_IMAGE}
              onError={handleProductImageError}
              alt={p.name} className="w-full h-28 object-cover bg-stone-100" />
            <div className="p-2.5">
              <p className="text-xs font-bold text-stone-800 truncate">{p.name}</p>
              <p className="text-xs font-extrabold text-brand-700 font-mono mt-1">
                {p.price ? new Intl.NumberFormat('vi-VN').format(p.price) + ' đ' : '—'}
              </p>
            </div>
          </Link>
        ))}
      </div>
    </section>
  );
};

export default RecentlyViewed;
