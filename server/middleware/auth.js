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
                user_roles: {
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
                },
                gym_branches: true
            }
        });

        if (!user) {
            throw new UnauthorizedError('User not found or inactive');
        }

        // Extract permissions from all roles
        let permissions = [];
        if (user.user_roles) {
            permissions = user.user_roles
                .flatMap(ur => ur.roles?.role_permissions || [])
                .map(rp => rp.permissions?.slug)
                .filter(Boolean);
        }

        // Extract roles array
        const roles = (user.user_roles || []).map(ur => ur.roles?.name).filter(Boolean);

        // Attach user info to request
        req.user = {
            id: user.id,
            email: user.email,
            roles: roles, // New array
            role: roles[0], // Backward compatibility (optional, better to use roles)
            role_id: null, // Removed
            home_branch_id: user.home_branch_id,
            permissions: [...new Set(permissions)],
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
        // Check if user has ANY of the required roles
        // allowedRoles e.g. ['super_admin', 'branch_manager']
        // user.roles e.g. ['trainer', 'member']
        const hasRole = req.user && req.user.roles && roles.some(role => req.user.roles.includes(role));

        if (!hasRole) {
            return res.status(403).json({
                success: false,
                message: 'Not authorized to access this route',
            });
        }
        next();
    };
};

module.exports = { protect: authMiddleware, authorize };
