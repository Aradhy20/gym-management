const JwtService = require('../services/JwtService');
const { UnauthorizedError } = require('../utils/errors');
const prisma = require('../config/prismaClient');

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

        // Fetch fresh user data with Role and Permissions
        const user = await prisma.users.findFirst({
            where: {
                id: parseInt(decoded.id),
                is_active: true
            },
            include: {
                roles: {
                    include: {
                        role_permissions: {
                            include: {
                                permissions: true
                            }
                        }
                    }
                }
            }
        });

        if (!user) {
            throw new UnauthorizedError('User not found or inactive');
        }

        // Extract permissions
        let permissions = [];
        if (user.roles && user.roles.role_permissions) {
            permissions = user.roles.role_permissions.map(rp => rp.permissions.slug);
        }

        // Attach user info to request
        req.user = {
            id: user.id,
            email: user.email,
            role: user.roles?.name || decoded.role,
            role_id: user.role_id,
            home_branch_id: user.home_branch_id,
            permissions: permissions,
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
