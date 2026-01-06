const AttendanceService = require('../services/AttendanceService');
const pool = require('../config/db');
const { success, error, paginated } = require('../utils/response');

class AttendanceController {
    /**
     * GET /api/attendance/logs
     * Get stored logs
     */
    static async getLogs(req, res) {
        try {
            const { page = 1, limit = 10, userId, fromDate, toDate } = req.query;
            const offset = (page - 1) * limit;

            const queryParams = [];
            let whereClause = 'WHERE 1=1';
            let paramIndex = 1;

            if (userId) {
                whereClause += ` AND a.user_id = $${paramIndex++}`;
                queryParams.push(userId);
            }

            if (fromDate) {
                whereClause += ` AND a.punch_time >= $${paramIndex++}`;
                queryParams.push(fromDate);
            }

            if (toDate) {
                // Ensure toDate includes end of day
                whereClause += ` AND a.punch_time <= $${paramIndex++}`;
                queryParams.push(new Date(toDate + ' 23:59:59'));
            }

            // Role filtering (if member, only see own)
            if (req.user.role === 'member') {
                whereClause += ` AND a.user_id = $${paramIndex++}`;
                queryParams.push(req.user.id);
            } else if (req.user.role !== 'super_admin') {
                // Branch Managers see logs for users in their branch
                whereClause += ` AND u.home_branch_id = $${paramIndex++}`;
                queryParams.push(req.user.home_branch_id);
            }

            const countQuery = `
                SELECT COUNT(*) 
                FROM attendance_logs a
                JOIN users u ON a.user_id = u.id
                ${whereClause}
            `;
            const countRes = await pool.query(countQuery, queryParams);
            const total = parseInt(countRes.rows[0].count);

            const dataQuery = `
                SELECT 
                    a.id, a.punch_time, a.punch_type, a.created_at,
                    u.first_name, u.last_name, u.university_code, u.member_type,
                    d.device_name, d.location
                FROM attendance_logs a
                JOIN users u ON a.user_id = u.id
                JOIN biometric_devices d ON a.device_id = d.id
                ${whereClause}
                ORDER BY a.punch_time DESC
                LIMIT $${paramIndex} OFFSET $${paramIndex + 1}
            `;

            const logsRes = await pool.query(dataQuery, [...queryParams, limit, offset]);

            return paginated(res, logsRes.rows, {
                page: parseInt(page),
                limit: parseInt(limit),
                total,
                totalPages: Math.ceil(total / limit)
            });

        } catch (e) {
            console.error('Get logs error:', e);
            return error(res, 'Failed to fetch attendance logs');
        }
    }

    /**
     * POST /api/attendance/sync
     * Trigger manual sync
     */
    static async sync(req, res) {
        try {
            // Check permissions? Usually admin only
            if (req.user.role === 'member') return error(res, 'Unauthorized', 403);

            // Async background process or await? 
            // If many devices, background is better, but user wants feedback.
            // Let's await for now.
            const results = await AttendanceService.syncAllDevices();

            return success(res, results, 'Sync completed');
        } catch (e) {
            console.error('Sync error:', e);
            return error(res, 'Sync failed');
        }
    }
}

module.exports = AttendanceController;
