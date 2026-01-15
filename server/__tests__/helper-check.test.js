const { createTestUser, createTestBranch, cleanupTestData, prisma } = require('./helpers/testHelpers');

describe('Test Helper - Simple Check', () => {
    it('should create test branch', async () => {
        const branch = await createTestBranch({
            name: 'Simple Test',
            code: 'SIM001'
        });

        console.log('Branch created:', branch);
        expect(branch).toBeDefined();
        expect(branch.id).toBeDefined();

        await prisma.gym_branches.delete({ where: { id: branch.id } });
    });

    it('should create test user', async () => {
        const branch = await createTestBranch({
            name: 'User Test',
            code: 'USR001'
        });

        const result = await createTestUser({
            email: 'simple@test.com',
            roleName: 'super_admin',
            branchId: branch.id
        });

        console.log('User created:', result.user.id);
        console.log('Token:', result.authToken.substring(0, 50));

        expect(result.user).toBeDefined();
        expect(result.authToken).toBeDefined();

        await cleanupTestData();
        await prisma.$disconnect();
    });
});
