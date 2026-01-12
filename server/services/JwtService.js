const jwt = require('jsonwebtoken');
require('dotenv').config();

class JwtService {
    /**
     * Generate access token
     * @param {Object} payload - User data to encode
     * @returns {String} JWT token
     */
    static generateAccessToken(payload) {
        return jwt.sign(payload, process.env.JWT_SECRET, {
            expiresIn: process.env.JWT_EXPIRES_IN || '24h',
        });
    }

    /**
     * Generate refresh token
     * @param {Object} payload - User data to encode
     * @returns {String} JWT refresh token
     */
    static generateRefreshToken(payload) {
        return jwt.sign(payload, process.env.JWT_REFRESH_SECRET, {
            expiresIn: process.env.JWT_REFRESH_EXPIRES_IN || '7d',
        });
    }

    /**
     * Verify access token
     * @param {String} token - JWT token to verify
     * @returns {Object} Decoded payload
     */
    static verifyAccessToken(token) {
        try {
            return jwt.verify(token, process.env.JWT_SECRET);
        } catch (error) {
            throw new Error('Invalid or expired token');
        }
    }

    /**
     * Verify refresh token
     * @param {String} token - JWT refresh token to verify
     * @returns {Object} Decoded payload
     */
    static verifyRefreshToken(token) {
        try {
            return jwt.verify(token, process.env.JWT_REFRESH_SECRET);
        } catch (error) {
            throw new Error('Invalid or expired refresh token');
        }
    }

    /**
     * Generate both access and refresh tokens
     * @param {Object} user - User object
     * @returns {Object} { accessToken, refreshToken }
     */
    static generateTokens(user) {
        const payload = {
            id: user.id,
            email: user.email,
            roles: user.roles || [],
            home_branch_id: user.home_branch_id,
        };

        return {
            accessToken: this.generateAccessToken(payload),
            refreshToken: this.generateRefreshToken(payload),
        };
    }
}

module.exports = JwtService;
