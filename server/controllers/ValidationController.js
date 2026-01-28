const prisma = require('../config/prismaClient');
const { success, error } = require('../utils/response');
const MainAppService = require('../services/MainAppService');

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
            let emailExistsInMainApp = false;
            let phoneExistsInMainApp = false;
            let emailExistsInLocalDB = false;
            let phoneExistsInLocalDB = false;

            // Check Main App Database first
            try {
                const mainAppService = new MainAppService(req.headers.authorization);

                if (email) {
                    const emailCheck = await mainAppService.checkUserExists(email);
                    emailExistsInMainApp = emailCheck.exists;
                }

                if (phone) {
                    const phoneCheck = await mainAppService.checkUserExists(phone);
                    phoneExistsInMainApp = phoneCheck.exists;
                }
            } catch (mainAppErr) {
                console.error('[ValidationController] Main App Check Failed:', mainAppErr.message);
                // Continue with local check if main app check fails
            }

            // Check Local Database
            if (email) {
                const user = await prisma.users.findUnique({ where: { email } });
                emailExistsInLocalDB = !!user;
            }

            if (phone) {
                const user = await prisma.users.findFirst({ where: { phone } });
                phoneExistsInLocalDB = !!user;
            }

            // Return simple response (exists in either database)
            if (email) {
                results.emailExists = emailExistsInMainApp || emailExistsInLocalDB;
            }
            if (phone) {
                results.phoneExists = phoneExistsInMainApp || phoneExistsInLocalDB;
            }

            return success(res, results, 'Validation check complete');
        } catch (err) {
            console.error('Validation check error:', err);
            return error(res, 'Validation check failed');
        }
    }
}

module.exports = ValidationController;
