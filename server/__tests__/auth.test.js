const request = require('supertest');
const app = require('../server');
const { PrismaClient } = require('@prisma/client');
const bcrypt = require('bcryptjs');

const prisma = new PrismaClient();

describe('Authentication API', () => {
    let testUser;
    let testRole;

    beforeAll(async () => {
        // Create test role
        testRole = await prisma.roles.create({
            data: {
                name: 'member',
                description: 'Member'
            }
        });

        // Create test user with hashed password
        const hashedPassword = await bcrypt.hash('Test@123', 10);

        testUser = await prisma.users.create({
            data: {
                email: 'test@gym.edu',
                password_hash: hashedPassword,
                first_name: 'Test',
                last_name: 'User',
                phone: '+91-9999999999',
                is_active: true,
                user_roles: {
                    create: {
                        role_id: testRole.id
                    }
                }
            }
        });
    });

    afterAll(async () => {
        // Cleanup
        await prisma.user_roles.deleteMany({});
        await prisma.users.deleteMany({});
        await prisma.roles.deleteMany({});
        await prisma.$disconnect();
    });

    describe('POST /api/auth/legacy/login', () => {
        it('should login with valid credentials', async () => {
            const response = await request(app)
                .post('/api/auth/legacy/login')
                .send({
                    email: 'test@gym.edu',
                    password: 'Test@123'
                });

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
            expect(response.body.data).toHaveProperty('token');
            expect(response.body.data).toHaveProperty('user');
            expect(response.body.data.user.email).toBe('test@gym.edu');
        });

        it('should reject invalid password', async () => {
            const response = await request(app)
                .post('/api/auth/legacy/login')
                .send({
                    email: 'test@gym.edu',
                    password: 'WrongPassword'
                });

            expect(response.status).toBe(401);
            expect(response.body.success).toBe(false);
        });

        it('should reject non-existent user', async () => {
            const response = await request(app)
                .post('/api/auth/legacy/login')
                .send({
                    email: 'nonexistent@gym.edu',
                    password: 'Test@123'
                });

            expect(response.status).toBe(401);
            expect(response.body.success).toBe(false);
        });

        it('should reject inactive user', async () => {
            // Create inactive user
            const inactivePassword = await bcrypt.hash('Test@123', 10);
            const inactiveUser = await prisma.users.create({
                data: {
                    email: 'inactive@gym.edu',
                    password_hash: inactivePassword,
                    first_name: 'Inactive',
                    last_name: 'User',
                    is_active: false,
                    user_roles: {
                        create: {
                            role_id: testRole.id
                        }
                    }
                }
            });

            const response = await request(app)
                .post('/api/auth/legacy/login')
                .send({
                    email: 'inactive@gym.edu',
                    password: 'Test@123'
                });

            expect(response.status).toBe(403);
            expect(response.body.success).toBe(false);

            // Cleanup
            await prisma.user_roles.deleteMany({ where: { user_id: inactiveUser.id } });
            await prisma.users.delete({ where: { id: inactiveUser.id } });
        });
    });

    describe('POST /api/auth/legacy/refresh', () => {
        let refreshToken;

        beforeAll(async () => {
            // Login to get refresh token
            const loginResponse = await request(app)
                .post('/api/auth/legacy/login')
                .send({
                    email: 'test@gym.edu',
                    password: 'Test@123'
                });

            refreshToken = loginResponse.body.data.refreshToken;
        });

        it('should refresh token with valid refresh token', async () => {
            const response = await request(app)
                .post('/api/auth/legacy/refresh')
                .send({
                    refreshToken
                });

            expect(response.status).toBe(200);
            expect(response.body.success).toBe(true);
            expect(response.body.data).toHaveProperty('token');
        });

        it('should reject invalid refresh token', async () => {
            const response = await request(app)
                .post('/api/auth/legacy/refresh')
                .send({
                    refreshToken: 'invalid_token'
                });

            expect(response.status).toBe(401);
            expect(response.body.success).toBe(false);
        });
    });
});
