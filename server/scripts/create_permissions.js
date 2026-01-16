const { PrismaClient } = require('@prisma/client');

const prisma = new PrismaClient();

async function main() {
    console.log('========================================');
    console.log('🔧 Creating Permissions and Assigning to Super Admin');
    console.log('========================================\n');

    // Get super_admin role
    const superAdminRole = await prisma.roles.findUnique({
        where: { name: 'super_admin' }
    });

    if (!superAdminRole) {
        console.error('❌ super_admin role not found!');
        console.error('   Please run reset_database.js first');
        return;
    }

    console.log(`✅ Found super_admin role (ID: ${superAdminRole.id})\n`);

    // Define all permissions with resource and action
    const permissionsToCreate = [
        { slug: 'data.access_all', resource: 'data', action: 'access_all', description: 'Access all data across all branches' },
        { slug: 'member.create', resource: 'member', action: 'create', description: 'Create new members' },
        { slug: 'member.read', resource: 'member', action: 'read', description: 'View members' },
        { slug: 'member.update', resource: 'member', action: 'update', description: 'Update member information' },
        { slug: 'member.delete', resource: 'member', action: 'delete', description: 'Delete members' },
        { slug: 'employee.create', resource: 'employee', action: 'create', description: 'Create new employees' },
        { slug: 'employee.read', resource: 'employee', action: 'read', description: 'View employees' },
        { slug: 'employee.update', resource: 'employee', action: 'update', description: 'Update employee information' },
        { slug: 'employee.delete', resource: 'employee', action: 'delete', description: 'Delete employees' },
        { slug: 'package.create', resource: 'package', action: 'create', description: 'Create new packages' },
        { slug: 'package.read', resource: 'package', action: 'read', description: 'View packages' },
        { slug: 'package.update', resource: 'package', action: 'update', description: 'Update packages' },
        { slug: 'package.delete', resource: 'package', action: 'delete', description: 'Delete packages' },
        { slug: 'subscription.create', resource: 'subscription', action: 'create', description: 'Create subscriptions' },
        { slug: 'subscription.read', resource: 'subscription', action: 'read', description: 'View subscriptions' },
        { slug: 'subscription.update', resource: 'subscription', action: 'update', description: 'Update subscriptions' },
        { slug: 'subscription.delete', resource: 'subscription', action: 'delete', description: 'Delete subscriptions' },
        { slug: 'invoice.create', resource: 'invoice', action: 'create', description: 'Create invoices' },
        { slug: 'invoice.read', resource: 'invoice', action: 'read', description: 'View invoices' },
        { slug: 'invoice.update', resource: 'invoice', action: 'update', description: 'Update invoices' },
        { slug: 'invoice.delete', resource: 'invoice', action: 'delete', description: 'Delete invoices' },
        { slug: 'report.view', resource: 'report', action: 'view', description: 'View reports' },
        { slug: 'shift.manage', resource: 'shift', action: 'manage', description: 'Manage shifts' },
        { slug: 'biometric.manage', resource: 'biometric', action: 'manage', description: 'Manage biometric devices' },
        { slug: 'branch.read', resource: 'branch', action: 'read', description: 'View branches' },
        { slug: 'branch.create', resource: 'branch', action: 'create', description: 'Create branches' },
        { slug: 'branch.update', resource: 'branch', action: 'update', description: 'Update branches' },
        { slug: 'branch.delete', resource: 'branch', action: 'delete', description: 'Delete branches' },
    ];

    console.log(`📝 Creating ${permissionsToCreate.length} permissions...\n`);

    // Create permissions
    let createdCount = 0;
    for (const perm of permissionsToCreate) {
        const existing = await prisma.permissions.findUnique({
            where: { slug: perm.slug }
        });

        if (!existing) {
            await prisma.permissions.create({
                data: {
                    slug: perm.slug,
                    resource: perm.resource,
                    action: perm.action,
                    description: perm.description,
                    status: true
                }
            });
            console.log(`   ✓ Created: ${perm.slug}`);
            createdCount++;
        } else {
            console.log(`   - Exists: ${perm.slug}`);
        }
    }

    console.log(`\n✅ Created ${createdCount} new permissions`);
    console.log(`   Total permissions: ${permissionsToCreate.length}\n`);

    // Get all permissions
    const allPermissions = await prisma.permissions.findMany();
    console.log(`📊 Found ${allPermissions.length} total permissions in database\n`);

    // Assign all permissions to super_admin role
    console.log(`🔗 Assigning permissions to super_admin role...\n`);

    let assignedCount = 0;
    for (const permission of allPermissions) {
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
            console.log(`   ✓ Assigned: ${permission.slug}`);
            assignedCount++;
        } else {
            console.log(`   - Already assigned: ${permission.slug}`);
        }
    }

    console.log(`\n✅ Assigned ${assignedCount} new permissions`);
    console.log(`   Total role_permissions: ${allPermissions.length}\n`);

    // Verify
    const rolePerms = await prisma.role_permissions.count({
        where: { role_id: superAdminRole.id }
    });

    console.log('========================================');
    console.log('🎉 COMPLETE!');
    console.log('========================================');
    console.log(`Super Admin Role: ${superAdminRole.name} (ID: ${superAdminRole.id})`);
    console.log(`Total Permissions Assigned: ${rolePerms}`);
    console.log('');
    console.log('⚠️  IMPORTANT: Logout and login again to refresh permissions!');
    console.log('========================================\n');
}

main()
    .catch((e) => {
        console.error('\n❌ ERROR:', e.message);
        console.error(e);
        process.exit(1)
            ;
    })
    .finally(async () => {
        await prisma.$disconnect();
    });
