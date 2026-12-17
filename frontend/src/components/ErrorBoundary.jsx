import React from 'react';

/** Chặn lỗi runtime (đặc biệt từ Three.js / ChatWidget) để không làm trắng toàn bộ trang. */
class ErrorBoundary extends React.Component {
  constructor(props) {
    super(props);
    this.state = { hasError: false, message: '' };
  }

  static getDerivedStateFromError(error) {
    return { hasError: true, message: error?.message || 'Lỗi không xác định' };
  }

  componentDidCatch(error, info) {
    console.error('[PhuQuy ErrorBoundary]', error, info?.componentStack);
  }

  render() {
    if (this.state.hasError) {
      return (
        <div className="min-h-screen flex items-center justify-center bg-stone-900 text-stone-100 p-6">
          <div className="max-w-md w-full bg-stone-800 border border-amber-500/30 rounded-3xl p-8 text-center">
            <div className="text-4xl mb-4">🛋️</div>
            <h1 className="text-lg font-bold text-amber-300 mb-2">Giao diện gặp sự cố</h1>
            <p className="text-xs text-stone-400 mb-6">
              Một thành phần (3D / chatbot) đang gặp lỗi. Vui lòng tải lại trang để tiếp tục mua sắm.
            </p>
            <p className="text-[11px] font-mono text-rose-300/70 mb-6 break-words">{this.state.message}</p>
            <button
              onClick={() => window.location.reload()}
              className="px-6 py-2.5 bg-amber-500 hover:bg-amber-400 text-stone-950 font-bold rounded-xl text-sm transition"
            >
              Tải lại trang
            </button>
          </div>
        </div>
      );
    }
    return this.props.children;
  }
}

export default ErrorBoundary;
