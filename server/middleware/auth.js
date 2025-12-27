const JwtService = require('../services/JwtService');
const { UnauthorizedError } = require('../utils/errors');

/**
 * Authentication middleware - verifies JWT token
 */
const authMiddleware = (req, res, next) => {
    try {
        // Get token from header
        const authHeader = req.headers.authorization;

        if (!authHeader || !authHeader.startsWith('Bearer ')) {
            throw new UnauthorizedError('No token provided');
        }

        const token = authHeader.substring(7); // Remove 'Bearer ' prefix

        // Verify token
        const decoded = JwtService.verifyAccessToken(token);

        // Attach user info to request
        req.user = {
            id: decoded.id,
            email: decoded.email,
            role: decoded.role,
            home_branch_id: decoded.home_branch_id,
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

module.exports = authMiddleware;
