const AttendanceService = require('../services/AttendanceService');
const prisma = require('../config/prismaClient');
const { success, error, paginated } = require('../utils/response');

class AttendanceController {
    /**
     * GET /api/attendance/logs
     * Get stored logs
     */
    static async getLogs(req, res) {
        try {
            const { page = 1, limit = 10, userId, fromDate, toDate } = req.query;
            const skip = (page - 1) * limit;

            const where = {};

            // Filters
            if (userId) {
                where.user_id = parseInt(userId);
            }

            if (fromDate || toDate) {
                where.punch_time = {};
                if (fromDate) where.punch_time.gte = new Date(fromDate);
                if (toDate) where.punch_time.lte = new Date(toDate + ' 23:59:59');
            }

            // Role filtering
            if (req.user.role === 'member') {
                where.user_id = req.user.id;
            } else if (req.user.role !== 'super_admin') {
                // Branch Managers see logs for users in their branch
                where.users = { home_branch_id: req.user.home_branch_id };
            }

            const [logs, total] = await Promise.all([
                prisma.attendance_logs.findMany({
                    where,
                    skip: parseInt(skip),
                    take: parseInt(limit),
                    orderBy: { punch_time: 'desc' },
                    include: {
                        users: {
                            select: {
                                first_name: true,
                                last_name: true,
                                university_code: true,
                                member_type: true
                            }
                        },
                        biometric_devices: {
                            select: {
                                device_name: true,
                                location: true
                            }
                        }
                    }
                }),
                prisma.attendance_logs.count({ where })
            ]);

            return paginated(res, logs.map(log => ({
                id: log.id,
                punchTime: log.punch_time,
                punchType: log.punch_type,
                createdAt: log.created_at,
                firstName: log.users?.first_name,
                lastName: log.users?.last_name,
                universityCode: log.users?.university_code,
                memberType: log.users?.member_type,
                deviceName: log.biometric_devices?.device_name,
                location: log.biometric_devices?.location,
            })), {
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
            // Check permissions
            if (req.user.role === 'member') return error(res, 'Unauthorized', 403);

            const results = await AttendanceService.syncAllDevices();

            return success(res, results, 'Sync completed');
        } catch (e) {
            console.error('Sync error:', e);
            return error(res, 'Sync failed');
        }
    }
}

module.exports = AttendanceController;
