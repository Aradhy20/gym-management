const prisma = require('../config/prismaClient');

async function fixSequences() {
    console.log('STARTING SEQUENCE FIX...');

    const tables = [
        'users',
        'gym_branches',
        'packages',
        'subscriptions',
        'invoices',
        'payments',
        'attendance_logs',
        'biometric_devices',
        'branch_devices',
        'device_membership',
        'device_shift_groups',
        'device_sync_logs',
        'diet_plan_details',
        'diet_plans',
        'exercise_library',
        'food_library',
        'member_diet_assignments',
        'member_workout_assignments',
        'permissions',
        'roles',
        'shifts',
        'subscription_freezes',
        'workout_plan_details',
        'workout_plans'
    ];

    for (const table of tables) {
        try {
            await prisma.$executeRawUnsafe(`SELECT setval(pg_get_serial_sequence('${table}', 'id'), coalesce(max(id)+1, 1), false) FROM "${table}";`);
            console.log(`✅ Fixed sequence for table: ${table}`);
        } catch (err) { // Ignore errors if table doesn't have an ID or sequence
            console.log(`⚠️ Skipped/Error for table ${table}:`, err.message.split('\n')[0]);
        }
    }

    console.log('DONE.');
}

fixSequences()
    .catch(e => console.error(e))
    .finally(async () => {
        await prisma.$disconnect();
    });
