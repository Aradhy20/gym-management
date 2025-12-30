import apiClient from './apiClient';

const rbacService = {
    // Roles
    getRoles: async () => {
        const response = await apiClient.get('/rbac/roles');
        return response.data;
    },
    createRole: async (data) => {
        const response = await apiClient.post('/rbac/roles', data);
        return response.data;
    },
    updateRole: async (id, data) => {
        const response = await apiClient.put(`/rbac/roles/${id}`, data);
        return response.data;
    },
    deleteRole: async (id) => {
        const response = await apiClient.delete(`/rbac/roles/${id}`);
        return response.data;
    },

    // Permissions
    getPermissions: async () => {
        const response = await apiClient.get('/rbac/permissions');
        return response.data;
    },
    updatePermission: async (id, data) => {
        const response = await apiClient.put(`/rbac/permissions/${id}`, data);
        return response.data;
    },

    // Role Permissions
    getRolePermissions: async (roleId) => {
        const response = await apiClient.get(`/rbac/roles/${roleId}/permissions`);
        return response.data;
    },
    assignPermissions: async (roleId, permissionIds) => {
        const response = await apiClient.post(`/rbac/roles/${roleId}/permissions`, { permissionIds });
        return response.data;
    },
};

export default rbacService;
