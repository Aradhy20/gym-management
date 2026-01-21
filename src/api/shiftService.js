// src/api/shiftService.js
import apiClient from "./apiClient";

const shiftService = {
    getAll: async () => {
        try {
            const response = await apiClient.get("/shifts");
            return response.data;
        } catch (error) {
            throw error;
        }
    },
};

export default shiftService;
