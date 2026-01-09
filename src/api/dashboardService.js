import apiClient from './apiClient';

const dashboardService = {
    getStats: async (timeRange = 'week') => {
        const response = await apiClient.get('/dashboard/stats', {
            params: { timeRange }
        });
        return response.data;
    },
};

export default dashboardService;
