require('dotenv').config({ path: '../.env' });
const prisma = require('../config/prismaClient');

const AttendanceService = require('../services/AttendanceService');

async function resetSync() {
    try {
        console.log('--- Resetting Sync for User 44824 ---');

        // 1. Find User
        const user = await prisma.users.findFirst({
            where: { university_code: '44824' }
        });

        if (!user) {
            console.log('User 44824 not found.');
            return;
        }

        // 2. Delete Logs for this user
        console.log(`Deleting attendance logs for user: ${user.first_name} ${user.last_name}...`);
        const deleted = await prisma.attendance_logs.deleteMany({
            where: { user_id: user.id }
        });
        console.log(`Deleted ${deleted.count} logs.`);

        // 3. Reset Device Last Sync Time (to 7 days ago)
        const date7DaysAgo = new Date();
        date7DaysAgo.setDate(date7DaysAgo.getDate() - 7);

        console.log(`Resetting active devices 'last_sync_time' to: ${date7DaysAgo.toISOString()}`);

        const updated = await prisma.biometric_devices.updateMany({
            where: { is_active: true },
            data: { last_sync_time: date7DaysAgo }
        });

        console.log(`Updated ${updated.count} devices.`);

        // 4. Force Sync Immediately
        console.log('--- Triggering Immediate Sync ---');
        const results = await AttendanceService.syncAllDevices();
        console.log('Sync Results:', JSON.stringify(results, null, 2));

        console.log('Done! Check the logs table now.');

    } catch (e) {
        console.error('Error:', e);
    } finally {
        await prisma.$disconnect();
    }
}

resetSync();
