import React, { useEffect, useRef, useState } from 'react';
import { Link, Outlet, useLocation, useNavigate } from 'react-router-dom';
import {
  LayoutDashboard, Package, FolderTree, ShoppingCart, Calendar, Users,
  Tag, MessageSquare, History, RotateCcw, Bot, LayoutTemplate,
  ArrowLeft, LogOut, Armchair, Menu, X
} from 'lucide-react';
import { useAuth } from '../context/AuthContext';

const ROLE_LABELS = {
  ROLE_ADMIN: 'Quản trị viên',
  ROLE_STAFF: 'Nhân viên CSKH',
  ROLE_WAREHOUSE: 'Thủ kho vận',
  ROLE_ACCOUNTANT: 'Kế toán',
};

const NAV_ITEMS = [
  { label: 'Tổng Quan (Dashboard)', path: '/admin', icon: LayoutDashboard, roles: ['ROLE_ADMIN', 'ROLE_STAFF', 'ROLE_WAREHOUSE', 'ROLE_ACCOUNTANT'] },
  { label: 'Quản Lý Sản Phẩm', path: '/admin/products', icon: Package, roles: ['ROLE_ADMIN'] },
  { label: 'Quản Lý Danh Mục', path: '/admin/categories', icon: FolderTree, roles: ['ROLE_ADMIN'] },
  { label: 'Quản Lý Đơn Hàng', path: '/admin/orders', icon: ShoppingCart, roles: ['ROLE_ADMIN', 'ROLE_STAFF', 'ROLE_WAREHOUSE', 'ROLE_ACCOUNTANT'] },
  { label: 'Đổi Trả & Bảo Hành', path: '/admin/returns', icon: RotateCcw, roles: ['ROLE_ADMIN', 'ROLE_STAFF', 'ROLE_WAREHOUSE'] },
  { label: 'Quản Lý Khách Hàng', path: '/admin/users', icon: Users, roles: ['ROLE_ADMIN'] },
  { label: 'Quản Lý Voucher', path: '/admin/vouchers', icon: Tag, roles: ['ROLE_ADMIN'] },
  { label: 'Kiểm Duyệt Đánh Giá', path: '/admin/reviews', icon: MessageSquare, roles: ['ROLE_ADMIN'] },
  { label: 'Tri Thức AI & Vector', path: '/admin/ai-knowledge', icon: Bot, roles: ['ROLE_ADMIN'] },
  { label: 'Banner & CMS Trang Chủ', path: '/admin/cms', icon: LayoutTemplate, roles: ['ROLE_ADMIN', 'ROLE_STAFF'] },
  { label: 'Lịch Hẹn Showroom', path: '/admin/appointments', icon: Calendar, roles: ['ROLE_ADMIN'] },
  { label: 'Nhật Ký Hoạt Động', path: '/admin/audit-logs', icon: History, roles: ['ROLE_ADMIN'] },
];

