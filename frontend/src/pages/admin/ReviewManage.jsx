import React, { useEffect, useState } from 'react';
import { MessageSquare, CheckCircle2, XCircle, Star, Reply, ShieldCheck, Send } from 'lucide-react';
import api from '../../api/client';
import useToast from '../../context/ToastContext';

const STATUS_BADGE = {
  APPROVED: 'bg-emerald-100 text-emerald-800 border-emerald-200',
  PENDING_REVIEW: 'bg-amber-100 text-amber-800 border-amber-200',
  REJECTED: 'bg-rose-100 text-rose-800 border-rose-200',
};

const ReviewManage = () => {
  const { toast, confirm: confirmDialog } = useToast();
  const [reviews, setReviews] = useState([]);
  const [loading, setLoading] = useState(true);
  const [replyingId, setReplyingId] = useState(null);
  const [replyText, setReplyText] = useState('');

  const fetchReviews = async () => {
    try {
      setLoading(true);
      const res = await api.get('/admin/reviews?page=0&size=50');
      if (res.success && res.data) {
        setReviews(res.data.content || []);
      }
    } catch (err) {
      console.error('Lỗi tải danh sách đánh giá:', err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchReviews();
  }, []);

  const handleUpdateStatus = async (id, status) => {
    try {
      const res = await api.patch(`/admin/reviews/${id}/status`, { status });
      if (res.success && res.data) {
        setReviews((prev) => prev.map((r) => (r.id === id ? res.data : r)));
      }
    } catch (err) {
      toast.error(err.message || 'Không thể cập nhật trạng thái đánh giá')
    }
  };

  const handleSubmitReply = async (id) => {
    if (!replyText.trim()) return;
    try {
      const res = await api.put(`/admin/reviews/${id}/reply`, { reply: replyText.trim() });
      if (res.success && res.data) {
        setReviews((prev) => prev.map((r) => (r.id === id ? res.data : r)));
        setReplyingId(null);
        setReplyText('');
      }
    } catch (err) {
      toast.error(err.message || 'Không thể gửi phản hồi')
    }
  };

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-xl sm:text-2xl font-bold text-stone-900 font-serif">
          Kiểm Duyệt Đánh Giá & Phản Hồi (AI Guardrail)
        </h1>
        <p className="text-xs text-stone-500 mt-0.5">
          Quản lý bình luận của khách hàng, xem trạng thái kiểm duyệt AI và trả lời trực tiếp
        </p>
      </div>

      <div className="bg-white rounded-3xl border border-stone-200 shadow-sm overflow-hidden">
        {loading ? (
          <div className="py-20 flex justify-center">
            <div className="w-8 h-8 border-4 border-brand-500 border-t-transparent rounded-full animate-spin"></div>
          </div>
        ) : reviews.length === 0 ? (
          <div className="p-12 text-center text-xs text-stone-400">
            Chưa có đánh giá nào từ khách hàng
          </div>
        ) : (
          <div className="divide-y divide-stone-100">
            {reviews.map((r) => (
              <div key={r.id} className="p-5 hover:bg-stone-50/60 transition space-y-3">
                <div className="flex flex-wrap items-start justify-between gap-4">
                  <div className="space-y-1">
                    <div className="flex flex-wrap items-center gap-2">
                      <span className="font-bold text-xs text-stone-900">{r.userFullName}</span>
                      {r.isVerifiedPurchase && (
                        <span className="inline-flex items-center gap-1 px-2 py-0.5 rounded-full text-[10px] font-bold bg-emerald-50 text-emerald-700 border border-emerald-200">
                          <ShieldCheck className="w-3 h-3" /> Đã mua hàng
                        </span>
                      )}
                      <span className={`px-2 py-0.5 rounded-full text-[10px] font-bold border ${STATUS_BADGE[r.status] || ''}`}>
                        {r.status}
                      </span>
                    </div>
                    <p className="text-[11px] text-brand-700 font-semibold">
                      Sản phẩm: {r.productName}
                    </p>
                    <div className="flex items-center gap-1 text-amber-500">
                      {Array.from({ length: 5 }).map((_, i) => (
                        <Star key={i} className={`w-3.5 h-3.5 ${i < r.rating ? 'fill-amber-400' : 'text-stone-200'}`} />
                      ))}
                    </div>
                  </div>

                  <div className="flex items-center gap-2">
                    <button
                      onClick={() => handleUpdateStatus(r.id, 'APPROVED')}
                      className="px-2.5 py-1.5 bg-emerald-50 hover:bg-emerald-100 text-emerald-700 border border-emerald-200 rounded-xl text-[11px] font-bold flex items-center gap-1 transition"
                    >
                      <CheckCircle2 className="w-3.5 h-3.5" /> Duyệt
                    </button>
                    <button
                      onClick={() => handleUpdateStatus(r.id, 'REJECTED')}
                      className="px-2.5 py-1.5 bg-rose-50 hover:bg-rose-100 text-rose-700 border border-rose-200 rounded-xl text-[11px] font-bold flex items-center gap-1 transition"
                    >
                      <XCircle className="w-3.5 h-3.5" /> Từ chối
                    </button>
                    <button
                      onClick={() => {
                        setReplyingId(replyingId === r.id ? null : r.id);
                        setReplyText(r.shopReply || '');
                      }}
                      className="px-2.5 py-1.5 bg-stone-100 hover:bg-stone-200 text-stone-700 rounded-xl text-[11px] font-bold flex items-center gap-1 transition"
                    >
                      <Reply className="w-3.5 h-3.5" /> Trả lời
                    </button>
                  </div>
                </div>

                <p className="text-xs text-stone-700 bg-stone-50 p-3 rounded-xl border border-stone-100">
                  {r.comment}
                </p>

                {r.moderationReason && (
                  <p className="text-[11px] text-stone-400 italic">
                    🤖 Ghi chú AI Guardrail: {r.moderationReason}
                  </p>
                )}

                {r.shopReply && replyingId !== r.id && (
                  <div className="ml-6 p-3 bg-amber-50/70 border-l-4 border-amber-500 rounded-r-xl text-xs">
                    <span className="font-bold text-amber-900 block mb-0.5">Phản hồi từ Nội Thất Phú Quý:</span>
                    <p className="text-stone-700">{r.shopReply}</p>
                  </div>
                )}

                {replyingId === r.id && (
                  <div className="ml-6 flex gap-2 pt-1">
                    <input
                      type="text"
                      value={replyText}
                      onChange={(e) => setReplyText(e.target.value)}
                      placeholder="Nhập nội dung phản hồi khách hàng..."
                      className="flex-1 text-xs px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl"
                    />
                    <button
                      onClick={() => handleSubmitReply(r.id)}
                      className="px-4 py-2 bg-brand-600 hover:bg-brand-700 text-white text-xs font-bold rounded-xl flex items-center gap-1"
                    >
                      <Send className="w-3.5 h-3.5" /> Gửi
                    </button>
                  </div>
                )}
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  );
};

export default ReviewManage;