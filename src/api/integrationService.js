import apiClient from './apiClient';

const integrationService = {
    /**
     * Search for a user in the Main App
     * @param {string} code - Student ID or Employee ID
     * @param {string} type - 'student' or 'employee'
     * @returns {Promise<Object>} Response with data property
     */
    searchUser: async (code, type) => {
        try {
            const response = await apiClient.get('/integrations/search-user', {
                params: { code, type }
            });
            return response.data;
        } catch (error) {
            // Return structured error
            throw error.response?.data || { success: false, message: error.message };
        }
    }
};

export default integrationService;
