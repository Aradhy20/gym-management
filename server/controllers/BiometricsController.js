const pool = require('../config/db');
const { success, error, paginated } = require('../utils/response');
const { ValidationError, NotFoundError, ForbiddenError } = require('../utils/errors');

class BiometricsController {
    /**
     * Mock ESSL device sync
     * POST /api/biometrics/sync
     */
    static async syncDevice(req, res) {
        try {
            const { deviceId, logs } = req.body;

            if (!deviceId || !logs || !Array.isArray(logs)) {
                throw new ValidationError('Device ID and logs array are required');
            }

            // Get device details
            const deviceResult = await pool.query(
                'SELECT id, branch_id FROM biometric_devices WHERE id = $1',
                [deviceId]
            );

            if (deviceResult.rows.length === 0) {
                throw new NotFoundError('Device not found');
            }

            const device = deviceResult.rows[0];

            // Permission check
            // Permission check
            const canAccessAll = req.user.permissions.includes('data.access_all');
            if (!canAccessAll && req.user.home_branch_id !== device.branch_id) {
                throw new ForbiddenError('Access denied');
            }

            const insertedLogs = [];

            // Process each log
            for (const log of logs) {
                const { userId, timestamp, type } = log;

                if (!userId || !timestamp || !type) {
                    continue; // Skip invalid logs
                }

                // Check if user is blocked
                const userCheck = await pool.query(
                    'SELECT id, biometric_blocked FROM users WHERE id = $1',
                    [userId]
                );

                if (userCheck.rows.length === 0 || userCheck.rows[0].biometric_blocked) {
                    continue; // Skip blocked users
                }

                // Insert log
                const result = await pool.query(
                    `INSERT INTO biometric_logs (user_id, device_id, entry_time, log_type)
           VALUES ($1, $2, $3, $4)
           ON CONFLICT DO NOTHING
           RETURNING id`,
                    [userId, deviceId, new Date(timestamp), type]
                );

                if (result.rows.length > 0) {
                    insertedLogs.push(result.rows[0].id);
                }
            }

            return success(res, {
                deviceId,
                totalReceived: logs.length,
                totalProcessed: insertedLogs.length,
            }, `Synced ${insertedLogs.length} logs successfully`);

        } catch (err) {
            if (err instanceof ValidationError || err instanceof NotFoundError || err instanceof ForbiddenError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Device sync error:', err);
            return error(res, 'Failed to sync device');
        }
    }

    /**
     * Get all biometric devices
     * GET /api/biometrics/devices
     */
    static async getDevices(req, res) {
        try {
            let whereClause = '';
            const queryParams = [];

            // Multi-gym filtering
            // Multi-gym filtering
            const canAccessAll = req.user.permissions.includes('data.access_all');
            if (!canAccessAll) {
                whereClause = 'WHERE branch_id = $1';
                queryParams.push(req.user.home_branch_id);
            }

            const result = await pool.query(
                `SELECT id, device_name, device_type, location, branch_id, is_active, created_at
         FROM biometric_devices
         ${whereClause}
         ORDER BY created_at DESC`,
                queryParams
            );

            return success(res, result.rows.map(dev => ({
                id: dev.id,
                deviceName: dev.device_name,
                deviceType: dev.device_type,
                location: dev.location,
                branchId: dev.branch_id,
                isActive: dev.is_active,
                createdAt: dev.created_at,
            })));

        } catch (err) {
            console.error('Get devices error:', err);
            return error(res, 'Failed to fetch devices');
        }
    }

    /**
     * Register new biometric device
     * POST /api/biometrics/devices
     */
    static async registerDevice(req, res) {
        try {
            const { deviceName, deviceType, location, branchId } = req.body;

            if (!deviceName || !deviceType) {
                throw new ValidationError('Device name and type are required');
            }

            // Determine branch ID
            let targetBranchId = branchId;
            const canAccessAll = req.user.permissions.includes('data.access_all');

            if (!canAccessAll) {
                targetBranchId = req.user.home_branch_id;
            } else if (!branchId) {
                throw new ValidationError('Branch ID is required for Admins with global access');
            }

            const result = await pool.query(
                `INSERT INTO biometric_devices (device_name, device_type, location, branch_id, is_active)
         VALUES ($1, $2, $3, $4, true)
         RETURNING id, device_name, device_type, location, branch_id, is_active, created_at`,
                [deviceName, deviceType, location || null, targetBranchId]
            );

            const device = result.rows[0];

            return success(res, {
                id: device.id,
                deviceName: device.device_name,
                deviceType: device.device_type,
                location: device.location,
                branchId: device.branch_id,
                isActive: device.is_active,
                createdAt: device.created_at,
            }, 'Device registered successfully', 201);

        } catch (err) {
            if (err instanceof ValidationError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Register device error:', err);
            return error(res, 'Failed to register device');
        }
    }

    /**
     * Block user from biometric access
     * POST /api/biometrics/users/:userId/block
     */
    static async blockUser(req, res) {
        try {
            const { userId } = req.params;
            const { reason } = req.body;

            // Get user
            const userResult = await pool.query(
                'SELECT id, home_branch_id, biometric_blocked FROM users WHERE id = $1',
                [userId]
            );

            if (userResult.rows.length === 0) {
                throw new NotFoundError('User not found');
            }

            const user = userResult.rows[0];

            // Permission check
            // Permission check
            const canAccessAll = req.user.permissions.includes('data.access_all');
            if (!canAccessAll && req.user.home_branch_id !== user.home_branch_id) {
                throw new ForbiddenError('Access denied');
            }

            if (user.biometric_blocked) {
                return success(res, { userId, blocked: true }, 'User is already blocked');
            }

            // Block user
            await pool.query(
                'UPDATE users SET biometric_blocked = true, updated_at = CURRENT_TIMESTAMP WHERE id = $1',
                [userId]
            );

            return success(res, {
                userId,
                blocked: true,
                reason: reason || 'No reason provided',
            }, 'User blocked from biometric access');

        } catch (err) {
            if (err instanceof NotFoundError || err instanceof ForbiddenError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Block user error:', err);
            return error(res, 'Failed to block user');
        }
    }

    /**
     * Unblock user from biometric access
     * POST /api/biometrics/users/:userId/unblock
     */
    static async unblockUser(req, res) {
        try {
            const { userId } = req.params;

            // Get user
            const userResult = await pool.query(
                'SELECT id, home_branch_id, biometric_blocked FROM users WHERE id = $1',
                [userId]
            );

            if (userResult.rows.length === 0) {
                throw new NotFoundError('User not found');
            }

            const user = userResult.rows[0];

            // Permission check
            // Permission check
            const canAccessAll = req.user.permissions.includes('data.access_all');
            if (!canAccessAll && req.user.home_branch_id !== user.home_branch_id) {
                throw new ForbiddenError('Access denied');
            }

            if (!user.biometric_blocked) {
                return success(res, { userId, blocked: false }, 'User is not blocked');
            }

            // Unblock user
            await pool.query(
                'UPDATE users SET biometric_blocked = false, updated_at = CURRENT_TIMESTAMP WHERE id = $1',
                [userId]
            );

            return success(res, {
                userId,
                blocked: false,
            }, 'User unblocked from biometric access');

        } catch (err) {
            if (err instanceof NotFoundError || err instanceof ForbiddenError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Unblock user error:', err);
            return error(res, 'Failed to unblock user');
        }
    }

    /**
     * Get biometric block status
     * GET /api/biometrics/users/:userId/status
     */
    static async getUserStatus(req, res) {
        try {
            const { userId } = req.params;

            const result = await pool.query(
                'SELECT id, biometric_blocked FROM users WHERE id = $1',
                [userId]
            );

            if (result.rows.length === 0) {
                throw new NotFoundError('User not found');
            }

            const user = result.rows[0];

            return success(res, {
                userId: user.id,
                blocked: user.biometric_blocked,
            });

        } catch (err) {
            if (err instanceof NotFoundError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Get user status error:', err);
            return error(res, 'Failed to fetch user status');
        }
    }

    /**
     * Get biometric logs
     * GET /api/biometrics/logs
     */
    static async getLogs(req, res) {
        try {
            const { page = 1, limit = 20, userId = '', startDate = '', endDate = '', branchId = '' } = req.query;
            const offset = (page - 1) * limit;

            let whereClause = '';
            const queryParams = [];
            let paramIndex = 1;

            // Multi-gym filtering
            // Multi-gym filtering
            const canAccessAll = req.user.permissions.includes('data.access_all');
            if (!canAccessAll) {
                whereClause = `WHERE bd.branch_id = $${paramIndex}`;
                queryParams.push(req.user.home_branch_id);
                paramIndex++;
            } else if (branchId) {
                whereClause = `WHERE bd.branch_id = $${paramIndex}`;
                queryParams.push(branchId);
                paramIndex++;
            }

            // User filter
            if (userId) {
                const filter = whereClause ? `AND bl.user_id = $${paramIndex}` : `WHERE bl.user_id = $${paramIndex}`;
                whereClause += filter;
                queryParams.push(userId);
                paramIndex++;
            }

            // Date filters
            if (startDate) {
                const filter = whereClause ? `AND bl.entry_time >= $${paramIndex}` : `WHERE bl.entry_time >= $${paramIndex}`;
                whereClause += filter;
                queryParams.push(startDate);
                paramIndex++;
            }

            if (endDate) {
                const filter = whereClause ? `AND bl.entry_time <= $${paramIndex}` : `WHERE bl.entry_time <= $${paramIndex}`;
                whereClause += filter;
                queryParams.push(endDate);
                paramIndex++;
            }

            // Get total count
            const countQuery = `
        SELECT COUNT(*) 
        FROM biometric_logs bl
        JOIN biometric_devices bd ON bl.device_id = bd.id
        ${whereClause}
      `;
            const countResult = await pool.query(countQuery, queryParams);
            const total = parseInt(countResult.rows[0].count);

            // Get logs
            queryParams.push(limit, offset);
            const logsQuery = `
        SELECT 
          bl.id, bl.user_id, bl.device_id, bl.entry_time, bl.log_type, bl.created_at,
          u.first_name, u.last_name, u.email,
          bd.device_name, bd.location
        FROM biometric_logs bl
        JOIN users u ON bl.user_id = u.id
        JOIN biometric_devices bd ON bl.device_id = bd.id
        ${whereClause}
        ORDER BY bl.entry_time DESC
        LIMIT $${paramIndex} OFFSET $${paramIndex + 1}
      `;

            const logs = await pool.query(logsQuery, queryParams);

            return paginated(res, logs.rows.map(log => ({
                id: log.id,
                userId: log.user_id,
                userName: `${log.first_name} ${log.last_name}`,
                userEmail: log.email,
                deviceId: log.device_id,
                deviceName: log.device_name,
                location: log.location,
                entryTime: log.entry_time,
                logType: log.log_type,
                createdAt: log.created_at,
            })), {
                page: parseInt(page),
                limit: parseInt(limit),
                total,
            });

        } catch (err) {
            console.error('Get logs error:', err);
            return error(res, 'Failed to fetch logs');
        }
    }

    /**
     * Get member's attendance logs
     * GET /api/biometrics/logs/member/:memberId
     */
    static async getMemberLogs(req, res) {
        try {
            const { memberId } = req.params;
            const { startDate = '', endDate = '' } = req.query;

            let dateFilter = '';
            const queryParams = [memberId];
            let paramIndex = 2;

            if (startDate) {
                dateFilter = `AND bl.entry_time >= $${paramIndex}`;
                queryParams.push(startDate);
                paramIndex++;
            }

            if (endDate) {
                const filter = dateFilter ? `AND bl.entry_time <= $${paramIndex}` : `AND bl.entry_time <= $${paramIndex}`;
                dateFilter += filter;
                queryParams.push(endDate);
            }

            const result = await pool.query(
                `SELECT 
          bl.id, bl.entry_time, bl.log_type,
          bd.device_name, bd.location
        FROM biometric_logs bl
        JOIN biometric_devices bd ON bl.device_id = bd.id
        WHERE bl.user_id = $1 ${dateFilter}
        ORDER BY bl.entry_time DESC
        LIMIT 100`,
                queryParams
            );

            return success(res, {
                memberId: parseInt(memberId),
                totalLogs: result.rows.length,
                logs: result.rows.map(log => ({
                    id: log.id,
                    entryTime: log.entry_time,
                    logType: log.log_type,
                    deviceName: log.device_name,
                    location: log.location,
                })),
            });

        } catch (err) {
            console.error('Get member logs error:', err);
            return error(res, 'Failed to fetch member logs');
        }
    }

    /**
     * Get daily attendance report
     * GET /api/biometrics/reports/daily
     */
    static async getDailyReport(req, res) {
        try {
            const { date = new Date().toISOString().split('T')[0], branchId = '' } = req.query;

            let whereClause = '';
            const queryParams = [date, `${date} 23:59:59`];
            let paramIndex = 3;

            // Multi-gym filtering
            // Multi-gym filtering
            const canAccessAll = req.user.permissions.includes('data.access_all');
            if (!canAccessAll) {
                whereClause = `AND bd.branch_id = $${paramIndex}`;
                queryParams.push(req.user.home_branch_id);
                paramIndex++;
            } else if (branchId) {
                whereClause = `AND bd.branch_id = $${paramIndex}`;
                queryParams.push(branchId);
                paramIndex++;
            }

            const result = await pool.query(
                `SELECT 
          COUNT(DISTINCT bl.user_id) as total_members,
          COUNT(*) as total_logs,
          COUNT(CASE WHEN bl.log_type = 'entry' THEN 1 END) as total_entries,
          COUNT(CASE WHEN bl.log_type = 'exit' THEN 1 END) as total_exits
        FROM biometric_logs bl
        JOIN biometric_devices bd ON bl.device_id = bd.id
        WHERE bl.entry_time >= $1 AND bl.entry_time <= $2 ${whereClause}`,
                queryParams
            );

            const report = result.rows[0];

            return success(res, {
                date,
                totalMembers: parseInt(report.total_members),
                totalLogs: parseInt(report.total_logs),
                totalEntries: parseInt(report.total_entries),
                totalExits: parseInt(report.total_exits),
            });

        } catch (err) {
            console.error('Get daily report error:', err);
            return error(res, 'Failed to generate daily report');
        }
    }
}

module.exports = BiometricsController;
