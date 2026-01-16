const AttendanceService = require('../services/AttendanceService');
const prisma = require('../config/prismaClient');
const { success, error, paginated } = require('../utils/response');

class AttendanceController {
    /**
     * GET /api/attendance/logs
     * Get stored logs
     */
    /**
     * GET /api/attendance/logs
     * Get stored logs
     */
    static async getLogs(req, res) {
        try {
            const {
                page = 1,
                limit = 10,
                userId,
                fromDate,
                toDate,
                search,
                memberType,
                branchId,
                packageId
            } = req.query;
            const skip = (page - 1) * limit;

            const where = {};

            // Date Filters
            if (fromDate || toDate) {
                where.punch_time = {};
                if (fromDate) where.punch_time.gte = new Date(fromDate);
                if (toDate) where.punch_time.lte = new Date(toDate + ' 23:59:59');
            }

            // User Relations Filter
            const userWhere = {};

            if (userId) {
                userWhere.id = parseInt(userId);
            }

            if (search) {
                userWhere.OR = [
                    { first_name: { contains: search, mode: 'insensitive' } },
                    { last_name: { contains: search, mode: 'insensitive' } },
                    { university_code: { contains: search, mode: 'insensitive' } },
                    { email: { contains: search, mode: 'insensitive' } }
                ];
            }

            if (memberType) {
                // Capitalize first letter to match Enum/DB values (Student, Employee, etc.)
                const capitalizedType = memberType.charAt(0).toUpperCase() + memberType.slice(1).toLowerCase();
                userWhere.member_type = capitalizedType;
            }

            // Branch Filter
            if (req.user.roles.includes('super_admin')) {
                if (branchId) userWhere.home_branch_id = parseInt(branchId);
            } else if (req.user.roles.includes('branch_manager')) {
                userWhere.user_branch_access = { some: { branch_id: { in: req.user.branch_ids || [] } } };
            } else if (req.user.roles.includes('member')) {
                userWhere.id = req.user.id;
            }

            // Package Filter (Users who have an active subscription to this package)
            if (packageId) {
                userWhere.subscriptions = {
                    some: {
                        package_id: parseInt(packageId),
                        status: 'active'
                    }
                };
            }

            // Apply user filters to where clause
            if (Object.keys(userWhere).length > 0) {
                where.users = userWhere;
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
                                member_type: true,
                                gym_branches: { select: { name: true } }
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
                branchName: log.users?.gym_branches?.name,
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
     * GET /api/attendance/analytics
     * Get attendance analytics
     */
    static async getAnalytics(req, res) {
        try {
            const { branchId, date } = req.query;

            // Base Date Range (Default Today)
            const queryDate = date ? new Date(date) : new Date();
            const startOfDay = new Date(queryDate.setHours(0, 0, 0, 0));
            const endOfDay = new Date(queryDate.setHours(23, 59, 59, 999));

            const where = {
                punch_time: {
                    gte: startOfDay,
                    lte: endOfDay
                },
                punch_type: 'CheckIn' // Or '0'? Usually we count unique people present. CheckIn is safer.
                // Actually, let's include all punches to be safe, but count distinct users.
            };

            // Branch Filter
            const userWhere = {};
            if (req.user.roles.includes('super_admin')) {
                if (branchId) userWhere.home_branch_id = parseInt(branchId);
            } else if (req.user.roles.includes('branch_manager')) {
                userWhere.user_branch_access = { some: { branch_id: { in: req.user.branch_ids || [] } } };
            }

            if (Object.keys(userWhere).length > 0) {
                where.users = userWhere;
            }

            // 1. Total Present (Unique Users)
            // distinct is not fully supported in count with where in older prisma, using groupBy
            const presentUsers = await prisma.attendance_logs.groupBy({
                by: ['user_id'],
                where: where
            });
            const totalPresent = presentUsers.length;

            // 2. Breakdown by Member Type
            // We need to fetch the users who are present and group them.
            // Since we can't easily join in groupBy, we might need a raw query or two steps.
            // Let's use two steps for simplicity and safety.
            // Get all user IDs present today
            const userIds = presentUsers.map(p => p.user_id);

            let breakdown = [];
            if (userIds.length > 0) {
                const users = await prisma.users.groupBy({
                    by: ['member_type'],
                    where: {
                        id: { in: userIds }
                    },
                    _count: { member_type: true }
                });
                breakdown = users.map(u => ({
                    type: u.member_type,
                    count: u._count.member_type
                }));
            }

            return success(res, {
                date: startOfDay,
                totalPresent,
                breakdown
            });

        } catch (e) {
            console.error('Analytics error:', e);
            return error(res, 'Failed to fetch analytics');
        }
    }

    /**
     * POST /api/attendance/sync
     * Trigger manual sync
     */
    static async sync(req, res) {
        try {
            // Check permissions
            if (req.user.roles.includes('member') && !req.user.roles.includes('super_admin') && !req.user.roles.includes('branch_manager')) return error(res, 'Unauthorized', 403);

            const results = await AttendanceService.syncAllDevices();

            return success(res, results, 'Sync completed');
        } catch (e) {
            console.error('Sync error:', e);
            return error(res, 'Sync failed');
        }
    }
}

module.exports = AttendanceController;