const AdminLayout = () => {
  const location = useLocation();
  const navigate = useNavigate();
  const { user, logout } = useAuth();
  const [drawerOpen, setDrawerOpen] = useState(false);
  const drawerDialogRef = useRef(null);

  const visibleNavItems = NAV_ITEMS.filter((item) => !user?.role || item.roles.includes(user.role));

  useEffect(() => {
    setDrawerOpen(false);
  }, [location.pathname]);

  useEffect(() => {
    const dialog = drawerDialogRef.current;
    if (!dialog) return;
    if (drawerOpen) {
      if (!dialog.open) dialog.showModal();
    } else if (dialog.open) {
      dialog.close();
    }
  }, [drawerOpen]);

  const SidebarBody = ({ onNavigate }) => (
    <div className="flex flex-col justify-between h-full">
      <div className="overflow-y-auto pr-1">
        {/* Brand */}
        <div className="flex items-center justify-between gap-3 mb-6 pb-4 border-b border-stone-800">
          <div className="flex items-center gap-3">
            <div className="w-10 h-10 rounded-xl bg-brand-500 text-white flex items-center justify-center flex-shrink-0">
              <Armchair className="w-6 h-6" />
            </div>
            <div>
              <span className="font-bold text-white tracking-wider block font-serif">PHÚ QUÝ</span>
              <span className="text-[10px] text-amber-400 uppercase font-semibold">
                {ROLE_LABELS[user?.role] || 'Admin Portal'}
              </span>
            </div>
          </div>
          {onNavigate && (
            <button
              type="button"
              onClick={onNavigate}
              aria-label="Đóng thanh điều hướng"
              className="lg:hidden p-1.5 rounded-lg text-stone-400 hover:text-white hover:bg-stone-800"
            >
              <X className="w-5 h-5" />
            </button>
          )}
        </div>

        {/* Navigation */}
        <nav aria-label="Menu quản trị" className="space-y-1">
          {visibleNavItems.map((item) => {
            const Icon = item.icon;
            const isActive = location.pathname === item.path;
            return (
              <Link
                key={item.path}
                to={item.path}
                onClick={onNavigate}
                aria-current={isActive ? 'page' : undefined}
                className={`flex items-center gap-3 px-3.5 py-2.5 rounded-xl text-xs font-semibold transition ${
                  isActive
                    ? 'bg-brand-600 text-white shadow-md border-l-2 border-amber-300'
                    : 'hover:bg-stone-800 hover:text-white text-stone-400'
                }`}
              >
                <Icon className="w-4 h-4 flex-shrink-0" />
                <span className="truncate">{item.label}</span>
              </Link>
            );
          })}
        </nav>
      </div>

      {/* Bottom user card & actions */}
      <div className="pt-4 mt-4 border-t border-stone-800 space-y-2">
        {user && (
          <div className="px-3 py-2 rounded-xl bg-stone-800/70 border border-stone-700/60">
            <p className="text-xs font-bold text-white truncate">{user.fullName}</p>
            <p className="text-[10px] text-stone-400 truncate">{user.email}</p>
          </div>
        )}
        <Link
          to="/"
          onClick={onNavigate}
          className="flex items-center gap-2.5 px-3 py-2 text-xs text-stone-400 hover:text-white rounded-lg hover:bg-stone-800 transition"
        >
          <ArrowLeft className="w-4 h-4" /> Về trang cửa hàng
        </Link>
        <button
          type="button"
          onClick={() => {
            logout();
            navigate('/login');
          }}
          className="w-full flex items-center gap-2.5 px-3 py-2 text-xs text-red-400 hover:text-red-300 rounded-lg hover:bg-stone-800 transition"
        >
          <LogOut className="w-4 h-4" /> Đăng xuất
        </button>
      </div>
    </div>
  );

  return (
    <div className="min-h-screen bg-stone-100 flex flex-col lg:flex-row">
      {/* Mobile / Tablet Sticky Header */}
      <header className="lg:hidden sticky top-0 z-30 bg-stone-900 text-white px-4 py-3 flex items-center justify-between border-b border-stone-800 shadow">
        <div className="flex items-center gap-2.5">
          <div className="w-8 h-8 rounded-lg bg-brand-500 flex items-center justify-center">
            <Armchair className="w-4 h-4" />
          </div>
          <div>
            <span className="font-bold text-sm font-serif tracking-wide">PHÚ QUÝ ADMIN</span>
            <span className="block text-[10px] text-amber-400">{ROLE_LABELS[user?.role] || 'Quản trị'}</span>
          </div>
        </div>
        <button
          type="button"
          onClick={() => setDrawerOpen(true)}
          aria-expanded={drawerOpen}
          aria-controls="admin-mobile-drawer"
          aria-label="Mở menu quản trị"
          className="p-2 rounded-xl bg-stone-800 text-stone-200 hover:text-white"
        >
          <Menu className="w-5 h-5" />
        </button>
      </header>

      {/* Desktop Fixed Sidebar */}
      <aside className="hidden lg:flex w-64 bg-stone-900 text-stone-300 flex-col justify-between p-5 fixed h-full z-30">
        <SidebarBody />
      </aside>

      {/* Mobile Native Modal Drawer (<dialog>) */}
      <dialog
        id="admin-mobile-drawer"
        ref={drawerDialogRef}
        aria-label="Menu điều hướng quản trị"
        onClose={() => setDrawerOpen(false)}
        onClick={(e) => {
          if (e.target === drawerDialogRef.current) setDrawerOpen(false);
        }}
        className="lg:hidden m-0 p-5 w-[min(18rem,82dvw)] h-[100dvh] max-h-none bg-stone-900 text-stone-300 border-r border-stone-800 shadow-2xl"
      >
        <SidebarBody onNavigate={() => setDrawerOpen(false)} />
      </dialog>

      {/* Main Content Area */}
      <main className="flex-1 lg:ml-64 p-4 sm:p-6 lg:p-8 min-h-screen overflow-y-auto">
        <div className="max-w-6xl mx-auto">
          <Outlet />
        </div>
      </main>
    </div>
  );
};

export default AdminLayout;
