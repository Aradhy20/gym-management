import apiClient from './apiClient';

/**
 * Branch API Service
 */
const branchService = {
    /**
     * Get all branches
     * @param {Object} params - { page, limit, search }
     * @returns {Promise}
     */
    getAll: async (params = {}) => {
        const response = await apiClient.get('/branches', { params });
        return response.data;
    },

    /**
     * Get branch by ID
     * @param {number} id 
     * @returns {Promise}
     */
    getById: async (id) => {
        const response = await apiClient.get(`/branches/${id}`);
        return response.data;
    },

    /**
     * Create new branch
     * @param {Object} branchData 
     * @returns {Promise}
     */
    create: async (branchData) => {
        const response = await apiClient.post('/branches', branchData);
        return response.data;
    },

    /**
     * Update branch
     * @param {number} id 
     * @param {Object} branchData 
     * @returns {Promise}
     */
    update: async (id, branchData) => {
        const response = await apiClient.put(`/branches/${id}`, branchData);
        return response.data;
    },

    /**
     * Delete branch
     * @param {number} id 
     * @returns {Promise}
     */
    delete: async (id) => {
        const response = await apiClient.delete(`/branches/${id}`);
        return response.data;
    },
};

export default branchService;
