import React, { createContext, useContext, useState, useEffect, useRef } from 'react';
import api from '../api/client';
import { useAuth } from './AuthContext';

const CartContext = createContext(null);
const GUEST_KEY = 'phuquy_guest_cart';

const emptyCart = { items: [], totalItems: 0, totalPrice: 0 };

const readGuestCart = () => {
  try {
    const raw = localStorage.getItem(GUEST_KEY);
    const parsed = raw ? JSON.parse(raw) : [];
    return Array.isArray(parsed) ? parsed : [];
  } catch {
    return [];
  }
};

const writeGuestCart = (items) => localStorage.setItem(GUEST_KEY, JSON.stringify(items));

const loadGuestCart = async () => summarizeGuest(await hydrateGuestItems(readGuestCart()));

/** Bổ sung thông tin hiển thị (tên, ảnh, giá) cho item giỏ khách bằng API sản phẩm. */
const hydrateGuestItems = async (items) => {
  return Promise.all(items.map(async (i) => {
    if (i.productName && i.unitPrice) return i;
    try {
      const res = await api.get(`/products/${i.productId}`);
      const p = res?.data || {};
      return {
        ...i,
        id: i.productId,
        productName: p.name || `Sản phẩm #${i.productId}`,
        productSlug: p.slug,
        productThumbnail: p.thumbnail,
        unitPrice: p.discountPrice || p.price || 0,
        material: p.material,
        dimensions: p.dimensions,
        quantity: i.quantity,
        totalPrice: (p.discountPrice || p.price || 0) * i.quantity,
      };
    } catch {
      return {
        ...i,
        id: i.productId,
        productName: `Sản phẩm #${i.productId}`,
        unitPrice: 0,
        totalPrice: 0,
      };
    }
  }));
};

const summarizeGuest = (items) => {
  const hydratedItems = items.map((i) => ({
    ...i,
    id: i.id || i.productId,
    unitPrice: i.unitPrice || 0,
    totalPrice: (i.unitPrice || 0) * (i.quantity || 0),
  }));
  const totalItems = hydratedItems.reduce((sum, i) => sum + (i.quantity || 0), 0);
  const totalPrice = hydratedItems.reduce((sum, i) => sum + (i.totalPrice || 0), 0);
  return { items: hydratedItems, totalItems, totalPrice };
};

export const CartProvider = ({ children }) => {
  const { user } = useAuth();
  const [cart, setCart] = useState(emptyCart);
  const [loading, setLoading] = useState(false);
  const mergedForUser = useRef(null);

  const fetchCart = async () => {
    if (!user) {
      setCart(await loadGuestCart());
      return;
    }
    try {
      setLoading(true);
      const res = await api.get('/cart');
      if (res.success && res.data) setCart(res.data);
    } catch (err) {
      console.error('Error fetching cart:', err);
    } finally {
      setLoading(false);
    }
  };

  // Đăng nhập → gộp giỏ khách vào server, rồi tải giỏ thật
  useEffect(() => {
    const run = async () => {
      if (!user) {
        mergedForUser.current = null;
        setCart(await loadGuestCart());
        return;
      }
      if (mergedForUser.current === user.id || mergedForUser.current === user.email) {
        await fetchCart();
        return;
      }
      const guestItems = readGuestCart();
      try {
        if (guestItems.length) {
          const res = await api.post('/cart/merge', {
            items: guestItems.map((i) => ({
              productId: i.productId,
              variantId: i.variantId || null,
              quantity: i.quantity,
              optionValueIds: i.optionValueIds || null,
            })),
          });
          if (res.success && res.data) setCart(res.data);
          localStorage.removeItem(GUEST_KEY);
        } else {
          await fetchCart();
        }
      } catch (err) {
        console.error('Không gộp được giỏ khách:', err);
        await fetchCart();
      } finally {
        mergedForUser.current = user.id || user.email;
      }
    };
    run();
  }, [user]);

  const addToCart = async (productId, quantity = 1, variantId = null, optionValueIds = null) => {
    if (!user) {
      const items = readGuestCart();
      const keyMatch = (i) => i.productId === productId
        && (i.variantId || null) === (variantId || null)
        && JSON.stringify(i.optionValueIds || []) === JSON.stringify(optionValueIds || []);
      const existing = items.find(keyMatch);
      if (existing) existing.quantity += quantity;
      else items.push({ productId, variantId, quantity, optionValueIds });
      const hydrated = await hydrateGuestItems(items);
      writeGuestCart(hydrated);
      setCart(summarizeGuest(hydrated));
      return cart;
    }
    const payload = { productId, quantity };
    if (variantId) payload.variantId = variantId;
    if (optionValueIds && optionValueIds.length) payload.optionValueIds = optionValueIds;
    const res = await api.post('/cart/items', payload);
    if (res.success && res.data) {
      setCart(res.data);
      return res.data;
    }
    throw new Error(res.message || 'Thêm vào giỏ thất bại');
  };

  const updateQuantity = async (itemId, quantity) => {
    if (!user) {
      const items = readGuestCart();
      const item = items.find((i) => String(i.productId) === String(itemId));
      if (item) item.quantity = quantity;
      writeGuestCart(items);
      setCart(summarizeGuest(items));
      return cart;
    }
    const res = await api.put(`/cart/items/${itemId}`, { quantity });
    if (res.success && res.data) {
      setCart(res.data);
      return res.data;
    }
    throw new Error(res.message || 'Cập nhật số lượng thất bại');
  };

  const removeItem = async (itemId) => {
    if (!user) {
      const items = readGuestCart().filter((i) => String(i.productId) !== String(itemId));
      writeGuestCart(items);
      setCart(summarizeGuest(items));
      return cart;
    }
    const res = await api.delete(`/cart/items/${itemId}`);
    if (res.success && res.data) {
      setCart(res.data);
      return res.data;
    }
    throw new Error(res.message || 'Xóa sản phẩm thất bại');
  };

  const clearCart = async () => {
    if (!user) {
      localStorage.removeItem(GUEST_KEY);
      setCart(emptyCart);
      return;
    }
    await api.delete('/cart/clear');
    setCart(emptyCart);
  };

  return (
    <CartContext.Provider value={{ cart, loading, addToCart, updateQuantity, removeItem, clearCart, fetchCart }}>
      {children}
    </CartContext.Provider>
  );
};

export const useCart = () => {
  const context = useContext(CartContext);
  if (!context) {
    throw new Error('useCart must be used within a CartProvider');
  }
  return context;
};
