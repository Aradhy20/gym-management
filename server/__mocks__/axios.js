// Mock axios for testing - this file is automatically used by Jest
const mockAxios = {
    post: jest.fn((url, data) => {
        // Mock APP API login endpoint
        if (url.includes('/auth/login')) {
            const { user_id, password, device_platform } = data;

            // Simulate successful login with valid credentials
            if ((user_id === 'emp003' || user_id === 'EMP001') && password === 'pass123' && device_platform) {
                return Promise.resolve({
                    data: {
                        success: true,
                        data: {
                            token: 'mock_app_jwt_token_' + Date.now(),
                            refreshToken: 'mock_refresh_token_' + Date.now(),
                            user: {
                                id: 1,
                                user_id: user_id,
                                email: user_id + '@test.com',
                                name: 'Test User',
                                firstName: 'Test',
                                lastName: 'User'
                            }
                        },
                        message: 'Login successful'
                    }
                });
            }

            // Simulate failed login
            return Promise.reject({
                response: {
                    status: 401,
                    data: {
                        success: false,
                        message: 'Invalid credentials'
                    }
                }
            });
        }

        // Mock OTP request
        if (url.includes('/auth/request-otp')) {
            return Promise.resolve({
                data: {
                    success: true,
                    message: 'OTP sent successfully'
                }
            });
        }

        // Mock OTP verify
        if (url.includes('/auth/verify-otp')) {
            return Promise.resolve({
                data: {
                    success: true,
                    data: {
                        token: 'mock_app_jwt_token_' + Date.now(),
                        user: { id: 1, name: 'Test User' }
                    }
                }
            });
        }

        // Mock other endpoints as needed
        return Promise.resolve({ data: { success: true } });
    }),

    get: jest.fn(() => Promise.resolve({ data: {} })),
    put: jest.fn(() => Promise.resolve({ data: {} })),
    delete: jest.fn(() => Promise.resolve({ data: {} })),
    patch: jest.fn(() => Promise.resolve({ data: {} })),
    create: jest.fn(function () { return this; }),
    defaults: {
        headers: {
            common: {}
        }
    },
    interceptors: {
        request: { use: jest.fn(), eject: jest.fn() },
        response: { use: jest.fn(), eject: jest.fn() }
    }
};

module.exports = mockAxios;
