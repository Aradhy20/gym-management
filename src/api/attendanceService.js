import apiClient from "./apiClient";
import { toast } from "react-toastify";

const attendanceService = {
    // Get logs
    getLogs: async (params) => {
        try {
            const response = await apiClient.get('/attendance/logs', {
                params,
            });
            return response.data;
        } catch (error) {
            throw error.response?.data?.message || "Failed to fetch logs";
        }
    },

    // Get analytics
    getAnalytics: async (params) => {
        try {
            const response = await apiClient.get('/attendance/analytics', {
                params,
            });
            return response.data;
        } catch (error) {
            throw error.response?.data?.message || "Failed to fetch analytics";
        }
    },

    // Trigger Sync
    sync: async () => {
        try {
            const response = await apiClient.post('/attendance/sync', {});
            return response.data;
        } catch (error) {
            throw error.response?.data?.message || "Sync failed";
        }
    },

    // Get member attendance
    getMemberAttendance: async (memberId, params) => {
        try {
            const response = await apiClient.get(`/attendance/member/${memberId}`, {
                params,
            });
            return response.data;
        } catch (error) {
            throw error.response?.data?.message || "Failed to fetch member attendance";
        }
    },
};

export default attendanceService;
