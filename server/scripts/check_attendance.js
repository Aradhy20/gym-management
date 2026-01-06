const prisma = require('../config/prismaClient');

async function checkAttendance() {
    console.log('--- CHECKING ATTENDANCE RECORDS ---');

    // 1. Get recent attendance logs
    const recentLogs = await prisma.attendance_logs.findMany({
        take: 10,
        orderBy: { punch_time: 'desc' },
        include: { users: { select: { first_name: true, last_name: true } } }
    });

    console.log(`Found ${recentLogs.length} recent attendance records.`);
    recentLogs.forEach(log => {
        console.log(`- User: ${log.users ? log.users.first_name : 'Unknown'} (ID: ${log.user_id}) | Time: ${log.punch_time.toISOString()} | Type: ${log.punch_type}`);
    });

    // 2. Count total records
    const count = await prisma.attendance_logs.count();
    console.log(`\nTotal Attendance Records: ${count}`);

    // 3. Check for specific user from the sync log if visible
    // The previous log showed user IDs like 44634, 44677, 44574. 
    // Let's see if these exist in users table.
    const sampleIds = [44634, 44677];
    const users = await prisma.users.findMany({
        where: { id: { in: sampleIds } }
    });
    console.log(`\nChecking existence of users from raw logs [${sampleIds.join(', ')}]:`);
    console.log(`Found ${users.length} users with these IDs.`);

    console.log('--- CHECK COMPLETE ---');
}

checkAttendance()
    .catch(e => console.error(e))
    .finally(async () => {
        await prisma.$disconnect();
    });
