// Mock axios BEFORE any other imports
jest.mock('axios');

const { PrismaClient } = require('@prisma/client');
const path = require('path');
require('dotenv').config({ path: path.join(__dirname, '../.env.test'), override: true });

// Safety checks
if (process.env.NODE_ENV !== 'test') {
    throw new Error('❌ Tests can only run in test environment! Set NODE_ENV=test');
}

if (!process.env.DATABASE_URL || !process.env.DATABASE_URL.includes('test')) {
    throw new Error('❌ Test database must have "test" in the name! Check .env.test');
}

const prisma = new PrismaClient();

// Global test setup
beforeAll(async () => {
    console.log('🔧 Setting up test database...');

    // Ensure database is clean
    await cleanDatabase();

    // Run migrations
    const { execSync } = require('child_process');
    execSync('npx prisma db push --skip-generate', {
        stdio: 'inherit',
        env: { ...process.env, DATABASE_URL: process.env.DATABASE_URL }
    });

    console.log('✅ Test database ready');
});

// Clean database after all tests
afterAll(async () => {
    console.log('🧹 Cleaning up test database...');
    try {
        await cleanDatabase();
        await prisma.$disconnect();
        console.log('✅ Cleanup complete');
    } catch (error) {
        console.error('Cleanup error:', error);
        await prisma.$disconnect();
    }
}, 10000); // 10 second timeout for cleanup

// Helper function to clean all tables
async function cleanDatabase() {
    const tables = [
        'payments',
        'invoices',
        'subscription_freezes',
        'subscriptions',
        'packages',
        'attendance_logs',
        'device_membership',
        'user_roles',
        'user_branch_access',
        'user_branches',
        'users',
        'biometric_devices',
        'branch_devices',
        'gym_branches',
        'roles',
        'permissions',
        'role_permissions',
    ];

    for (const table of tables) {
        try {
            await prisma.$executeRawUnsafe(`TRUNCATE TABLE "${table}" CASCADE;`);
        } catch (error) {
            // Table might not exist yet, ignore
        }
    }
}

// Export for use in tests
global.prisma = prisma;
global.cleanDatabase = cleanDatabase;
