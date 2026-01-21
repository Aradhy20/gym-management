const prisma = require('../config/prismaClient');
const { success, error } = require('../utils/response');
const { ValidationError, NotFoundError } = require('../utils/errors');

class RbacController {
    /**
     * Get all roles
     * GET /api/rbac/roles
     */
    static async getRoles(req, res) {
        try {
            const { page = 1, limit = 10, search = '' } = req.query;
            const skip = (page - 1) * limit;

            const where = {};
            if (search) {
                where.OR = [
                    { name: { contains: search, mode: 'insensitive' } },
                    { display_name: { contains: search, mode: 'insensitive' } },
                    { description: { contains: search, mode: 'insensitive' } }
                ];
            }

            const [roles, total] = await Promise.all([
                prisma.roles.findMany({
                    where,
                    skip: parseInt(skip),
                    take: parseInt(limit),
                    orderBy: { id: 'asc' }
                }),
                prisma.roles.count({ where })
            ]);

            return success(res, {
                data: roles,
                pagination: {
                    page: parseInt(page),
                    limit: parseInt(limit),
                    total,
                    totalPages: Math.ceil(total / limit)
                }
            });
        } catch (err) {
            console.error('Get roles error:', err);
            return error(res, 'Failed to fetch roles');
        }
    }

    /**
     * Create a new role
     * POST /api/rbac/roles
     */
    static async createRole(req, res) {
        try {
            const { name, displayName, description } = req.body;
            if (!name) throw new ValidationError('Role name is required');

            const role = await prisma.roles.create({
                data: {
                    name,
                    display_name: displayName,
                    description
                }
            });

            return success(res, role, 'Role created successfully', 201);
        } catch (err) {
            if (err.code === 'P2002') return error(res, 'Role name already exists', 409);
            console.error('Create role error:', err);
            return error(res, 'Failed to create role');
        }
    }

    /**
     * Update role
     * PUT /api/rbac/roles/:id
     */
    static async updateRole(req, res) {
        try {
            const { id } = req.params;
            const { displayName, description, status } = req.body;

            const role = await prisma.roles.update({
                where: { id: parseInt(id) },
                data: {
                    display_name: displayName,
                    description,
                    status
                }
            });

            return success(res, role, 'Role updated successfully');
        } catch (err) {
            if (err.code === 'P2025') return error(res, 'Role not found', 404);
            console.error('Update role error:', err);
            return error(res, 'Failed to update role');
        }
    }

    /**
     * Delete role
     * DELETE /api/rbac/roles/:id
     */
    static async deleteRole(req, res) {
        try {
            const { id } = req.params;

            await prisma.roles.delete({
                where: { id: parseInt(id) }
            });

            return success(res, { id }, 'Role deleted successfully');
        } catch (err) {
            if (err.code === 'P2025') return error(res, 'Role not found', 404);
            console.error('Delete role error:', err);
            return error(res, 'Failed to delete role');
        }
    }

    /**
     * Create a new permission
     * POST /api/rbac/permissions
     */
    static async createPermission(req, res) {
        try {
            const { slug, resource, action, description } = req.body;
            if (!slug || !resource || !action) throw new ValidationError('Slug, resource, and action are required');

            const permission = await prisma.permissions.create({
                data: {
                    slug,
                    resource,
                    action,
                    description
                }
            });

            return success(res, permission, 'Permission created successfully', 201);
        } catch (err) {
            if (err.code === 'P2002') return error(res, 'Permission slug already exists', 409);
            console.error('Create permission error:', err);
            return error(res, 'Failed to create permission');
        }
    }

    /**
     * Update permission
     * PUT /api/rbac/permissions/:id
     */
    static async updatePermission(req, res) {
        try {
            const { id } = req.params;
            const { slug, resource, action, description, status } = req.body;

            const permission = await prisma.permissions.update({
                where: { id: parseInt(id) },
                data: {
                    slug,
                    resource,
                    action,
                    description,
                    status
                }
            });

            return success(res, permission, 'Permission updated successfully');
        } catch (err) {
            if (err.code === 'P2025') return error(res, 'Permission not found', 404);
            console.error('Update permission error:', err);
            return error(res, 'Failed to update permission');
        }
    }

    /**
     * Get all permissions
     * GET /api/rbac/permissions
     */
    static async getPermissions(req, res) {
        try {
            const { page = 1, limit = 10, search = '' } = req.query;
            const skip = (page - 1) * limit;

            const where = {};
            if (search) {
                where.OR = [
                    { slug: { contains: search, mode: 'insensitive' } },
                    { resource: { contains: search, mode: 'insensitive' } },
                    { action: { contains: search, mode: 'insensitive' } },
                    { description: { contains: search, mode: 'insensitive' } }
                ];
            }

            const [permissions, total] = await Promise.all([
                prisma.permissions.findMany({
                    where,
                    skip: parseInt(skip),
                    take: parseInt(limit),
                    orderBy: { id: 'asc' }
                }),
                prisma.permissions.count({ where })
            ]);

            return success(res, {
                data: permissions,
                pagination: {
                    page: parseInt(page),
                    limit: parseInt(limit),
                    total,
                    totalPages: Math.ceil(total / limit)
                }
            });
        } catch (err) {
            console.error('Get permissions error:', err);
            return error(res, 'Failed to fetch permissions');
        }
    }

    /**
     * Assign permissions to a role (Bulk replace)
     * POST /api/rbac/roles/:id/permissions
     */
    static async assignPermissions(req, res) {
        try {
            const { id } = req.params; // role_id
            const { permissionIds } = req.body; // array of IDs

            if (!Array.isArray(permissionIds)) throw new ValidationError('permissionIds must be an array');

            const roleId = parseInt(id);

            // Use transaction
            await prisma.$transaction(async (tx) => {
                // 1. Check role exists
                const role = await tx.roles.findUnique({ where: { id: roleId } });
                if (!role) throw new NotFoundError('Role not found');

                // 2. Clear existing permissions
                await tx.role_permissions.deleteMany({
                    where: { role_id: roleId }
                });

                // 3. Insert new permissions
                if (permissionIds.length > 0) {
                    const data = permissionIds.map(pId => ({
                        role_id: roleId,
                        permission_id: parseInt(pId)
                    }));
                    await tx.role_permissions.createMany({
                        data,
                        skipDuplicates: true
                    });
                }
            });

            return success(res, { roleId: id, permissionIds }, 'Permissions assigned successfully');
        } catch (err) {
            if (err instanceof ValidationError || err instanceof NotFoundError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Assign permissions error:', err);
            return error(res, 'Failed to assign permissions');
        }
    }

    /**
     * Get permissions for a specific role
     * GET /api/rbac/roles/:id/permissions
     */
    static async getRolePermissions(req, res) {
        try {
            const { id } = req.params;
            const roleId = parseInt(id);

            // Find permissions linked to this role
            const rolePermissions = await prisma.permissions.findMany({
                where: {
                    role_permissions: {
                        some: {
                            role_id: roleId
                        }
                    }
                },
                select: {
                    id: true,
                    slug: true,
                    resource: true,
                    action: true
                }
            });

            return success(res, rolePermissions);
        } catch (err) {
            console.error('Get role permissions error:', err);
            return error(res, 'Failed to fetch role permissions');
        }
    }
}

module.exports = RbacController;
