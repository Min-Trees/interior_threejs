import React, { useState } from 'react';
import { User, Phone, MapPin, Lock, ShieldCheck, CheckCircle2 } from 'lucide-react';
import { useAuth } from '../context/AuthContext';
import api from '../api/client';
import AddressBook from '../components/AddressBook';
import useToast from '../context/ToastContext';

const ProfilePage = () => {
  const { toast, confirm: confirmDialog } = useToast();
  const { user, updateProfile } = useAuth();
  const [profileForm, setProfileForm] = useState({
    fullName: user?.fullName || '',
    phone: user?.phone || '',
    address: user?.address || '',
  });
  const [profileMsg, setProfileMsg] = useState('');
  const [savingProfile, setSavingProfile] = useState(false);

  const [pwdForm, setPwdForm] = useState({
    currentPassword: '',
    newPassword: '',
    confirmPassword: '',
  });
  const [pwdMsg, setPwdMsg] = useState({ type: '', text: '' });
  const [savingPwd, setSavingPwd] = useState(false);

  if (!user) {
    return (
      <div className="max-w-3xl mx-auto px-4 py-20 text-center text-sm text-stone-600">
        Vui lòng đăng nhập để quản lý hồ sơ cá nhân.
      </div>
    );
  }

  const handleProfileSubmit = async (e) => {
    e.preventDefault();
    setSavingProfile(true);
    setProfileMsg('');
    try {
      await updateProfile(profileForm);
      setProfileMsg('Đã cập nhật thông tin tài khoản thành công!');
    } catch (err) {
      toast.error(err.message || 'Cập nhật thất bại')
    } finally {
      setSavingProfile(false);
    }
  };

  const handlePasswordSubmit = async (e) => {
    e.preventDefault();
    setPwdMsg({ type: '', text: '' });
    if (pwdForm.newPassword !== pwdForm.confirmPassword) {
      setPwdMsg({ type: 'error', text: 'Mật khẩu xác nhận không khớp' });
      return;
    }
    setSavingPwd(true);
    try {
      const res = await api.post('/auth/change-password', {
        currentPassword: pwdForm.currentPassword,
        newPassword: pwdForm.newPassword,
      });
      if (res.success) {
        setPwdMsg({ type: 'success', text: 'Đổi mật khẩu thành công!' });
        setPwdForm({ currentPassword: '', newPassword: '', confirmPassword: '' });
      }
    } catch (err) {
      setPwdMsg({ type: 'error', text: err.message || 'Đổi mật khẩu thất bại' });
    } finally {
      setSavingPwd(false);
    }
  };

  return (
    <div className="max-w-4xl mx-auto px-4 sm:px-6 lg:px-8 py-10 space-y-8">
      <div className="pb-5 border-b border-stone-200 flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-extrabold text-stone-900 font-serif">Hồ Sơ & Bảo Mật Tài Khoản</h1>
          <p className="text-xs text-stone-500 mt-1">Quản lý thông tin giao hàng mặc định và mật khẩu đăng nhập</p>
        </div>
        <span className="inline-flex items-center gap-1.5 px-3 py-1 bg-amber-50 border border-amber-200 rounded-full text-xs font-bold text-amber-800">
          <ShieldCheck className="w-4 h-4" />
          {user.role === 'ROLE_ADMIN' ? 'Quản trị viên' : 'Thành viên Phú Quý'}
        </span>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 gap-8">
        {/* Thông tin cá nhân */}
        <form onSubmit={handleProfileSubmit} className="bg-white p-6 rounded-3xl border border-stone-200 shadow-sm space-y-4">
          <h2 className="text-base font-bold text-stone-900 flex items-center gap-2 font-serif">
            <User className="w-4 h-4 text-brand-600" /> Thông Tin Cá Nhân
          </h2>

          {profileMsg && (
            <div className="p-3 rounded-xl bg-emerald-50 border border-emerald-200 text-xs text-emerald-700 font-semibold flex items-center gap-2">
              <CheckCircle2 className="w-4 h-4" /> {profileMsg}
            </div>
          )}

          <div className="space-y-3 text-xs">
            <div>
              <label className="font-semibold text-stone-700 block mb-1">Email đăng nhập</label>
              <input
                type="email"
                disabled
                value={user.email}
                className="w-full px-3 py-2 bg-stone-100 border border-stone-200 rounded-xl text-stone-500 cursor-not-allowed"
              />
            </div>

            <div>
              <label className="font-semibold text-stone-700 block mb-1">Họ và tên</label>
              <input
                type="text"
                required
                value={profileForm.fullName}
                onChange={(e) => setProfileForm({ ...profileForm, fullName: e.target.value })}
                className="w-full px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl"
              />
            </div>

            <div>
              <label className="font-semibold text-stone-700 block mb-1">Số điện thoại</label>
              <div className="relative">
                <input
                  type="text"
                  value={profileForm.phone}
                  onChange={(e) => setProfileForm({ ...profileForm, phone: e.target.value })}
                  className="w-full pl-9 pr-3 py-2 bg-stone-50 border border-stone-200 rounded-xl"
                />
                <Phone className="w-3.5 h-3.5 text-stone-400 absolute left-3 top-2.5" />
              </div>
            </div>

            <div>
              <label className="font-semibold text-stone-700 block mb-1">Địa chỉ giao hàng mặc định</label>
              <div className="relative">
                <input
                  type="text"
                  value={profileForm.address}
                  onChange={(e) => setProfileForm({ ...profileForm, address: e.target.value })}
                  className="w-full pl-9 pr-3 py-2 bg-stone-50 border border-stone-200 rounded-xl"
                />
                <MapPin className="w-3.5 h-3.5 text-stone-400 absolute left-3 top-2.5" />
              </div>
            </div>
          </div>

          <button
            type="submit"
            disabled={savingProfile}
            className="w-full py-2.5 bg-brand-600 hover:bg-brand-700 text-white font-bold text-xs rounded-xl transition shadow"
          >
            {savingProfile ? 'Đang lưu...' : 'Lưu Thông Tin'}
          </button>
        </form>

        {/* Đổi mật khẩu */}
        <form onSubmit={handlePasswordSubmit} className="bg-white p-6 rounded-3xl border border-stone-200 shadow-sm space-y-4">
          <h2 className="text-base font-bold text-stone-900 flex items-center gap-2 font-serif">
            <Lock className="w-4 h-4 text-brand-600" /> Đổi Mật Khẩu Bảo Mật
          </h2>

          {pwdMsg.text && (
            <div className={`p-3 rounded-xl text-xs font-semibold border ${
              pwdMsg.type === 'success'
                ? 'bg-emerald-50 border-emerald-200 text-emerald-700'
                : 'bg-rose-50 border-rose-200 text-rose-700'
            }`}>
              {pwdMsg.text}
            </div>
          )}

          <div className="space-y-3 text-xs">
            <div>
              <label className="font-semibold text-stone-700 block mb-1">Mật khẩu hiện tại *</label>
              <input
                type="password"
                required
                value={pwdForm.currentPassword}
                onChange={(e) => setPwdForm({ ...pwdForm, currentPassword: e.target.value })}
                className="w-full px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl"
              />
            </div>

            <div>
              <label className="font-semibold text-stone-700 block mb-1">Mật khẩu mới (tối thiểu 6 ký tự) *</label>
              <input
                type="password"
                required
                minLength={6}
                value={pwdForm.newPassword}
                onChange={(e) => setPwdForm({ ...pwdForm, newPassword: e.target.value })}
                className="w-full px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl"
              />
            </div>

            <div>
              <label className="font-semibold text-stone-700 block mb-1">Xác nhận mật khẩu mới *</label>
              <input
                type="password"
                required
                minLength={6}
                value={pwdForm.confirmPassword}
                onChange={(e) => setPwdForm({ ...pwdForm, confirmPassword: e.target.value })}
                className="w-full px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl"
              />
            </div>
          </div>

          <button
            type="submit"
            disabled={savingPwd}
            className="w-full py-2.5 bg-stone-900 hover:bg-stone-800 text-white font-bold text-xs rounded-xl transition shadow"
          >
            {savingPwd ? 'Đang cập nhật...' : 'Cập Nhật Mật Khẩu'}
          </button>
        </form>
      </div>

      <AddressBook />
    </div>
  );
};

export default ProfilePage;