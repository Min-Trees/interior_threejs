import React, { useEffect, useState } from 'react';
import { LayoutTemplate, Plus, Trash2, Save, CheckCircle2, Image as ImageIcon } from 'lucide-react';
import api from '../../api/client';
import useToast from '../../context/ToastContext';

const CmsManage = () => {
  const { toast, confirm: confirmDialog } = useToast();
  const [banners, setBanners] = useState([]);
  const [loading, setLoading] = useState(true);
  const [formData, setFormData] = useState({
    slotKey: 'HERO_MAIN',
    title: '',
    subtitle: '',
    imageUrl: '',
    ctaText: 'Khám phá bộ sưu tập',
    ctaLink: '/products',
    isActive: true,
  });

  const fetchBanners = async () => {
    try {
      setLoading(true);
      const res = await api.get('/admin/cms/banners');
      if (res.success && res.data) {
        setBanners(res.data);
      }
    } catch (err) {
      console.error('Lỗi tải CMS banners:', err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchBanners();
  }, []);

  const handleSaveBanner = async (e) => {
    e.preventDefault();
    try {
      const res = await api.post('/admin/cms/banners', formData);
      if (res.success && res.data) {
        toast.success('Đã lưu Banner CMS mới thành công!')
        setFormData({
          slotKey: 'HERO_MAIN',
          title: '',
          subtitle: '',
          imageUrl: '',
          ctaText: 'Khám phá bộ sưu tập',
          ctaLink: '/products',
          isActive: true,
        });
        fetchBanners();
      }
    } catch (err) {
      toast.error(err.message || 'Không thể lưu banner')
    }
  };

  const handleToggleActive = async (banner) => {
    try {
      const res = await api.put(`/admin/cms/banners/${banner.id}`, {
        ...banner,
        isActive: !banner.isActive,
      });
      if (res.success) fetchBanners();
    } catch (err) {
      toast.error(err.message || 'Lỗi cập nhật trạng thái banner')
    }
  };

  const handleDelete = async (id) => {
    if (!await confirmDialog('Xóa banner này?')) return;
    try {
      await api.delete(`/admin/cms/banners/${id}`);
      fetchBanners();
    } catch (err) {
      toast.error(err.message || 'Không thể xóa banner')
    }
  };

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-xl sm:text-2xl font-bold text-stone-900 font-serif flex items-center gap-2">
          <LayoutTemplate className="w-6 h-6 text-brand-600" /> Quản Lý Banner & Nội Dung Trang Chủ (CMS)
        </h1>
        <p className="text-xs text-stone-500 mt-0.5">
          Cập nhật nhanh hình ảnh Hero, thông điệp khuyến mãi và nút kêu gọi hành động trên trang chủ
        </p>
      </div>

      {/* Create Form */}
      <form onSubmit={handleSaveBanner} className="bg-white p-6 rounded-3xl border border-stone-200 shadow-sm space-y-4 text-xs">
        <h2 className="text-sm font-bold text-stone-900 font-serif">Tạo / Cập Nhật Banner Mới</h2>
        <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
          <div>
            <label className="font-semibold text-stone-700 block mb-1">Vị trí hiển thị</label>
            <select
              value={formData.slotKey}
              onChange={(e) => setFormData({ ...formData, slotKey: e.target.value })}
              className="w-full px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl"
            >
              <option value="HERO_MAIN">Hero Banner Trang Chủ (HERO_MAIN)</option>
              <option value="PROMO_STRIP">Dải Thông Báo Khuyến Mãi (PROMO_STRIP)</option>
            </select>
          </div>
          <div>
            <label className="font-semibold text-stone-700 block mb-1">Tiêu đề chính *</label>
            <input
              type="text"
              required
              placeholder="VD: Bộ Sưu Tập Thu Đông — Giảm Đến 20%"
              value={formData.title}
              onChange={(e) => setFormData({ ...formData, title: e.target.value })}
              className="w-full px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl"
            />
          </div>
          <div className="md:col-span-2">
            <label className="font-semibold text-stone-700 block mb-1">Mô tả chi tiết</label>
            <textarea
              rows="2"
              value={formData.subtitle}
              onChange={(e) => setFormData({ ...formData, subtitle: e.target.value })}
              className="w-full px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl"
            />
          </div>
          <div>
            <label className="font-semibold text-stone-700 block mb-1">URL Hình nền Banner</label>
            <input
              type="text"
              placeholder="https://..."
              value={formData.imageUrl}
              onChange={(e) => setFormData({ ...formData, imageUrl: e.target.value })}
              className="w-full px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl"
            />
          </div>
          <div className="grid grid-cols-2 gap-2">
            <div>
              <label className="font-semibold text-stone-700 block mb-1">Chữ trên nút (CTA)</label>
              <input
                type="text"
                value={formData.ctaText}
                onChange={(e) => setFormData({ ...formData, ctaText: e.target.value })}
                className="w-full px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl"
              />
            </div>
            <div>
              <label className="font-semibold text-stone-700 block mb-1">Đường dẫn CTA</label>
              <input
                type="text"
                value={formData.ctaLink}
                onChange={(e) => setFormData({ ...formData, ctaLink: e.target.value })}
                className="w-full px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl font-mono"
              />
            </div>
          </div>
        </div>
        <div className="flex justify-end">
          <button type="submit" className="px-5 py-2 bg-brand-600 hover:bg-brand-700 text-white font-bold rounded-xl shadow flex items-center gap-1.5">
            <Plus className="w-4 h-4" /> Xuất Bản Banner
          </button>
        </div>
      </form>

      {/* Banners List */}
      <div className="bg-white rounded-3xl border border-stone-200 shadow-sm divide-y divide-stone-100">
        {loading ? (
          <div className="py-16 flex justify-center">
            <div className="w-8 h-8 border-4 border-brand-500 border-t-transparent rounded-full animate-spin"></div>
          </div>
        ) : (
          banners.map((b) => (
            <div key={b.id} className="p-5 flex flex-wrap items-center justify-between gap-4 text-xs">
              <div className="flex items-center gap-4 min-w-0 max-w-2xl">
                {b.imageUrl ? (
                  <img src={b.imageUrl} alt={b.title} className="w-24 h-16 rounded-xl object-cover border border-stone-200 flex-shrink-0" />
                ) : (
                  <div className="w-24 h-16 rounded-xl bg-stone-100 flex items-center justify-center text-stone-400">
                    <ImageIcon className="w-5 h-5" />
                  </div>
                )}
                <div className="min-w-0 space-y-1">
                  <div className="flex items-center gap-2">
                    <span className="font-mono text-[10px] font-bold px-2 py-0.5 rounded bg-amber-100 text-amber-900">
                      {b.slotKey}
                    </span>
                    <span className="font-bold text-stone-900 truncate">{b.title}</span>
                  </div>
                  <p className="text-stone-500 line-clamp-2">{b.subtitle}</p>
                </div>
              </div>
              <div className="flex items-center gap-2">
                <button
                  onClick={() => handleToggleActive(b)}
                  className={`px-3 py-1.5 rounded-xl font-bold border transition ${
                    b.isActive
                      ? 'bg-emerald-50 text-emerald-700 border-emerald-200'
                      : 'bg-stone-100 text-stone-500 border-stone-200'
                  }`}
                >
                  {b.isActive ? 'Đang hiển thị' : 'Đang ẩn'}
                </button>
                <button
                  onClick={() => handleDelete(b.id)}
                  className="p-1.5 text-stone-400 hover:text-rose-600 rounded-lg hover:bg-rose-50"
                >
                  <Trash2 className="w-4 h-4" />
                </button>
              </div>
            </div>
          ))
        )}
      </div>
    </div>
  );
};

export default CmsManage;