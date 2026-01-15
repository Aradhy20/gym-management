const request = require('supertest');
const app = require('../server');
const { PrismaClient } = require('@prisma/client');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');

const prisma = new PrismaClient();

/**
 * Helper to generate App-style JWT token for testing
 * This mimics the token structure from the external app
 */
function generateAppToken(authUserId, email = 'test@test.com') {
    return jwt.sign(
        {
            userId: authUserId,  // Note: 'userId' not 'id'
            email: email,
            phone: '+91-9999999999'
        },
        process.env.JWT_SECRET,
        { expiresIn: '24h' }
    );
}

describe('Branch API', () => {
    let authToken;
    let testBranch;
    let testRole;
    let testUser;
    const authUserId = 'TEST_AUTH_USER_' + Date.now();

    beforeAll(async () => {
        // Create super_admin role
        testRole = await prisma.roles.create({
            data: {
                name: 'super_admin',
                description: 'Super Admin'
            }
        });

        // Create test branch
        testBranch = await prisma.gym_branches.create({
            data: {
                name: 'Test Branch',
                code: 'TB001',
                address: '123 Test St',
                status: true
            }
        });

        // Create test user with auth_user_id
        const hashedPassword = await bcrypt.hash('Test@123', 10);
        testUser = await prisma.users.create({
            data: {
                auth_user_id: authUserId,  // Important: this links to app user
                email: 'admin@branch.test',
                password_hash: hashedPassword,
                first_name: 'Admin',
                last_name: 'User',
                is_active: true,
                home_branch_id: testBranch.id,
                user_roles: {
                    create: {
                        role_id: testRole.id
                    }
                }
            }
        });

        // Generate app-style token
        authToken = generateAppToken(authUserId, 'admin@branch.test');
    });

    afterAll(async () => {
        await prisma.user_roles.deleteMany({});
        await prisma.users.deleteMany({});
        await prisma.gym_branches.deleteMany({});
        await prisma.roles.deleteMany({});
        await prisma.$disconnect();
    });

    describe('GET /api/branches', () => {
        it('should return list of branches', async () => {
            const response = await request(app)
                .get('/api/branches')
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
            expect(Array.isArray(response.body.data)).toBe(true);
            expect(response.body.data.length).toBeGreaterThan(0);
        });

        it('should filter branches by status', async () => {
            const response = await request(app)
                .get('/api/branches?status=true')
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.data.every(b => b.status === true)).toBe(true);
        });
    });

    describe('GET /api/branches/:id', () => {
        it('should return branch by ID', async () => {
            const response = await request(app)
                .get(`/api/branches/${testBranch.id}`)
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
            expect(response.body.data.id).toBe(testBranch.id);
            expect(response.body.data.name).toBe('Test Branch');
        });

        it('should return 404 for non-existent branch', async () => {
            const response = await request(app)
                .get('/api/branches/99999')
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(404);
        });
    });

    describe('POST /api/branches', () => {
        it('should create a new branch', async () => {
            const newBranch = {
                name: 'New Test Branch',
                code: 'NTB001',
                address: '456 New St',
                status: true
            };

            const response = await request(app)
                .post('/api/branches')
                .set('Authorization', `Bearer ${authToken}`)
                .send(newBranch);

            expect(response.status).toBe(201);
            expect(response.body.success).toBe(true);
            expect(response.body.data.name).toBe(newBranch.name);
            expect(response.body.data.code).toBe(newBranch.code);
        });

        it('should reject duplicate branch code', async () => {
            const duplicateBranch = {
                name: 'Duplicate Branch',
                code: 'TB001', // Same as testBranch
                address: '789 Dup St',
                status: true
            };

            const response = await request(app)
                .post('/api/branches')
                .set('Authorization', `Bearer ${authToken}`)
                .send(duplicateBranch);

            expect(response.status).toBe(400);
        });

        it('should validate required fields', async () => {
            const response = await request(app)
                .post('/api/branches')
                .set('Authorization', `Bearer ${authToken}`)
                .send({ name: 'Incomplete Branch' }); // Missing code

            expect(response.status).toBe(400);
        });
    });

    describe('PUT /api/branches/:id', () => {
        it('should update branch', async () => {
            const updates = {
                name: 'Updated Branch Name',
                address: 'Updated Address'
            };

            const response = await request(app)
                .put(`/api/branches/${testBranch.id}`)
                .set('Authorization', `Bearer ${authToken}`)
                .send(updates);

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
            expect(response.body.data.name).toBe(updates.name);
        });
    });

    describe('DELETE /api/branches/:id', () => {
        it('should delete (deactivate) branch', async () => {
            // Create a branch to delete
            const branchToDelete = await prisma.gym_branches.create({
                data: {
                    name: 'Branch to Delete',
                    code: 'BTD001',
                    status: true
                }
            });

            const response = await request(app)
                .delete(`/api/branches/${branchToDelete.id}`)
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
        });
    });

    describe('Authorization', () => {
        it('should reject requests without token', async () => {
            const response = await request(app)
                .get('/api/branches');

            expect(response.status).toBe(401);
        });

        it('should reject requests with invalid token', async () => {
            const response = await request(app)
                .get('/api/branches')
                .set('Authorization', 'Bearer invalid_token');

            expect(response.status).toBe(401);
        });
    });
});
