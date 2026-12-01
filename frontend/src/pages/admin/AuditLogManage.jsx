import React, { useEffect, useState } from 'react';
import { History, RefreshCw, ShieldAlert, Filter } from 'lucide-react';
import api from '../../api/client';

const formatDate = (dateStr) => {
  if (!dateStr) return '';
  return new Date(dateStr).toLocaleString('vi-VN');
};

const ENTITY_COLORS = {
  ORDER: 'bg-blue-100 text-blue-800',
  PRODUCT: 'bg-amber-100 text-amber-800',
  USER: 'bg-purple-100 text-purple-800',
  VOUCHER: 'bg-emerald-100 text-emerald-800',
  PAYMENT: 'bg-rose-100 text-rose-800',
};

const AuditLogManage = () => {
  const [logs, setLogs] = useState([]);
  const [loading, setLoading] = useState(true);
  const [entityFilter, setEntityFilter] = useState('');

  const fetchLogs = async () => {
    try {
      setLoading(true);
      const url = entityFilter
        ? `/admin/audit-logs?size=50&entityType=${entityFilter}`
        : '/admin/audit-logs?size=50';
      const res = await api.get(url);
      if (res.success && res.data) {
        setLogs(res.data.content || []);
      }
    } catch (err) {
      console.error('Lỗi tải Audit Logs:', err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchLogs();
  }, [entityFilter]);

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <h1 className="text-xl sm:text-2xl font-bold text-stone-900 font-serif flex items-center gap-2">
            <History className="w-6 h-6 text-brand-600" /> Nhật Ký Hoạt Động Hệ Thống (Audit Logs)
          </h1>
          <p className="text-xs text-stone-500 mt-0.5">
            Theo dõi lịch sử thao tác quản trị: chỉnh sửa giá/tồn kho, đổi trạng thái đơn, hoàn tiền và khóa tài khoản
          </p>
        </div>

        <div className="flex items-center gap-2">
          <div className="flex items-center gap-1.5 bg-white border border-stone-200 rounded-xl px-3 py-1.5 text-xs">
            <Filter className="w-3.5 h-3.5 text-stone-400" />
            <select
              value={entityFilter}
              onChange={(e) => setEntityFilter(e.target.value)}
              className="bg-transparent font-semibold text-stone-700 focus:outline-none"
            >
              <option value="">Tất cả phân hệ</option>
              <option value="ORDER">Đơn hàng (ORDER)</option>
              <option value="PRODUCT">Sản phẩm (PRODUCT)</option>
              <option value="PAYMENT">Thanh toán (PAYMENT)</option>
              <option value="USER">Người dùng (USER)</option>
              <option value="VOUCHER">Khuyến mãi (VOUCHER)</option>
            </select>
          </div>
          <button
            onClick={fetchLogs}
            className="p-2 bg-white border border-stone-200 rounded-xl hover:bg-stone-50 text-stone-600 transition"
            title="Làm mới"
          >
            <RefreshCw className="w-4 h-4" />
          </button>
        </div>
      </div>

      <div className="bg-white rounded-3xl border border-stone-200 shadow-sm overflow-hidden">
        {loading ? (
          <div className="py-20 flex justify-center">
            <div className="w-8 h-8 border-4 border-brand-500 border-t-transparent rounded-full animate-spin"></div>
          </div>
        ) : logs.length === 0 ? (
          <div className="p-12 text-center text-xs text-stone-400">
            Chưa có bản ghi nhật ký hoạt động nào.
          </div>
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full text-left text-xs">
              <thead className="bg-stone-50 text-stone-500 border-b border-stone-200">
                <tr>
                  <th className="py-3 px-5 font-semibold">Thời Gian</th>
                  <th className="py-3 px-4 font-semibold">Người Thực Hiện</th>
                  <th className="py-3 px-4 font-semibold">Phân Hệ</th>
                  <th className="py-3 px-4 font-semibold">Hành Động</th>
                  <th className="py-3 px-4 font-semibold">Đối Tượng</th>
                  <th className="py-3 px-5 font-semibold">Chi Tiết Thay Đổi</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-stone-100 text-stone-700">
                {logs.map((log) => (
                  <tr key={log.id} className="hover:bg-stone-50/70 transition">
                    <td className="py-3 px-5 text-[11px] text-stone-500 font-mono whitespace-nowrap">
                      {formatDate(log.createdAt)}
                    </td>
                    <td className="py-3 px-4 font-semibold text-stone-900">
                      {log.actorEmail}
                    </td>
                    <td className="py-3 px-4">
                      <span className={`px-2 py-0.5 rounded-full text-[10px] font-bold ${ENTITY_COLORS[log.entityType] || 'bg-stone-100 text-stone-700'}`}>
                        {log.entityType}
                      </span>
                    </td>
                    <td className="py-3 px-4 font-mono text-[11px] font-bold text-stone-800">
                      {log.action}
                    </td>
                    <td className="py-3 px-4 font-mono text-[11px] text-brand-700">
                      {log.entityId || '-'}
                    </td>
                    <td className="py-3 px-5 text-xs text-stone-600">
                      {log.details}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>
    </div>
  );
};

export default AuditLogManage;
