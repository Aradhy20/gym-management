require('dotenv').config({ path: '../.env' });
const prisma = require('../config/prismaClient');

async function getRawLog() {
    try {
        console.log('Searching database for user 44824...');

        // 1. Find User ID
        const user = await prisma.users.findFirst({
            where: { university_code: '44824' }
        });

        if (!user) {
            console.log('User with university_code 44824 not found in database.');
            return;
        }

        console.log(`Found User: ${user.first_name} ${user.last_name} (ID: ${user.id})`);

        // 2. Fetch Latest Log
        const log = await prisma.attendance_logs.findFirst({
            where: { user_id: user.id },
            orderBy: { punch_time: 'desc' }
        });

        if (!log) {
            console.log('No attendance logs found in database for this user.');
            return;
        }

        console.log('\n--- Latest Log Details ---');
        console.log(`Punch Time: ${log.punch_time}`);
        console.log(`Punch Type: ${log.punch_type}`);
        console.log('\n--- RAW DATA FROM MACHINE ---');
        console.log(log.raw_data);

    } catch (e) {
        console.error('Error:', e);
    } finally {
        await prisma.$disconnect();
    }
}

getRawLog();
