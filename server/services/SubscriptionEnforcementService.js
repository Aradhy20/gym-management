const prisma = require('../config/prismaClient');
const SoapClient = require('../utils/soapClient');
const cron = require('node-cron');

class SubscriptionEnforcementService {
    constructor() {
        this.queue = [];
        this.isProcessing = false;
    }

    /**
     * Initialize the nightly job
     */
    init() {
        // Run every day at 02:00 AM
        cron.schedule('0 2 * * *', async () => {
            console.log('⏰ Starting Nightly Subscription Check...');
            await this.checkSubscriptions();
        });
        console.log('✅ Subscription Enforcement Service initialized (02:00 AM daily)');
    }

    /**
     * Add a command to the sequential queue
     * @param {Object} command - { type: 'block'|'unblock', userId, userCode, deviceId, ... }
     */
    enqueue(command) {
        this.queue.push(command);
        console.log(`[Queue] Added ${command.type} for User ${command.userCode} (Queue size: ${this.queue.length})`);
        this.processQueue();
    }

    /**
     * Process the queue sequentially
     */
    async processQueue() {
        if (this.isProcessing) return;
        this.isProcessing = true;

        while (this.queue.length > 0) {
            const cmd = this.queue.shift();
            try {
                await this.executeCommand(cmd);
                // Wait small delay between commands to be safe
                await new Promise(resolve => setTimeout(resolve, 500));
            } catch (err) {
                console.error(`[Queue Error] Failed to execute ${cmd.type} for ${cmd.userCode}:`, err.message);
                // Optionally retry? For now, just log and continue
            }
        }

        this.isProcessing = false;
        console.log('[Queue] All commands processed');
    }

    /**
     * Execute a single command
     */
    async executeCommand(cmd) {
        const { type, userId, userCode, deviceId } = cmd;

        // Fetch device details including auth
        const device = await prisma.biometric_devices.findUnique({
            where: { id: parseInt(deviceId) }
        });

        if (!device) throw new Error(`Device ${deviceId} not found`);
        console.log('[DEBUG] Device Details in Service:', JSON.stringify(device));

        let soapBody;
        let actionUrl;

        if (type === 'sync') {
            // Need full user details for Sync
            const user = await prisma.users.findUnique({
                where: { id: parseInt(userId) }
            });
            if (!user) return; // User gone?

            // Resolve Group ID for this device
            // Using findFirst as device_shift_groups might not have unique constraint on (device_id, shift_id) in schema, 
            // but logic implies unique combination.
            const group = await prisma.device_shift_groups.findFirst({
                where: {
                    device_id: device.id,
                    shift_id: user.shift_id
                }
            });
            const resolvedGroupId = group ? group.group_id : 1;

            // Dynamic Expiry Logic
            let expiryTo = '2099-12-31';
            // Note: user.id (Int) vs user.role (String)
            // Original code: if (user.role === 'member')
            if (user.role === 'member') {
                const sub = await prisma.subscriptions.findFirst({
                    where: {
                        user_id: user.id,
                        status: 'active'
                    },
                    orderBy: { end_date: 'desc' }
                });

                if (sub) {
                    expiryTo = sub.end_date.toISOString().split('T')[0];
                } else {
                    const yesterday = new Date();
                    yesterday.setDate(yesterday.getDate() - 1);
                    expiryTo = yesterday.toISOString().split('T')[0];
                }
            }

            const soapUser = {
                employeeCode: user.university_code || (user.sponsor_employee_code ? `${user.sponsor_employee_code}-${user.id}` : user.id.toString()),
                name: `${user.first_name} ${user.last_name}`,
                expiryFrom: new Date().toISOString().split('T')[0],
                expiryTo: expiryTo,
                groupId: resolvedGroupId,
                photoBase64: user.profile_photo_url || ''
            };

            // Update local membership
            await prisma.device_membership.upsert({
                where: {
                    user_id_device_id: {
                        user_id: user.id,
                        device_id: device.id
                    }
                },
                create: {
                    user_id: user.id,
                    device_id: device.id,
                    group_id: resolvedGroupId,
                    shift_id: user.shift_id,
                    last_synced_at: new Date()
                },
                update: {
                    group_id: resolvedGroupId,
                    shift_id: user.shift_id,
                    last_synced_at: new Date()
                }
            });

            // Use SetUserInfo for Sync (Ensures visibility)
            actionUrl = 'http://tempuri.org/SetUserInfo';
            soapBody = SoapClient.createSetUserInfoBody(soapUser, device);

        } else {
            // Block/Unblock Logic
            const userObj = { employeeCode: userCode };
            actionUrl = 'http://tempuri.org/BlockUnblockUser';

            if (type === 'block') {
                soapBody = SoapClient.createBlockUnblockBody(userObj, device, true);
            } else if (type === 'unblock') {
                soapBody = SoapClient.createBlockUnblockBody(userObj, device, false);
            } else {
                return;
            }
        }

        const result = await SoapClient.sendRequest(device.ip_address, device.port || 4370, actionUrl, soapBody);

        try {
            const fs = require('fs');
            const path = require('path');
            fs.writeFileSync(path.join(__dirname, '../last_soap_response.json'), JSON.stringify(result, null, 2));
        } catch (ignored) { }

        // Update DB state
        if (result.success) {
            const isBlocked = (type === 'block');
            await prisma.device_membership.upsert({
                where: {
                    user_id_device_id: {
                        user_id: parseInt(userId),
                        device_id: parseInt(deviceId)
                    }
                },
                create: {
                    user_id: parseInt(userId),
                    device_id: parseInt(deviceId),
                    is_blocked: isBlocked,
                    last_push_result: 'Success',
                    updated_at: new Date()
                },
                update: {
                    is_blocked: isBlocked,
                    last_push_result: 'Success',
                    updated_at: new Date()
                }
            });
            // Extract specific response message based on command type
            let responseStatus = 'DONE';
            try {
                const body = result.data['soap:Envelope']['soap:Body'][0];
                if (type === 'block' || type === 'unblock') {
                    const inner = body['BlockUnblockUserResponse'];
                    if (inner && inner[0]) {
                        responseStatus = inner[0]['BlockUnblockUserResult'][0];
                    }
                } else if (type === 'sync') {
                    // Usually SetUserInfoResponse
                    const inner = body['SetUserInfoResponse'];
                    if (inner && inner[0]) {
                        // Some devices return Boolean, some string
                        responseStatus = inner[0]['SetUserInfoResult'] ? inner[0]['SetUserInfoResult'][0] : 'OK';
                    }
                }
            } catch (err) {
                // Keep default if parsing fails
            }

            console.log(`[Device] ${type.toUpperCase()} User ${userCode} on Device ${device.device_name} | Result: ${responseStatus}`);
        }
    }

