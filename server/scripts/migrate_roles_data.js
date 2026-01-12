const { PrismaClient } = require('@prisma/client');
const prisma = new PrismaClient();

async function migrateRoles() {
    console.log('🔄 Starting role migration...');

    try {
        // 1. Fetch all Roles to build a lookup map
        const roles = await prisma.roles.findMany();
        const rolesMap = {};
        roles.forEach(r => {
            rolesMap[r.name] = r.id; // e.g., 'super_admin': 1
        });
        console.log(`✅ Loaded ${roles.length} roles.`);

        // 2. Fetch all Users
        // We use raw query or just findMany. Since schema hasn't changed yet, 
        // the generated client still has role and role_id fields.
        const users = await prisma.users.findMany({
            select: {
                id: true,
                email: true,
                role: true,    // Enum
                role_id: true  // Int
            }
        });
        console.log(`analyzing ${users.length} users...`);

        let migratedCount = 0;
        let skippedCount = 0;
        let errorCount = 0;

        for (const user of users) {
            let targetRoleId = user.role_id;

            // Fallback: if no role_id, try to finding ID from role enum string
            if (!targetRoleId && user.role) {
                targetRoleId = rolesMap[user.role];
            }

            if (targetRoleId) {
                try {
                    // Check if already exists
                    const existing = await prisma.user_roles.findUnique({
                        where: {
                            user_id_role_id: {
                                user_id: user.id,
                                role_id: targetRoleId
                            }
                        }
                    });

                    if (!existing) {
                        await prisma.user_roles.create({
                            data: {
                                user_id: user.id,
                                role_id: targetRoleId
                            }
                        });
                        migratedCount++;
                    } else {
                        // Already exists
                        migratedCount++;
                    }
                } catch (err) {
                    console.error(`❌ Failed to migrate user ${user.email} (ID: ${user.id}):`, err.message);
                    errorCount++;
                }
            } else {
                console.warn(`⚠️ User ${user.email} (ID: ${user.id}) has no valid role or role_id. Skipped.`);
                skippedCount++;
            }
        }

        console.log('\n================================');
        console.log('Migration Summary');
        console.log('================================');
        console.log(`Total Users: ${users.length}`);
        console.log(`✅ Migrated: ${migratedCount}`);
        console.log(`⚠️ Skipped:  ${skippedCount}`);
        console.log(`❌ Errors:   ${errorCount}`);
        console.log('================================');

    } catch (err) {
        console.error('Migration failed:', err);
    } finally {
        await prisma.$disconnect();
    }
}

migrateRoles();
