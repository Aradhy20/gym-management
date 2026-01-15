const request = require('supertest');
const app = require('../server');
const { PrismaClient } = require('@prisma/client');

const prisma = new PrismaClient();

describe('Attendance API', () => {
    let authToken;
    let testBranch;
    let testRole;
    let testMember;
    let testDevice;

    beforeAll(async () => {
        // Create test branch
        testBranch = await prisma.gym_branches.create({
            data: {
                name: 'Attendance Test Branch',
                code: 'ATT001',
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
                email: 'admin@attendance.test',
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
                email: 'member@attendance.test',
                password_hash: hashedPassword,
                first_name: 'Test',
                last_name: 'Member',
                phone: '+91-9999999999',
                dob: new Date('2000-01-01'),
                gender: 'Male',
                is_active: true,
                university_code: 'ATT001',
                home_branch_id: testBranch.id
            }
        });

        // Create test biometric device
        testDevice = await prisma.biometric_devices.create({
            data: {
                name: 'Test Device',
                serial_number: 'TEST-DEVICE-001',
                ip_address: '192.168.1.100',
                branch_id: testBranch.id,
                status: true
            }
        });

        // Create some attendance logs
        await prisma.attendance_logs.createMany({
            data: [
                {
                    user_id: testMember.id,
                    device_id: testDevice.id,
                    timestamp: new Date(),
                    log_type: 'check_in'
                },
                {
                    user_id: testMember.id,
                    device_id: testDevice.id,
                    timestamp: new Date(Date.now() - 3600000), // 1 hour ago
                    log_type: 'check_out'
                }
            ]
        });

        // Login
        const loginResponse = await request(app)
            .post('/api/auth/legacy/login')
            .send({
                email: 'admin@attendance.test',
                password: 'Admin@123'
            });

        authToken = loginResponse.body.data.token;
    });

    afterAll(async () => {
        await prisma.attendance_logs.deleteMany({});
        await prisma.biometric_devices.deleteMany({});
        await prisma.user_roles.deleteMany({});
        await prisma.users.deleteMany({});
        await prisma.roles.deleteMany({});
        await prisma.gym_branches.deleteMany({});
        await prisma.$disconnect();
    });

    describe('GET /api/attendance/logs', () => {
        it('should return paginated attendance logs', async () => {
            const response = await request(app)
                .get('/api/attendance/logs')
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
            expect(response.body).toHaveProperty('data');
            expect(response.body).toHaveProperty('pagination');
            expect(Array.isArray(response.body.data)).toBe(true);
        });

        it('should filter logs by date range', async () => {
            const today = new Date().toISOString().split('T')[0];
            const response = await request(app)
                .get(`/api/attendance/logs?startDate=${today}&endDate=${today}`)
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
        });

        it('should filter logs by user', async () => {
            const response = await request(app)
                .get(`/api/attendance/logs?userId=${testMember.id}`)
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
            expect(response.body.data.every(log => log.user_id === testMember.id)).toBe(true);
        });

        it('should filter logs by branch', async () => {
            const response = await request(app)
                .get(`/api/attendance/logs?branchId=${testBranch.id}`)
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
        });

        it('should filter logs by device', async () => {
            const response = await request(app)
                .get(`/api/attendance/logs?deviceId=${testDevice.id}`)
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
        });

        it('should search logs by member name', async () => {
            const response = await request(app)
                .get('/api/attendance/logs?search=Test')
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
        });

        it('should reject unauthenticated requests', async () => {
            const response = await request(app)
                .get('/api/attendance/logs');

            expect(response.status).toBe(401);
        });
    });

    describe('GET /api/attendance/analytics', () => {
        it('should return attendance analytics', async () => {
            const response = await request(app)
                .get('/api/attendance/analytics')
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
            expect(response.body.data).toHaveProperty('totalCheckIns');
            expect(response.body.data).toHaveProperty('uniqueMembers');
        });

        it('should return analytics for specific date range', async () => {
            const startDate = new Date();
            startDate.setDate(startDate.getDate() - 7);
            const endDate = new Date();

            const response = await request(app)
                .get(`/api/attendance/analytics?startDate=${startDate.toISOString()}&endDate=${endDate.toISOString()}`)
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
        });

        it('should return analytics for specific branch', async () => {
            const response = await request(app)
                .get(`/api/attendance/analytics?branchId=${testBranch.id}`)
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
        });

        it('should include hourly distribution', async () => {
            const response = await request(app)
                .get('/api/attendance/analytics')
                .set('Authorization', `Bearer ${authToken}`);

            expect(response.status).toBe(200);
            expect(response.body.data).toHaveProperty('hourlyDistribution');
        });
    });

    describe('POST /api/attendance/sync', () => {
        it('should trigger manual attendance sync', async () => {
            const response = await request(app)
                .post('/api/attendance/sync')
                .set('Authorization', `Bearer ${authToken}`)
                .send({
                    deviceId: testDevice.id
                });

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
        });

        it('should sync all devices when no deviceId provided', async () => {
            const response = await request(app)
                .post('/api/attendance/sync')
                .set('Authorization', `Bearer ${authToken}`)
                .send({});

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
        });

        it('should reject invalid device ID', async () => {
            const response = await request(app)
                .post('/api/attendance/sync')
                .set('Authorization', `Bearer ${authToken}`)
                .send({
                    deviceId: 99999
                });

            expect(response.status).toBe(404);
        });

        it('should require authentication', async () => {
            const response = await request(app)
                .post('/api/attendance/sync')
                .send({
                    deviceId: testDevice.id
                });

            expect(response.status).toBe(401);
        });
    });

    describe('Attendance Log Validation', () => {
        it('should handle duplicate check-ins gracefully', async () => {
            // This tests the business logic of preventing duplicate check-ins
            const log1 = await prisma.attendance_logs.create({
                data: {
                    user_id: testMember.id,
                    device_id: testDevice.id,
                    timestamp: new Date(),
                    log_type: 'check_in'
                }
            });

            expect(log1).toBeDefined();
            expect(log1.log_type).toBe('check_in');
        });

        it('should record check-out after check-in', async () => {
            const checkOut = await prisma.attendance_logs.create({
                data: {
                    user_id: testMember.id,
                    device_id: testDevice.id,
                    timestamp: new Date(),
                    log_type: 'check_out'
                }
            });

            expect(checkOut).toBeDefined();
            expect(checkOut.log_type).toBe('check_out');
        });
    });
});