    /**
     * Nightly check logic
     */
    async checkSubscriptions() {
        try {
            // 1. Activate upcoming subscriptions
            await prisma.subscriptions.updateMany({
                where: {
                    status: 'upcoming',
                    start_date: { lte: new Date() }
                },
                data: { status: 'active' }
            });

            // 2. Update expired subscriptions
            await prisma.subscriptions.updateMany({
                where: {
                    end_date: { lt: new Date() },
                    status: 'active'
                },
                data: {
                    status: 'expired'
                }
            });

            // 3. Find expired users
            // Users who are members, active, and DO NOT have any active subscription
            const expiredUsers = await prisma.users.findMany({
                where: {
                    role: 'member',
                    is_active: true,
                    subscriptions: {
                        none: {
                            status: 'active'
                        }
                    }
                },
                select: {
                    id: true,
                    university_code: true,
                    home_branch_id: true
                }
            });

            console.log(`[Nightly] Found ${expiredUsers.length} users with no active subscription`);

            for (const user of expiredUsers) {
                // 1. Get all branches
                // Using user_branch_access to match MemberController logic
                const accessBranches = await prisma.user_branch_access.findMany({
                    where: { user_id: user.id },
                    select: { branch_id: true }
                });
                const branchIds = accessBranches.map(a => a.branch_id);
                if (user.home_branch_id) branchIds.push(user.home_branch_id);
                const distinctBranchIds = [...new Set(branchIds)];

                if (distinctBranchIds.length === 0) continue;

                // 2. Get all devices
                const devices = await prisma.biometric_devices.findMany({
                    where: {
                        is_active: true,
                        branch_devices: {
                            some: { branch_id: { in: distinctBranchIds } }
                        }
                    },
                    include: {
                        branch_devices: {
                            where: { branch_id: { in: distinctBranchIds } }
                        }
                    }
                });

                for (const dev of devices) {
                    // Check if already blocked
                    const membership = await prisma.device_membership.findUnique({
                        where: {
                            user_id_device_id: {
                                user_id: user.id,
                                device_id: dev.id
                            }
                        },
                        select: { is_blocked: true }
                    });

                    if (!membership || !membership.is_blocked) {
                        const associatedBranchId = dev.branch_devices[0]?.branch_id;
                        this.enqueue({
                            type: 'block',
                            userId: user.id,
                            userCode: user.university_code || `MEM${user.id}`, // Fallback if no code
                            deviceId: dev.id,
                            branchId: associatedBranchId
                        });
                    }
                }
            }
        } catch (err) {
            console.error('[Nightly Check Error]', err);
        }
    }
}

module.exports = new SubscriptionEnforcementService();
