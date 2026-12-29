import React, { useEffect, useState } from 'react';
import { Users, Lock, Unlock, Search, ShieldCheck, Mail, Phone, MapPin } from 'lucide-react';
import api from '../../api/client';
import useToast from '../../context/ToastContext';

const UserManage = () => {
  const { toast, confirm: confirmDialog } = useToast();
  const [users, setUsers] = useState([]);
  const [loading, setLoading] = useState(true);
  const [searchTerm, setSearchTerm] = useState('');
  const [updatingId, setUpdatingId] = useState(null);

  const fetchUsers = async () => {
    try {
      setLoading(true);
      const res = await api.get('/users/admin/all?size=50');
      if (res.success && res.data) {
        setUsers(res.data.content || []);
      }
    } catch (err) {
      console.error('Lỗi lấy danh sách người dùng:', err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchUsers();
  }, []);

  const handleToggleStatus = async (user) => {
    const action = user.status === 'ACTIVE' ? 'khóa' : 'mở khóa';
    if (!await confirmDialog(`Bạn có chắc chắn muốn ${action} tài khoản ${user.email}?`)) return;

    try {
      setUpdatingId(user.id);
      const res = await api.put(`/users/admin/${user.id}/toggle-status`);
      if (res.success) {
        setUsers((prev) =>
          prev.map((u) => (u.id === user.id ? { ...u, status: res.data.status } : u))
        );
      }
    } catch (err) {
      toast.error(err.response?.data?.message || err.message || 'Không thể cập nhật trạng thái')
    } finally {
      setUpdatingId(null);
    }
  };

  const handleRoleChange = async (userId, newRole) => {
    try {
      setUpdatingId(userId);
      const res = await api.put(`/users/admin/${userId}/role?role=${encodeURIComponent(newRole)}`);
      if (res.success && res.data) {
        setUsers((prev) =>
          prev.map((u) => (u.id === userId ? { ...u, role: res.data.role } : u))
        );
        toast.success(`Đã cập nhật vai trò thành ${res.data.role}!`);
      }
    } catch (err) {
      toast.error(err.message || 'Không thể cập nhật phân quyền')
    } finally {
      setUpdatingId(null);
    }
  };

  const filteredUsers = users.filter((u) => {
    const q = searchTerm.toLowerCase();
    return (
      (u.fullName && u.fullName.toLowerCase().includes(q)) ||
      (u.email && u.email.toLowerCase().includes(q)) ||
      (u.phone && u.phone.includes(q))
    );
  });

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <h1 className="text-xl sm:text-2xl font-bold text-stone-900 font-serif">
            Quản Lý Khách Hàng & Tài Khoản
          </h1>
          <p className="text-xs text-stone-500 mt-0.5">
            Xem danh sách thành viên, phân quyền và kiểm soát bảo mật tài khoản
          </p>
        </div>

        <div className="relative">
          <Search className="w-4 h-4 text-stone-400 absolute left-3 top-1/2 -translate-y-1/2" />
          <input
            type="text"
            placeholder="Tìm theo tên, email, SĐT..."
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
            className="pl-9 pr-4 py-2 bg-white border border-stone-200 rounded-xl text-xs w-64 shadow-sm"
          />
        </div>
      </div>

      {/* Users Table */}
      <div className="bg-white rounded-3xl border border-stone-200 shadow-sm overflow-hidden">
        {loading ? (
          <div className="py-20 flex justify-center">
            <div className="w-8 h-8 border-4 border-brand-500 border-t-transparent rounded-full animate-spin"></div>
          </div>
        ) : filteredUsers.length === 0 ? (
          <div className="p-12 text-center text-xs text-stone-400">
            Không tìm thấy tài khoản người dùng nào
          </div>
        ) : (
          <div
            tabIndex={0}
            role="region"
            aria-label="Bảng quản lý tài khoản và phân quyền"
            className="overflow-auto max-h-[70vh]"
          >
            <table className="w-full text-left text-xs border-collapse">
              <thead className="sticky top-0 z-10 bg-stone-50 text-stone-500 border-b border-stone-200 shadow-xs">
                <tr>
                  <th className="py-3 px-5 font-semibold">Khách Hàng</th>
                  <th className="py-3 px-4 font-semibold">Liên Hệ</th>
                  <th className="py-3 px-4 font-semibold">Vai Trò</th>
                  <th className="py-3 px-4 font-semibold">Trạng Thái</th>
                  <th className="py-3 px-5 font-semibold text-right">Thao Tác</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-stone-100 text-stone-700">
                {filteredUsers.map((u) => (
                  <tr key={u.id} className="hover:bg-stone-50/70 transition">
                    <td className="py-3.5 px-5">
                      <div className="flex items-center gap-3">
                        <div className="w-9 h-9 rounded-full bg-amber-100 text-amber-800 font-bold flex items-center justify-center text-xs">
                          {u.fullName ? u.fullName.charAt(0).toUpperCase() : 'U'}
                        </div>
                        <div>
                          <p className="font-bold text-stone-900">{u.fullName || 'Khách vãng lai'}</p>
                          <p className="text-[11px] text-stone-400 flex items-center gap-1">
                            <Mail className="w-3 h-3" /> {u.email}
                          </p>
                        </div>
                      </div>
                    </td>

                    <td className="py-3.5 px-4 space-y-1">
                      {u.phone ? (
                        <p className="text-[11px] text-stone-600 flex items-center gap-1 font-mono">
                          <Phone className="w-3 h-3 text-stone-400" /> {u.phone}
                        </p>
                      ) : (
                        <span className="text-[11px] text-stone-400 italic">Chưa cập nhật SĐT</span>
                      )}
                      {u.address && (
                        <p className="text-[10px] text-stone-500 flex items-center gap-1 truncate max-w-xs">
                          <MapPin className="w-3 h-3 text-stone-400" /> {u.address}
                        </p>
                      )}
                    </td>

                    <td className="py-3.5 px-4">
                      <select
                        value={u.role}
                        disabled={updatingId === u.id}
                        onChange={(e) => handleRoleChange(u.id, e.target.value)}
                        className="px-2.5 py-1 rounded-xl border border-stone-200 bg-stone-50 text-[11px] font-bold text-stone-800 focus:outline-none"
                      >
                        <option value="ROLE_CUSTOMER">Khách hàng (CUSTOMER)</option>
                        <option value="ROLE_STAFF">Nhân viên CSKH (STAFF)</option>
                        <option value="ROLE_WAREHOUSE">Thủ kho & Vận đơn (WAREHOUSE)</option>
                        <option value="ROLE_ACCOUNTANT">Kế toán (ACCOUNTANT)</option>
                        <option value="ROLE_ADMIN">Quản trị viên (ADMIN)</option>
                      </select>
                    </td>

                    <td className="py-3.5 px-4">
                      <span className={`px-2.5 py-0.5 rounded-full text-[10px] font-bold ${
                        u.status === 'ACTIVE'
                          ? 'bg-emerald-100 text-emerald-800'
                          : 'bg-rose-100 text-rose-800'
                      }`}>
                        {u.status === 'ACTIVE' ? 'Hoạt động' : 'Đang bị khóa'}
                      </span>
                    </td>

                    <td className="py-3.5 px-5 text-right">
                      {u.role !== 'ROLE_ADMIN' && (
                        <button
                          onClick={() => handleToggleStatus(u)}
                          disabled={updatingId === u.id}
                          className={`px-3 py-1.5 rounded-xl text-xs font-bold transition flex items-center gap-1.5 ml-auto ${
                            u.status === 'ACTIVE'
                              ? 'bg-rose-50 text-rose-700 hover:bg-rose-100 border border-rose-200'
                              : 'bg-emerald-50 text-emerald-700 hover:bg-emerald-100 border border-emerald-200'
                          }`}
                        >
                          {u.status === 'ACTIVE' ? (
                            <>
                              <Lock className="w-3 h-3" /> Khóa
                            </>
                          ) : (
                            <>
                              <Unlock className="w-3 h-3" /> Mở khóa
                            </>
                          )}
                        </button>
                      )}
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

export default UserManage;