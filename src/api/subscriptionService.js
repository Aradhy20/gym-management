import apiClient from './apiClient';

const subscriptionService = {
    getAll: async (params = {}) => {
        const response = await apiClient.get('/subscriptions', { params });
        return response.data;
    },

    getById: async (id) => {
        const response = await apiClient.get(`/subscriptions/${id}`);
        return response.data;
    },

    assign: async (data) => {
        const response = await apiClient.post('/subscriptions', data);
        return response.data;
    },

    renew: async (id, data) => {
        const response = await apiClient.post(`/subscriptions/${id}/renew`, data);
        return response.data;
    },

    freeze: async (id, reason) => {
        const response = await apiClient.post(`/subscriptions/${id}/freeze`, { reason });
        return response.data;
    },

    unfreeze: async (id) => {
        const response = await apiClient.post(`/subscriptions/${id}/unfreeze`);
        return response.data;
    },

    cancel: async (id, reason) => {
        const response = await apiClient.delete(`/subscriptions/${id}`, {
            data: { reason },
        });
        return response.data;
    },

    requestCancellation: async (id, data) => {
        const response = await apiClient.post(`/subscriptions/${id}/cancel-request`, data);
        return response.data;
    },

    getCancellationRequests: async (params = {}) => {
        const response = await apiClient.get('/subscriptions/cancel-requests', { params });
        return response.data;
    },

    approveCancellation: async (requestId, data) => {
        const response = await apiClient.post(`/subscriptions/cancel-requests/${requestId}/approve`, data);
        return response.data;
    },

    rejectCancellation: async (requestId) => {
        const response = await apiClient.post(`/subscriptions/cancel-requests/${requestId}/reject`);
        return response.data;
    },

    getMemberSubscription: async (memberId) => {
        const response = await apiClient.get(`/subscriptions/member/${memberId}`);
        return response.data;
    },
};

export default subscriptionService;
