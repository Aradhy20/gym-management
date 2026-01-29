import apiClient from './apiClient';

/**
 * Member API Service
 */
const memberService = {
    /**
     * Create new member
     * @param {Object} memberData 
     * @returns {Promise}
     */
    create: async (memberData) => {
        const config = {};
        if (memberData instanceof FormData) {
            config.headers = { 'Content-Type': 'multipart/form-data' };
        }
        const response = await apiClient.post('/members', memberData, config);
        return response.data;
    },

    /**
     * Get all members with pagination and filters
     * @param {Object} params - { page, limit, search, memberType, branchId }
     * @returns {Promise}
     */
    getAll: async (params = {}) => {
        const response = await apiClient.get('/members', { params });
        return response.data;
    },

    /**
     * Get member by ID
     * @param {number} id 
     * @returns {Promise}
     */
    getById: async (id) => {
        const response = await apiClient.get(`/members/${id}`);
        return response.data;
    },

    /**
     * Update member
     * @param {number} id 
     * @param {Object} memberData 
     * @returns {Promise}
     */
    update: async (id, memberData) => {
        const response = await apiClient.put(`/members/${id}`, memberData);
        return response.data;
    },

    /**
     * Delete (deactivate) member
     * @param {number} id 
     * @returns {Promise}
     */
    delete: async (id) => {
        const response = await apiClient.delete(`/members/${id}`);
        return response.data;
    },

    /**
     * Upload profile picture for a member
     * @param {number} id
     * @param {FormData} formData
     * @returns {Promise}
     */
    uploadProfilePicture: async (id, formData) => {
        const response = await apiClient.post(
            `/members/${id}/upload-photo`,
            formData,
            {
                headers: {
                    "Content-Type": "multipart/form-data",
                },
            },
        );
        return response.data;
    },

    /**
     * Download bulk upload template
     * @returns {Promise}
     */
    downloadTemplate: async () => {
        const response = await apiClient.get("/members/bulk-template", {
            responseType: "blob", // Important for file download
        });
        return response.data;
    },

    /**
     * Bulk upload members from a file
     * @param {FormData} formData
     * @returns {Promise}
     */
    bulkUpload: async (formData) => {
        const response = await apiClient.post("/members/bulk-upload", formData, {
            headers: {
                "Content-Type": "multipart/form-data",
            },
            timeout: 60000, // Longer timeout for bulk operations
        });
        return response.data;
    },

    /**
     * Sync member data with the main application
     * @param {number} id
     * @returns {Promise}
     */
    syncWithMainApp: async (id) => {
        const response = await apiClient.post(`/members/${id}/sync`);
        return response.data;
    },
};

export default memberService;
