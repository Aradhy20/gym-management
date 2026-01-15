import { http, HttpResponse } from 'msw';

export const handlers = [
    // Mock login endpoint
    http.post('http://localhost:5000/api/auth/login', async ({ request }) => {
        const body = await request.json();

        if (body.email === 'test@gym.edu' && body.password === 'Test@123') {
            return HttpResponse.json({
                success: true,
                data: {
                    token: 'mock-jwt-token',
                    user: {
                        id: 1,
                        email: 'test@gym.edu',
                        firstName: 'Test',
                        lastName: 'User',
                        roles: ['super_admin'],
                        permissions: ['*']
                    }
                }
            });
        }

        return HttpResponse.json(
            { success: false, message: 'Invalid credentials' },
            { status: 401 }
        );
    }),

    // Mock get profile endpoint
    http.get('http://localhost:5000/api/auth/me', ({ request }) => {
        const authHeader = request.headers.get('Authorization');

        if (authHeader && authHeader.includes('mock-jwt-token')) {
            return HttpResponse.json({
                success: true,
                data: {
                    id: 1,
                    email: 'test@gym.edu',
                    firstName: 'Test',
                    lastName: 'User',
                    roles: ['super_admin'],
                    permissions: ['*']
                }
            });
        }

        return HttpResponse.json(
            { success: false, message: 'Unauthorized' },
            { status: 401 }
        );
    }),

    // Mock members list endpoint
    http.get('http://localhost:5000/api/members', () => {
        return HttpResponse.json({
            success: true,
            data: [
                {
                    id: 1,
                    firstName: 'John',
                    lastName: 'Doe',
                    email: 'john@test.com',
                    memberType: 'Student',
                    isActive: true
                }
            ],
            pagination: {
                page: 1,
                limit: 10,
                total: 1,
                totalPages: 1
            }
        });
    }),
];
