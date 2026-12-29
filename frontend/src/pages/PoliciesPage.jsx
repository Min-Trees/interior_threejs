import React, { useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import { ShieldCheck, Truck, Sparkles, Ruler, ChevronLeft } from 'lucide-react';

const SECTIONS = {
  'bao-hanh': {
    title: 'Chính sách bảo hành 3 năm',
    icon: ShieldCheck,
    content: [
      'Tất cả sản phẩm nội thất Phú Quý được bảo hành chính hãng 3 năm kể từ ngày giao hàng và lắp đặt hoàn tất.',
      'Bảo hành bao gồm: lỗi kỹ thuật sản xuất, bong tróc sơn, nứt gỗ, lỗi cơ khí (bản lề, ray trượt).',
      'Bảo hành không áp dụng cho: hao mòn tự nhiên, trầy xước do sử dụng, tác động ngoại lực, ngâm nước, để gần nguồn nhiệt trực tiếp.',
      'Quý khách gửi yêu cầu bảo hành tại mục Lịch sử đơn hàng → Đổi trả / Bảo hành, đính kèm ảnh minh chứng. Chúng tôi phản hồi trong 24 giờ làm việc.',
    ],
  },
  'van-chuyen': {
    title: 'Chính sách vận chuyển & lắp đặt',
    icon: Truck,
    content: [
      'Giao hàng nội thành: phí từ 250.000đ, miễn phí cho đơn từ 5.000.000đ.',
      'Giao hàng toàn quốc: phí từ 450.000đ, miễn phí cho đơn từ 10.000.000đ.',
      'Miễn phí lắp đặt tại nhà trong khu vực nội thành. Các tỉnh thành khác hỗ trợ lắp đặt qua đối tác địa phương.',
      'Thời gian giao hàng dự kiến 3-7 ngày làm việc. Khách được cung cấp mã vận đơn để theo dõi tại Lịch sử đơn hàng.',
    ],
  },
  'bao-quan': {
    title: 'Hướng dẫn bảo quản đồ gỗ & da',
    icon: Sparkles,
    content: [
      'Lau chùi bằng khăn mềm, khô. Tránh dùng dung môi, nước nóng hoặc chất tẩy rửa mạnh.',
      'Giữ sản phẩm cách nguồn nhiệt, ánh nắng trực tiếp và độ ẩm cao trên 70%.',
      'Với ghế sofa da: dùng dung dịch chuyên dụng mỗi 3-6 tháng, tránh để vật sắc nhọn tiếp xúc bề mặt.',
      'Kiểm tra và siết lại ốc vít, bản lề định kỳ 6 tháng một lần để giữ độ bền ổn định.',
    ],
  },
  'doi-tra': {
    title: 'Chính sách đổi trả trong 30 ngày',
    icon: ShieldCheck,
    content: [
      'Đổi trả trong vòng 30 ngày kể từ ngày nhận hàng nếu sản phẩm còn nguyên vẹn, chưa qua sử dụng hoặc phát sinh lỗi kỹ thuật.',
      'Áp dụng đổi mẫu/màu/kích thước hoặc trả hàng hoàn tiền. Sản phẩm mới phát sinh chênh lệch giá (nếu có).',
      'Trường hợp sản phẩm lỗi do nhà sản xuất: Phú Quý chi trả toàn bộ chi phí vận chuyển đổi trả.',
      'Gửi yêu cầu tại Lịch sử đơn hàng → Đổi trả / Bảo hành. Sau khi duyệt, tiền được hoàn về phương thức thanh toán ban đầu trong 3-7 ngày làm việc.',
    ],
  },
  'du-an': {
    title: 'Dự án thiết kế & thi công trọn gói',
    icon: Ruler,
    content: [
      'Phú Quý nhận thiết kế và thi công nội thất trọn gói cho căn hộ, nhà phố, biệt thự và showroom.',
      'Quy trình: tư vấn → khảo sát thực tế → phác thảo 3D → báo giá → sản xuất → lắp đặt → nghiệm thu.',
      'Khách có thể dùng công cụ Phòng 3D trên website để thử bố trí nội thất trước khi đặt hàng.',
      'Liên hệ Hotline 1900 6868 hoặc đặt lịch hẹn showroom để được kiến trúc sư tư vấn miễn phí.',
    ],
  },
};

const normalizeSectionKey = (raw) => (raw === 'doa-tra' ? 'doi-tra' : raw) || 'bao-hanh';

const PoliciesPage = () => {
  const [key, setKey] = useState(() => normalizeSectionKey(window.location.hash.replace('#', '')));
  const section = SECTIONS[key] || SECTIONS['bao-hanh'];
  const Icon = section.icon;

  useEffect(() => {
    const onHashChange = () => setKey(normalizeSectionKey(window.location.hash.replace('#', '')));
    window.addEventListener('hashchange', onHashChange);
    return () => window.removeEventListener('hashchange', onHashChange);
  }, []);

  return (
    <div className="min-h-screen bg-stone-900 text-stone-100 py-14 px-4">
      <div className="max-w-4xl mx-auto">
        <Link to="/" className="inline-flex items-center gap-1 text-xs text-amber-400 hover:text-amber-300 mb-6">
          <ChevronLeft size={14} /> Trang chủ
        </Link>

        <div className="flex flex-wrap gap-2 mb-6">
          {Object.entries(SECTIONS).map(([k, s]) => (
            <a
              key={k}
              href={`/chinh-sach#${k}`}
              onClick={(e) => {
                e.preventDefault();
                window.location.hash = k;
                setKey(k);
              }}
              className={`px-4 py-2 rounded-xl text-xs font-bold transition ${k === key
                ? 'bg-amber-500 text-stone-950'
                : 'bg-stone-800 text-stone-300 hover:bg-stone-700'}`}
            >
              {s.title}
            </a>
          ))}
        </div>

        <article className="bg-stone-800/60 border border-stone-700 rounded-3xl p-8">
          <h1 className="flex items-center gap-3 text-xl font-bold font-serif text-amber-300 mb-6">
            <Icon size={22} /> {section.title}
          </h1>
          <ul className="space-y-4 text-sm text-stone-300 leading-relaxed">
            {section.content.map((line, i) => (
              <li key={i} className="flex gap-3">
                <span className="text-amber-500 font-bold">{i + 1}.</span>
                <span>{line}</span>
              </li>
            ))}
          </ul>
          <p className="mt-8 pt-5 border-t border-stone-700 text-xs text-stone-400">
            Mọi thắc mắc xin liên hệ Hotline <strong className="text-amber-400">1900 6868</strong> hoặc ghé Showroom Phú Quý.
          </p>
        </article>
      </div>
    </div>
  );
};

export default PoliciesPage;
