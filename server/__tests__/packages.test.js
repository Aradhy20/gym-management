const request = require('supertest');
const app = require('../server');
const { createTestUser, createTestBranch, createTestPackage, cleanupTestData, prisma } = require('./helpers/testHelpers');

describe('Package API', () => {
    let authToken;
    let testBranch;
    let testPackage;

    beforeAll(async () => {
        // Create test branch
        testBranch = await createTestBranch({
            name: 'Package Test Branch',
            code: 'PKG001'
        });

        // Create admin user
        const adminResult = await createTestUser({
            email: 'admin@package.test',
            roleName: 'super_admin',
            branchId: testBranch.id
        });
        authToken = adminResult.authToken;

        // Create test package
        testPackage = await createTestPackage(testBranch.id, {
            name: 'Monthly Package',
            basePrice: 1000,
            durationDays: 30
        });
    });

    afterAll(async () => {
        await cleanupTestData();
        await prisma.$disconnect();
    });

    describe('GET /api/packages', () => {
        it('should return list of packages', async () => {
            const response = await request(app)
                .get('/api/packages')
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
            expect(Array.isArray(response.body.data)).toBe(true);
        });

        it('should filter by branch', async () => {
            const response = await request(app)
                .get(`/api/packages?branchId=${testBranch.id}`)
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
        });

        it('should filter by status', async () => {
            const response = await request(app)
                .get('/api/packages?status=true')
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
        });
    });

    describe('GET /api/packages/:id', () => {
        it('should return package by ID', async () => {
            const response = await request(app)
                .get(`/api/packages/${testPackage.id}`)
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
            expect(response.body.data.id).toBe(testPackage.id);
        });

        it('should return 404 for non-existent package', async () => {
            const response = await request(app)
                .get('/api/packages/99999')
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(404);
        });
    });

    describe('POST /api/packages', () => {
        it('should create a new package', async () => {
            const newPackage = {
                name: 'Quarterly Package',
                basePrice: 2500,
                durationDays: 90,
                branchId: testBranch.id,
                status: true
            };

            const response = await request(app)
                .post('/api/packages')
                .set('Authorization', `Bearer ${authToken}`)
                .send(newPackage);

            expect(response.status).toBe(201);
            expect(response.body.success).toBe(true);
            expect(response.body.data.name).toBe(newPackage.name);
        });

        it('should validate price is positive', async () => {
            const invalidPackage = {
                name: 'Invalid Package',
                basePrice: -100,
                durationDays: 30,
                branchId: testBranch.id
            };

            const response = await request(app)
                .post('/api/packages')
                .set('Authorization', `Bearer ${authToken}`)
                .send(invalidPackage);

            expect(response.status).toBe(400);
        });

        it('should validate duration is positive', async () => {
            const invalidPackage = {
                name: 'Invalid Duration',
                basePrice: 1000,
                durationDays: 0,
                branchId: testBranch.id
            };

            const response = await request(app)
                .post('/api/packages')
                .set('Authorization', `Bearer ${authToken}`)
                .send(invalidPackage);

            expect(response.status).toBe(400);
        });
    });

    describe('PUT /api/packages/:id', () => {
        it('should update package', async () => {
            const updates = {
                name: 'Updated Package Name',
                basePrice: 1200
            };

            const response = await request(app)
                .put(`/api/packages/${testPackage.id}`)
                .set('Authorization', `Bearer ${authToken}`)
                .send(updates);

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
            expect(response.body.data.name).toBe(updates.name);
        });
    });

    describe('DELETE /api/packages/:id', () => {
        it('should delete (deactivate) package', async () => {
            const packageToDelete = await createTestPackage(testBranch.id, {
                name: 'Package to Delete'
            });

            const response = await request(app)
                .delete(`/api/packages/${packageToDelete.id}`)
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
        });
    });

    describe('Authorization', () => {
        it('should reject requests without token', async () => {
            const response = await request(app)
                .get('/api/packages');

            expect(response.status).toBe(401);
        });
    });
});
