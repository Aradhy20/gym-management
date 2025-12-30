const pool = require('../config/db');
const { ForbiddenError } = require('../utils/errors');

/**
 * RBAC middleware - checks if user has permission
 * @param {String} permission - Permission in format "resource.action" (e.g., "member.create")
 */
const can = (permission) => {
    return async (req, res, next) => {
        try {
            const { role, role_id } = req.user;

            // Super Admin bypass
            if (role === 'super_admin') {
                return next();
            }

            if (!role_id) {
                throw new ForbiddenError('User has no role assigned');
            }

            const [resource, action] = permission.split('.');

            // Check permission in database (Roles -> RolePermissions -> Permissions)
            const query = `
                SELECT 1 
                FROM role_permissions rp
                JOIN permissions p ON rp.permission_id = p.id
                WHERE rp.role_id = $1 
                AND p.resource = $2 
                AND p.action = $3
            `;

            const result = await pool.query(query, [role_id, resource, action]);

            if (result.rows.length === 0) {
                throw new ForbiddenError(`You don't have permission to ${action} ${resource}`);
            }

            next();
        } catch (error) {
            console.error('RBAC Error:', error);
            if (error instanceof ForbiddenError) {
                return res.status(403).json({
                    success: false,
                    message: error.message,
                });
            }

            return res.status(500).json({
                success: false,
                message: 'Permission check failed',
            });
        }
    };
};

/**
 * Check if user has specific role(s)
 * @param {Array|String} roles - Single role or array of allowed roles
 */
const roleIs = (roles) => {
    return (req, res, next) => {
        const allowedRoles = Array.isArray(roles) ? roles : [roles];

        if (!allowedRoles.includes(req.user.role)) {
            return res.status(403).json({
                success: false,
                message: 'Forbidden: Insufficient role',
            });
        }

        next();
    };
};

module.exports = {
    can,
    roleIs,
};
