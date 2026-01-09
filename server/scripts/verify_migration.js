const { PrismaClient } = require('@prisma/client');
const prisma = new PrismaClient();

async function verify() {
    console.log('🔍 Verifying schema changes...');
    try {
        // Check if we can query the new field
        // Since it's nullable, existing users should have null.
        // We'll trust Prisma Client's generated types if we can fetch user.

        // We can also query raw SQL to check column existence to be sure
        const result = await prisma.$queryRaw`
      SELECT column_name 
      FROM information_schema.columns 
      WHERE table_name = 'users' AND column_name = 'auth_user_id';
    `;

        if (result.length > 0) {
            console.log('✅ Column `auth_user_id` exists in `users` table.');
        } else {
            console.error('❌ Column `auth_user_id` NOT found in `users` table.');
        }

        // Verify data count
        const userCount = await prisma.users.count();
        console.log(`✅ Users count: ${userCount}`);

        const branchCount = await prisma.gym_branches.count();
        console.log(`✅ Branches count: ${branchCount}`);

    } catch (error) {
        console.error('Verification failed:', error);
    } finally {
        await prisma.$disconnect();
    }
}

verify();
