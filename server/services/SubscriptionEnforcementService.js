const pool = require('../config/db');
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
        const { type, userId, userCode, deviceId, branchId } = cmd;

        // Fetch device details including auth
        const devRes = await pool.query('SELECT * FROM biometric_devices WHERE id = $1', [deviceId]);
        if (devRes.rows.length === 0) throw new Error(`Device ${deviceId} not found`);
        const device = devRes.rows[0];
        console.log('[DEBUG] Device Details in Service:', JSON.stringify(device));

        let soapBody;
        let actionUrl;

        if (type === 'sync') {
            // Need full user details for Sync
            // We fetch fresh from DB to be sure
            const userRes = await pool.query('SELECT * FROM users WHERE id = $1', [userId]);
            if (userRes.rows.length === 0) return; // User gone?
            const user = userRes.rows[0];

            // Resolve Group ID for this device
            const groupRes = await pool.query(
                'SELECT group_id FROM device_shift_groups WHERE device_id = $1 AND shift_id = $2',
                [device.id, user.shift_id]
            );
            const resolvedGroupId = groupRes.rows.length > 0 ? groupRes.rows[0].group_id : 1;

            // Dynamic Expiry Logic
            let expiryTo = '2099-12-31';
            if (user.role === 'member') {
                const subRes = await pool.query(
                    `SELECT end_date FROM subscriptions WHERE user_id = $1 AND status = 'active' ORDER BY end_date DESC LIMIT 1`,
                    [userId]
                );
                if (subRes.rows.length > 0) {
                    expiryTo = subRes.rows[0].end_date.toISOString().split('T')[0];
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
            await pool.query(
                `INSERT INTO device_membership (user_id, device_id, group_id, shift_id, last_synced_at)
                  VALUES ($1, $2, $3, $4, NOW())
                  ON CONFLICT (user_id, device_id) 
                  DO UPDATE SET group_id = $3, shift_id = $4, last_synced_at = NOW()`,
                [userId, device.id, resolvedGroupId, user.shift_id]
            );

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
            await pool.query(
                `INSERT INTO device_membership (user_id, device_id, is_blocked, last_push_result, updated_at)
                  VALUES ($1, $2, $3, 'Success', NOW())
                  ON CONFLICT (user_id, device_id) 
                  DO UPDATE SET is_blocked = $3, last_push_result = 'Success', updated_at = NOW()`,
                [userId, deviceId, isBlocked]
            );
            console.log(`[Device] ${type.toUpperCase()} User ${userCode} on Device ${device.device_name} DONE`);
        }
    }

    /**
     * Nightly check logic
     */
    async checkSubscriptions() {
        try {
            // 1. Find users whose subscription expired YESTERDAY (or are expired and not yet blocked)
            // We'll look for active subscriptions that just ended.
            // Actually, simplified logic: Find all users with NO active subscription
            // AND who are NOT marked as blocked in device_membership.

            /*
              Logic:
              Get all users.
              Check their subscription status.
              If expired -> Ensure blocked on all their branch devices.
              If active -> Ensure unblocked on all their branch devices.
            */

            // This can be heavy, so let's optimize.
            // Find users who EXPIRED yesterday:
            // ending_date < NOW() AND status = 'active'

            // First, update subscription status in DB
            await pool.query(`
                UPDATE subscriptions 
                SET status = 'expired' 
                WHERE end_date < CURRENT_DATE AND status = 'active'
            `);

            // Find all users who are 'expired' or 'cancelled'
            // and act on them.

            const expiredUsers = await pool.query(`
                SELECT u.id, u.university_code as user_code, u.home_branch_id 
                FROM users u
                LEFT JOIN subscriptions s ON u.id = s.user_id AND s.status = 'active'
                WHERE s.id IS NULL AND u.role = 'member' AND u.is_active = true
            `);

            console.log(`[Nightly] Found ${expiredUsers.rows.length} users with no active subscription`);

            for (const user of expiredUsers.rows) {
                // M:N Device Logic
                // 1. Get all branches
                const branchRes = await pool.query(`
                    SELECT branch_id FROM user_branches WHERE user_id = $1
                    UNION
                    SELECT home_branch_id FROM users WHERE id = $1
                `, [user.id]);

                const branchIds = branchRes.rows.filter(r => r.branch_id).map(r => r.branch_id);

                if (branchIds.length === 0) continue;

                // 2. Get all devices
                const devices = await pool.query(`
                    SELECT bd.*, brd.branch_id as associated_branch_id 
                    FROM biometric_devices bd
                    JOIN branch_devices brd ON bd.id = brd.device_id
                    WHERE brd.branch_id = ANY($1::int[]) AND bd.is_active = true
                `, [branchIds]);

                for (const dev of devices.rows) {
                    // Check if already blocked
                    const memCheck = await pool.query(
                        'SELECT is_blocked FROM device_membership WHERE user_id = $1 AND device_id = $2',
                        [user.id, dev.id]
                    );

                    if (memCheck.rows.length === 0 || !memCheck.rows[0].is_blocked) {
                        this.enqueue({
                            type: 'block',
                            userId: user.id,
                            userCode: user.user_code || `MEM${user.id}`,
                            deviceId: dev.id,
                            branchId: dev.associated_branch_id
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
