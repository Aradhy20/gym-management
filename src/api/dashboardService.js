import apiClient from './apiClient';

const dashboardService = {
    getStats: async (timeRange = 'week') => {
        const response = await apiClient.get('/dashboard/stats', {
            params: { timeRange }
        });
        return response.data;
    },
    getAnalyticsDetail: async (type, branchId) => {
        const response = await apiClient.get('/dashboard/analytics', {
            params: { type, branchId }
        });
        return response.data;
    },
};

export default dashboardService;
