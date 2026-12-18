import React from 'react';
import { BrowserRouter, Routes, Route, Outlet } from 'react-router-dom';
import { AuthProvider } from './context/AuthContext';
import { CartProvider } from './context/CartContext';
import { WishlistProvider } from './context/WishlistContext';
import { CompareProvider } from './context/CompareContext';
import { ToastProvider } from './context/ToastContext';
import Navbar from './components/Navbar';
import Footer from './components/Footer';
import ChatWidget from './components/ChatWidget';
import CompareDrawer from './components/CompareDrawer';
import ProtectedRoute from './components/ProtectedRoute';
import AdminLayout from './components/AdminLayout';

// Pages
import Home from './pages/Home';
import Products from './pages/Products';
import ProductDetail from './pages/ProductDetail';
import Cart from './pages/Cart';
import Checkout from './pages/Checkout';
import OrderHistory from './pages/OrderHistory';
import Login from './pages/Login';
import Register from './pages/Register';
import WishlistPage from './pages/WishlistPage';
import ComparePage from './pages/ComparePage';
import RoomConceptPage from './pages/RoomConceptPage';
import VNPayCallback from './pages/VNPayCallback';
import ProfilePage from './pages/ProfilePage';
import PoliciesPage from './pages/PoliciesPage';

// Admin Pages
import Dashboard from './pages/admin/Dashboard';
import ProductManage from './pages/admin/ProductManage';
import CategoryManage from './pages/admin/CategoryManage';
import OrderManage from './pages/admin/OrderManage';
import UserManage from './pages/admin/UserManage';
import VoucherManage from './pages/admin/VoucherManage';
import ReviewManage from './pages/admin/ReviewManage';
import AppointmentManage from './pages/admin/AppointmentManage';
import AuditLogManage from './pages/admin/AuditLogManage';
import ReturnManage from './pages/admin/ReturnManage';
import AiKnowledgeManage from './pages/admin/AiKnowledgeManage';
import CmsManage from './pages/admin/CmsManage';

// Customer layout wrapper
const CustomerLayout = () => (
  <div className="flex flex-col min-h-screen">
    <Navbar />
    <main className="flex-1">
      <Outlet />
    </main>
    <Footer />
    <ChatWidget />
    <CompareDrawer />
  </div>
);

function App() {
  return (
    <ToastProvider>
    <AuthProvider>
      <CartProvider>
        <WishlistProvider>
          <CompareProvider>
            <BrowserRouter>
              <Routes>
                {/* Customer Facing Routes */}
                <Route element={<CustomerLayout />}>
                  <Route path="/" element={<Home />} />
                  <Route path="/products" element={<Products />} />
                  <Route path="/products/:slug" element={<ProductDetail />} />
                  <Route path="/cart" element={<Cart />} />
                  <Route path="/checkout" element={<Checkout />} />
                  <Route path="/payment/vnpay/callback" element={<VNPayCallback />} />
                  <Route path="/orders" element={<OrderHistory />} />
                  <Route path="/profile" element={<ProfilePage />} />
                  <Route path="/yeu-thich" element={<WishlistPage />} />
                  <Route path="/so-sanh" element={<ComparePage />} />
                  <Route path="/phong-3d" element={<RoomConceptPage />} />
                  <Route path="/ai-room-3d" element={<RoomConceptPage />} />
                  <Route path="/room-concept" element={<RoomConceptPage />} />
                  <Route path="/chinh-sach" element={<PoliciesPage />} />
                  <Route path="/login" element={<Login />} />
                  <Route path="/register" element={<Register />} />
                </Route>

                {/* Admin Routes */}
                <Route element={<ProtectedRoute requireAdmin={true} />}>
                  <Route path="/admin" element={<AdminLayout />}>
                    <Route index element={<Dashboard />} />
                    <Route path="products" element={<ProductManage />} />
                    <Route path="categories" element={<CategoryManage />} />
                    <Route path="orders" element={<OrderManage />} />
                    <Route path="users" element={<UserManage />} />
                    <Route path="vouchers" element={<VoucherManage />} />
                    <Route path="reviews" element={<ReviewManage />} />
                    <Route path="returns" element={<ReturnManage />} />
                    <Route path="ai-knowledge" element={<AiKnowledgeManage />} />
                    <Route path="cms" element={<CmsManage />} />
                    <Route path="appointments" element={<AppointmentManage />} />
                    <Route path="audit-logs" element={<AuditLogManage />} />
                  </Route>
                </Route>

                {/* Fallback */}
                <Route path="*" element={<Home />} />
              </Routes>
            </BrowserRouter>
          </CompareProvider>
        </WishlistProvider>
      </CartProvider>
    </AuthProvider>
    </ToastProvider>
  );
}

export default App;
