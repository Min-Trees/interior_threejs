import React from 'react';
import { Printer, X, FileText, ShieldCheck } from 'lucide-react';

const formatPrice = (amount) => {
  if (!amount) return '0 đ';
  return new Intl.NumberFormat('vi-VN').format(amount) + ' đ';
};

const EInvoiceModal = ({ isOpen, onClose, order }) => {
  if (!isOpen || !order) return null;

  const totalAmount = Number(order.totalAmount || 0);
  const preTax = Math.round(totalAmount / 1.08); // Thuế GTGT 8%
  const vatAmount = totalAmount - preTax;

  return (
    <div className="fixed inset-0 z-50 bg-black/70 backdrop-blur-sm flex items-center justify-center p-4 overflow-y-auto">
      <div className="bg-white rounded-3xl max-w-2xl w-full p-8 space-y-6 shadow-2xl text-stone-800 my-8 print:shadow-none">
        <div className="flex items-start justify-between border-b-2 border-stone-900 pb-5">
          <div>
            <div className="flex items-center gap-2 text-brand-700 font-bold text-xs uppercase tracking-widest mb-1">
              <FileText className="w-4 h-4" /> Hóa Đơn Giá Trị Gia Tăng Điện Tử (e-Invoice)
            </div>
            <h2 className="text-xl font-extrabold font-serif text-stone-900">
              CÔNG TY CỔ PHẦN NỘI THẤT CAO CẤP PHÚ QUÝ
            </h2>
            <p className="text-[11px] text-stone-500">
              MST: 0318889999 • 88 Xa Lộ Hà Nội, P. Thảo Điền, TP. Thủ Đức, TP.HCM
            </p>
          </div>
          <div className="text-right">
            <span className="font-mono text-xs font-bold bg-stone-100 px-3 py-1 rounded-lg border border-stone-200 block">
              Số HĐ: INV-{order.orderCode}
            </span>
            <span className="text-[10px] text-stone-400 mt-1 block">
              Ngày lập: {new Date(order.createdAt).toLocaleDateString('vi-VN')}
            </span>
          </div>
        </div>

        {/* Customer / Tax Info */}
        <div className="grid grid-cols-1 sm:grid-cols-2 gap-4 bg-stone-50 p-4 rounded-2xl border border-stone-200/70 text-xs">
          <div className="space-y-1">
            <p><span className="text-stone-500">Khách hàng / Người nhận:</span> <strong>{order.recipientName}</strong></p>
            <p><span className="text-stone-500">Số điện thoại:</span> {order.recipientPhone}</p>
            <p><span className="text-stone-500">Địa chỉ:</span> {order.shippingAddress}</p>
          </div>
          <div className="space-y-1">
            <p><span className="text-stone-500">Đơn vị mua hàng:</span> <strong>{order.companyName || 'Khách hàng cá nhân'}</strong></p>
            <p><span className="text-stone-500">Mã số thuế (MST):</span> <span className="font-mono">{order.taxCode || 'Không cung cấp'}</span></p>
            <p><span className="text-stone-500">Email nhận HĐĐT:</span> {order.invoiceEmail || order.userEmail || '-'}</p>
          </div>
        </div>

        {/* Items Table */}
        <table className="w-full text-xs text-left border-collapse">
          <thead>
            <tr className="bg-stone-900 text-amber-300">
              <th className="py-2.5 px-3 rounded-tl-xl">STT</th>
              <th className="py-2.5 px-3">Tên hàng hóa / Quy cách</th>
              <th className="py-2.5 px-3 text-center">SL</th>
              <th className="py-2.5 px-3 text-right">Đơn giá</th>
              <th className="py-2.5 px-3 text-right rounded-tr-xl">Thành tiền</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-stone-200">
            {order.items?.map((item, idx) => (
              <tr key={item.id || idx}>
                <td className="py-2.5 px-3 font-mono">{idx + 1}</td>
                <td className="py-2.5 px-3">
                  <span className="font-semibold text-stone-900">{item.productName}</span>
                  {item.variantLabel && (
                    <span className="block text-[10px] text-stone-500">{item.variantLabel}</span>
                  )}
                </td>
                <td className="py-2.5 px-3 text-center font-mono">{item.quantity}</td>
                <td className="py-2.5 px-3 text-right font-mono">{formatPrice(item.unitPrice)}</td>
                <td className="py-2.5 px-3 text-right font-mono font-bold">{formatPrice(item.totalPrice)}</td>
              </tr>
            ))}
          </tbody>
        </table>

        {/* Summary */}
        <div className="border-t border-stone-200 pt-4 space-y-1.5 text-xs">
          <div className="flex justify-between">
            <span className="text-stone-500">Cộng tiền hàng (trước thuế GTGT 8%):</span>
            <span className="font-mono font-semibold">{formatPrice(preTax)}</span>
          </div>
          <div className="flex justify-between">
            <span className="text-stone-500">Thuế giá trị gia tăng (VAT 8%):</span>
            <span className="font-mono font-semibold">{formatPrice(vatAmount)}</span>
          </div>
          {order.discountAmount > 0 && (
            <div className="flex justify-between text-emerald-700">
              <span>Chiết khấu / Voucher ({order.voucherCode}):</span>
              <span className="font-mono">-{formatPrice(order.discountAmount)}</span>
            </div>
          )}
          <div className="flex justify-between text-sm font-extrabold text-stone-900 pt-2 border-t border-stone-300">
            <span>TỔNG CỘNG THANH TOÁN:</span>
            <span className="font-mono text-brand-700">{formatPrice(totalAmount)}</span>
          </div>
          {order.installmentMonths > 0 && (
            <p className="text-[11px] text-indigo-700 font-semibold text-right">
              (Trả góp 0% kỳ hạn {order.installmentMonths} tháng • ~{formatPrice(Math.round(totalAmount / order.installmentMonths))}/tháng)
            </p>
          )}
        </div>

        <div className="flex items-center justify-between pt-4 border-t border-stone-200 print:hidden">
          <span className="text-[11px] text-emerald-700 font-semibold flex items-center gap-1">
            <ShieldCheck className="w-4 h-4" /> Đã ký số bởi Nội Thất Phú Quý
          </span>
          <div className="flex items-center gap-2">
            <button
              onClick={() => window.print()}
              className="px-4 py-2 bg-stone-900 hover:bg-stone-800 text-white text-xs font-bold rounded-xl flex items-center gap-1.5 shadow"
            >
              <Printer className="w-3.5 h-3.5" /> In / Lưu PDF Hóa Đơn
            </button>
            <button
              onClick={onClose}
              className="px-4 py-2 bg-stone-100 hover:bg-stone-200 text-stone-700 text-xs font-bold rounded-xl flex items-center gap-1"
            >
              <X className="w-3.5 h-3.5" /> Đóng
            </button>
          </div>
        </div>
      </div>
    </div>
  );
};

export default EInvoiceModal;
