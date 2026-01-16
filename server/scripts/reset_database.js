const { PrismaClient } = require('@prisma/client');
const bcrypt = require('bcryptjs');

const prisma = new PrismaClient();

async function main() {
    console.log('🌱 Creating Campus Gym and Super Admin...');

    // Create Campus Gym Branch
    const campusGym = await prisma.gym_branches.create({
        data: {
            name: 'Campus Gym',
            code: 'CAMPUS',
            address: 'Main Campus',
            phone: '+91-9999999999',
            email: 'campus.gym@university.edu',
            status: true
        }
    });

    console.log('✅ Campus Gym branch created');

    // Create default roles if they don't exist
    let superAdminRole = await prisma.roles.findUnique({ where: { name: 'super_admin' } });
    if (!superAdminRole) {
        superAdminRole = await prisma.roles.create({
            data: {
                name: 'super_admin',
                description: 'Super Administrator with full access'
            }
        });
        console.log('✅ Created super_admin role');
    }

    let memberRole = await prisma.roles.findUnique({ where: { name: 'member' } });
    if (!memberRole) {
        memberRole = await prisma.roles.create({
            data: {
                name: 'member',
                description: 'Gym Member'
            }
        });
        console.log('✅ Created member role');
    }

    // Create Super Admin User
    const passwordHash = await bcrypt.hash('admin123', 10);

    const superAdmin = await prisma.users.create({
        data: {
            auth_user_id: '5d65a8fd-7fd3-49b7-9394-628e0cedd084',
            email: 'admin@gym.edu',
            password_hash: passwordHash,
            first_name: 'Super',
            last_name: 'Admin',
            phone: '+91-9999999999',
            member_type: null,
            dob: new Date('1985-01-01'),
            gender: 'Male',
            address: 'University Administration Block, Main Campus',
            emergency_contact_name: 'Admin Emergency',
            emergency_contact_phone: '+91-9999999999',
            height_cm: 175.00,
            weight_kg: 75.00,
            blood_group: 'O+',
            profile_photo_url: '/api/uploads/profile-pictures/user-1-1767178550588.png',
            is_active: true
        }
    });

    console.log('✅ Super Admin user created');

    // Assign Super Admin Role
    await prisma.user_roles.create({
        data: {
            user_id: superAdmin.id,
            role_id: superAdminRole.id
        }
    });
    console.log('✅ Super Admin role assigned');

    // Assign Super Admin to Campus Gym (using user_branches)
    await prisma.user_branches.create({
        data: {
            user_id: superAdmin.id,
            branch_id: campusGym.id,
            assigned_by: superAdmin.id
        }
    });

    // Also add to user_branch_access for compatibility
    await prisma.user_branch_access.create({
        data: {
            user_id: superAdmin.id,
            branch_id: campusGym.id
        }
    });

    console.log('✅ Super Admin assigned to Campus Gym');

    console.log('');
    console.log('🎉 Database setup complete!');
    console.log('');
    console.log('📋 Summary:');
    console.log(`   Branch: ${campusGym.name} (ID: ${campusGym.id})`);
    console.log(`   Admin: ${superAdmin.email} (ID: ${superAdmin.id})`);
    console.log(`   Password: admin123`);
    console.log('');
}

main()
    .catch((e) => {
        console.error('❌ Error:', e);
        process.exit(1);
    })
    .finally(async () => {
        await prisma.$disconnect();
    });
