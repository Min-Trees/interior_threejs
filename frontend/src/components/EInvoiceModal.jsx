import React, { useEffect, useState } from 'react';
import { Printer, X, ShieldCheck } from 'lucide-react';

const formatNumber = (amount) => {
  const num = Number(amount || 0);
  return new Intl.NumberFormat('vi-VN').format(Math.round(num));
};

const formatPrice = (amount) => `${formatNumber(amount)} đ`;

const formatDateShort = (dateStr) => {
  if (!dateStr) return '';
  const d = new Date(dateStr);
  if (Number.isNaN(d.getTime())) return '';
  const dd = String(d.getDate()).padStart(2, '0');
  const mm = String(d.getMonth() + 1).padStart(2, '0');
  const yyyy = d.getFullYear();
  return `${dd}/${mm}/${yyyy}`;
};

/**
 * Chuyển số tiền VND sang chữ tiếng Việt chuẩn xác để in trên hóa đơn.
 */
function numberToVietnameseWords(amount) {
  const n = Math.round(Number(amount || 0));
  if (n <= 0) return 'Không đồng.';

  const digits = ['không', 'một', 'hai', 'ba', 'bốn', 'năm', 'sáu', 'bảy', 'tám', 'chín'];
  const units = ['', 'nghìn', 'triệu', 'tỷ', 'nghìn tỷ'];

  const readGroup = (num, showZeroHundred) => {
    const tram = Math.floor(num / 100);
    const chuc = Math.floor((num % 100) / 10);
    const donvi = num % 10;
    let out = '';

    if (tram > 0 || showZeroHundred) {
      out += `${digits[tram]} trăm `;
      if (chuc === 0 && donvi > 0) out += 'linh ';
    }
    if (chuc > 1) {
      out += `${digits[chuc]} mươi `;
      if (donvi === 1) out += 'mốt ';
      else if (donvi === 5) out += 'lăm ';
      else if (donvi > 0) out += `${digits[donvi]} `;
    } else if (chuc === 1) {
      out += 'mười ';
      if (donvi === 1) out += 'một ';
      else if (donvi === 5) out += 'lăm ';
      else if (donvi > 0) out += `${digits[donvi]} `;
    } else if (donvi > 0) {
      out += `${digits[donvi]} `;
    }
    return out.trim();
  };

  let temp = n;
  const groups = [];
  while (temp > 0) {
    groups.push(temp % 1000);
    temp = Math.floor(temp / 1000);
  }

  let result = '';
  for (let i = groups.length - 1; i >= 0; i--) {
    const g = groups[i];
    if (g > 0) {
      const showZeroHundred = i < groups.length - 1;
      const chunk = readGroup(g, showZeroHundred);
      result += `${chunk}${units[i] ? ' ' + units[i] : ''} `;
    }
  }

  const trimmed = result.trim();
  return trimmed.charAt(0).toUpperCase() + trimmed.slice(1) + ' đồng.';
}

const formatSelectedOptionsText = (raw) => {
  if (!raw) return '';
  try {
    const parsed = typeof raw === 'string' ? JSON.parse(raw) : raw;
    if (Array.isArray(parsed)) {
      return parsed.map((o) => o?.label || o?.name || String(o)).filter(Boolean).join(', ');
    }
  } catch {
    return typeof raw === 'string' ? raw : '';
  }
  return '';
};

const getUnitLabel = (name = '') => {
  const lower = name.toLowerCase();
  if (lower.includes('bộ ') || lower.includes('combo') || lower.includes('hệ tủ')) return 'Bộ';
  return 'Cái';
};

