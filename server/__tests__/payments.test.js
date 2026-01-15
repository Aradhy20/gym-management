const request = require('supertest');
const app = require('../server');
const { PrismaClient } = require('@prisma/client');

const prisma = new PrismaClient();

describe('Payment & Invoice API', () => {
    let authToken;
    let testBranch;
    let testRole;
    let testMember;
    let testPackage;
    let testSubscription;

    beforeAll(async () => {
        // Create test branch
        testBranch = await prisma.gym_branches.create({
            data: {
                name: 'Payment Test Branch',
                code: 'PAY001',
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
                email: 'admin@payment.test',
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
                email: 'member@payment.test',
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
                name: 'Test Package',
                description: 'Test package for payments',
                base_price: 1000,
                duration_days: 30,
                branch_id: testBranch.id,
                status: true
            }
        });

        // Create test subscription
        const startDate = new Date();
        const endDate = new Date();
        endDate.setDate(endDate.getDate() + 30);

        testSubscription = await prisma.subscriptions.create({
            data: {
                user_id: testMember.id,
                package_id: testPackage.id,
                start_date: startDate,
                end_date: endDate,
                total_amount: 1000,
                paid_amount: 0,
                balance_amount: 1000,
                status: 'active'
            }
        });

        // Login
        const loginResponse = await request(app)
            .post('/api/auth/legacy/login')
            .send({
                email: 'admin@payment.test',
                password: 'Admin@123'
            });

        authToken = loginResponse.body.data.token;
    });

    afterAll(async () => {
        await prisma.invoices.deleteMany({});
        await prisma.subscriptions.deleteMany({});
        await prisma.packages.deleteMany({});
        await prisma.user_roles.deleteMany({});
        await prisma.users.deleteMany({});
        await prisma.roles.deleteMany({});
        await prisma.gym_branches.deleteMany({});
        await prisma.$disconnect();
    });

    describe('POST /api/payments', () => {
        it('should record a payment successfully', async () => {
            const paymentData = {
                subscriptionId: testSubscription.id,
                amount: 500,
                paymentMethod: 'cash',
                notes: 'Partial payment'
            };

            const response = await request(app)
                .post('/api/payments')
                .set('Authorization', `Bearer ${authToken}`)
                .send(paymentData);

            expect(response.status).toBe(201);
            expect(response.body.success).toBe(true);
            expect(response.body.data.amount).toBe(500);
        });

        it('should reject payment exceeding balance', async () => {
            const paymentData = {
                subscriptionId: testSubscription.id,
                amount: 10000, // More than balance
                paymentMethod: 'cash'
            };

            const response = await request(app)
                .post('/api/payments')
                .set('Authorization', `Bearer ${authToken}`)
                .send(paymentData);

            expect(response.status).toBe(400);
            expect(response.body.success).toBe(false);
        });

        it('should validate required fields', async () => {
            const response = await request(app)
                .post('/api/payments')
                .set('Authorization', `Bearer ${authToken}`)
                .send({
                    amount: 100
                    // Missing subscriptionId
                });

            expect(response.status).toBe(400);
            expect(response.body.success).toBe(false);
        });

        it('should reject negative amounts', async () => {
            const response = await request(app)
                .post('/api/payments')
                .set('Authorization', `Bearer ${authToken}`)
                .send({
                    subscriptionId: testSubscription.id,
                    amount: -100,
                    paymentMethod: 'cash'
                });

            expect(response.status).toBe(400);
        });
    });

    describe('GET /api/payments', () => {
        it('should return paginated payments list', async () => {
            const response = await request(app)
                .get('/api/payments')
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
            expect(response.body).toHaveProperty('data');
            expect(response.body).toHaveProperty('pagination');
            expect(Array.isArray(response.body.data)).toBe(true);
        });

        it('should filter payments by date range', async () => {
            const today = new Date().toISOString().split('T')[0];
            const response = await request(app)
                .get(`/api/payments?startDate=${today}&endDate=${today}`)
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
        });

        it('should filter by payment method', async () => {
            const response = await request(app)
                .get('/api/payments?paymentMethod=cash')
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
        });
    });

    describe('POST /api/invoices/generate', () => {
        it('should generate invoice for subscription', async () => {
            const response = await request(app)
                .post('/api/invoices/generate')
                .set('Authorization', `Bearer ${authToken}`)
                .send({
                    subscriptionId: testSubscription.id
                });

            expect(response.status).toBe(201);
            expect(response.body.success).toBe(true);
            expect(response.body.data).toHaveProperty('invoiceNumber');
        });

        it('should reject invalid subscription ID', async () => {
            const response = await request(app)
                .post('/api/invoices/generate')
                .set('Authorization', `Bearer ${authToken}`)
                .send({
                    subscriptionId: 99999
                });

            expect(response.status).toBe(404);
        });
    });

    describe('GET /api/invoices', () => {
        it('should return paginated invoices list', async () => {
            const response = await request(app)
                .get('/api/invoices')
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
            expect(Array.isArray(response.body.data)).toBe(true);
        });

        it('should search invoices by member name', async () => {
            const response = await request(app)
                .get('/api/invoices?search=Test')
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
        });
    });

    describe('GET /api/invoices/:id', () => {
        let invoiceId;

        beforeAll(async () => {
            const invoice = await prisma.invoices.findFirst();
            if (invoice) {
                invoiceId = invoice.id;
            }
        });

        it('should return invoice by ID with details', async () => {
            if (!invoiceId) {
                // Create invoice first
                const createResponse = await request(app)
                    .post('/api/invoices/generate')
                    .set('Authorization', `Bearer ${authToken}`)
                    .send({ subscriptionId: testSubscription.id });

                invoiceId = createResponse.body.data.id;
            }

            const response = await request(app)
                .get(`/api/invoices/${invoiceId}`)
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
            expect(response.body.data.id).toBe(invoiceId);
        });

        it('should return 404 for non-existent invoice', async () => {
            const response = await request(app)
                .get('/api/invoices/99999')
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(404);
        });
    });

    describe('GET /api/payments/stats', () => {
        it('should return earnings statistics', async () => {
            const response = await request(app)
                .get('/api/payments/stats')
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
            expect(response.body.data).toHaveProperty('today');
            expect(response.body.data).toHaveProperty('thisWeek');
            expect(response.body.data).toHaveProperty('thisMonth');
        });
    });

    describe('GET /api/reports/revenue', () => {
        it('should return revenue report', async () => {
            const response = await request(app)
                .get('/api/reports/revenue')
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
        });

        it('should filter revenue by date range', async () => {
            const startDate = new Date();
            startDate.setDate(startDate.getDate() - 30);
            const endDate = new Date();

            const response = await request(app)
                .get(`/api/reports/revenue?startDate=${startDate.toISOString()}&endDate=${endDate.toISOString()}`)
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
        });
    });
});
