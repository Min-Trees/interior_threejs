import React, { useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import { Package, Clock, Truck, CheckCircle2, XCircle, ArrowRight, FileText, RotateCcw, X, ShoppingCart, CreditCard } from 'lucide-react';
import api from '../api/client';
import { useAuth } from '../context/AuthContext';
import { useCart } from '../context/CartContext';
import EInvoiceModal from '../components/EInvoiceModal';
import useToast from '../context/ToastContext';
import { FALLBACK_PRODUCT_IMAGE, handleProductImageError } from '../utils/imageFallback';

const formatPrice = (amount) => {
  if (!amount) return '0 đ';
  return new Intl.NumberFormat('vi-VN').format(amount) + ' đ';
};

const formatDate = (dateStr) => {
  if (!dateStr) return '';
  const d = new Date(dateStr);
  return d.toLocaleDateString('vi-VN', {
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
    hour: '2-digit',
    minute: '2-digit',
  });
};

const STATUS_MAP = {
  PENDING: { label: 'Chờ xác nhận', color: 'bg-amber-100 text-amber-800 border-amber-200', icon: Clock },
  CONFIRMED: { label: 'Đã xác nhận', color: 'bg-blue-100 text-blue-800 border-blue-200', icon: CheckCircle2 },
  SHIPPING: { label: 'Đang giao hàng', color: 'bg-purple-100 text-purple-800 border-purple-200', icon: Truck },
  COMPLETED: { label: 'Đã hoàn thành', color: 'bg-emerald-100 text-emerald-800 border-emerald-200', icon: CheckCircle2 },
  CANCELLED: { label: 'Đã hủy', color: 'bg-rose-100 text-rose-800 border-rose-200', icon: XCircle },
};

const formatPaymentMethod = (order) => {
  switch (order.paymentMethod) {
    case 'COD':
      return 'Tiền mặt khi nhận hàng (COD)';
    case 'BANKING':
      return 'Chuyển khoản VietQR Napas247';
    case 'VNPAY':
      return 'Cổng thanh toán VNPay';
    case 'MOMO':
      return 'Ví điện tử MoMo';
    case 'INSTALLMENT':
      return `Trả góp 0% (${order.installmentMonths || 6} tháng)`;
    default:
      return order.paymentMethod || 'Chuyển khoản';
  }
};

const OrderHistory = () => {
  const { toast, confirm: confirmDialog } = useToast();
  const { user } = useAuth();
  const { fetchCart } = useCart();
  const [orders, setOrders] = useState([]);
  const [returns, setReturns] = useState([]);
  const [loading, setLoading] = useState(true);
  const [cancellingCode, setCancellingCode] = useState(null);
  const [payingOrderCode, setPayingOrderCode] = useState(null);
  const [invoiceOrder, setInvoiceOrder] = useState(null);
  const [rmaOrder, setRmaOrder] = useState(null);
  const [rmaForm, setRmaForm] = useState({ requestType: 'EXCHANGE', reason: '', evidenceImageUrl: '' });
  const [uploadingEvidence, setUploadingEvidence] = useState(false);

  const handleEvidenceUpload = async (e) => {
    const file = e.target.files?.[0];
    if (!file) return;
    const fd = new FormData();
    fd.append('file', file);
    try {
      setUploadingEvidence(true);
      const res = await api.post('/upload/image', fd, { headers: { 'Content-Type': 'multipart/form-data' } });
      if (res.success && res.data?.url) {
        setRmaForm((prev) => ({ ...prev, evidenceImageUrl: res.data.url }));
      }
    } catch (err) {
      toast.error('Không thể tải ảnh minh chứng')
    } finally {
      setUploadingEvidence(false);
    }
  };

  const handleRmaSubmit = async (e) => {
    e.preventDefault();
    if (!rmaOrder) return;
    try {
      const res = await api.post('/returns', {
        orderCode: rmaOrder.orderCode,
        ...rmaForm,
      });
      if (res.success && res.data) {
        toast.success('Đã gửi yêu cầu đổi trả / bảo hành thành công!')
        setReturns((prev) => [res.data, ...prev]);
        setRmaOrder(null);
        setRmaForm({ requestType: 'EXCHANGE', reason: '', evidenceImageUrl: '' });
      }
    } catch (err) {
      toast.error(err.message || 'Không thể gửi yêu cầu')
    }
  };

  const handleCancelOrder = async (orderCode) => {
    if (!await confirmDialog(`Bạn có chắc chắn muốn hủy đơn hàng ${orderCode}?`, { danger: true, confirmText: 'Hủy đơn' })) return;
    try {
      setCancellingCode(orderCode);
      const res = await api.post(`/orders/${orderCode}/cancel?reason=Khách hàng hủy trên trang lịch sử`);
      if (res.success) {
        toast.success('Đã hủy đơn hàng thành công! Số lượng sản phẩm đã được hoàn trả về kho.')
        setOrders((prev) =>
          prev.map((o) => (o.orderCode === orderCode ? { ...o, status: 'CANCELLED' } : o))
        );
      }
    } catch (err) {
      toast.error(err?.response?.data?.message || err.message || 'Không thể hủy đơn hàng')
    } finally {
      setCancellingCode(null);
    }
  };

  const handleReorder = async (orderCode) => {
    try {
      const res = await api.post(`/orders/${orderCode}/reorder`);
      const added = res.data ?? 0;
      if (added > 0) toast.success(`Đã thêm ${added} sản phẩm vào giỏ hàng.`);
      else toast.info('Không có sản phẩm nào có thể thêm lại (hết hàng hoặc ngừng bán).');
      await fetchCart();
    } catch (err) {
      toast.error(err?.response?.data?.message || err.message || 'Không thể mua lại đơn hàng')
    }
  };

  const handlePayWithVnpay = async (orderCode) => {
    try {
      setPayingOrderCode(orderCode);
      const res = await api.get(`/payments/vnpay/create-url?orderCode=${encodeURIComponent(orderCode)}`);
      if (res.success && res.data?.paymentUrl) {
        window.location.href = res.data.paymentUrl;
        return;
      }
      toast.error('Không tạo được liên kết thanh toán VNPAY');
    } catch (err) {
      toast.error(err?.response?.data?.message || err.message || 'Lỗi tạo liên kết thanh toán VNPAY');
    } finally {
      setPayingOrderCode(null);
    }
  };

  useEffect(() => {
    const fetchOrders = async () => {
      try {
        const [res, rmaRes] = await Promise.all([
          api.get('/orders/my-orders'),
          api.get('/returns/my-requests').catch(() => null),
        ]);
        if (res.success && res.data) {
          setOrders(res.data);
        }
        if (rmaRes?.success && rmaRes.data) {
          setReturns(rmaRes.data);
        }
      } catch (err) {
        console.error('Error fetching orders:', err);
      } finally {
        setLoading(false);
      }
    };
    if (user) {
      fetchOrders();
    }
  }, [user]);

  if (!user) {
    return (
      <div className="max-w-4xl mx-auto px-4 py-20 text-center">
        <h2 className="text-xl font-bold text-stone-900 mb-2">Vui lòng đăng nhập</h2>
        <Link to="/login" className="text-brand-600 font-semibold text-sm hover:underline">
          Đăng nhập để xem lịch sử đơn hàng →
        </Link>
      </div>
    );
  }

  return (
    <div className="max-w-5xl mx-auto px-4 sm:px-6 lg:px-8 py-10">
      <div className="flex items-center justify-between pb-6 border-b border-stone-200 mb-8">
        <div>
          <h1 className="text-2xl sm:text-3xl font-extrabold text-stone-900 font-serif">
            Lịch Sử Đơn Hàng
          </h1>
          <p className="text-xs text-stone-500 mt-1">
            Theo dõi tiến độ vận chuyển và bảo hành các sản phẩm bạn đã đặt
          </p>
        </div>
      </div>

      {loading ? (
        <div className="flex justify-center py-20">
          <div className="w-10 h-10 border-4 border-brand-500 border-t-transparent rounded-full animate-spin"></div>
        </div>
      ) : orders.length === 0 ? (
        <div className="text-center py-20 bg-white rounded-3xl border border-stone-200 p-8">
          <div className="w-16 h-16 rounded-full bg-stone-100 text-stone-400 flex items-center justify-center mx-auto mb-4">
            <Package className="w-8 h-8" />
          </div>
          <h3 className="text-base font-bold text-stone-900 mb-1">Chưa có đơn hàng nào</h3>
          <p className="text-xs text-stone-500 mb-6">
            Bạn chưa đặt mua sản phẩm nào từ Nội thất Phú Quý.
          </p>
          <Link
            to="/products"
            className="bg-brand-600 hover:bg-brand-700 text-white text-xs font-bold px-6 py-3 rounded-xl transition shadow"
          >
            Mua sắm ngay
          </Link>
        </div>
      ) : (
        <div className="space-y-6">
          {orders.map((order) => {
            const statusConfig = STATUS_MAP[order.status] || STATUS_MAP.PENDING;
            const StatusIcon = statusConfig.icon;

            return (
              <div
                key={order.id}
                className="bg-white rounded-3xl border border-stone-200/80 shadow-sm overflow-hidden"
              >
                {/* Order Header */}
                <div className="p-5 bg-stone-50/70 border-b border-stone-100 flex flex-wrap items-center justify-between gap-4">
                  <div className="space-y-1">
                    <div className="flex items-center gap-3">
                      <span className="font-mono font-bold text-sm text-stone-900">
                        {order.orderCode}
                      </span>
                      <span className={`inline-flex items-center gap-1 text-[11px] font-bold px-2.5 py-0.5 rounded-full border ${statusConfig.color}`}>
                        <StatusIcon className="w-3 h-3" />
                        {statusConfig.label}
                      </span>
                    </div>
                    <p className="text-[11px] text-stone-400">
                      Ngày đặt: {formatDate(order.createdAt)}
                    </p>
                  </div>

                  <div className="flex items-center gap-4">
                    <div className="text-right">
                      <span className="text-[11px] text-stone-500 block">Tổng tiền:</span>
                      <span className="text-base font-extrabold text-brand-700 font-mono">
                        {formatPrice(order.totalAmount)}
                      </span>
                    </div>
                    <button
                      onClick={() => setInvoiceOrder(order)}
                      className="px-3 py-1.5 bg-amber-50 hover:bg-amber-100 text-amber-800 border border-amber-200 text-xs font-bold rounded-xl transition flex items-center gap-1"
                      title="Xem hóa đơn VAT điện tử"
                    >
                      <FileText className="w-3.5 h-3.5" /> Hóa Đơn
                    </button>
                    {order.paymentMethod === 'VNPAY' && order.paymentStatus === 'UNPAID' && order.status !== 'CANCELLED' && (
                      <button
                        onClick={() => handlePayWithVnpay(order.orderCode)}
                        disabled={payingOrderCode === order.orderCode}
                        className="px-3 py-1.5 bg-blue-600 hover:bg-blue-700 text-white text-xs font-bold rounded-xl transition flex items-center gap-1 shadow-sm disabled:opacity-50"
                      >
                        <CreditCard className="w-3.5 h-3.5" />
                        {payingOrderCode === order.orderCode ? 'Đang chuyển...' : 'Thanh toán VNPAY'}
                      </button>
                    )}
                    {order.status === 'COMPLETED' && (
                      <>
                        <button
                          onClick={() => handleReorder(order.orderCode)}
                          className="px-3 py-1.5 bg-brand-50 hover:bg-brand-100 text-brand-700 border border-brand-200 text-xs font-bold rounded-xl transition flex items-center gap-1"
                          title="Thêm lại các sản phẩm vào giỏ hàng"
                        >
                          <ShoppingCart className="w-3.5 h-3.5" /> Mua lại
                        </button>
                        <button
                          onClick={() => setRmaOrder(order)}
                          className="px-3 py-1.5 bg-stone-100 hover:bg-stone-200 text-stone-800 border border-stone-200 text-xs font-bold rounded-xl transition flex items-center gap-1"
                        >
                          <RotateCcw className="w-3.5 h-3.5" /> Đổi trả / BH
                        </button>
                      </>
                    )}
                    {(order.status === 'PENDING' || order.status === 'CONFIRMED') && (
                      <button
                        onClick={() => handleCancelOrder(order.orderCode)}
                        disabled={cancellingCode === order.orderCode}
                        className="px-3 py-1.5 bg-rose-50 hover:bg-rose-100 text-rose-700 border border-rose-200 text-xs font-bold rounded-xl transition shadow-sm disabled:opacity-50"
                      >
                        {cancellingCode === order.orderCode ? 'Đang hủy...' : 'Hủy đơn'}
                      </button>
                    )}
                  </div>
                </div>

                {/* Delivery Tracking Stepper Timeline */}
                {order.status !== 'CANCELLED' && (
                  <div className="px-5 py-3.5 bg-white border-b border-stone-100">
                    <div className="flex items-start justify-between text-[11px] font-semibold">
                      {[
                        { key: 'PENDING', label: 'Đặt hàng', time: order.createdAt },
                        { key: 'CONFIRMED', label: 'Đã xác nhận', time: order.confirmedAt },
                        { key: 'SHIPPING', label: 'Đang giao hàng', time: order.shippedAt },
                        { key: 'COMPLETED', label: 'Hoàn thành', time: order.completedAt },
                      ].map((step, idx, arr) => {
                        const orderIdx = ['PENDING', 'CONFIRMED', 'SHIPPING', 'COMPLETED'].indexOf(order.status);
                        const active = idx <= orderIdx;
                        return (
                          <React.Fragment key={step.key}>
                            <div className="flex flex-col items-center gap-1 min-w-[64px] text-center">
                              <span
                                className={`w-5 h-5 rounded-full flex items-center justify-center text-[10px] font-bold ${
                                  active ? 'bg-emerald-500 text-white' : 'bg-stone-200 text-stone-500'
                                }`}
                              >
                                {active ? '✓' : idx + 1}
                              </span>
                              <span className={active ? 'text-emerald-700 font-bold' : 'text-stone-400'}>
                                {step.label}
                              </span>
                              {step.time && active && (
                                <span className="text-[10px] text-stone-400 font-normal">
                                  {formatDate(step.time)}
                                </span>
                              )}
                            </div>
                            {idx < arr.length - 1 && (
                              <div className={`flex-1 h-0.5 mx-2 mt-2.5 ${idx < orderIdx ? 'bg-emerald-500' : 'bg-stone-200'}`} />
                            )}
                          </React.Fragment>
                        );
                      })}
                    </div>
                    {order.trackingCode && (
                      <div className="mt-2.5 pt-2 border-t border-stone-100 flex flex-wrap items-center justify-between text-[11px] text-stone-600">
                        <span>
                          🚚 Đơn vị vận chuyển: <strong>{order.shippingCarrier || 'Phú Quý Express'}</strong>
                        </span>
                        <span>
                          Mã vận đơn: <span className="font-mono font-bold text-brand-700">{order.trackingCode}</span>
                        </span>
                      </div>
                    )}
                  </div>
                )}

                {/* Items */}
                <div className="p-5 divide-y divide-stone-100">
                  {order.items.map((item) => (
                    <div key={item.id} className="py-3 first:pt-0 last:pb-0 flex items-center gap-4">
                      <img
                        src={item.productThumbnail || FALLBACK_PRODUCT_IMAGE}
                        alt={item.productName}
                        onError={handleProductImageError}
                        className="w-14 h-14 rounded-xl object-cover bg-stone-100 flex-shrink-0"
                      />
                      <div className="flex-1 min-w-0">
                        <h4 className="font-bold text-xs sm:text-sm text-stone-900 truncate">
                          {item.productName}
                        </h4>
                        {item.variantLabel && (
                          <p className="text-[10px] text-brand-700 font-semibold">{item.variantLabel}</p>
                        )}
                        <p className="text-[11px] text-stone-500">
                          {formatPrice(item.unitPrice)} x {item.quantity}
                        </p>
                      </div>
                      <div className="font-bold text-xs sm:text-sm text-stone-900 font-mono text-right">
                        {formatPrice(item.totalPrice)}
                      </div>
                    </div>
                  ))}
                </div>

                {/* Footer details */}
                <div className="p-4 bg-stone-50/50 border-t border-stone-100 text-xs text-stone-600 flex flex-wrap justify-between gap-2">
                  <div>
                    <span>Giao đến: </span>
                    <span className="font-medium text-stone-800">{order.recipientName} - {order.recipientPhone} ({order.shippingAddress})</span>
                  </div>
                  <div className="space-y-1 text-right">
                    <div>
                      <span>Thanh toán: </span>
                      <span className="font-semibold text-stone-800">
                        {formatPaymentMethod(order)}
                      </span>{' '}
                      <span className={`ml-2 px-2 py-0.5 rounded-full text-[10px] font-bold ${
                        order.paymentStatus === 'PAID'
                          ? 'bg-emerald-100 text-emerald-700'
                          : order.paymentStatus === 'DEPOSIT_PAID'
                            ? 'bg-blue-100 text-blue-800'
                            : 'bg-amber-100 text-amber-800'
                      }`}>
                        {order.paymentStatus === 'PAID'
                          ? 'Đã thanh toán'
                          : order.paymentStatus === 'DEPOSIT_PAID'
                            ? `Đã đặt cọc ${order.depositPercent || ''}%`
                            : 'Chưa thanh toán'}
                      </span>
                    </div>
                    {order.depositPercent > 0 && order.depositPercent < 100 && (
                      <div className="text-[11px] text-stone-600">
                        Đã trả: <span className="font-mono font-bold text-emerald-700">{formatPrice(order.paidAmount || 0)}</span>
                        {' • '}
                        Còn thu khi giao: <span className="font-mono font-bold text-amber-700">{formatPrice(order.remainingAmount ?? order.totalAmount)}</span>
                      </div>
                    )}
                  </div>
                </div>
              </div>
            );
          })}
        </div>
      )}

      {/* Danh sách yêu cầu Đổi trả / Bảo hành đã gửi */}
      {returns.length > 0 && (
        <div className="mt-10 bg-white rounded-3xl border border-stone-200 p-6 space-y-4">
          <h2 className="text-base font-bold text-stone-900 font-serif flex items-center gap-2">
            <RotateCcw className="w-4 h-4 text-brand-600" /> Yêu Cầu Đổi Trả / Bảo Hành Của Bạn
          </h2>
          <div className="divide-y divide-stone-100 text-xs">
            {returns.map((r) => (
              <div key={r.id} className="py-3 flex flex-wrap items-center justify-between gap-3">
                <div className="flex flex-col gap-1">
                  <div>
                    <span className="font-mono font-bold text-brand-700 mr-2">{r.orderCode}</span>
                    <span className="px-2 py-0.5 rounded-full bg-stone-100 font-bold text-[10px] mr-2">{r.requestType}</span>
                    <span className="text-stone-700">{r.reason}</span>
                  </div>
                  {r.adminNote && <p className="text-[11px] text-amber-700">Phản hồi từ Phú Quý: {r.adminNote}</p>}
                  {r.refundedAmount != null && (
                    <p className="text-[11px] font-bold text-emerald-700">
                      Đã hoàn {Number(r.refundedAmount).toLocaleString('vi-VN')}đ • Mã GD: {r.refundTransactionNo}
                    </p>
                  )}
                </div>
                <div className="text-right">
                  <span className={`px-2.5 py-0.5 rounded-full font-bold text-[10px] ${
                    r.status === 'COMPLETED' ? 'bg-emerald-100 text-emerald-800'
                      : r.status === 'REJECTED' ? 'bg-rose-100 text-rose-800'
                        : r.status === 'REFUNDING' ? 'bg-indigo-100 text-indigo-800'
                          : r.status === 'APPROVED' ? 'bg-blue-100 text-blue-800'
                            : 'bg-amber-100 text-amber-800'
                  }`}>
                    {r.status}
                  </span>
                  {r.completedAt && <p className="text-[10px] text-stone-400 mt-1">Hoàn tất {new Date(r.completedAt).toLocaleDateString('vi-VN')}</p>}
                </div>
              </div>
            ))}
          </div>
        </div>
      )}

      {/* Modal Yêu cầu Đổi trả / Bảo hành */}
      {rmaOrder && (
        <div className="fixed inset-0 z-50 bg-black/50 backdrop-blur-sm flex items-center justify-center p-4">
          <div className="bg-white rounded-3xl max-w-md w-full p-6 space-y-4 shadow-2xl">
            <div className="flex items-center justify-between pb-3 border-b">
              <h3 className="font-bold text-base text-stone-900 font-serif">
                Yêu Cầu Đổi Trả / Bảo Hành #{rmaOrder.orderCode}
              </h3>
              <button onClick={() => setRmaOrder(null)} className="text-stone-400 hover:text-stone-700">
                <X className="w-5 h-5" />
              </button>
            </div>
            <form onSubmit={handleRmaSubmit} className="space-y-3 text-xs">
              <div>
                <label className="font-semibold text-stone-700 block mb-1">Hình thức yêu cầu</label>
                <select
                  value={rmaForm.requestType}
                  onChange={(e) => setRmaForm({ ...rmaForm, requestType: e.target.value })}
                  className="w-full px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl"
                >
                  <option value="EXCHANGE">Đổi mẫu / màu / kích thước (trong 30 ngày)</option>
                  <option value="RETURN">Trả hàng hoàn tiền (trong 30 ngày)</option>
                  <option value="WARRANTY">Bảo hành kỹ thuật chính hãng (3 năm)</option>
                </select>
              </div>
              <div>
                <label className="font-semibold text-stone-700 block mb-1">Lý do chi tiết *</label>
                <textarea
                  rows="3"
                  required
                  value={rmaForm.reason}
                  onChange={(e) => setRmaForm({ ...rmaForm, reason: e.target.value })}
                  placeholder="Mô tả tình trạng sản phẩm hoặc nhu cầu đổi trả..."
                  className="w-full px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl"
                />
              </div>
              <div>
                <label className="font-semibold text-stone-700 block mb-1">Ảnh minh chứng (nếu có)</label>
                <div className="flex items-center gap-2">
                  <input
                    type="file"
                    accept="image/*"
                    disabled={uploadingEvidence}
                    onChange={handleEvidenceUpload}
                    className="text-xs"
                  />
                  {uploadingEvidence && <span className="text-amber-600">Đang tải...</span>}
                </div>
              </div>
              <div className="flex justify-end gap-2 pt-3 border-t">
                <button type="button" onClick={() => setRmaOrder(null)} className="px-4 py-2 bg-stone-100 rounded-xl font-bold">
                  Hủy
                </button>
                <button type="submit" className="px-5 py-2 bg-brand-600 hover:bg-brand-700 text-white rounded-xl font-bold shadow">
                  Gửi Yêu Cầu
                </button>
              </div>
            </form>
          </div>
        </div>
      )}

      <EInvoiceModal
        isOpen={Boolean(invoiceOrder)}
        order={invoiceOrder}
        onClose={() => setInvoiceOrder(null)}
      />
    </div>
  );
};

export default OrderHistory;