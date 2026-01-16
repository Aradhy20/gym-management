const { PrismaClient } = require('@prisma/client');

const prisma = new PrismaClient();

async function main() {
    console.log('🔧 Assigning permissions to super_admin role...');

    // Get super_admin role
    const superAdminRole = await prisma.roles.findUnique({
        where: { name: 'super_admin' }
    });

    if (!superAdminRole) {
        console.error('❌ super_admin role not found!');
        return;
    }

    // Define all permissions that should exist
    const permissionsToCreate = [
        { slug: 'data.access_all', description: 'Access all data across all branches' },
        { slug: 'member.create', description: 'Create new members' },
        { slug: 'member.read', description: 'View members' },
        { slug: 'member.update', description: 'Update member information' },
        { slug: 'member.delete', description: 'Delete members' },
        { slug: 'employee.create', description: 'Create new employees' },
        { slug: 'employee.read', description: 'View employees' },
        { slug: 'employee.update', description: 'Update employee information' },
        { slug: 'employee.delete', description: 'Delete employees' },
        { slug: 'package.create', description: 'Create new packages' },
        { slug: 'package.read', description: 'View packages' },
        { slug: 'package.update', description: 'Update packages' },
        { slug: 'package.delete', description: 'Delete packages' },
        { slug: 'subscription.create', description: 'Create subscriptions' },
        { slug: 'subscription.read', description: 'View subscriptions' },
        { slug: 'subscription.update', description: 'Update subscriptions' },
        { slug: 'subscription.delete', description: 'Delete subscriptions' },
        { slug: 'invoice.create', description: 'Create invoices' },
        { slug: 'invoice.read', description: 'View invoices' },
        { slug: 'invoice.update', description: 'Update invoices' },
        { slug: 'invoice.delete', description: 'Delete invoices' },
        { slug: 'report.view', description: 'View reports' },
        { slug: 'shift.manage', description: 'Manage shifts' },
        { slug: 'biometric.manage', description: 'Manage biometric devices' },
        { slug: 'branch.read', description: 'View branches' },
        { slug: 'branch.create', description: 'Create branches' },
        { slug: 'branch.update', description: 'Update branches' },
        { slug: 'branch.delete', description: 'Delete branches' },
    ];

    // Create permissions if they don't exist
    for (const perm of permissionsToCreate) {
        try {
            await prisma.permissions.upsert({
                where: { slug: perm.slug },
                update: { description: perm.description },
                create: perm
            });
        } catch (error) {
            console.log(`  Skipping ${perm.slug} (already exists)`);
        }
    }

    console.log(`✅ Created/verified ${permissionsToCreate.length} permissions`);

    // Get all permissions
    const allPermissions = await prisma.permissions.findMany();

    // Assign all permissions to super_admin role
    let assignedCount = 0;
    for (const permission of allPermissions) {
        try {
            const existing = await prisma.role_permissions.findUnique({
                where: {
                    role_id_permission_id: {
                        role_id: superAdminRole.id,
                        permission_id: permission.id
                    }
                }
            });

            if (!existing) {
                await prisma.role_permissions.create({
                    data: {
                        role_id: superAdminRole.id,
                        permission_id: permission.id
                    }
                });
                assignedCount++;
            }
        } catch (error) {
            console.log(`  Skipping permission ${permission.slug} (already assigned)`);
        }
    }

    console.log(`✅ Assigned ${assignedCount} new permissions to super_admin role`);
    console.log(`   Total permissions: ${allPermissions.length}`);
    console.log('');
    console.log('🎉 Super admin now has full permissions!');
    console.log('   Please logout and login again to refresh permissions.');
}

main()
    .catch((e) => {
        console.error('❌ Error:', e);
        process.exit(1);
    })
    .finally(async () => {
        await prisma.$disconnect();
    });
