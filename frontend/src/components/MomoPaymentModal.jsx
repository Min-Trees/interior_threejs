import React, { useState, useEffect } from 'react';
import api from '../api/client';
import useToast from '../context/ToastContext';

const MomoPaymentModal = ({ isOpen, onClose, order, onPaymentConfirmed }) => {
  const { toast, confirm: confirmDialog } = useToast();
  const [timeLeft, setTimeLeft] = useState(600);
  const [confirming, setConfirming] = useState(false);
  const [isPaid, setIsPaid] = useState(false);

  useEffect(() => {
    if (!isOpen || !order?.orderCode) return;
    setTimeLeft(600);
    setIsPaid(false);

    const timer = setInterval(() => {
      setTimeLeft((prev) => (prev > 0 ? prev - 1 : 0));
    }, 1000);

    const poller = setInterval(async () => {
      try {
        const res = await api.get(`/payments/status/${order.orderCode}`);
        if (res.success && (res.data?.paymentStatus === 'PAID' || res.data?.paymentStatus === 'DEPOSIT_PAID')) {
          setIsPaid(true);
          clearInterval(poller);
          setTimeout(() => onPaymentConfirmed(), 1400);
        }
      } catch (ignored) {}
    }, 3000);

    return () => {
      clearInterval(timer);
      clearInterval(poller);
    };
  }, [isOpen, order?.orderCode]);

  if (!isOpen || !order) return null;

  const mins = Math.floor(timeLeft / 60).toString().padStart(2, '0');
  const secs = (timeLeft % 60).toString().padStart(2, '0');
  const isDeposit = order.depositPercent > 0 && order.depositPercent < 100 && order.depositAmount > 0;
  const orderAmount = isDeposit ? order.depositAmount : (order.totalAmount || 0);
  const orderCode = order.orderCode || 'PQ-MOMO';

  const momoPayload = `2|99|0909888999|PHU QUY LUXURY|phuquy@momo.vn|0|0|${Math.round(orderAmount)}|${orderCode}|transfer_myqr`;
  const qrUrl = `https://api.qrserver.com/v1/create-qr-code/?size=240x240&data=${encodeURIComponent(momoPayload)}`;

  const handleSimulateMomoConfirm = async () => {
    try {
      setConfirming(true);
      const res = await api.post(`/payments/demo/confirm?orderCode=${encodeURIComponent(orderCode)}&method=MOMO`);
      if (res.success) {
        setIsPaid(true);
        setTimeout(() => onPaymentConfirmed(), 1200);
      }
    } catch (err) {
      toast.error(err.message || 'Không thể xác nhận thanh toán MoMo')
    } finally {
      setConfirming(false);
    }
  };

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-black/75 backdrop-blur-sm">
      <div className="bg-stone-900 border border-pink-500/40 rounded-3xl max-w-md w-full overflow-hidden shadow-2xl text-stone-100">
        <div className="bg-gradient-to-r from-pink-900/90 via-stone-900 to-pink-900/90 p-5 border-b border-pink-500/30 flex items-center justify-between">
          <div className="flex items-center gap-3">
            <div className="w-10 h-10 rounded-2xl bg-pink-600 text-white font-black flex items-center justify-center text-sm shadow">
              MoMo
            </div>
            <div>
              <h3 className="font-serif text-base font-bold text-pink-200">Ví Điện Tử MoMo</h3>
              <p className="text-[11px] text-stone-400">Quét mã QR bằng ứng dụng MoMo</p>
            </div>
          </div>
          <button onClick={onClose} className="w-8 h-8 rounded-full bg-stone-800 hover:bg-stone-700 text-stone-300">
            ✕
          </button>
        </div>

        <div className="p-6 space-y-4 text-center">
          {isPaid && (
            <div className="p-3 bg-emerald-500/20 border border-emerald-500/50 rounded-2xl text-emerald-300 text-xs font-bold">
              🎉 Thanh toán MoMo thành công! Đang chuyển trang...
            </div>
          )}

          <div className="flex items-center justify-between px-4 py-2 bg-pink-500/10 border border-pink-500/30 rounded-xl text-xs">
            <span className="text-stone-300">Thời gian giữ mã:</span>
            <span className="font-mono font-bold text-pink-400">{mins}:{secs}</span>
          </div>

          <div className="inline-block p-4 bg-white rounded-2xl border-2 border-pink-500 shadow-inner">
            <img src={qrUrl} alt="MoMo QR" className="w-52 h-52 object-contain" />
          </div>

          <div className="bg-stone-800/70 rounded-2xl p-3 text-xs space-y-1.5 text-left">
            <div className="flex justify-between">
              <span className="text-stone-400">Mã đơn hàng:</span>
              <span className="font-mono font-bold text-pink-300">{orderCode}</span>
            </div>
            <div className="flex justify-between">
              <span className="text-stone-400">
                {isDeposit ? `Cần đặt cọc (${order.depositPercent}%):` : 'Số tiền:'}
              </span>
              <span className="font-mono font-bold text-white">{orderAmount.toLocaleString('vi-VN')} đ</span>
            </div>
            {isDeposit && (
              <div className="flex justify-between">
                <span className="text-stone-400">Còn lại thu khi giao:</span>
                <span className="font-mono font-semibold text-stone-200">
                  {Math.max(0, (order.totalAmount || 0) - orderAmount).toLocaleString('vi-VN')} đ
                </span>
              </div>
            )}
          </div>
        </div>

        <div className="p-4 bg-stone-900 border-t border-stone-800 flex justify-end gap-2">
          <button
            onClick={onClose}
            className="px-4 py-2 bg-stone-800 hover:bg-stone-700 text-stone-300 rounded-xl text-xs font-semibold"
          >
            Đóng
          </button>
          <button
            onClick={handleSimulateMomoConfirm}
            disabled={confirming || isPaid}
            className="px-4 py-2 bg-pink-600 hover:bg-pink-700 disabled:opacity-50 text-white rounded-xl text-xs font-bold shadow"
          >
            {confirming ? 'Đang xác nhận...' : '✓ Xác Nhận Thanh Toán MoMo'}
          </button>
        </div>
      </div>
    </div>
  );
};

export default MomoPaymentModal;