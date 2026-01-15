const request = require('supertest');
const app = require('../server');
const { createTestUser, createTestBranch, cleanupTestData, prisma } = require('./helpers/testHelpers');

describe('Member API', () => {
    let authToken;
    let testBranch;
    let testMember;

    beforeAll(async () => {
        // Create test branch
        testBranch = await createTestBranch({
            name: 'Member Test Branch',
            code: 'MEMB001'
        });

        // Create admin user
        const adminResult = await createTestUser({
            email: 'admin@member.test',
            roleName: 'super_admin',
            branchId: testBranch.id
        });
        authToken = adminResult.authToken;

        // Create a test member
        const memberResult = await createTestUser({
            email: 'member@test.com',
            firstName: 'John',
            lastName: 'Doe',
            roleName: 'member',
            branchId: testBranch.id
        });
        testMember = memberResult.user;
    });

    afterAll(async () => {
        await cleanupTestData();
        await prisma.$disconnect();
    });

    describe('GET /api/members', () => {
        it('should return list of members', async () => {
            const response = await request(app)
                .get('/api/members')
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
            expect(Array.isArray(response.body.data)).toBe(true);
        });

        it('should support pagination', async () => {
            const response = await request(app)
                .get('/api/members?page=1&limit=10')
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body).toHaveProperty('pagination');
        });

        it('should search members by name', async () => {
            const response = await request(app)
                .get('/api/members?search=John')
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
        });

        it('should filter by branch', async () => {
            const response = await request(app)
                .get(`/api/members?branchId=${testBranch.id}`)
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            if (response.body.data && response.body.data.length > 0) {
                expect(response.body.data.every(m => m.home_branch_id === testBranch.id)).toBe(true);
            }
        });
    });

    describe('GET /api/members/:id', () => {
        it('should return member by ID', async () => {
            const response = await request(app)
                .get(`/api/members/${testMember.id}`)
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
            expect(response.body.data.id).toBe(testMember.id);
            expect(response.body.data.email).toBe('member@test.com');
        });

        it('should return 404 for non-existent member', async () => {
            const response = await request(app)
                .get('/api/members/99999')
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(404);
        });
    });

    describe('POST /api/members', () => {
        it('should create a new member', async () => {
            const newMember = {
                email: 'newmember' + Date.now() + '@test.com',
                password: 'Test@123',
                firstName: 'Jane',
                lastName: 'Smith',
                phone: '9876543210',  // 10 digits starting with 6-9
                memberType: 'Student',
                universityCode: 'STU' + Date.now(),
                dob: '1995-05-15',
                gender: 'Female',
                heightCm: 165,
                weightKg: 60,
                emergencyContactName: 'Emergency Contact',
                emergencyContactPhone: '9999999999'
            };

            const response = await request(app)
                .post('/api/members')
                .set('Authorization', `Bearer ${authToken}`)
                .send(newMember);

            expect(response.status).toBe(201);
            expect(response.body.success).toBe(true);
            expect(response.body.data.email).toBe(newMember.email);
        });

        it('should validate required fields', async () => {
            const response = await request(app)
                .post('/api/members')
                .set('Authorization', `Bearer ${authToken}`)
                .send({ email: 'incomplete@test.com' }); // Missing required fields

            expect(response.status).toBe(400);
        });

        it('should reject duplicate email', async () => {
            const duplicate = {
                email: 'member@test.com', // Already exists
                password: 'Test@123',
                firstName: 'Duplicate',
                lastName: 'User',
                phone: '8888888888',
                memberType: 'Student',
                universityCode: 'DUP123',
                dob: '1995-01-01',
                gender: 'Male',
                heightCm: 170,
                weightKg: 70,
                emergencyContactName: 'Emergency',
                emergencyContactPhone: '7777777777'
            };

            const response = await request(app)
                .post('/api/members')
                .set('Authorization', `Bearer ${authToken}`)
                .send(duplicate);

            expect(response.status).toBe(400);
        });
    });

    describe('PUT /api/members/:id', () => {
        it('should update member details', async () => {
            const updates = {
                firstName: 'Updated',
                lastName: 'Name',
                phone: '+91-7777777777'
            };

            const response = await request(app)
                .put(`/api/members/${testMember.id}`)
                .set('Authorization', `Bearer ${authToken}`)
                .send(updates);

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
            expect(response.body.data.first_name).toBe(updates.firstName);
        });
    });

    describe('DELETE /api/members/:id', () => {
        it('should deactivate member', async () => {
            // Create a member to delete
            const memberToDelete = await createTestUser({
                email: 'delete@test.com',
                roleName: 'member',
                branchId: testBranch.id
            });

            const response = await request(app)
                .delete(`/api/members/${memberToDelete.user.id}`)
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
        });
    });

    describe('Authorization', () => {
        it('should reject requests without token', async () => {
            const response = await request(app)
                .get('/api/members');

            expect(response.status).toBe(401);
        });
    });
});
