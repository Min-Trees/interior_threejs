import React, { useEffect, useState } from 'react';
import { Tag, Plus, Trash2, X, CheckCircle2, Clock, Percent, DollarSign } from 'lucide-react';
import api from '../../api/client';
import useToast from '../../context/ToastContext';

const formatPrice = (amount) => {
  if (!amount) return '0 đ';
  return new Intl.NumberFormat('vi-VN').format(amount) + ' đ';
};

const VoucherManage = () => {
  const { toast, confirm: confirmDialog } = useToast();
  const [vouchers, setVouchers] = useState([]);
  const [loading, setLoading] = useState(true);
  const [modalOpen, setModalOpen] = useState(false);
  const [formData, setFormData] = useState({
    code: '',
    title: '',
    description: '',
    discountType: 'PERCENTAGE',
    discountValue: 10,
    minOrderValue: 5000000,
    maxDiscountAmount: 2000000,
    usageLimit: 50,
    startDate: '',
    endDate: '',
    isActive: true,
  });

  const fetchVouchers = async () => {
    try {
      setLoading(true);
      const res = await api.get('/admin/vouchers');
      if (res.success && res.data) {
        setVouchers(res.data);
      }
    } catch (err) {
      console.error('Lỗi lấy danh sách voucher:', err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchVouchers();
  }, []);

  const handleCreateVoucher = async (e) => {
    e.preventDefault();
    try {
      const payload = {
        ...formData,
        code: formData.code.trim().toUpperCase(),
        discountValue: Number(formData.discountValue),
        minOrderValue: Number(formData.minOrderValue),
        maxDiscountAmount: formData.maxDiscountAmount ? Number(formData.maxDiscountAmount) : null,
        usageLimit: Number(formData.usageLimit),
        startDate: formData.startDate ? new Date(formData.startDate).toISOString() : null,
        endDate: formData.endDate ? new Date(formData.endDate).toISOString() : null,
      };

      const res = await api.post('/admin/vouchers', payload);
      if (res.success) {
        toast.success('Tạo mã voucher thành công!')
        setModalOpen(false);
        fetchVouchers();
      }
    } catch (err) {
      toast.error(err.response?.data?.message || err.message || 'Không thể tạo mã voucher')
    }
  };

  const handleDeleteVoucher = async (id, code) => {
    if (!await confirmDialog(`Bạn có chắc muốn xóa/tạm khóa voucher ${code}?`)) return;
    try {
      const res = await api.delete(`/admin/vouchers/${id}`);
      if (res.success) {
        fetchVouchers();
      }
    } catch (err) {
      toast.error(err.response?.data?.message || err.message || 'Lỗi xóa voucher')
    }
  };

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <h1 className="text-xl sm:text-2xl font-bold text-stone-900 font-serif">
            Quản Lý Mã Giảm Giá & Khuyến Mãi
          </h1>
          <p className="text-xs text-stone-500 mt-0.5">
            Cấu hình mã voucher ưu đãi, tỷ lệ chiết khấu và điều kiện áp dụng
          </p>
        </div>

        <button
          onClick={() => setModalOpen(true)}
          className="px-4 py-2 bg-brand-600 hover:bg-brand-700 text-white text-xs font-bold rounded-xl transition shadow flex items-center gap-1.5"
        >
          <Plus className="w-4 h-4" /> Tạo Mã Voucher Mới
        </button>
      </div>

      {/* Vouchers List */}
      <div className="bg-white rounded-3xl border border-stone-200 shadow-sm overflow-hidden">
        {loading ? (
          <div className="py-20 flex justify-center">
            <div className="w-8 h-8 border-4 border-brand-500 border-t-transparent rounded-full animate-spin"></div>
          </div>
        ) : vouchers.length === 0 ? (
          <div className="p-12 text-center text-xs text-stone-400">
            Chưa có mã giảm giá nào trong hệ thống
          </div>
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full text-left text-xs">
              <thead className="bg-stone-50 text-stone-500 border-b border-stone-200">
                <tr>
                  <th className="py-3 px-5 font-semibold">Mã & Tiêu Đề</th>
                  <th className="py-3 px-4 font-semibold">Loại & Mức Giảm</th>
                  <th className="py-3 px-4 font-semibold">Đơn Tối Thiểu</th>
                  <th className="py-3 px-4 font-semibold">Lượt Dùng</th>
                  <th className="py-3 px-4 font-semibold">Trạng Thái</th>
                  <th className="py-3 px-5 font-semibold text-right">Thao Tác</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-stone-100 text-stone-700">
                {vouchers.map((v) => (
                  <tr key={v.id} className="hover:bg-stone-50/70 transition">
                    <td className="py-3.5 px-5">
                      <div className="flex items-center gap-2">
                        <span className="font-mono font-bold text-brand-700 bg-brand-50 px-2 py-0.5 rounded-lg border border-brand-200">
                          {v.code}
                        </span>
                        <span className="font-semibold text-stone-900">{v.title}</span>
                      </div>
                      {v.description && (
                        <p className="text-[11px] text-stone-400 mt-0.5">{v.description}</p>
                      )}
                    </td>

                    <td className="py-3.5 px-4">
                      {v.discountType === 'PERCENTAGE' ? (
                        <span className="inline-flex items-center gap-1 text-emerald-700 font-bold bg-emerald-50 px-2 py-0.5 rounded-full border border-emerald-200 text-[11px]">
                          <Percent className="w-3 h-3" /> Giảm {v.discountValue}%
                        </span>
                      ) : (
                        <span className="inline-flex items-center gap-1 text-amber-700 font-bold bg-amber-50 px-2 py-0.5 rounded-full border border-amber-200 text-[11px]">
                          <DollarSign className="w-3 h-3" /> Giảm {formatPrice(v.discountValue)}
                        </span>
                      )}
                    </td>

                    <td className="py-3.5 px-4 font-mono">
                      {formatPrice(v.minOrderValue)}
                    </td>

                    <td className="py-3.5 px-4">
                      <span className="font-mono text-stone-900 font-bold">{v.usedCount}</span>
                      <span className="text-stone-400 text-[11px]"> / {v.usageLimit}</span>
                    </td>

                    <td className="py-3.5 px-4">
                      <span className={`px-2.5 py-0.5 rounded-full text-[10px] font-bold ${
                        v.isActive
                          ? 'bg-emerald-100 text-emerald-800'
                          : 'bg-rose-100 text-rose-800'
                      }`}>
                        {v.isActive ? 'Đang kích hoạt' : 'Tạm khóa'}
                      </span>
                    </td>

                    <td className="py-3.5 px-5 text-right">
                      <button
                        onClick={() => handleDeleteVoucher(v.id, v.code)}
                        className="p-1.5 text-stone-400 hover:text-rose-600 rounded-lg hover:bg-rose-50 transition"
                        title="Xóa voucher"
                      >
                        <Trash2 className="w-4 h-4" />
                      </button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>

      {/* Modal Create Voucher */}
      {modalOpen && (
        <div className="fixed inset-0 z-50 bg-black/50 backdrop-blur-sm flex items-center justify-center p-4">
          <div className="bg-white rounded-3xl max-w-lg w-full p-6 space-y-4 shadow-xl animate-in zoom-in-95">
            <div className="flex items-center justify-between pb-3 border-b">
              <h3 className="font-bold text-base text-stone-900 font-serif">
                Tạo Mã Khuyến Mãi Mới
              </h3>
              <button onClick={() => setModalOpen(false)} className="text-stone-400 hover:text-stone-700">
                <X className="w-5 h-5" />
              </button>
            </div>

            <form onSubmit={handleCreateVoucher} className="space-y-3 text-xs">
              <div className="grid grid-cols-2 gap-3">
                <div>
                  <label className="font-semibold text-stone-700 block mb-1">Mã Voucher (Code) *</label>
                  <input
                    type="text"
                    required
                    placeholder="VD: PHUQUY10"
                    value={formData.code}
                    onChange={(e) => setFormData({ ...formData, code: e.target.value })}
                    className="w-full px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl font-mono uppercase"
                  />
                </div>

                <div>
                  <label className="font-semibold text-stone-700 block mb-1">Loại giảm giá *</label>
                  <select
                    value={formData.discountType}
                    onChange={(e) => setFormData({ ...formData, discountType: e.target.value })}
                    className="w-full px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl"
                  >
                    <option value="PERCENTAGE">Phần trăm (%)</option>
                    <option value="FIXED_AMOUNT">Số tiền cố định (VNĐ)</option>
                  </select>
                </div>

                <div className="col-span-2">
                  <label className="font-semibold text-stone-700 block mb-1">Tiêu đề khuyến mãi *</label>
                  <input
                    type="text"
                    required
                    placeholder="VD: Giảm 10% tri ân khách hàng tân gia"
                    value={formData.title}
                    onChange={(e) => setFormData({ ...formData, title: e.target.value })}
                    className="w-full px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl"
                  />
                </div>

                <div>
                  <label className="font-semibold text-stone-700 block mb-1">Mức giảm *</label>
                  <input
                    type="number"
                    required
                    min="1"
                    placeholder={formData.discountType === 'PERCENTAGE' ? 'VD: 10 (%)' : 'VD: 500000 (VNĐ)'}
                    value={formData.discountValue}
                    onChange={(e) => setFormData({ ...formData, discountValue: e.target.value })}
                    className="w-full px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl font-mono"
                  />
                </div>

                <div>
                  <label className="font-semibold text-stone-700 block mb-1">Đơn hàng tối thiểu (VNĐ)</label>
                  <input
                    type="number"
                    min="0"
                    placeholder="VD: 5000000"
                    value={formData.minOrderValue}
                    onChange={(e) => setFormData({ ...formData, minOrderValue: e.target.value })}
                    className="w-full px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl font-mono"
                  />
                </div>

                <div>
                  <label className="font-semibold text-stone-700 block mb-1">Giảm tối đa (nếu có)</label>
                  <input
                    type="number"
                    min="0"
                    placeholder="VD: 2000000"
                    value={formData.maxDiscountAmount}
                    onChange={(e) => setFormData({ ...formData, maxDiscountAmount: e.target.value })}
                    className="w-full px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl font-mono"
                  />
                </div>

                <div>
                  <label className="font-semibold text-stone-700 block mb-1">Giới hạn lượt dùng</label>
                  <input
                    type="number"
                    min="1"
                    value={formData.usageLimit}
                    onChange={(e) => setFormData({ ...formData, usageLimit: e.target.value })}
                    className="w-full px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl font-mono"
                  />
                </div>
              </div>

              <div className="flex justify-end gap-2 pt-3 border-t">
                <button
                  type="button"
                  onClick={() => setModalOpen(false)}
                  className="px-4 py-2 bg-stone-100 hover:bg-stone-200 text-stone-700 font-bold rounded-xl"
                >
                  Hủy
                </button>
                <button
                  type="submit"
                  className="px-5 py-2 bg-brand-600 hover:bg-brand-700 text-white font-bold rounded-xl shadow"
                >
                  Tạo Voucher
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  );
};

export default VoucherManage;