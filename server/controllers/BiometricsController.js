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
                `SELECT id, device_name, device_type, location, branch_id, is_active, created_at, serial_number, ip_address, port, username, password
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
                serialNumber: dev.serial_number,
                ipAddress: dev.ip_address,
                port: dev.port,
                username: dev.username,
                // password: dev.password // Security: typically don't send back password. If needed for edit, maybe send empty or handle carefully. 
                // For now, let's send it as requested for the edit form pre-fill, although discouraged in prod.
                // Or better, don't send it, and if left empty in form, don't update it in backend.
                // Let's verify frontend logic first. Frontend sets password: "". Ideally we shouldn't send it.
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
            const { deviceName, deviceType, location, branchId, serialNumber, ipAddress, port, username, password } = req.body;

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

            // Check if branch already has a device
            const existing = await pool.query('SELECT id FROM biometric_devices WHERE branch_id = $1', [targetBranchId]);
            if (existing.rows.length > 0) {
                throw new ValidationError('This branch already has a registered biometric device');
            }

            const result = await pool.query(
                `INSERT INTO biometric_devices (
                    device_name, device_type, location, branch_id, is_active, 
                    serial_number, ip_address, port, username, password
                )
                 VALUES ($1, $2, $3, $4, true, $5, $6, $7, $8, $9)
                 RETURNING id, device_name, device_type, location, branch_id, is_active, created_at, serial_number, ip_address, port`,
                [
                    deviceName,
                    deviceType,
                    location || null,
                    targetBranchId,
                    serialNumber || null,
                    ipAddress || null,
                    port || 4370,
                    username || null,
                    password || null
                ]
            );

            const device = result.rows[0];

            // Add to branch_devices (M:N)
            await pool.query(
                `INSERT INTO branch_devices (branch_id, device_id, is_primary) VALUES ($1, $2, true)`,
                [targetBranchId, device.id]
            );

            return success(res, {
                id: device.id,
                deviceName: device.device_name,
                deviceType: device.device_type,
                location: device.location,
                branchId: device.branch_id,
                isActive: device.is_active,
                createdAt: device.created_at,
                serialNumber: device.serial_number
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
     * Update biometric device
     * PUT /api/biometrics/devices/:id
     */
    static async updateDevice(req, res) {
        try {
            const { id } = req.params;
            const { deviceName, deviceType, location, branchId, serialNumber, ipAddress, port, username, password } = req.body;

            // Check if device exists
            const existing = await pool.query('SELECT * FROM biometric_devices WHERE id = $1', [id]);
            if (existing.rows.length === 0) {
                throw new NotFoundError('Device not found');
            }

            const device = existing.rows[0];

            // Permission check
            const canAccessAll = req.user.permissions.includes('data.access_all');
            if (!canAccessAll && req.user.home_branch_id !== device.branch_id) {
                throw new ForbiddenError('Access denied');
            }

            // Update fields
            const result = await pool.query(
                `UPDATE biometric_devices SET
                    device_name = COALESCE($1, device_name),
                    device_type = COALESCE($2, device_type),
                    location = COALESCE($3, location),
                    branch_id = COALESCE($4, branch_id),
                    serial_number = COALESCE($5, serial_number),
                    ip_address = COALESCE($6, ip_address),
                    port = COALESCE($7, port),
                    username = COALESCE($8, username),
                    password = COALESCE($9, password),
                    updated_at = CURRENT_TIMESTAMP
                 WHERE id = $10
                 RETURNING *`,
                [
                    deviceName,
                    deviceType,
                    location,
                    branchId,
                    serialNumber,
                    ipAddress,
                    port,
                    username,
                    password,
                    id
                ]
            );

            const updatedDevice = result.rows[0];

            return success(res, {
                id: updatedDevice.id,
                deviceName: updatedDevice.device_name,
                deviceType: updatedDevice.device_type,
                location: updatedDevice.location,
                branchId: updatedDevice.branch_id,
                isActive: updatedDevice.is_active,
                serialNumber: updatedDevice.serial_number,
                ipAddress: updatedDevice.ip_address,
                port: updatedDevice.port,
                updatedAt: updatedDevice.updated_at
            }, 'Device updated successfully');

        } catch (err) {
            if (err instanceof NotFoundError || err instanceof ForbiddenError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Update device error:', err);
            return error(res, 'Failed to update device');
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

    /**
     * Sync user to device (SOAP)
     * POST /api/biometrics/sync-user/:userId
     */
    static async syncUser(req, res) {
        try {
            const { userId } = req.params;
            const { deviceId } = req.body; // Optional: sync to specific device or all

            // Fetch user details
            const userRes = await pool.query('SELECT * FROM users WHERE id = $1', [userId]);
            if (userRes.rows.length === 0) throw new NotFoundError('User not found');
            const user = userRes.rows[0];

            // Construct user object for SOAP
            const soapUser = {
                employeeCode: user.university_code
                    || (user.sponsor_employee_code ? `${user.sponsor_employee_code}-${user.id}` : user.id.toString()),
                name: `${user.first_name} ${user.last_name}`,
                expiryFrom: new Date().toISOString().split('T')[0], // Today
                expiryTo: '2099-12-31', // Default future date, logic should be smarter based on subscription
                groupId: user.shift_id || 1, // Use shift_id as group_id or map it
                photoBase64: user.profile_photo_url || '' // This implies URL is base64 or we need to fetch it? Assuming base64 for now per user constraints
            };

            // Fetch active subscription for expiry
            const subRes = await pool.query(
                `SELECT end_date FROM subscriptions WHERE user_id = $1 AND status = 'active' ORDER BY end_date DESC LIMIT 1`,
                [userId]
            );
            if (subRes.rows.length > 0) {
                soapUser.expiryTo = subRes.rows[0].end_date.toISOString().split('T')[0];
            }

            // M:N Device Sync
            // 1. Get all branches for user (Home + Assigned)
            const branchRes = await pool.query(`
                SELECT branch_id FROM user_branches WHERE user_id = $1
                UNION
                SELECT home_branch_id FROM users WHERE id = $1
            `, [userId]);

            const branchIds = branchRes.rows.filter(r => r.branch_id).map(r => r.branch_id);

            if (branchIds.length === 0) {
                return error(res, 'User has no assigned branches');
            }

            // 2. Get all devices in these branches
            const devices = await pool.query(`
                SELECT bd.* FROM biometric_devices bd
                JOIN branch_devices brd ON bd.id = brd.device_id
                WHERE brd.branch_id = ANY($1::int[]) AND bd.is_active = true
            `, [branchIds]);

            if (devices.rows.length === 0) {
                return success(res, [], 'No active devices found for user branches');
            }

            const SoapClient = require('../utils/soapClient');
            const results = [];

            // 3. Sync to ALL devices
            // 3. Sync to ALL devices
            for (const dev of devices.rows) {
                try {
                    // Resolve Group ID for this specific device & user's shift
                    const groupRes = await pool.query(
                        'SELECT group_id FROM device_shift_groups WHERE device_id = $1 AND shift_id = $2',
                        [dev.id, user.shift_id]
                    );

                    let resolvedGroupId = 1; // Default
                    if (groupRes.rows.length > 0) {
                        resolvedGroupId = groupRes.rows[0].group_id;
                    }

                    // Update device_membership with the resolved group and shift
                    await pool.query(
                        `INSERT INTO device_membership (user_id, device_id, group_id, shift_id, last_synced_at)
                         VALUES ($1, $2, $3, $4, NOW())
                         ON CONFLICT (user_id, device_id) 
                         DO UPDATE SET group_id = $3, shift_id = $4, last_synced_at = NOW()`,
                        [userId, dev.id, resolvedGroupId, user.shift_id]
                    );

                    // Use resolved group ID for SOAP
                    const deviceSpecificUser = {
                        ...soapUser,
                        groupId: resolvedGroupId,
                        // Ensure we pass card number if available, but for now it might be in user object or empty
                    };

                    const xml = SoapClient.createAddEmployeeBody(deviceSpecificUser, dev);
                    const result = await SoapClient.sendRequest(dev.ip_address, dev.port, 'http://tempuri.org/AddEmployeeByCompanyShortName', xml);
                    results.push({ device: dev.device_name, success: true, msg: result.message, groupId: resolvedGroupId });
                } catch (e) {
                    results.push({ device: dev.device_name, success: false, error: e.message });
                }
            }

            return success(res, results, 'Sync completed for all applicable devices');

        } catch (err) {
            if (err instanceof NotFoundError) return error(res, err.message, err.statusCode);
            console.error('Sync user error:', err);
            return error(res, 'Failed to sync user');
        }
    }

    /**
     * Block/Unblock user (SOAP) - Immediate Action
     * POST /api/biometrics/users/:userId/command
     */
    static async commandUser(req, res) {
        try {
            const { userId } = req.params;
            const { action, deviceId } = req.body; // action: 'block' | 'unblock'

            if (!['block', 'unblock', 'sync'].includes(action)) {
                throw new ValidationError('Invalid action');
            }

            // Enqueue via Service
            const SubscriptionEnforcementService = require('../services/SubscriptionEnforcementService');

            // Get user code
            const userRes = await pool.query('SELECT university_code FROM users WHERE id = $1', [userId]);
            if (userRes.rows.length === 0) throw new NotFoundError('User not found');
            const userCode = userRes.rows[0].university_code;

            // Find devices (M:N)
            let devices = [];
            if (deviceId) {
                const d = await pool.query('SELECT * FROM biometric_devices WHERE id = $1', [deviceId]);
                if (d.rows.length > 0) devices = d.rows;
            } else {
                // Get all branches for user
                const branchRes = await pool.query(`
                    SELECT branch_id FROM user_branches WHERE user_id = $1
                    UNION
                    SELECT home_branch_id FROM users WHERE id = $1
                 `, [userId]);
                const branchIds = branchRes.rows.filter(r => r.branch_id).map(r => r.branch_id);

                // Get devices
                if (branchIds.length > 0) {
                    const d = await pool.query(`
                        SELECT bd.*, brd.branch_id as associated_branch_id 
                        FROM biometric_devices bd
                        JOIN branch_devices brd ON bd.id = brd.device_id
                        WHERE brd.branch_id = ANY($1::int[]) AND bd.is_active = true
                     `, [branchIds]);
                    devices = d.rows;
                }
            }

            if (devices.length === 0) {
                return error(res, 'No target devices found');
            }

            console.log(`[Command] Processing '${action}' for User ${userCode} found ${devices.length} devices`);

            for (const dev of devices) {
                console.log(`[Command] Enqueuing for device ${dev.id} (${dev.ip_address})`);
                SubscriptionEnforcementService.enqueue({
                    type: action,
                    userId,
                    userCode,
                    deviceId: dev.id,
                    branchId: dev.associated_branch_id || dev.branch_id // Fallback
                });
            }

            return success(res, { queued: true }, `Command '${action}' queued for ${devices.length} devices`);

        } catch (err) {
            console.error('Command user error:', err);
            return error(res, 'Failed to queue command');
        }
    }
    /**
     * Configure Device-Shift-Group Mapping
     * POST /api/biometrics/device-groups
     */
    static async configureDeviceGroup(req, res) {
        try {
            const { deviceId, shiftId, groupId } = req.body;

            if (!deviceId || !shiftId || !groupId) {
                throw new ValidationError('Device ID, Shift ID, and Group ID are required');
            }

            // Permission: strictly super admin or manage settings
            // Handled by route permission check

            await pool.query(
                `INSERT INTO device_shift_groups (device_id, shift_id, group_id)
                 VALUES ($1, $2, $3)
                 ON CONFLICT (device_id, shift_id) 
                 DO UPDATE SET group_id = $3, is_active = true`,
                [deviceId, shiftId, groupId]
            );

            return success(res, { deviceId, shiftId, groupId }, 'Device group mapping configured');

        } catch (err) {
            console.error('Configure device group error:', err);
            return error(res, 'Failed to configure device group');
        }
    }
}

module.exports = BiometricsController;
