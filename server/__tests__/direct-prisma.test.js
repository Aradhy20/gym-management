const { PrismaClient } = require('@prisma/client');
const bcrypt = require('bcryptjs');
const crypto = require('crypto');

const prisma = new PrismaClient();

describe('Direct Prisma Test', () => {
    let testBranch;
    let testRole;

    afterAll(async () => {
        await prisma.user_roles.deleteMany({});
        await prisma.users.deleteMany({});
        await prisma.roles.deleteMany({});
        await prisma.gym_branches.deleteMany({});
        await prisma.$disconnect();
    });

    it('should create branch, role, and user', async () => {
        // Create branch
        testBranch = await prisma.gym_branches.create({
            data: {
                name: 'Direct Test Branch',
                code: 'DIR001',
                status: true
            }
        });
        console.log('Branch created:', testBranch.id);

        // Create role
        testRole = await prisma.roles.create({
            data: {
                name: 'super_admin',
                description: 'Super Admin'
            }
        });
        console.log('Role created:', testRole.id);

        // Create user
        const hashedPassword = await bcrypt.hash('Test@123', 10);
        const user = await prisma.users.create({
            data: {
                auth_user_id: crypto.randomUUID(),  // Use proper UUID
                email: 'direct@test.com',
                password_hash: hashedPassword,
                first_name: 'Direct',
                last_name: 'Test',
                is_active: true,
                home_branch_id: testBranch.id,
                user_roles: {
                    create: {
                        role_id: testRole.id
                    }
                }
            }
        });
        console.log('User created:', user.id);

        expect(user).toBeDefined();
        expect(user.id).toBeDefined();
    });
});
