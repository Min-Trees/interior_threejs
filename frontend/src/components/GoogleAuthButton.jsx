import React, { useEffect, useRef, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';
import useToast from '../context/ToastContext';

const CLIENT_ID = import.meta.env.VITE_GOOGLE_CLIENT_ID || '';
const GIS_SCRIPT = 'https://accounts.google.com/gsi/client';

let gisLoadPromise = null;
function loadGis() {
  if (window.google?.accounts?.id) return Promise.resolve(window.google.accounts.id);
  if (!gisLoadPromise) {
    gisLoadPromise = new Promise((resolve, reject) => {
      const script = document.createElement('script');
      script.src = GIS_SCRIPT;
      script.async = true;
      script.defer = true;
      script.onload = () => window.google?.accounts?.id
        ? resolve(window.google.accounts.id)
        : reject(new Error('Google Identity Service unavailable'));
      script.onerror = () => reject(new Error('Không tải được Google Identity Service'));
      document.head.appendChild(script);
    });
  }
  return gisLoadPromise;
}

const GoogleAuthButton = ({ mode = 'login', onError }) => {
  const { loginWithGoogle } = useAuth();
  const { toast } = useToast();
  const navigate = useNavigate();
  const buttonRef = useRef(null);
  const [ready, setReady] = useState(false);
  const [error, setError] = useState('');
  const [working, setWorking] = useState(false);

  useEffect(() => {
    if (!CLIENT_ID || !buttonRef.current) return;
    let cancelled = false;
    const container = buttonRef.current;
    loadGis().then((gsi) => {
      if (cancelled) return;
      gsi.initialize({
        client_id: CLIENT_ID,
        callback: async (response) => {
          if (!response?.credential) return;
          setWorking(true);
          try {
            const user = await loginWithGoogle(response.credential);
            toast.success(`Chào mừng ${user.fullName}! Đăng nhập Google thành công.`);
            navigate(user.role === 'ROLE_ADMIN' ? '/admin' : '/');
          } catch (err) {
            const message = err.message || 'Không thể đăng nhập bằng Google';
            if (onError) onError(message);
            else toast.error(message);
          } finally {
            setWorking(false);
          }
        },
      });
      container.replaceChildren();
      gsi.renderButton(container, {
        theme: 'outline',
        size: 'large',
        width: Math.min(container.offsetWidth || 320, 400),
        text: mode === 'register' ? 'signup_with' : 'signin_with',
        shape: 'rectangular',
        logo_alignment: 'left',
        locale: 'vi',
      });
      setReady(true);
    }).catch(() => {
      if (!cancelled) {
        const message = 'Không thể tải nút đăng nhập Google. Vui lòng thử lại sau.';
        setError(message);
        if (onError) onError(message);
      }
    });
    return () => { cancelled = true; };
  }, [mode, loginWithGoogle, navigate, toast, onError]);

  if (!CLIENT_ID) return null;

  return (
    <div className="space-y-2">
      <div className="relative flex items-center gap-3 py-1">
        <span className="h-px flex-1 bg-stone-200" />
        <span className="text-[11px] font-semibold text-stone-400 uppercase tracking-wider">hoặc</span>
        <span className="h-px flex-1 bg-stone-200" />
      </div>
      <div className="flex justify-center min-h-[44px] items-center relative">
        {!ready && !error && (
          <div className="absolute inset-0 w-full h-11 rounded-lg bg-stone-100 animate-pulse" />
        )}
        {error && <span className="text-[11px] text-stone-500">{error}</span>}
        {/* React không quản lý children của node này: chỉ Google GIS được phép ghi vào */}
        <div
          ref={buttonRef}
          className={`w-full flex justify-center ${working ? 'opacity-60 pointer-events-none' : ''}`}
          dangerouslySetInnerHTML={{ __html: '' }}
        />
      </div>
    </div>
  );
};

export default GoogleAuthButton;
