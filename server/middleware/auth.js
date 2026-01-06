const JwtService = require('../services/JwtService');
const { UnauthorizedError } = require('../utils/errors');

/**
 * Authentication middleware - verifies JWT token
 */
const authMiddleware = async (req, res, next) => {
    try {
        // Get token from header
        const authHeader = req.headers.authorization;

        if (!authHeader || !authHeader.startsWith('Bearer ')) {
            throw new UnauthorizedError('No token provided');
        }

        const token = authHeader.substring(7); // Remove 'Bearer ' prefix

        // Verify token
        const decoded = JwtService.verifyAccessToken(token);

        // Fetch fresh user data from DB with Role and Permissions
        const userQuery = `
            SELECT u.id, u.email, u.first_name, u.home_branch_id, u.role_id, r.name as role_name,
                   array_agg(p.slug) as permissions
            FROM users u
            LEFT JOIN roles r ON u.role_id = r.id
            LEFT JOIN role_permissions rp ON r.id = rp.role_id
            LEFT JOIN permissions p ON rp.permission_id = p.id
            WHERE u.id = $1 AND u.is_active = true
            GROUP BY u.id, r.name
        `;

        const { rows } = await require('../config/db').query(userQuery, [decoded.id]);

        if (rows.length === 0) {
            throw new UnauthorizedError('User not found or inactive');
        }

        const user = rows[0];

        // Attach user info to request
        req.user = {
            id: user.id,
            email: user.email,
            role: user.role_name || decoded.role,
            role_id: user.role_id,
            home_branch_id: user.home_branch_id,
            permissions: user.permissions || [], // Array of permission slugs
        };

        next();
    } catch (error) {
        if (error instanceof UnauthorizedError) {
            return res.status(401).json({
                success: false,
                message: error.message,
            });
        }

        return res.status(401).json({
            success: false,
            message: 'Invalid or expired token',
        });
    }
};

/**
 * Authorize middleware - checks user role
 * @param  {...string} roles - Allowed roles
 */
const authorize = (...roles) => {
    return (req, res, next) => {
        if (!req.user || !roles.includes(req.user.role)) {
            return res.status(403).json({
                success: false,
                message: 'Not authorized to access this route',
            });
        }
        next();
    };
};

module.exports = { protect: authMiddleware, authorize };
