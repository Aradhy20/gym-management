const pool = require('../config/db');
const { ForbiddenError } = require('../utils/errors');

/**
 * RBAC middleware - checks if user has permission
 * @param {String} permission - Permission in format "resource.action" (e.g., "member.create")
 */
const can = (permission) => {
    return async (req, res, next) => {
        try {
            const { role } = req.user;

            // Super Admin bypass
            if (role === 'super_admin') {
                return next();
            }

            const [resource, action] = permission.split('.');

            // Check permission in database
            const result = await pool.query(
                `SELECT * FROM permissions 
         WHERE role = $1 AND resource = $2 AND action = $3`,
                [role, resource, action]
            );

            if (result.rows.length === 0) {
                throw new ForbiddenError(`You don't have permission to ${action} ${resource}`);
            }

            next();
        } catch (error) {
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
