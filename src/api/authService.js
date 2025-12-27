import apiClient from './apiClient';

/**
 * Authentication API Service
 */
const authService = {
    /**
     * Login user
     * @param {string} email 
     * @param {string} password 
     * @returns {Promise}
     */
    login: async (email, password) => {
        const response = await apiClient.post('/auth/login', { email, password });

        // Store tokens and user data
        const { accessToken, refreshToken, user } = response.data.data;
        localStorage.setItem('accessToken', accessToken);
        localStorage.setItem('refreshToken', refreshToken);
        localStorage.setItem('user', JSON.stringify(user));

        return response.data;
    },

    /**
     * Logout user
     */
    logout: () => {
        localStorage.removeItem('accessToken');
        localStorage.removeItem('refreshToken');
        localStorage.removeItem('user');
    },

    /**
     * Get current user profile
     * @returns {Promise}
     */
    getProfile: async () => {
        const response = await apiClient.get('/auth/me');
        return response.data;
    },

    /**
     * Register new staff member (admin only)
     * @param {Object} userData 
     * @returns {Promise}
     */
    register: async (userData) => {
        const response = await apiClient.post('/auth/register', userData);
        return response.data;
    },

    /**
     * Get stored user from localStorage
     * @returns {Object|null}
     */
    getCurrentUser: () => {
        const userStr = localStorage.getItem('user');
        return userStr ? JSON.parse(userStr) : null;
    },

    /**
     * Check if user is authenticated
     * @returns {boolean}
     */
    isAuthenticated: () => {
        return !!localStorage.getItem('accessToken');
    },
};

export default authService;
