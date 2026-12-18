import React, { createContext, useCallback, useContext, useMemo, useRef, useState } from 'react';
import { CheckCircle2, XCircle, AlertTriangle, Info, X } from 'lucide-react';

const ToastContext = createContext(null);

const VARIANTS = {
  success: { Icon: CheckCircle2, cls: 'border-emerald-200 bg-emerald-50 text-emerald-900', icon: 'text-emerald-600' },
  error: { Icon: XCircle, cls: 'border-red-200 bg-red-50 text-red-900', icon: 'text-red-600' },
  warning: { Icon: AlertTriangle, cls: 'border-amber-200 bg-amber-50 text-amber-900', icon: 'text-amber-600' },
  info: { Icon: Info, cls: 'border-stone-200 bg-white text-stone-900', icon: 'text-brand-600' },
};

export const ToastProvider = ({ children }) => {
  const [toasts, setToasts] = useState([]);
  const [dialog, setDialog] = useState(null);
  const counter = useRef(0);
  const timers = useRef(new Map());

  const dismiss = useCallback((id) => {
    clearTimeout(timers.current.get(id));
    timers.current.delete(id);
    setToasts((prev) => prev.filter((t) => t.id !== id));
  }, []);

  const push = useCallback((type, message, duration = 4000) => {
    const id = ++counter.current;
    setToasts((prev) => [...prev.slice(-4), { id, type, message }]);
    timers.current.set(id, setTimeout(() => dismiss(id), duration));
    return id;
  }, [dismiss]);

  const toast = useMemo(() => ({
    success: (msg, duration) => push('success', msg, duration),
    error: (msg, duration) => push('error', msg, duration),
    warning: (msg, duration) => push('warning', msg, duration),
    info: (msg, duration) => push('info', msg, duration),
  }), [push]);

  // Promise-based replacement for window.confirm
  const confirm = useCallback((message, options = {}) => new Promise((resolve) => {
    setDialog({
      message,
      title: options.title || 'Xác nhận',
      confirmText: options.confirmText || 'Xác nhận',
      cancelText: options.cancelText || 'Hủy',
      danger: !!options.danger,
      resolve: (value) => { setDialog(null); resolve(value); },
    });
  }), []);

  const value = useMemo(() => ({ toast, confirm }), [toast, confirm]);

  return (
    <ToastContext.Provider value={value}>
      {children}

      {/* Toast stack */}
      <div className="fixed bottom-4 right-4 z-[100] flex flex-col gap-2 w-[calc(100%-2rem)] max-w-sm pointer-events-none" role="region" aria-label="Thông báo">
        {toasts.map((t) => {
          const { Icon, cls, icon } = VARIANTS[t.type] || VARIANTS.info;
          return (
            <div key={t.id} role="status" className={`pointer-events-auto flex items-start gap-3 px-4 py-3 rounded-xl border shadow-lg backdrop-blur animate-in slide-in-from-right-4 fade-in ${cls}`}>
              <Icon className={`w-5 h-5 shrink-0 mt-0.5 ${icon}`} />
              <p className="flex-1 text-sm font-medium leading-snug whitespace-pre-line break-words">{t.message}</p>
              <button onClick={() => dismiss(t.id)} className="shrink-0 p-0.5 rounded hover:bg-black/5 transition" aria-label="Đóng thông báo">
                <X className="w-4 h-4" />
              </button>
            </div>
          );
        })}
      </div>

      {/* Confirm dialog */}
      {dialog && (
        <div className="fixed inset-0 z-[110] flex items-center justify-center p-4 bg-stone-950/50 backdrop-blur-sm" role="presentation" onClick={() => dialog.resolve(false)}>
          <div role="alertdialog" aria-modal="true" aria-labelledby="confirm-title" aria-describedby="confirm-message"
               className="w-full max-w-md bg-white rounded-2xl shadow-2xl border border-stone-200 p-6 space-y-4 animate-in zoom-in-95 fade-in"
               onClick={(e) => e.stopPropagation()}>
            <h2 id="confirm-title" className="text-lg font-bold font-serif text-stone-900">{dialog.title}</h2>
            <p id="confirm-message" className="text-sm text-stone-600 leading-relaxed whitespace-pre-line">{dialog.message}</p>
            <div className="flex justify-end gap-2 pt-2">
              <button onClick={() => dialog.resolve(false)} autoFocus
                      className="px-4 py-2 rounded-xl border border-stone-200 text-sm font-semibold text-stone-700 hover:bg-stone-50 transition min-h-[40px]">
                {dialog.cancelText}
              </button>
              <button onClick={() => dialog.resolve(true)}
                      className={`px-4 py-2 rounded-xl text-sm font-semibold text-white shadow-sm transition min-h-[40px] ${
                        dialog.danger ? 'bg-red-600 hover:bg-red-700' : 'bg-brand-600 hover:bg-brand-700'
                      }`}>
                {dialog.confirmText}
              </button>
            </div>
          </div>
        </div>
      )}
    </ToastContext.Provider>
  );
};

export const useToast = () => {
  const ctx = useContext(ToastContext);
  if (!ctx) throw new Error('useToast must be used within ToastProvider');
  return ctx;
};

export default useToast;
