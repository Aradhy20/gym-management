require('dotenv').config({ path: '../.env' });
const prisma = require('../config/prismaClient');

async function clearLogs() {
    try {
        console.log('--- Clearing ALL Attendance Logs ---');

        // 1. Delete All Logs
        const deleted = await prisma.attendance_logs.deleteMany({});
        console.log(`Deleted ${deleted.count} log entries.`);

        // 2. Reset Device Last Sync Time (to 7 days ago)
        const date7DaysAgo = new Date();
        date7DaysAgo.setDate(date7DaysAgo.getDate() - 7);

        console.log(`Resetting active devices 'last_sync_time' to: ${date7DaysAgo.toISOString()}`);

        const updated = await prisma.biometric_devices.updateMany({
            where: { is_active: true },
            data: { last_sync_time: date7DaysAgo }
        });

        console.log(`Updated ${updated.count} devices.`);
        console.log('Done! All logs cleared. Please click "Sync Now" to re-fetch correctly matched data.');

    } catch (e) {
        console.error('Error:', e);
    } finally {
        await prisma.$disconnect();
    }
}

clearLogs();
