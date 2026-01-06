const BiometricsController = require('../controllers/BiometricsController');
const prisma = require('../config/prismaClient');

// Mock Express Response
const res = {
    status: function (code) {
        this.statusCode = code;
        return this;
    },
    json: function (data) {
        console.log('[MOCK RES] JSON:', JSON.stringify(data, null, 2));
        this.data = data;
        return this;
    }
};

// Mock Express Request
const req = {
    body: {
        deviceId: 1, // Mock device
        logs: [
            {
                userId: '44824', // Samkit Modi (ID 12)
                timestamp: new Date().toISOString(),
                type: 'entry'
            },
            {
                userId: '99999', // Non-existent
                timestamp: new Date().toISOString(),
                type: 'entry'
            }
        ]
    },
    user: {
        role: 'super_admin' // Bypass permission checks inside controller
    }
};

async function testLogic() {
    console.log('--- TESTING CONTROLLER LOGIC DIRECTLY ---');
    try {
        // Ensure mock device exists for FK constraint
        const dev = await prisma.biometric_devices.upsert({
            where: { id: 1 },
            update: {},
            create: {
                id: 1,
                device_name: 'Test Logic Device',
                serial_number: 'TEST-LOGIC',
                branch_id: 1,
                device_type: 'Test',
                location: 'Test',
                ip_address: '127.0.0.1'
            }
        });

        console.log('Calling syncDevice with university_code "44824" and "99999"...');
        await BiometricsController.syncDevice(req, res);

    } catch (e) {
        console.error('Test Failed:', e);
    } finally {
        await prisma.$disconnect();
    }
}

testLogic();
