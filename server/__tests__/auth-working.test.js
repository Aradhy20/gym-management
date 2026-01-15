const request = require('supertest');
const app = require('../server');
const { PrismaClient } = require('@prisma/client');
const bcrypt = require('bcryptjs');

const prisma = new PrismaClient();

describe('Auth API - Legacy Login', () => {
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

    it('should login with valid credentials', async () => {
        const response = await request(app)
            .post('/api/auth/legacy/login')
            .send({
                email: 'test@gym.edu',
                password: 'Test@123'
            });

        console.log('Status:', response.status);
        console.log('Body:', JSON.stringify(response.body, null, 2));

        expect(response.status).toBe(200);
        expect(response.body.success).toBe(true);
        expect(response.body.data).toHaveProperty('accessToken');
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
});
