const cron = require('node-cron');
const prisma = require('../config/prismaClient');
const SubscriptionEnforcementService = require('../services/SubscriptionEnforcementService');

/**
 * ShiftEnforcementJob
 * Runs periodically to Block/Unblock users based on their assigned shift time.
 * Enforces "Wall Clock" timing (ignoring date, comparing HH:mm in Gym's Timezone).
 */
class ShiftEnforcementJob {
    init() {
        // Run every 2 minutes
        cron.schedule('*/2 * * * *', async () => {
            console.log('⏰ Starting Shift Enforcement Check...');
            await this.enforceShifts();
        });
        console.log('✅ Shift Enforcement Job initialized (Every 2 mins)');
    }

    async enforceShifts() {
        try {
            // 1. Get Current Time in Gym's Timezone (e.g., IST)
            // Ideally, timezone should be configurable. Defaulting to 'Asia/Kolkata' or system local
            const timeZone = process.env.GYM_TIMEZONE || 'Asia/Kolkata';
            const now = new Date();
            const localTimeStr = now.toLocaleTimeString('en-US', { timeZone, hour12: false, hour: '2-digit', minute: '2-digit' });
            const [currentHours, currentMinutes] = localTimeStr.split(':').map(Number);
            const currentTotalMinutes = (currentHours * 60) + currentMinutes;

            console.log(`[ShiftEnforce] Current Time (${timeZone}): ${localTimeStr} (${currentTotalMinutes} mins)`);

            // 2. Fetch Users with Shifts and Active Subscriptions (Members only?)
            // We usually only enforce this for Members. Employees might have different rules.
            const users = await prisma.users.findMany({
                where: {
                    user_roles: {
                        some: {
                            roles: {
                                name: 'member'
                            }
                        }
                    },
                    is_active: true,
                    shift_id: { not: null },
                    subscriptions: {
                        some: { status: { in: ['active', 'upcoming'] } } // Enforce for active and upcoming members
                    }
                },
                include: {
                    shifts: true,
                    // Get device access info
                    user_branch_access: true
                }
            });

            console.log(`[ShiftEnforce] Checking shifts for ${users.length} members...`);

            for (const user of users) {
                if (!user.shifts) continue;

                // 3. Parse Shift Times (Treat as Wall Clock)
                // user.shifts.start_time is a Date object (e.g., 1970-01-01T05:00:00.000Z)
                // We use UTC methods to extract the raw stored digits "05:00"
                const shiftStart = new Date(user.shifts.start_time);
                const startTotalMinutes = (shiftStart.getUTCHours() * 60) + shiftStart.getUTCMinutes();

                const shiftEnd = new Date(user.shifts.end_time);
                let endTotalMinutes = (shiftEnd.getUTCHours() * 60) + shiftEnd.getUTCMinutes();

                // Handle overnight shifts (e.g., 22:00 to 05:00)
                // If End < Start, it implies next day, but comparison needs care based on "Now"
                const isOvernight = endTotalMinutes < startTotalMinutes;

                let isInsideShift = false;
                if (isOvernight) {
                    // Inside if: (Now >= Start) OR (Now <= End)
                    isInsideShift = (currentTotalMinutes >= startTotalMinutes) || (currentTotalMinutes <= endTotalMinutes);
                } else {
                    // Standard: Start <= Now <= End
                    isInsideShift = (currentTotalMinutes >= startTotalMinutes) && (currentTotalMinutes <= endTotalMinutes);
                }

                // Allow a buffer? e.g., 15 mins before/after
                // For now, strict.

                // 4. Decide Action: Block if OUTSIDE, Unblock if INSIDE
                // We need to check current state on devices to avoid swamping the queue
                // We'll iterate all relevant devices
                const branchIds = user.user_branch_access.map(uba => uba.branch_id);

                const devices = await prisma.biometric_devices.findMany({
                    where: {
                        is_active: true,
                        branch_devices: { some: { branch_id: { in: branchIds } } }
                    },
                    include: { branch_devices: { where: { branch_id: { in: branchIds } } } }
                });

                for (const dev of devices) {
                    const membership = await prisma.device_membership.findUnique({
                        where: {
                            user_id_device_id: { user_id: user.id, device_id: dev.id }
                        }
                    });

                    // Current State
                    const isCurrentlyBlocked = membership?.is_blocked ?? false; // Default valid if not found? Assume not present.

                    if (isInsideShift && isCurrentlyBlocked) {
                        // User is INSIDE shift but BLOCKED -> UNBLOCK
                        console.log(`[ShiftEnforce] ✅ Unblocking User ${user.university_code} (Shift: ${startTotalMinutes}-${endTotalMinutes} vs Now: ${currentTotalMinutes})`);
                        SubscriptionEnforcementService.enqueue({
                            type: 'unblock',
                            userId: user.id,
                            userCode: user.university_code || user.sponsor_employee_code,
                            deviceId: dev.id,
                            branchId: dev.branch_devices[0]?.branch_id
                        });
                    } else if (!isInsideShift && !isCurrentlyBlocked) {
                        // User is OUTSIDE shift but ACTIVE -> BLOCK
                        console.log(`[ShiftEnforce] ⛔ Blocking User ${user.university_code} (Shift: ${startTotalMinutes}-${endTotalMinutes} vs Now: ${currentTotalMinutes})`);
                        SubscriptionEnforcementService.enqueue({
                            type: 'block',
                            userId: user.id,
                            userCode: user.university_code || user.sponsor_employee_code,
                            deviceId: dev.id,
                            branchId: dev.branch_devices[0]?.branch_id
                        });
                    }
                }
            }

        } catch (err) {
            console.error('[ShiftEnforce Error]', err);
        }
    }
}

module.exports = new ShiftEnforcementJob();
