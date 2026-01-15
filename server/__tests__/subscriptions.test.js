const request = require('supertest');
const app = require('../server');
const { PrismaClient } = require('@prisma/client');

const prisma = new PrismaClient();

describe('Subscription API', () => {
    let authToken;
    let testBranch;
    let testPackage;
    let testMember;
    let testRole;
    let memberRole;

    beforeAll(async () => {
        // Create test branch
        testBranch = await prisma.gym_branches.create({
            data: {
                name: 'Test Branch',
                code: 'SUB001',
                status: true
            }
        });

        // Create roles
        testRole = await prisma.roles.create({
            data: { name: 'super_admin', description: 'Super Admin' }
        });

        memberRole = await prisma.roles.create({
            data: { name: 'member', description: 'Member' }
        });

        // Create admin user
        const bcrypt = require('bcryptjs');
        const hashedPassword = await bcrypt.hash('Admin@123', 10);

        const adminUser = await prisma.users.create({
            data: {
                email: 'admin@sub.test',
                password_hash: hashedPassword,
                first_name: 'Admin',
                last_name: 'User',
                is_active: true,
                home_branch_id: testBranch.id,
                user_roles: {
                    create: { role_id: testRole.id }
                }
            }
        });

        // Create test member
        testMember = await prisma.users.create({
            data: {
                email: 'member@sub.test',
                password_hash: hashedPassword,
                first_name: 'Test',
                last_name: 'Member',
                phone: '+91-9999999999',
                dob: new Date('2000-01-01'),
                gender: 'Male',
                member_type: 'Student',
                is_active: true,
                home_branch_id: testBranch.id,
                user_roles: {
                    create: { role_id: memberRole.id }
                }
            }
        });

        // Create test package
        testPackage = await prisma.packages.create({
            data: {
                name: 'Monthly Package',
                base_price: 1000,
                duration_days: 30,
                branch_id: testBranch.id,
                status: true
            }
        });

        // Login
        const loginResponse = await request(app)
            .post('/api/auth/legacy/login')
            .send({
                email: 'admin@sub.test',
                password: 'Admin@123'
            });

        authToken = loginResponse.body.data.token;
    });

    afterAll(async () => {
        await prisma.payments.deleteMany({});
        await prisma.invoices.deleteMany({});
        await prisma.subscription_freezes.deleteMany({});
        await prisma.subscriptions.deleteMany({});
        await prisma.packages.deleteMany({});
        await prisma.user_roles.deleteMany({});
        await prisma.users.deleteMany({});
        await prisma.roles.deleteMany({});
        await prisma.gym_branches.deleteMany({});
    });

    describe('POST /api/subscriptions', () => {
        it('should create a new subscription with payment', async () => {
            const subscriptionData = {
                memberId: testMember.id,
                packageId: testPackage.id,
                startDate: new Date().toISOString().split('T')[0],
                paymentMethod: 'cash',
                discountAmount: 0
            };

            const response = await request(app)
                .post('/api/subscriptions')
                .set('Authorization', `Bearer ${authToken}`)
                .send(subscriptionData);

            expect(response.status).toBe(201);
            expect(response.body.success).toBe(true);
            expect(response.body.data).toHaveProperty('subscription');
            expect(response.body.data).toHaveProperty('invoice');
            expect(response.body.data.subscription.status).toBe('active');
        });

        it('should reject duplicate active subscription', async () => {
            const subscriptionData = {
                memberId: testMember.id,
                packageId: testPackage.id,
                paymentMethod: 'cash'
            };

            const response = await request(app)
                .post('/api/subscriptions')
                .set('Authorization', `Bearer ${authToken}`)
                .send(subscriptionData);

            expect(response.status).toBe(400);
            expect(response.body.message).toContain('already has');
        });

        it('should validate required fields', async () => {
            const response = await request(app)
                .post('/api/subscriptions')
                .set('Authorization', `Bearer ${authToken}`)
                .send({
                    memberId: testMember.id
                    // Missing packageId
                });

            expect(response.status).toBe(400);
        });

        it('should validate payment method', async () => {
            const response = await request(app)
                .post('/api/subscriptions')
                .set('Authorization', `Bearer ${authToken}`)
                .send({
                    memberId: testMember.id,
                    packageId: testPackage.id,
                    paymentMethod: 'invalid_method'
                });

            expect(response.status).toBe(400);
        });
    });

    describe('GET /api/subscriptions', () => {
        it('should return paginated subscriptions list', async () => {
            const response = await request(app)
                .get('/api/subscriptions')
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
            expect(response.body).toHaveProperty('data');
            expect(response.body).toHaveProperty('pagination');
        });

        it('should filter by status', async () => {
            const response = await request(app)
                .get('/api/subscriptions?status=active')
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.data.every(s => s.status === 'active')).toBe(true);
        });

        it('should filter by member', async () => {
            const response = await request(app)
                .get(`/api/subscriptions?memberId=${testMember.id}`)
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.data.every(s => s.memberId === testMember.id)).toBe(true);
        });
    });

    describe('GET /api/subscriptions/:id', () => {
        let subscriptionId;

        beforeAll(async () => {
            const sub = await prisma.subscriptions.findFirst();
            subscriptionId = sub.id;
        });

        it('should return subscription by ID', async () => {
            const response = await request(app)
                .get(`/api/subscriptions/${subscriptionId}`)
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
            expect(response.body.data.id).toBe(subscriptionId);
            expect(response.body.data).toHaveProperty('member');
            expect(response.body.data).toHaveProperty('package');
        });
    });

    describe('POST /api/subscriptions/:id/freeze', () => {
        let subscriptionId;

        beforeAll(async () => {
            const sub = await prisma.subscriptions.findFirst({ where: { status: 'active' } });
            subscriptionId = sub.id;
        });

        it('should freeze active subscription', async () => {
            const response = await request(app)
                .post(`/api/subscriptions/${subscriptionId}/freeze`)
                .set('Authorization', `Bearer ${authToken}`)
                .send({
                    reason: 'Medical emergency'
                });

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
            expect(response.body.data.status).toBe('frozen');
        });
    });

    describe('POST /api/subscriptions/:id/unfreeze', () => {
        let subscriptionId;

        beforeAll(async () => {
            const sub = await prisma.subscriptions.findFirst({ where: { status: 'frozen' } });
            subscriptionId = sub.id;
        });

        it('should unfreeze frozen subscription', async () => {
            const response = await request(app)
                .post(`/api/subscriptions/${subscriptionId}/unfreeze`)
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
            expect(response.body.data.status).toBe('active');
            expect(response.body.data).toHaveProperty('daysFrozen');
        });
    });
});
