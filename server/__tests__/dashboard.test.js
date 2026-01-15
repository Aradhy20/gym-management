const request = require('supertest');
const app = require('../server');
const { PrismaClient } = require('@prisma/client');

const prisma = new PrismaClient();

describe('Dashboard API', () => {
    let authToken;
    let testBranch;
    let testRole;
    let testMember;
    let testPackage;

    beforeAll(async () => {
        // Create test branch
        testBranch = await prisma.gym_branches.create({
            data: {
                name: 'Dashboard Test Branch',
                code: 'DASH001',
                status: true
            }
        });

        // Create super_admin role
        testRole = await prisma.roles.create({
            data: {
                name: 'super_admin',
                description: 'Super Administrator'
            }
        });

        // Create admin user
        const bcrypt = require('bcryptjs');
        const hashedPassword = await bcrypt.hash('Admin@123', 10);

        const adminUser = await prisma.users.create({
            data: {
                email: 'admin@dashboard.test',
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

        // Create test member
        testMember = await prisma.users.create({
            data: {
                email: 'member@dashboard.test',
                password_hash: hashedPassword,
                first_name: 'Test',
                last_name: 'Member',
                phone: '+91-9999999999',
                dob: new Date('2000-01-01'),
                gender: 'Male',
                is_active: true,
                home_branch_id: testBranch.id
            }
        });

        // Create test package
        testPackage = await prisma.packages.create({
            data: {
                name: 'Dashboard Test Package',
                description: 'Test package',
                base_price: 1000,
                duration_days: 30,
                branch_id: testBranch.id,
                status: true
            }
        });

        // Create active subscription
        const startDate = new Date();
        const endDate = new Date();
        endDate.setDate(endDate.getDate() + 15); // Expires in 15 days

        await prisma.subscriptions.create({
            data: {
                user_id: testMember.id,
                package_id: testPackage.id,
                start_date: startDate,
                end_date: endDate,
                total_amount: 1000,
                paid_amount: 500,
                balance_amount: 500,
                status: 'active'
            }
        });

        // Create attendance log for today
        const device = await prisma.biometric_devices.create({
            data: {
                name: 'Test Device',
                serial_number: 'DASH-001',
                ip_address: '192.168.1.100',
                branch_id: testBranch.id,
                status: true
            }
        });

        await prisma.attendance_logs.create({
            data: {
                user_id: testMember.id,
                device_id: device.id,
                timestamp: new Date(),
                log_type: 'check_in'
            }
        });

        // Login
        const loginResponse = await request(app)
            .post('/api/auth/legacy/login')
            .send({
                email: 'admin@dashboard.test',
                password: 'Admin@123'
            });

        authToken = loginResponse.body.data.token;
    });

    afterAll(async () => {
        await prisma.attendance_logs.deleteMany({});
        await prisma.biometric_devices.deleteMany({});
        await prisma.invoices.deleteMany({});
        await prisma.subscriptions.deleteMany({});
        await prisma.packages.deleteMany({});
        await prisma.user_roles.deleteMany({});
        await prisma.users.deleteMany({});
        await prisma.roles.deleteMany({});
        await prisma.gym_branches.deleteMany({});
        await prisma.$disconnect();
    });

    describe('GET /api/dashboard/stats', () => {
        it('should return dashboard statistics', async () => {
            const response = await request(app)
                .get('/api/dashboard/stats')
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
            expect(response.body.data).toHaveProperty('activeMembers');
            expect(response.body.data).toHaveProperty('totalRevenue');
            expect(response.body.data).toHaveProperty('pendingPayments');
        });

        it('should include member statistics', async () => {
            const response = await request(app)
                .get('/api/dashboard/stats')
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.data.activeMembers).toBeGreaterThanOrEqual(0);
        });

        it('should include revenue statistics', async () => {
            const response = await request(app)
                .get('/api/dashboard/stats')
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.data).toHaveProperty('todayRevenue');
            expect(response.body.data).toHaveProperty('weekRevenue');
            expect(response.body.data).toHaveProperty('monthRevenue');
        });

        it('should include attendance statistics', async () => {
            const response = await request(app)
                .get('/api/dashboard/stats')
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.data).toHaveProperty('todayCheckIns');
        });

        it('should filter stats by branch', async () => {
            const response = await request(app)
                .get(`/api/dashboard/stats?branchId=${testBranch.id}`)
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
        });

        it('should require authentication', async () => {
            const response = await request(app)
                .get('/api/dashboard/stats');

            expect(response.status).toBe(401);
        });
    });

    describe('GET /api/dashboard/expiring-memberships', () => {
        it('should return memberships expiring soon', async () => {
            const response = await request(app)
                .get('/api/dashboard/expiring-memberships')
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
            expect(Array.isArray(response.body.data)).toBe(true);
        });

        it('should filter by days parameter', async () => {
            const response = await request(app)
                .get('/api/dashboard/expiring-memberships?days=30')
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
        });

        it('should include member details', async () => {
            const response = await request(app)
                .get('/api/dashboard/expiring-memberships?days=30')
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            if (response.body.data.length > 0) {
                expect(response.body.data[0]).toHaveProperty('user');
                expect(response.body.data[0]).toHaveProperty('package');
            }
        });
    });

    describe('GET /api/dashboard/pending-payments', () => {
        it('should return members with pending payments', async () => {
            const response = await request(app)
                .get('/api/dashboard/pending-payments')
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
            expect(Array.isArray(response.body.data)).toBe(true);
        });

        it('should only include subscriptions with balance', async () => {
            const response = await request(app)
                .get('/api/dashboard/pending-payments')
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            if (response.body.data.length > 0) {
                expect(response.body.data.every(sub => sub.balance_amount > 0)).toBe(true);
            }
        });

        it('should support pagination', async () => {
            const response = await request(app)
                .get('/api/dashboard/pending-payments?page=1&limit=10')
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body).toHaveProperty('pagination');
        });
    });

    describe('GET /api/dashboard/revenue-trend', () => {
        it('should return revenue trend data', async () => {
            const response = await request(app)
                .get('/api/dashboard/revenue-trend')
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
            expect(Array.isArray(response.body.data)).toBe(true);
        });

        it('should support different time ranges', async () => {
            const ranges = ['today', 'week', 'month', 'year'];

            for (const range of ranges) {
                const response = await request(app)
                    .get(`/api/dashboard/revenue-trend?range=${range}`)
                    .set('Authorization', `Bearer ${authToken}`);

                expect(response.status).toBe(200);
                expect(response.body.success).toBe(true);
            }
        });

        it('should return data in correct format', async () => {
            const response = await request(app)
                .get('/api/dashboard/revenue-trend?range=week')
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            if (response.body.data.length > 0) {
                expect(response.body.data[0]).toHaveProperty('date');
                expect(response.body.data[0]).toHaveProperty('revenue');
            }
        });
    });

    describe('GET /api/dashboard/recent-activities', () => {
        it('should return recent activities', async () => {
            const response = await request(app)
                .get('/api/dashboard/recent-activities')
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
            expect(Array.isArray(response.body.data)).toBe(true);
        });

        it('should limit results', async () => {
            const response = await request(app)
                .get('/api/dashboard/recent-activities?limit=5')
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.data.length).toBeLessThanOrEqual(5);
        });

        it('should include activity type and timestamp', async () => {
            const response = await request(app)
                .get('/api/dashboard/recent-activities')
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            if (response.body.data.length > 0) {
                expect(response.body.data[0]).toHaveProperty('type');
                expect(response.body.data[0]).toHaveProperty('timestamp');
            }
        });
    });

    describe('Dashboard Performance', () => {
        it('should respond within acceptable time', async () => {
            const startTime = Date.now();

            const response = await request(app)
                .get('/api/dashboard/stats')
                .set('Authorization', `Bearer ${authToken}`);

            const endTime = Date.now();
            const responseTime = endTime - startTime;

            expect(response.status).toBe(200);
            expect(responseTime).toBeLessThan(3000); // Should respond within 3 seconds
        });
    });
});
