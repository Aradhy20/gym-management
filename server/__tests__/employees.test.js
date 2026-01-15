const request = require('supertest');
const app = require('../server');
const { createTestUser, createTestBranch, cleanupTestData, prisma } = require('./helpers/testHelpers');

describe('Employee API', () => {
    let authToken;
    let testBranch;
    let testEmployee;

    beforeAll(async () => {
        // Create test branch
        testBranch = await createTestBranch({
            name: 'Employee Test Branch',
            code: 'EMP001'
        });

        // Create admin user
        const adminResult = await createTestUser({
            email: 'admin@employee.test',
            roleName: 'super_admin',
            branchId: testBranch.id
        });
        authToken = adminResult.authToken;

        // Create a test employee
        const empResult = await createTestUser({
            email: 'employee@test.com',
            firstName: 'Test',
            lastName: 'Employee',
            roleName: 'branch_manager',
            branchId: testBranch.id
        });
        testEmployee = empResult.user;
    });

    afterAll(async () => {
        await cleanupTestData();
        await prisma.$disconnect();
    });

    describe('GET /api/employees', () => {
        it('should return list of employees', async () => {
            const response = await request(app)
                .get('/api/employees')
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
            expect(Array.isArray(response.body.data)).toBe(true);
        });

        it('should support pagination', async () => {
            const response = await request(app)
                .get('/api/employees?page=1&limit=10')
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body).toHaveProperty('pagination');
        });

        it('should search employees by name', async () => {
            const response = await request(app)
                .get('/api/employees?search=Test')
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
        });

        it('should filter by branch', async () => {
            const response = await request(app)
                .get(`/api/employees?branchId=${testBranch.id}`)
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
        });

        it('should filter by role', async () => {
            const response = await request(app)
                .get('/api/employees?role=branch_manager')
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
        });
    });

    describe('GET /api/employees/:id', () => {
        it('should return employee by ID', async () => {
            const response = await request(app)
                .get(`/api/employees/${testEmployee.id}`)
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
            expect(response.body.data.id).toBe(testEmployee.id);
        });

        it('should return 404 for non-existent employee', async () => {
            const response = await request(app)
                .get('/api/employees/99999')
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(404);
        });
    });

    describe('POST /api/employees', () => {
        it('should create a new employee', async () => {
            const newEmployee = {
                firstName: 'New',
                lastName: 'Employee',
                email: 'newemp' + Date.now() + '@test.com',
                password: 'Test@123',
                role: 'trainer',
                phone: '9876543210',  // Optional but if provided must be valid
                homeBranchId: testBranch.id
            };

            const response = await request(app)
                .post('/api/employees')
                .set('Authorization', `Bearer ${authToken}`)
                .send(newEmployee);

            expect(response.status).toBe(201);
            expect(response.body.success).toBe(true);
            expect(response.body.data.email).toBe(newEmployee.email);
        });

        it('should validate required fields', async () => {
            const response = await request(app)
                .post('/api/employees')
                .set('Authorization', `Bearer ${authToken}`)
                .send({ email: 'incomplete@test.com' }); // Missing firstName, password, role

            expect(response.status).toBe(400);
        });

        it('should reject duplicate email', async () => {
            const duplicate = {
                firstName: 'Duplicate',
                lastName: 'Employee',
                email: 'employee@test.com', // Already exists
                password: 'Test@123',
                role: 'trainer',
                phone: '8888888888',
                homeBranchId: testBranch.id
            };

            const response = await request(app)
                .post('/api/employees')
                .set('Authorization', `Bearer ${authToken}`)
                .send(duplicate);

            expect(response.status).toBe(400);
        });

        it('should validate email format', async () => {
            const invalidEmail = {
                firstName: 'Invalid',
                lastName: 'Email',
                email: 'invalid-email',  // Invalid format
                password: 'Test@123',
                role: 'trainer',
                phone: '7777777777',
                homeBranchId: testBranch.id
            };

            const response = await request(app)
                .post('/api/employees')
                .set('Authorization', `Bearer ${authToken}`)
                .send(invalidEmail);

            expect(response.status).toBe(400);
        });
    });

    describe('PUT /api/employees/:id', () => {
        it('should update employee details', async () => {
            const updates = {
                firstName: 'Updated',
                lastName: 'Employee',
                phone: '+91-6666666666'
            };

            const response = await request(app)
                .put(`/api/employees/${testEmployee.id}`)
                .set('Authorization', `Bearer ${authToken}`)
                .send(updates);

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
            expect(response.body.data.first_name).toBe(updates.firstName);
        });

        it('should update employee status', async () => {
            const response = await request(app)
                .put(`/api/employees/${testEmployee.id}`)
                .set('Authorization', `Bearer ${authToken}`)
                .send({ isActive: false });

            expect(response.status).toBe(200);
            expect(response.body.data.is_active).toBe(false);
        });
    });

    describe('Authorization', () => {
        it('should reject requests without token', async () => {
            const response = await request(app)
                .get('/api/employees');

            expect(response.status).toBe(401);
        });

        it('should reject invalid token', async () => {
            const response = await request(app)
                .get('/api/employees')
                .set('Authorization', 'Bearer invalid_token');

            expect(response.status).toBe(401);
        });
    });
});
