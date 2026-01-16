const { success, error } = require('../utils/response');
const MainAppService = require('../services/MainAppService');

class IntegrationController {
    /**
     * Search user in Main App by Code (Student ID / Employee ID)
     * GET /api/integrations/search-user?code=...&type=student|employee
     */
    static async searchUser(req, res) {
        try {
            const { code, type } = req.query;
            if (!code || !type) {
                return error(res, 'Missing code or type parameter', 400);
            }

            const mainAppService = new MainAppService(req.headers.authorization);
            let result = null;

            if (type.toLowerCase() === 'student') {
                // Search by Student ID
                // MainAppService needs a method for this.
                result = await mainAppService.findStudent({ code });
            } else if (type.toLowerCase() === 'employee') {
                // Search by Employee ID
                result = await mainAppService.findEmployee({ code });
            } else {
                return error(res, 'Invalid type. Must be student or employee', 400);
            }

            if (result) {
                return success(res, result, 'User found in Main App');
            } else {
                return error(res, 'User not found in Main App', 404);
            }

        } catch (err) {
            console.error('[IntegrationSearch] Error:', err.message);
            return error(res, 'Failed to search user in Main App: ' + err.message, 500);
        }
    }
    /**
     * Search user list (partial matching for dropdowns)
     * GET /api/integrations/search-list?type=student|employee&query=...
     */
    static async searchUserList(req, res) {
        try {
            const { type, query } = req.query;
            if (!type || !query) {
                return error(res, 'Missing type or query parameter', 400);
            }

            const mainAppService = new MainAppService(req.headers.authorization);
            let results = [];

            if (type.toLowerCase() === 'student') {
                results = await mainAppService.searchStudents({ query });
            } else if (type.toLowerCase() === 'employee') {
                results = await mainAppService.searchEmployees({ query });
            } else {
                return error(res, 'Invalid type', 400);
            }

            // Map results to ensure consistent field names for frontend
            const mappedResults = results.map(user => ({
                ...user,
                firstName: user.first_name || user.firstName || user.name?.split(' ')[0] || '',
                lastName: user.last_name || user.lastName || (user.name?.split(' ').slice(1).join(' ')) || '',
                phone: user.phone || user.contactNumber || ''
            }));

            return success(res, mappedResults, 'User list');
        } catch (err) {
            console.error('[IntegrationList] Error:', err.message);
            return error(res, 'Failed to search list', 500);
        }
    }
}

module.exports = IntegrationController;
