import axios from 'axios';

const api = axios.create({
  baseURL: '/api/v1',
  headers: {
    'Content-Type': 'application/json',
  },
});

// Request Interceptor: Tự động gán JWT Bearer Token
api.interceptors.request.use(
  (config) => {
    const token = localStorage.getItem('phuquy_token');
    if (token) {
      config.headers.Authorization = `Bearer ${token}`;
    }
    return config;
  },
  (error) => Promise.reject(error)
);

// Response Interceptor: Tự động làm mới Token bằng Refresh Token khi hết hạn 401
api.interceptors.response.use(
  (response) => response.data,
  async (error) => {
    const originalRequest = error.config;
    if (
      error.response &&
      error.response.status === 401 &&
      !originalRequest._retry &&
      !originalRequest.url?.includes('/auth/refresh-token')
    ) {
      const refreshToken = localStorage.getItem('phuquy_refresh_token');
      if (refreshToken) {
        originalRequest._retry = true;
        try {
          const res = await axios.post(`/api/v1/auth/refresh-token?refreshToken=${encodeURIComponent(refreshToken)}`);
          const newToken = res.data?.data?.token;
          const newRefresh = res.data?.data?.refreshToken;
          if (newToken) {
            localStorage.setItem('phuquy_token', newToken);
            if (newRefresh) localStorage.setItem('phuquy_refresh_token', newRefresh);
            originalRequest.headers.Authorization = `Bearer ${newToken}`;
            const retryResponse = await axios(originalRequest);
            return retryResponse.data;
          }
        } catch (refreshErr) {
          localStorage.removeItem('phuquy_token');
          localStorage.removeItem('phuquy_refresh_token');
          localStorage.removeItem('phuquy_user');
        }
      } else {
        localStorage.removeItem('phuquy_token');
        localStorage.removeItem('phuquy_user');
      }
    }
    const message = error.response?.data?.message || error.message || 'Đã xảy ra lỗi kết nối';
    return Promise.reject(new Error(message));
  }
);

export default api;
