import axios from "axios";
import { toast } from "react-toastify";

const API_URL = import.meta.env.VITE_API_URL || "http://localhost:5000/api";

const attendanceService = {
    // Get logs
    getLogs: async (params) => {
        try {
            const response = await axios.get(`${API_URL}/attendance/logs`, {
                params,
                withCredentials: true,
            });
            return response.data;
        } catch (error) {
            throw error.response?.data?.message || "Failed to fetch logs";
        }
    },

    // Trigger Sync
    sync: async () => {
        try {
            const response = await axios.post(
                `${API_URL}/attendance/sync`,
                {},
                { withCredentials: true }
            );
            return response.data;
        } catch (error) {
            throw error.response?.data?.message || "Sync failed";
        }
    },
};

export default attendanceService;
