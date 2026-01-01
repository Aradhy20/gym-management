const pool = require('../config/db');
const { success, error } = require('../utils/response');
const { ValidationError, NotFoundError } = require('../utils/errors');

class RbacController {
    /**
     * Get all roles
     * GET /api/rbac/roles
     */
    /**
     * Get all roles
     * GET /api/rbac/roles
     */
    /**
     * Get all roles
     * GET /api/rbac/roles
     */
    static async getRoles(req, res) {
        try {
            const { page = 1, limit = 10, search = '' } = req.query;
            const offset = (page - 1) * limit;

            let query = `SELECT id, name, display_name, description, status, created_at, updated_at FROM roles`;
            let countQuery = `SELECT COUNT(*) FROM roles`;
            let params = [];
            let countParams = [];

            if (search) {
                const searchPattern = `%${search}%`;
                query += ` WHERE name ILIKE $1 OR display_name ILIKE $1 OR description ILIKE $1`;
                countQuery += ` WHERE name ILIKE $1 OR display_name ILIKE $1 OR description ILIKE $1`;
                params.push(searchPattern);
                countParams.push(searchPattern);
            }

            query += ` ORDER BY id ASC LIMIT $${params.length + 1} OFFSET $${params.length + 2}`;
            params.push(limit, offset);

            const countResult = await pool.query(countQuery, countParams);
            const total = parseInt(countResult.rows[0].count);

            const result = await pool.query(query, params);

            return success(res, {
                data: result.rows,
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

            const result = await pool.query(`
                INSERT INTO roles (name, display_name, description)
                VALUES ($1, $2, $3)
                RETURNING *
            `, [name, displayName, description]);

            return success(res, result.rows[0], 'Role created successfully', 201);
        } catch (err) {
            if (err.code === '23505') return error(res, 'Role name already exists', 409);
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

            const result = await pool.query(`
                UPDATE roles 
                SET display_name = COALESCE($1, display_name),
                    description = COALESCE($2, description),
                    status = COALESCE($3, status),
                    updated_at = CURRENT_TIMESTAMP
                WHERE id = $4
                RETURNING *
            `, [displayName, description, status, id]);

            if (result.rows.length === 0) throw new NotFoundError('Role not found');

            return success(res, result.rows[0], 'Role updated successfully');
        } catch (err) {
            if (err instanceof NotFoundError) return error(res, err.message, err.statusCode);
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
            // Prevent deleting core roles like super_admin might be wise, but keeping it simple for now

            const result = await pool.query('DELETE FROM roles WHERE id = $1 RETURNING id', [id]);

            if (result.rows.length === 0) throw new NotFoundError('Role not found');

            return success(res, { id }, 'Role deleted successfully');
        } catch (err) {
            if (err instanceof NotFoundError) return error(res, err.message, err.statusCode);
            console.error('Delete role error:', err);
            return error(res, 'Failed to delete role');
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

            const result = await pool.query(`
                UPDATE permissions
                SET slug = COALESCE($1, slug),
                    resource = COALESCE($2, resource),
                    action = COALESCE($3, action),
                    description = COALESCE($4, description),
                    status = COALESCE($5, status),
                    updated_at = CURRENT_TIMESTAMP
                WHERE id = $6
                RETURNING *
            `, [slug, resource, action, description, status, id]);

            if (result.rows.length === 0) throw new NotFoundError('Permission not found');

            return success(res, result.rows[0], 'Permission updated successfully');
        } catch (err) {
            if (err instanceof NotFoundError) return error(res, err.message, err.statusCode);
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
            const offset = (page - 1) * limit;

            let query = `SELECT id, slug, resource, action, description, status FROM permissions`;
            let countQuery = `SELECT COUNT(*) FROM permissions`;
            let params = [];
            let countParams = [];

            if (search) {
                const searchPattern = `%${search}%`;
                query += ` WHERE slug ILIKE $1 OR resource ILIKE $1 OR action ILIKE $1 OR description ILIKE $1`;
                countQuery += ` WHERE slug ILIKE $1 OR resource ILIKE $1 OR action ILIKE $1 OR description ILIKE $1`;
                params.push(searchPattern);
                countParams.push(searchPattern);
            }

            query += ` ORDER BY id ASC LIMIT $${params.length + 1} OFFSET $${params.length + 2}`;
            params.push(limit, offset);

            const countResult = await pool.query(countQuery, countParams);
            const total = parseInt(countResult.rows[0].count);

            const result = await pool.query(query, params);

            return success(res, {
                data: result.rows,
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
        const client = await pool.connect();
        try {
            const { id } = req.params; // role_id
            const { permissionIds } = req.body; // array of IDs

            if (!Array.isArray(permissionIds)) throw new ValidationError('permissionIds must be an array');

            await client.query('BEGIN');

            // 1. Check role exists
            const roleCheck = await client.query('SELECT id FROM roles WHERE id = $1', [id]);
            if (roleCheck.rows.length === 0) throw new NotFoundError('Role not found');

            // 2. Clear existing permissions for this role
            await client.query('DELETE FROM role_permissions WHERE role_id = $1', [id]);

            // 3. Insert new permissions
            if (permissionIds.length > 0) {
                const values = permissionIds.map((pId) => `(${id}, ${parseInt(pId)})`).join(',');
                await client.query(`
                    INSERT INTO role_permissions (role_id, permission_id)
                    VALUES ${values}
                    ON CONFLICT DO NOTHING
                `);
            }

            await client.query('COMMIT');

            return success(res, { roleId: id, permissionIds }, 'Permissions assigned successfully');
        } catch (err) {
            await client.query('ROLLBACK');
            if (err instanceof ValidationError || err instanceof NotFoundError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Assign permissions error:', err);
            return error(res, 'Failed to assign permissions');
        } finally {
            client.release();
        }
    }

    /**
     * Get permissions for a specific role
     * GET /api/rbac/roles/:id/permissions
     */
    static async getRolePermissions(req, res) {
        try {
            const { id } = req.params;

            const result = await pool.query(`
                SELECT p.id, p.slug, p.resource, p.action
                FROM permissions p
                JOIN role_permissions rp ON p.id = rp.permission_id
                WHERE rp.role_id = $1
            `, [id]);

            return success(res, result.rows);
        } catch (err) {
            console.error('Get role permissions error:', err);
            return error(res, 'Failed to fetch role permissions');
        }
    }
}

module.exports = RbacController;
