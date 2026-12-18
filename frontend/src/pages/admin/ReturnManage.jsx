import React, { useEffect, useState } from 'react';
import { RotateCcw, CheckCircle2, XCircle, Clock, Image as ImageIcon } from 'lucide-react';
import api from '../../api/client';
import useToast from '../../context/ToastContext';

const STATUS_STYLE = {
  PENDING: 'bg-amber-100 text-amber-800',
  APPROVED: 'bg-blue-100 text-blue-800',
  REFUNDING: 'bg-indigo-100 text-indigo-800',
  REJECTED: 'bg-rose-100 text-rose-800',
  COMPLETED: 'bg-emerald-100 text-emerald-800',
};

const STATUS_FLOW = ['PENDING', 'APPROVED', 'REFUNDING', 'COMPLETED'];

const ReturnManage = () => {
  const { toast, confirm: confirmDialog } = useToast();
  const [requests, setRequests] = useState([]);
  const [loading, setLoading] = useState(true);

  const fetchReturns = async () => {
    try {
      setLoading(true);
      const res = await api.get('/admin/returns?size=50');
      if (res.success && res.data) {
        setRequests(res.data.content || []);
      }
    } catch (err) {
      console.error('Lỗi tải danh sách yêu cầu RMA:', err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchReturns();
  }, []);

  const handleUpdate = async (id, status) => {
    if (status === 'COMPLETED' && !await confirmDialog(
      'Hoàn tất yêu cầu này sẽ hoàn lại tồn kho và thực hiện hoàn tiền (nếu đơn đã thanh toán). Bạn có chắc chắn?'
    )) return;
    const adminNote = window.prompt('Nhập ghi chú xử lý cho khách hàng (tùy chọn):', '');
    if (adminNote === null) return;
    try {
      const res = await api.put(`/admin/returns/${id}`, { status, adminNote });
      if (res.success && res.data) {
        setRequests((prev) => prev.map((r) => (r.id === id ? res.data : r)));
      }
    } catch (err) {
      toast.error(err.message || 'Không thể cập nhật trạng thái RMA')
    }
  };

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-xl sm:text-2xl font-bold text-stone-900 font-serif flex items-center gap-2">
          <RotateCcw className="w-6 h-6 text-brand-600" /> Quản Lý Đổi Trả 30 Ngày & Bảo Hành (RMA)
        </h1>
        <p className="text-xs text-stone-500 mt-0.5">
          Tiếp nhận, kiểm tra hình ảnh minh chứng và phê duyệt yêu cầu đổi trả / bảo hành 3 năm
        </p>
      </div>

      <div className="bg-white rounded-3xl border border-stone-200 shadow-sm overflow-hidden">
        {loading ? (
          <div className="py-20 flex justify-center">
            <div className="w-8 h-8 border-4 border-brand-500 border-t-transparent rounded-full animate-spin"></div>
          </div>
        ) : requests.length === 0 ? (
          <div className="p-12 text-center text-xs text-stone-400">
            Chưa có yêu cầu đổi trả / bảo hành nào từ khách hàng.
          </div>
        ) : (
          <div className="divide-y divide-stone-100">
            {requests.map((r) => (
              <div key={r.id} className="p-5 flex flex-wrap items-start justify-between gap-4 hover:bg-stone-50/70 transition text-xs">
                <div className="space-y-1.5 max-w-xl">
                  <div className="flex items-center gap-2">
                    <span className="font-mono font-bold text-brand-700">{r.orderCode}</span>
                    <span className="px-2 py-0.5 rounded-full bg-stone-100 text-stone-800 font-bold text-[10px]">
                      {r.requestType}
                    </span>
                    <span className={`px-2 py-0.5 rounded-full text-[10px] font-bold ${STATUS_STYLE[r.status] || ''}`}>
                      {r.status}
                    </span>
                  </div>
                  <p className="font-semibold text-stone-900">{r.customerName} ({r.customerEmail})</p>
                  <p className="text-stone-600 bg-stone-50 p-2.5 rounded-xl border border-stone-100">{r.reason}</p>
                  {r.adminNote && (
                    <p className="text-[11px] text-amber-800 italic">Ghi chú Admin: {r.adminNote}</p>
                  )}
                  {r.refundedAmount != null && (
                    <p className="text-[11px] font-bold text-emerald-700">
                      Đã hoàn {Number(r.refundedAmount).toLocaleString('vi-VN')}đ • Mã GD: {r.refundTransactionNo}
                    </p>
                  )}
                  <div className="flex flex-wrap items-center gap-1.5 pt-1">
                    {STATUS_FLOW.map((s, i) => {
                      const currentIdx = STATUS_FLOW.indexOf(r.status);
                      const done = currentIdx >= i && r.status !== 'REJECTED';
                      return (
                        <React.Fragment key={s}>
                          {i > 0 && <span className="text-stone-300">→</span>}
                          <span className={`px-1.5 py-0.5 rounded text-[9px] font-bold ${
                            done ? 'bg-emerald-50 text-emerald-700' : 'bg-stone-100 text-stone-400'
                          }`}>{s}</span>
                        </React.Fragment>
                      );
                    })}
                  </div>
                  {r.evidenceImageUrl && (
                    <a
                      href={r.evidenceImageUrl}
                      target="_blank"
                      rel="noreferrer"
                      className="inline-flex items-center gap-1 text-brand-600 hover:underline font-semibold text-[11px]"
                    >
                      <ImageIcon className="w-3.5 h-3.5" /> Xem ảnh minh chứng đính kèm
                    </a>
                  )}
                </div>

                <div className="flex items-center gap-2">
                  <button
                    onClick={() => handleUpdate(r.id, 'APPROVED')}
                    className="px-3 py-1.5 bg-blue-50 hover:bg-blue-100 text-blue-700 border border-blue-200 rounded-xl font-bold flex items-center gap-1"
                  >
                    <CheckCircle2 className="w-3.5 h-3.5" /> Duyệt
                  </button>
                  {r.status === 'APPROVED' && (
                    <button
                      onClick={() => handleUpdate(r.id, 'REFUNDING')}
                      className="px-3 py-1.5 bg-indigo-50 hover:bg-indigo-100 text-indigo-700 border border-indigo-200 rounded-xl font-bold"
                    >
                      Đang hoàn tiền
                    </button>
                  )}
                  <button
                    onClick={() => handleUpdate(r.id, 'COMPLETED')}
                    className="px-3 py-1.5 bg-emerald-50 hover:bg-emerald-100 text-emerald-700 border border-emerald-200 rounded-xl font-bold flex items-center gap-1"
                  >
                    <Clock className="w-3.5 h-3.5" /> Hoàn tất
                  </button>
                  <button
                    onClick={() => handleUpdate(r.id, 'REJECTED')}
                    className="px-3 py-1.5 bg-rose-50 hover:bg-rose-100 text-rose-700 border border-rose-200 rounded-xl font-bold flex items-center gap-1"
                  >
                    <XCircle className="w-3.5 h-3.5" /> Từ chối
                  </button>
                </div>
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  );
};

export default ReturnManage;