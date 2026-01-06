const prisma = require('../config/prismaClient');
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
                const user = await prisma.users.findUnique({ where: { email } });
                results.emailExists = !!user;
            }

            if (phone) {
                const user = await prisma.users.findFirst({ where: { phone } });
                results.phoneExists = !!user;
            }

            return success(res, results, 'Validation check complete');
        } catch (err) {
            console.error('Validation check error:', err);
            return error(res, 'Validation check failed');
        }
    }
}

module.exports = ValidationController;
