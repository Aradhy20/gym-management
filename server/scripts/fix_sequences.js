const { PrismaClient } = require('@prisma/client');

const prisma = new PrismaClient();

async function fixSequences() {
    console.log('🔧 Fixing database sequences...');

    try {
        const tables = [
            'users',
            'gym_branches',
            'roles',
            'permissions',
            'biometric_devices',
            'packages',
            'subscriptions',
            'invoices',
            'payments',
            'shifts',
            'taxes',
            'diet_plans',
            'workout_plans',
            'food_library',
            'exercise_library'
        ];

        for (const table of tables) {
            try {
                await prisma.$executeRawUnsafe(
                    `SELECT setval(pg_get_serial_sequence('${table}', 'id'), COALESCE((SELECT MAX(id) FROM ${table}), 1))`
                );
                console.log(`✅ Fixed sequence for ${table}`);
            } catch (err) {
                console.log(`⚠️  Skipped ${table}: ${err.message}`);
            }
        }

        console.log('✅ All sequences fixed');
    } catch (error) {
        console.error('❌ Error:', error.message);
    } finally {
        await prisma.$disconnect();
    }
}

fixSequences();
