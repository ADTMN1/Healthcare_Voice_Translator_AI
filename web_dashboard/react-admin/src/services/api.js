import axios from 'axios';

// Create axios instance
const api = axios.create({
  baseURL: 'http://localhost:8000',
  timeout: 10000,
  headers: {
    'Content-Type': 'application/json',
  },
});

// Request interceptor
api.interceptors.request.use(
  (config) => {
    const token = localStorage.getItem('authToken');
    if (token) {
      config.headers.Authorization = `Bearer ${token}`;
    }
    return config;
  },
  (error) => {
    return Promise.reject(error);
  }
);

// Response interceptor
api.interceptors.response.use(
  (response) => response,
  (error) => {
    if (error.response?.status === 401) {
      // Token expired or invalid
      localStorage.removeItem('authToken');
      localStorage.removeItem('user');
      window.location.href = '/login';
    }
    return Promise.reject(error);
  }
);

// Auth services
export const authService = {
  login: async (credentials) => {
    const response = await api.post('/api/auth/login', credentials);
    return response.data;
  },
  
  getCurrentUser: async () => {
    const response = await api.get('/api/auth/me');
    return response.data;
  },
};

// Dashboard services
export const dashboardService = {
  getStats: async () => {
    const response = await api.get('/api/dashboard/stats');
    return response.data;
  },
  
  getWeeklyData: async () => {
    const response = await api.get('/api/dashboard/weekly');
    return response.data;
  },
};

// Translation services
export const translationService = {
  getTranslations: async (params) => {
    const response = await api.get('/api/translations', { params });
    return response.data;
  },
  
  updateTranslationStatus: async (id, status) => {
    const response = await api.patch(`/api/translations/${id}`, { status });
    return response.data;
  },
};

// User services
export const userService = {
  getUsers: async (params) => {
    const response = await api.get('/api/users', { params });
    return response.data;
  },
  
  createUser: async (userData) => {
    const response = await api.post('/api/users', userData);
    return response.data;
  },
  
  updateUser: async (id, userData) => {
    const response = await api.put(`/api/users/${id}`, userData);
    return response.data;
  },
  
  deleteUser: async (id) => {
    const response = await api.delete(`/api/users/${id}`);
    return response.data;
  },
};

// Settings services
export const settingsService = {
  getSettings: async () => {
    const response = await api.get('/api/settings');
    return response.data;
  },
  
  updateSettings: async (settings) => {
    const response = await api.put('/api/settings', settings);
    return response.data;
  },
};

export default api;
