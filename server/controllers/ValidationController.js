const pool = require('../config/db');
const { success, error } = require('../utils/response');

class ValidationController {
    /**
     * Check if a user exists by email or phone
     * GET /api/validation/check-user
     * Query params: email, phone
     */
    static async checkUserExistence(req, res) {
        try {
            const { email, phone } = req.query;

            if (!email && !phone) {
                return error(res, 'Email or phone query parameter is required');
            }

            const results = {};

            if (email) {
                const emailQuery = 'SELECT id FROM users WHERE email = $1';
                const emailRes = await pool.query(emailQuery, [email]);
                results.emailExists = emailRes.rows.length > 0;
            }

            if (phone) {
                const phoneQuery = 'SELECT id FROM users WHERE phone = $1';
                const phoneRes = await pool.query(phoneQuery, [phone]);
                results.phoneExists = phoneRes.rows.length > 0;
            }

            return success(res, results, 'Validation check complete');
        } catch (err) {
            console.error('Validation check error:', err);
            return error(res, 'Validation check failed');
        }
    }
}

module.exports = ValidationController;
