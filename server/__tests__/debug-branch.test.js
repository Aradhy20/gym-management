const request = require('supertest');
const app = require('../server');
const { createTestUser, createTestBranch, cleanupTestData, prisma } = require('./helpers/testHelpers');

describe('Branch API - Debug Test', () => {
    let authToken;
    let testBranch;
    let testUser;

    beforeAll(async () => {
        console.log('=== SETUP START ===');

        // Create test branch first
        testBranch = await createTestBranch({
            name: 'Debug Test Branch',
            code: 'DBG001'
        });
        console.log('Created branch:', testBranch.id);

        // Create super_admin user
        const result = await createTestUser({
            email: 'debug@branch.test',
            roleName: 'super_admin',
            branchId: testBranch.id
        });

        testUser = result.user;
        authToken = result.authToken;

        console.log('Created user:', testUser.id);
        console.log('User auth_user_id:', testUser.auth_user_id);
        console.log('User roles:', result.role.name);
        console.log('Token generated');
        console.log('=== SETUP COMPLETE ===');
    });

    afterAll(async () => {
        await cleanupTestData();
        await prisma.$disconnect();
    });

    it('should test authentication and get branches', async () => {
        console.log('\n=== TEST START ===');
        console.log('Making request to /api/branches');
        console.log('Using token:', authToken.substring(0, 50) + '...');

        const response = await request(app)
            .get('/api/branches')
            .set('Authorization', `Bearer ${authToken}`);

        console.log('Response status:', response.status);
        console.log('Response body:', JSON.stringify(response.body, null, 2));

        if (response.status !== 200) {
            console.log('FAILED - Expected 200, got', response.status);
        } else {
            console.log('SUCCESS - Got 200 response');
        }

        expect(response.status).toBe(200);
        expect(response.body.success).toBe(true);
    });
});
