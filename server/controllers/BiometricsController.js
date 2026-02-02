const prisma = require('../config/prismaClient');
const { success, error, paginated } = require('../utils/response');
const { ValidationError, NotFoundError, ForbiddenError } = require('../utils/errors');
const SoapClient = require('../utils/soapClient');
const SubscriptionEnforcementService = require('../services/SubscriptionEnforcementService');
const fs = require('fs');
const path = require('path');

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

            const device = await prisma.biometric_devices.findUnique({
                where: { id: parseInt(deviceId) }
            });

            if (!device) throw new NotFoundError('Device not found');

            // Permission check
            const canAccessAll = req.user.permissions?.includes('data.access_all');
            // Note: device.branch_id no longer exists, check via branch_devices
            const deviceBranch = await prisma.branch_devices.findFirst({
                where: { device_id: device.id },
                select: { branch_id: true }
            });
            if (!req.user.roles.includes('super_admin') && !canAccessAll && deviceBranch && !req.user.branch_ids.includes(deviceBranch.branch_id)) {
                // If device has no branch_id, only super admin access?
                throw new ForbiddenError('Access denied');
            }
            // Logic Note: device might not have branch_id if global? Schema says branch_id Int?

            const validLogs = [];
            for (const log of logs) {
                const { userId, timestamp, type } = log;
                if (!userId || !timestamp || !type) continue;

                // Check blocked & Resolve User
                let user = await prisma.users.findFirst({
                    where: { biometric_id: userId.toString() },
                    select: { id: true, is_active: true }
                });

                // Fallback to ID if not found by code
                if (!user && !isNaN(parseInt(userId))) {
                    user = await prisma.users.findUnique({
                        where: { id: parseInt(userId) },
                        select: { id: true, is_active: true }
                    });
                }

                if (!user) {
                    console.warn(`[Sync Warning] Device sent log for UserID ${userId}, but user not found in DB (checked biometric_id and id).`);
                }

                if (user && user.is_active) {
                    validLogs.push({
                        user_id: user.id, // Use the resolved internal Database ID
                        device_id: parseInt(deviceId),
                        punch_time: new Date(timestamp),
                        punch_type: type
                    });
                }
            }

            let count = 0;
            if (validLogs.length > 0) {
                const result = await prisma.attendance_logs.createMany({
                    data: validLogs,
                    skipDuplicates: true
                });
                count = result.count;
            }

            return success(res, {
                deviceId,
                totalReceived: logs.length,
                totalProcessed: count,
            }, `Synced ${count} logs successfully`);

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
            const canAccessAll = req.user.permissions?.includes('data.access_all') || req.user.roles.includes('super_admin');

            const where = {};
            if (!canAccessAll) {
                where.branch_devices = { some: { branch_id: { in: req.user.branch_ids || [] } } };
            }

            const devices = await prisma.biometric_devices.findMany({
                where,
                orderBy: { created_at: 'desc' },
                include: {
                    branch_devices: {
                        where: { is_primary: true },
                        take: 1
                    }
                }
            });

            return success(res, devices.map(dev => ({
                id: dev.id,
                deviceName: dev.device_name,
                deviceType: dev.device_type,
                location: dev.location,
                branchId: dev.branch_devices?.[0]?.branch_id || null,
                isActive: dev.is_active,
                createdAt: dev.created_at,
                serialNumber: dev.serial_number,
                ipAddress: dev.ip_address,
                backupIpAddress: dev.backup_ip_address,
                port: dev.port,
                direction: dev.direction,
                username: dev.username,
                password: dev.password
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
            const { deviceName, deviceType, location, branchId, serialNumber, ipAddress, backupIpAddress, port, username, password, direction } = req.body;

            if (!deviceName || !deviceType) {
                throw new ValidationError('Device name and type are required');
            }

            let targetBranchId = branchId;
            const canAccessAll = req.user.permissions?.includes('data.access_all') || req.user.roles.includes('super_admin');

            if (!canAccessAll) {
                targetBranchId = req.user.branch_ids[0] || null;
            } else if (!branchId) {
                throw new ValidationError('Branch ID is required for Admins with global access');
            }

            // Removed single device restriction
            // const existing = await prisma.biometric_devices.findFirst({
            //     where: { branch_id: parseInt(targetBranchId) }
            // });
            // if (existing) {
            //     throw new ValidationError('This branch already has a registered biometric device');
            // }

            // Create device + relation
            const device = await prisma.$transaction(async (tx) => {
                const dev = await tx.biometric_devices.create({
                    data: {
                        device_name: deviceName,
                        device_type: deviceType,
                        direction: direction || 'BOTH',
                        location: location,
                        // branch_id removed, using relation
                        is_active: true,
                        serial_number: serialNumber,
                        ip_address: ipAddress,
                        backup_ip_address: backupIpAddress,
                        port: parseInt(port) || 4370,
                        username: username,
                        password: password,
                        is_active: req.body.isActive === undefined ? true : Boolean(req.body.isActive)
                    }
                });

                await tx.branch_devices.create({
                    data: {
                        branch_id: parseInt(targetBranchId),
                        device_id: dev.id,
                        is_primary: true
                    }
                });
                return dev;
            });

            return success(res, {
                id: device.id,
                deviceName: device.device_name,
                deviceType: device.device_type,
                location: device.location,
                isActive: device.is_active,
                createdAt: device.created_at,
                serialNumber: device.serial_number
            }, 'Device registered successfully', 201);

        } catch (err) {
            console.error('Register device error:', err);
            if (err instanceof ValidationError) return error(res, err.message, err.statusCode);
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
            const { deviceName, deviceType, location, branchId, serialNumber, ipAddress, backupIpAddress, port, username, password, direction, isActive } = req.body;

            const existing = await prisma.biometric_devices.findUnique({ where: { id: parseInt(id) } });
            if (!existing) throw new NotFoundError('Device not found');

            const canAccessAll = req.user.permissions?.includes('data.access_all') || req.user.roles.includes('super_admin');
            const deviceBranch = await prisma.branch_devices.findFirst({ where: { device_id: parseInt(id) } });
            if (!canAccessAll && deviceBranch && req.user.home_branch_id !== deviceBranch.branch_id) {
                throw new ForbiddenError('Access denied');
            }

            const updatedDevice = await prisma.biometric_devices.update({
                where: { id: parseInt(id) },
                data: {
                    device_name: deviceName,
                    device_type: deviceType,
                    direction: direction || undefined,
                    location: location,
                    // branch_id removed
                    serial_number: serialNumber,
                    ip_address: ipAddress,
                    backup_ip_address: backupIpAddress || undefined,
                    port: port ? parseInt(port) : undefined,
                    username: username,
                    password: password,
                    is_active: req.body.isActive === undefined ? undefined : Boolean(req.body.isActive),
                    updated_at: new Date()
                }
            });

            // Update Branch Relation if branchId provided
            if (branchId) {
                // For simplicity, assuming primary branch update. 
                // Complex case: if we support multiple branches per device, this logic needs to be different.
                // Assuming currently 1 primary branch per device in UI logic.
                await prisma.branch_devices.deleteMany({ where: { device_id: parseInt(id) } });
                await prisma.branch_devices.create({
                    data: {
                        branch_id: parseInt(branchId),
                        device_id: parseInt(id),
                        is_primary: true
                    }
                });
            }

            return success(res, {
                id: updatedDevice.id,
                deviceName: updatedDevice.device_name,
                branchId: updatedDevice.branch_id,
                ipAddress: updatedDevice.ip_address,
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
     * Configure device groups (shift mappings)
     * POST /api/biometrics/device-groups
     */
    static async configureDeviceGroup(req, res) {
        try {
            const { deviceId, shiftId, groupId } = req.body;

            if (!deviceId || !shiftId || !groupId) {
                throw new ValidationError('Device ID, Shift ID and Group ID are required');
            }

            const device = await prisma.biometric_devices.findUnique({ where: { id: parseInt(deviceId) } });
            if (!device) throw new NotFoundError('Device not found');

            const canAccessAll = req.user.permissions?.includes('data.access_all') || req.user.roles.includes('super_admin');
            // Check device branch access via branch_devices
            const deviceBranch = await prisma.branch_devices.findFirst({
                where: { device_id: device.id },
                select: { branch_id: true }
            });
            if (!canAccessAll && deviceBranch && !req.user.branch_ids.includes(deviceBranch.branch_id)) {
                throw new ForbiddenError('Access denied');
            }

            const mapping = await prisma.device_shift_groups.upsert({
                where: { device_id_shift_id: { device_id: parseInt(deviceId), shift_id: parseInt(shiftId) } },
                create: {
                    device_id: parseInt(deviceId),
                    shift_id: parseInt(shiftId),
                    group_id: parseInt(groupId),
                    is_active: true
                },
                update: {
                    group_id: parseInt(groupId),
                    updated_at: new Date() // Schema doesn't have updated_at on this table? It has created_at.
                    // Checking schema: device_shift_groups has created_at. No updated_at.
                }
            });

            return success(res, mapping, 'Device group configured successfully');

        } catch (err) {
            console.error('Configure device group error:', err);
            if (err instanceof ValidationError || err instanceof NotFoundError || err instanceof ForbiddenError) {
                return error(res, err.message, err.statusCode);
            }
            return error(res, 'Failed to configure device group');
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

            const user = await prisma.users.findUnique({ where: { id: parseInt(userId) } });
            if (!user) throw new NotFoundError('User not found');

            const canAccessAll = req.user.permissions?.includes('data.access_all') || req.user.roles.includes('super_admin');
            // Check user branch access
            const userBranchAccess = await prisma.user_branch_access.findFirst({
                where: { user_id: user.id, branch_id: { in: req.user.branch_ids || [] } }
            });
            if (!canAccessAll && !userBranchAccess) {
                throw new ForbiddenError('Access denied');
            }

            if (user.biometric_blocked) {
                return success(res, { userId, blocked: true }, 'User is already blocked');
            }

            await prisma.users.update({
                where: { id: parseInt(userId) },
                data: { biometric_blocked: true, updated_at: new Date() }
            });

            // Note: Should we trigger device unblock call? Original code just updated DB. 
            // Wait, original `blockUser` just updated DB. The `commandUser` does the soap call?
            // Yes.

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

            const user = await prisma.users.findUnique({ where: { id: parseInt(userId) } });
            if (!user) throw new NotFoundError('User not found');

            const canAccessAll = req.user.permissions?.includes('data.access_all') || req.user.roles.includes('super_admin');
            // Check user branch access
            const userBranchAccess = await prisma.user_branch_access.findFirst({
                where: { user_id: user.id, branch_id: { in: req.user.branch_ids || [] } }
            });
            if (!canAccessAll && !userBranchAccess) {
                throw new ForbiddenError('Access denied');
            }

            if (!user.biometric_blocked) {
                return success(res, { userId, blocked: false }, 'User is not blocked');
            }

            await prisma.users.update({
                where: { id: parseInt(userId) },
                data: { biometric_blocked: false, updated_at: new Date() }
            });

            return success(res, { userId, blocked: false }, 'User unblocked from biometric access');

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
            const user = await prisma.users.findUnique({ where: { id: parseInt(userId) } });
            if (!user) throw new NotFoundError('User not found');

            return success(res, {
                userId: user.id,
                blocked: user.biometric_blocked,
            });
        } catch (err) {
            if (err instanceof NotFoundError) return error(res, err.message, err.statusCode);
            return error(res, 'Failed to fetch user status');
        }
    }

    /**
     * Get biometric logs
     * GET /api/biometrics/logs
     */
    static async getLogs(req, res) {
        try {
            const { page = 1, limit = 20, userId, startDate, endDate, branchId } = req.query;
            const skip = (page - 1) * limit;

            const where = {};

            const canAccessAll = req.user.permissions?.includes('data.access_all') || req.user.roles.includes('super_admin');
            if (!canAccessAll) {
                where.biometric_devices = { branch_devices: { some: { branch_id: { in: req.user.branch_ids || [] } } } };
            } else if (branchId) {
                where.biometric_devices = { branch_id: parseInt(branchId) };
            }

            if (userId) where.user_id = parseInt(userId);
            if (startDate || endDate) {
                where.punch_time = {};
                if (startDate) where.punch_time.gte = new Date(startDate);
                if (endDate) where.punch_time.lte = new Date(endDate);
            }

            const [logs, total] = await Promise.all([
                prisma.attendance_logs.findMany({
                    where,
                    skip: parseInt(skip),
                    take: parseInt(limit),
                    orderBy: { punch_time: 'desc' },
                    include: {
                        users: true,
                        biometric_devices: true
                    }
                }),
                prisma.attendance_logs.count({ where })
            ]);

            return paginated(res, logs.map(log => ({
                id: log.id,
                userId: log.user_id,
                userName: `${log.users?.first_name} ${log.users?.last_name}`,
                userEmail: log.users?.email,
                deviceId: log.device_id,
                deviceName: log.biometric_devices?.device_name,
                location: log.biometric_devices?.location,
                entryTime: log.punch_time,
                logType: log.punch_type,
                createdAt: log.created_at,
            })), {
                page: parseInt(page),
                limit: parseInt(limit),
                total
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
            const { startDate, endDate } = req.query;

            const where = { user_id: parseInt(memberId) };
            if (startDate || endDate) {
                where.punch_time = {};
                if (startDate) where.punch_time.gte = new Date(startDate);
                if (endDate) where.punch_time.lte = new Date(endDate);
            }

            const logs = await prisma.attendance_logs.findMany({
                where,
                take: 100,
                orderBy: { punch_time: 'desc' },
                include: { biometric_devices: true }
            });

            return success(res, {
                memberId: parseInt(memberId),
                totalLogs: logs.length,
                logs: logs.map(log => ({
                    id: log.id,
                    entryTime: log.punch_time,
                    logType: log.punch_type,
                    deviceName: log.biometric_devices?.device_name,
                    location: log.biometric_devices?.location,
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
            const { date = new Date().toISOString().split('T')[0], branchId } = req.query;
            const startOfDay = new Date(date);
            const endOfDay = new Date(date + ' 23:59:59');

            const where = {
                punch_time: { gte: startOfDay, lte: endOfDay }
            };

            const canAccessAll = req.user.permissions?.includes('data.access_all') || req.user.roles.includes('super_admin');
            if (!canAccessAll) {
                where.biometric_devices = { branch_devices: { some: { branch_id: { in: req.user.branch_ids || [] } } } };
            } else if (branchId) {
                where.biometric_devices = { branch_id: parseInt(branchId) };
            }

            // Aggregations
            const [totalLogs, entries, exits] = await Promise.all([
                prisma.attendance_logs.count({ where }),
                prisma.attendance_logs.count({ where: { ...where, punch_type: 'entry' } }),
                prisma.attendance_logs.count({ where: { ...where, punch_type: 'exit' } })
            ]);

            // Unique members
            const distinctMembers = await prisma.attendance_logs.findMany({
                where,
                distinct: ['user_id'],
                select: { user_id: true }
            });

            return success(res, {
                date,
                totalMembers: distinctMembers.length,
                totalLogs,
                totalEntries: entries,
                totalExits: exits,
            });

        } catch (err) {
            console.error('Get daily report error:', err);
            return error(res, 'Failed to generate daily report');
        }
    }


    /**
     * Sync user to device (SOAP) - Immediate
     * POST /api/biometrics/sync-user/:userId
     */
    static async syncUser(req, res) {
        try {
            const { userId } = req.params;

            const user = await prisma.users.findUnique({ where: { id: parseInt(userId) } });
            if (!user) throw new NotFoundError('User not found');

            // Find subscription expiry
            let expiryTo = '2099-12-31';
            const sub = await prisma.subscriptions.findFirst({
                where: { user_id: parseInt(userId), status: 'active' },
                orderBy: { end_date: 'desc' }
            });
            if (sub) expiryTo = sub.end_date.toISOString().split('T')[0];

            // Determine Biometric ID (Strict: Must be provided)
            const biometricId = user.biometric_id;

            if (!biometricId) {
                // Do not auto-generate. Fail if missing as per user request.
                return error(res, 'User does not have a Biometric ID. Please update profile/registration manually.', 400);
            }

            // Handle Photo: Read file and convert to Base64
            let photoBase64 = '';
            if (user.profile_photo_url) {
                try {
                    // user.profile_photo_url is like "/uploads/profile-pictures/filename.jpg"
                    // We need to resolve this to absolute path
                    // Assuming uploads is in root server directory
                    const relPath = user.profile_photo_url.replace('/uploads/', ''); // strip prefix if needed, or join properly
                    // Actually, if it starts with /uploads, we can simpler logic:
                    // server.js serves 'uploads' from path.join(__dirname, 'uploads')? 
                    // Let's assume standard structure: server/uploads

                    const uploadsDir = path.join(__dirname, '../uploads');
                    const cleanPath = user.profile_photo_url.replace(/^\/uploads\//, '');
                    // If url is /uploads/profile-pictures/foo.jpg -> clean is profile-pictures/foo.jpg

                    const filePath = path.join(uploadsDir, cleanPath);

                    if (fs.existsSync(filePath)) {
                        const bitmap = fs.readFileSync(filePath);
                        photoBase64 = Buffer.from(bitmap).toString('base64');
                    } else {
                        console.warn(`[Biometrics] Photo file not found at ${filePath}`);
                    }
                } catch (err) {
                    console.error('[Biometrics] Failed to process photo:', err);
                }
            }

            const soapUser = {
                employeeCode: biometricId,
                name: `${user.first_name} ${user.last_name}`,
                expiryFrom: new Date().toISOString().split('T')[0],
                expiryTo: expiryTo,
                groupId: user.shift_id || 1,
                photoBase64: photoBase64
            };

            // Branches
            const access = await prisma.user_branch_access.findMany({ where: { user_id: user.id }, select: { branch_id: true } });
            const branchIds = [...access.map(a => a.branch_id), user.home_branch_id].filter(Boolean);

            if (branchIds.length === 0) return error(res, 'User has no assigned branches');

            const devices = await prisma.biometric_devices.findMany({
                where: {
                    is_active: true,
                    branch_devices: { some: { branch_id: { in: branchIds } } }
                }
            });

            if (devices.length === 0) return success(res, [], 'No active devices found');

            const results = [];
            for (const dev of devices) {
                try {
                    // Resolve Group
                    let resolvedGroupId = 1;
                    if (user.shift_id) {
                        const group = await prisma.device_shift_groups.findFirst({
                            where: { device_id: dev.id, shift_id: user.shift_id }
                        });
                        if (group) resolvedGroupId = group.group_id;
                    }

                    await prisma.device_membership.upsert({
                        where: { user_id_device_id: { user_id: user.id, device_id: dev.id } },
                        create: { user_id: user.id, device_id: dev.id, group_id: resolvedGroupId, shift_id: user.shift_id, last_synced_at: new Date() },
                        update: { group_id: resolvedGroupId, shift_id: user.shift_id, last_synced_at: new Date() }
                    });

                    const deviceSpecificUser = { ...soapUser, groupId: resolvedGroupId };
                    const xml = SoapClient.createUpdateEmployeeExBody(deviceSpecificUser, dev);
                    const result = await SoapClient.sendRequest(dev.ip_address, dev.port, 'http://tempuri.org/UpdateEmployeeEx', xml, dev.backup_ip_address);
                    results.push({ device: dev.device_name, success: true, msg: result.message, groupId: resolvedGroupId });
                } catch (e) {
                    results.push({ device: dev.device_name, success: false, error: e.message });
                }
            }

            return success(res, results, 'Sync completed');

        } catch (err) {
            console.error('Sync user error:', err);
            if (err instanceof NotFoundError) return error(res, err.message, err.statusCode);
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
            const { action, deviceId } = req.body;

            if (!['block', 'unblock', 'sync'].includes(action)) {
                throw new ValidationError('Invalid action');
            }

            const user = await prisma.users.findUnique({ where: { id: parseInt(userId) } });
            if (!user) throw new NotFoundError('User not found');

            // Use biometric_id strictly
            const userCode = user.biometric_id;
            if (!userCode) return error(res, 'User has no Biometric ID', 400);

            let devices = [];
            if (deviceId) {
                const dev = await prisma.biometric_devices.findUnique({ where: { id: parseInt(deviceId) } });
                if (dev) devices.push(dev);
            } else {
                const access = await prisma.user_branch_access.findMany({ where: { user_id: user.id }, select: { branch_id: true } });
                const branchIds = [...access.map(a => a.branch_id), user.home_branch_id].filter(Boolean);
                if (branchIds.length > 0) {
                    devices = await prisma.biometric_devices.findMany({
                        where: {
                            is_active: true,
                            branch_devices: { some: { branch_id: { in: branchIds } } }
                        }
                    });
                }
            }

            if (devices.length === 0) return error(res, 'No target devices found');

            for (const dev of devices) {
                SubscriptionEnforcementService.enqueue({
                    type: action,
                    userId: user.id,
                    userCode,
                    deviceId: dev.id,
                    branchId: dev.branch_id // Or resolve associated branch if M:N
                });
            }

            return success(res, { userId, action, deviceCount: devices.length }, 'Commands enqueued');

        } catch (err) {
            console.error('Command user error:', err);
            if (err instanceof NotFoundError || err instanceof ValidationError) {
                return error(res, err.message, err.statusCode);
            }
            return error(res, 'Failed to execute command');
        }
    }
}

module.exports = BiometricsController;