const EInvoiceModal = ({ isOpen, onClose, order }) => {
  const [customLogo, setCustomLogo] = useState(null);

  useEffect(() => {
    if (!isOpen) return;
    const onKey = (e) => {
      if (e.key === 'Escape') onClose();
    };
    window.addEventListener('keydown', onKey);
    return () => window.removeEventListener('keydown', onKey);
  }, [isOpen, onClose]);

  if (!isOpen || !order) return null;

  const items = order.items || [];
  const itemsSubtotal = items.reduce((sum, it) => sum + Number(it.totalPrice || 0), 0);
  const discountAmount = Number(order.discountAmount || 0);
  const shippingFee = Number(order.shippingFee || 0);
  const totalAmount = Number(order.totalAmount ?? Math.max(0, itemsSubtotal - discountAmount + shippingFee));

  const paidAmount = Number(
    order.paidAmount != null
      ? order.paidAmount
      : order.paymentStatus === 'PAID'
        ? totalAmount
        : order.paymentStatus === 'DEPOSIT_PAID'
          ? (order.depositAmount || 0)
          : 0
  );
  const remainingAmount = Number(
    order.remainingAmount != null ? order.remainingAmount : Math.max(0, totalAmount - paidAmount)
  );
  const isDeposit = order.depositPercent > 0 && order.depositPercent < 100;
  const vatIncluded = Math.round(totalAmount - totalAmount / 1.08);
  const deliveryDateText =
    formatDateShort(order.completedAt || order.shippedAt) || 'Dự kiến 24–48 giờ';

  const handleLogoUpload = (e) => {
    const file = e.target.files?.[0];
    if (!file) return;
    const reader = new FileReader();
    reader.onload = () => setCustomLogo(reader.result);
    reader.readAsDataURL(file);
  };

  const paymentLabelMap = {
    COD: 'Thanh toán khi nhận hàng (COD)',
    BANKING: 'Chuyển khoản ngân hàng (VietQR)',
    VNPAY: 'Cổng thanh toán VNPAY',
    MOMO: 'Ví điện tử MoMo',
    INSTALLMENT: `Trả góp 0% (${order.installmentMonths || 6} tháng)`,
  };

  return (
    <div
      role="dialog"
      aria-modal="true"
      aria-label={`Hóa đơn bán hàng ${order.orderCode}`}
      className="fixed inset-0 z-50 bg-black/70 backdrop-blur-xs flex items-start justify-center p-3 sm:p-6 overflow-y-auto print:bg-white print:p-0 print:static"
    >
      <div className="invoice-print-sheet bg-[#fffdf9] w-full max-w-3xl rounded-2xl shadow-2xl overflow-hidden border-t-[6px] border-[#5b3a24] text-stone-800 my-4 print:my-0 print:shadow-none print:rounded-none print:max-w-none">
        {/* Toolbar không in */}
        <div className="flex items-center justify-between px-6 py-3 bg-[#f4eee6] border-b border-[#e5d9ca] print:hidden">
          <span className="text-[11px] text-emerald-700 font-semibold flex items-center gap-1.5">
            <ShieldCheck className="w-4 h-4" /> Chứng từ bán hàng điện tử — Nội Thất Phú Quý
          </span>
          <div className="flex items-center gap-2">
            <button
              type="button"
              onClick={() => window.print()}
              className="px-3.5 py-1.5 bg-[#5b3a24] hover:bg-[#462c1b] text-white text-xs font-bold rounded-lg flex items-center gap-1.5 shadow-xs transition"
            >
              <Printer className="w-3.5 h-3.5" /> In / Lưu PDF Hóa Đơn
            </button>
            <button
              type="button"
              onClick={onClose}
              className="px-3 py-1.5 bg-white hover:bg-stone-100 text-stone-700 text-xs font-bold rounded-lg flex items-center gap-1 border border-stone-200 transition"
            >
              <X className="w-3.5 h-3.5" /> Đóng
            </button>
          </div>
        </div>

        {/* Nội dung phiếu hóa đơn */}
        <div className="p-6 sm:p-9 space-y-5 text-xs">
          {/* Header Công ty & Số phiếu */}
          <div className="flex flex-col sm:flex-row justify-between gap-4">
            <div className="flex items-start gap-4 flex-1">
              <label
                title="Bấm để đổi logo khi in"
                className="w-20 h-20 rounded-xl border border-dashed border-[#c7b59e] bg-[#faf5ee] flex flex-col items-center justify-center text-center cursor-pointer flex-shrink-0 overflow-hidden hover:border-[#5b3a24] transition print:border-solid print:border-[#e0d4c3]"
              >
                <input type="file" accept="image/*" onChange={handleLogoUpload} className="hidden" />
                {customLogo ? (
                  <img src={customLogo} alt="Logo Phú Quý" className="w-full h-full object-contain p-1" />
                ) : (
                  <>
                    <span className="font-serif text-lg font-extrabold text-[#5b3a24] leading-none">PQ</span>
                    <span className="text-[9px] text-stone-500 mt-1 px-1 leading-tight">Nội Thất Phú Quý</span>
                  </>
                )}
              </label>

              <div className="space-y-1 flex-1 min-w-0">
                <h2 className="text-base sm:text-lg font-extrabold font-serif text-[#5b3a24] tracking-wide uppercase">
                  CÔNG TY CỔ PHẦN NỘI THẤT PHÚ QUÝ
                </h2>
                <p className="text-[11px] text-stone-600 border-b border-dotted border-stone-300 pb-0.5">
                  <span className="font-semibold text-stone-700">Địa chỉ:</span> 88 Xa Lộ Hà Nội, P. Thảo Điền, TP. Thủ Đức, TP.HCM
                </p>
                <p className="text-[11px] text-stone-600 border-b border-dotted border-stone-300 pb-0.5">
                  <span className="font-semibold text-stone-700">Xưởng/Showroom:</span> Showroom Phú Quý Thảo Điền • Thủ Đức
                </p>
                <div className="grid grid-cols-1 sm:grid-cols-2 gap-2 text-[11px] text-stone-600">
                  <p className="border-b border-dotted border-stone-300 pb-0.5">
                    <span className="font-semibold text-stone-700">Điện thoại:</span> 0909 123 456
                  </p>
                  <p className="border-b border-dotted border-stone-300 pb-0.5">
                    <span className="font-semibold text-stone-700">MST:</span> <span className="font-mono">0318889999</span>
                  </p>
                </div>
              </div>
            </div>

            <div className="sm:w-52 space-y-1.5 text-[11px] pt-1">
              <div className="flex justify-between gap-2 border-b border-dotted border-stone-300 pb-0.5">
                <span className="text-stone-500">Số:</span>
                <span className="font-mono font-bold text-[#5b3a24]">HD-{order.orderCode}</span>
              </div>
              <div className="flex justify-between gap-2 border-b border-dotted border-stone-300 pb-0.5">
                <span className="text-stone-500">Ngày:</span>
                <span className="font-semibold text-stone-800">{formatDateShort(order.createdAt) || formatDateShort(new Date())}</span>
              </div>
              <div className="flex justify-between gap-2 border-b border-dotted border-stone-300 pb-0.5">
                <span className="text-stone-500">Giao hàng:</span>
                <span className="font-semibold text-stone-800">{deliveryDateText}</span>
              </div>
            </div>
          </div>

          {/* Tiêu đề Hóa đơn */}
          <div className="border-t-2 border-[#5b3a24] pt-4 text-center">
            <h1 className="text-xl sm:text-2xl font-extrabold font-serif tracking-wider text-[#5b3a24] uppercase">
              HÓA ĐƠN BÁN HÀNG
            </h1>
          </div>

          {/* Khối thông tin khách hàng */}
          <div className="bg-[#f4eee6] rounded-xl p-4 space-y-2 text-[11px]">
            <div className="grid grid-cols-1 sm:grid-cols-12 gap-2">
              <div className="sm:col-span-7 border-b border-dotted border-[#ccbba7] pb-0.5">
                <span className="text-stone-600">Khách hàng: </span>
                <strong className="text-stone-900">{order.recipientName}</strong>
              </div>
              <div className="sm:col-span-5 border-b border-dotted border-[#ccbba7] pb-0.5">
                <span className="text-stone-600">Điện thoại: </span>
                <strong className="font-mono text-stone-900">{order.recipientPhone}</strong>
              </div>
            </div>

            <div className="border-b border-dotted border-[#ccbba7] pb-0.5">
              <span className="text-stone-600">Địa chỉ giao: </span>
              <span className="font-medium text-stone-900">{order.shippingAddress}</span>
            </div>

            <div className="grid grid-cols-1 sm:grid-cols-12 gap-2">
              <div className="sm:col-span-7 border-b border-dotted border-[#ccbba7] pb-0.5">
                <span className="text-stone-600">Đơn vị/Công ty: </span>
                <strong className="text-stone-900">{order.companyName || 'Khách hàng cá nhân'}</strong>
              </div>
              <div className="sm:col-span-5 border-b border-dotted border-[#ccbba7] pb-0.5">
                <span className="text-stone-600">MST: </span>
                <span className="font-mono font-semibold text-stone-900">{order.taxCode || 'Không cung cấp'}</span>
              </div>
            </div>
          </div>

          {/* Bảng sản phẩm chi tiết */}
          <div className="overflow-x-auto">
            <table className="w-full text-[11px] border-collapse border border-[#d6c8b6]">
              <thead>
                <tr className="bg-[#5b3a24] text-white">
                  <th className="py-2 px-2.5 text-center border border-[#724e35] w-10">STT</th>
                  <th className="py-2 px-2.5 text-left border border-[#724e35]">Sản phẩm / Quy cách</th>
                  <th className="py-2 px-2.5 text-left border border-[#724e35] w-28">Loại gỗ / Vật liệu</th>
                  <th className="py-2 px-2.5 text-center border border-[#724e35] w-12">ĐVT</th>
                  <th className="py-2 px-2.5 text-center border border-[#724e35] w-12">SL</th>
                  <th className="py-2 px-2.5 text-right border border-[#724e35] w-24">Đơn giá (đ)</th>
                  <th className="py-2 px-2.5 text-right border border-[#724e35] w-28">Thành tiền (đ)</th>
                </tr>
              </thead>
              <tbody>
                {items.map((item, idx) => {
                  const optText = formatSelectedOptionsText(item.selectedOptions);
                  const specLine = [item.variantLabel, item.dimensions, optText].filter(Boolean).join(' • ');
                  return (
                    <tr key={item.id || idx} className="align-top bg-white">
                      <td className="py-2 px-2.5 text-center font-bold border border-[#d6c8b6] text-stone-700">
                        {idx + 1}
                      </td>
                      <td className="py-2 px-2.5 border border-[#d6c8b6]">
                        <div className="font-bold text-stone-900">{item.productName}</div>
                        {specLine && <div className="text-[10px] text-stone-500 mt-0.5">{specLine}</div>}
                      </td>
                      <td className="py-2 px-2.5 border border-[#d6c8b6] text-stone-700">
                        {item.material || 'Gỗ tự nhiên / Da nỉ cao cấp'}
                      </td>
                      <td className="py-2 px-2.5 text-center border border-[#d6c8b6] text-stone-700">
                        {getUnitLabel(item.productName)}
                      </td>
                      <td className="py-2 px-2.5 text-center font-mono font-semibold border border-[#d6c8b6]">
                        {item.quantity}
                      </td>
                      <td className="py-2 px-2.5 text-right font-mono border border-[#d6c8b6]">
                        {formatNumber(item.unitPrice)}
                      </td>
                      <td className="py-2 px-2.5 text-right font-mono font-bold border border-[#d6c8b6] text-stone-900">
                        {formatNumber(item.totalPrice)}
                      </td>
                    </tr>
                  );
                })}
              </tbody>
            </table>
          </div>

          {/* 2 cột cuối: Bằng chữ + Chuyển khoản + Bảo hành | Bảng tổng tiền + Đặt cọc */}
          <div className="grid grid-cols-1 md:grid-cols-12 gap-6 pt-1">
            {/* Cột trái */}
            <div className="md:col-span-6 space-y-3 text-[11px]">
              <p className="text-stone-800">
                <span className="italic">Bằng chữ: </span>
                <strong className="italic">{numberToVietnameseWords(totalAmount)}</strong>
              </p>

              <div className="space-y-1">
                <h3 className="font-extrabold uppercase text-[#5b3a24] text-[11px]">
                  THANH TOÁN CHUYỂN KHOẢN
                </h3>
                <p className="border-b border-dotted border-stone-300 pb-0.5 text-stone-700">
                  <span className="text-stone-500">Hình thức: </span>
                  <span className="font-semibold">{paymentLabelMap[order.paymentMethod] || order.paymentMethod}</span>
                </p>
                <p className="border-b border-dotted border-stone-300 pb-0.5 text-stone-700">
                  <span className="text-stone-500">Ngân hàng: </span>
                  <span className="font-semibold">MBBank (Ngân hàng Quân Đội)</span>
                </p>
                <p className="border-b border-dotted border-stone-300 pb-0.5 text-stone-700">
                  <span className="text-stone-500">Số tài khoản: </span>
                  <span className="font-mono font-bold">0909123456</span>
                </p>
                <p className="border-b border-dotted border-stone-300 pb-0.5 text-stone-700">
                  <span className="text-stone-500">Chủ tài khoản: </span>
                  <span className="font-semibold">CONG TY CP NOI THAT PHU QUY</span>
                </p>
              </div>

              <div className="space-y-0.5 pt-1 text-stone-700 leading-relaxed">
                <h3 className="font-extrabold uppercase text-[#5b3a24] text-[11px] mb-1">
                  BẢO HÀNH & GHI CHÚ
                </h3>
                <p className="border-b border-dotted border-stone-300 pb-0.5">
                  - Bảo hành 12–36 tháng đối với lỗi kỹ thuật, mối mọt.
                </p>
                <p className="border-b border-dotted border-stone-300 pb-0.5">
                  - Không bảo hành hư hỏng do ngấm nước, va đập, tự ý sửa chữa.
                </p>
                <p className="border-b border-dotted border-stone-300 pb-0.5">
                  - Quý khách vui lòng kiểm tra hàng trước khi ký nhận.
                </p>
              </div>
            </div>

            {/* Cột phải */}
            <div className="md:col-span-6 space-y-1.5 text-xs">
              <div className="flex justify-between py-1 border-b border-dotted border-stone-300">
                <span className="text-stone-600">Cộng tiền hàng</span>
                <span className="font-mono font-bold text-stone-900">{formatNumber(itemsSubtotal)}</span>
              </div>
              <div className="flex justify-between py-1 border-b border-dotted border-stone-300">
                <span className="text-stone-600">
                  Giảm giá {order.voucherCode ? `(${order.voucherCode})` : ''}
                </span>
                <span className="font-mono font-semibold text-emerald-700">
                  {discountAmount > 0 ? `-${formatNumber(discountAmount)}` : '0'}
                </span>
              </div>
              <div className="flex justify-between py-1 border-b border-dotted border-stone-300">
                <span className="text-stone-600">Vận chuyển, lắp đặt</span>
                <span className="font-mono font-semibold text-stone-800">
                  {shippingFee > 0 ? formatNumber(shippingFee) : '0'}
                </span>
              </div>
              <div className="flex justify-between py-1 border-b border-dotted border-stone-300">
                <span className="text-stone-600">Thuế GTGT (Đã gồm VAT 8%)</span>
                <span className="font-mono text-stone-700">{formatNumber(vatIncluded)}</span>
              </div>

              <div className="flex justify-between items-center bg-[#5b3a24] text-white px-3 py-2 rounded font-extrabold text-sm mt-1">
                <span>TỔNG CỘNG</span>
                <span className="font-mono">{formatPrice(totalAmount)}</span>
              </div>

              <div className="flex justify-between py-1 border-b border-dotted border-stone-300">
                <span className="text-stone-700 font-medium">
                  {isDeposit
                    ? `Đã đặt cọc (${order.depositPercent}%)`
                    : paidAmount > 0
                      ? 'Đã thanh toán'
                      : 'Đã đặt cọc'}
                </span>
                <span className="font-mono font-bold text-emerald-700">
                  {formatNumber(paidAmount)}
                </span>
              </div>

              <div className="flex justify-between py-1.5 text-sm font-extrabold text-stone-900">
                <span>Còn phải thu</span>
                <span className="font-mono text-[#5b3a24]">{formatPrice(remainingAmount)}</span>
              </div>

              {order.installmentMonths > 0 && (
                <p className="text-[10px] text-indigo-700 font-semibold text-right">
                  Trả góp 0% kỳ hạn {order.installmentMonths} tháng (~{formatPrice(totalAmount / order.installmentMonths)}/tháng)
                </p>
              )}
            </div>
          </div>

          {/* Chữ ký 3 bên */}
          <div className="grid grid-cols-3 gap-4 text-center pt-5 pb-12 text-[11px]">
            <div>
              <div className="font-bold text-stone-900">Khách hàng</div>
              <div className="italic text-stone-500 text-[10px]">(Ký, ghi rõ họ tên)</div>
            </div>
            <div>
              <div className="font-bold text-stone-900">Người giao hàng</div>
              <div className="italic text-stone-500 text-[10px]">(Ký, ghi rõ họ tên)</div>
            </div>
            <div>
              <div className="font-bold text-stone-900">Người lập phiếu</div>
              <div className="italic text-stone-500 text-[10px]">(Ký, ghi rõ họ tên)</div>
            </div>
          </div>

          {/* Chân trang */}
          <div className="border-t border-[#e0d4c3] pt-3 text-center text-[10px] text-stone-500 space-y-0.5">
            <p>Cảm ơn Quý khách đã tin chọn sản phẩm của chúng tôi!</p>
            <p>Chứng từ bán hàng điện tử nội bộ Nội Thất Phú Quý.</p>
          </div>
        </div>
      </div>
    </div>
  );
};

export default EInvoiceModal;
