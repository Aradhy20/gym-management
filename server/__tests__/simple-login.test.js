const request = require('supertest');
const app = require('../server');

describe('Simple Login Test', () => {
    it('should test external API login with mock', async () => {
        const response = await request(app)
            .post('/api/auth/login')
            .send({
                user_id: 'EMP001',
                password: 'pass123',
                device_platform: 'web'
            });

        console.log('Response status:', response.status);
        console.log('Response body:', JSON.stringify(response.body, null, 2));

        expect(response.status).toBe(200);
        expect(response.body.success).toBe(true);
        expect(response.body.data).toHaveProperty('token');
    });

    it('should test legacy login', async () => {
        // First create a test user
        const { PrismaClient } = require('@prisma/client');
        const bcrypt = require('bcryptjs');
        const prisma = new PrismaClient();

        const hashedPassword = await bcrypt.hash('Test@123', 10);

        try {
            await prisma.users.create({
                data: {
                    email: 'simpletest@test.com',
                    password_hash: hashedPassword,
                    first_name: 'Simple',
                    last_name: 'Test',
                    is_active: true
                }
            });
        } catch (e) {
            // User might already exist
        }

        const response = await request(app)
            .post('/api/auth/legacy/login')
            .send({
                email: 'simpletest@test.com',
                password: 'Test@123'
            });

        console.log('Legacy Response status:', response.status);
        console.log('Legacy Response body:', JSON.stringify(response.body, null, 2));

        expect(response.status).toBe(200);
        expect(response.body.success).toBe(true);

        // Cleanup
        await prisma.users.deleteMany({ where: { email: 'simpletest@test.com' } });
        await prisma.$disconnect();
    });
});
