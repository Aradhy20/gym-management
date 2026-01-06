const axios = require('axios');
const prisma = require('../config/prismaClient');

async function diagnose() {
    console.log('--- STARTING ATTENDANCE DIAGNOSIS ---');

    // 1. Check Database Connection
    console.log('\n1. Checking Database Connection...');
    try {
        await prisma.$connect();
        const userCount = await prisma.users.count();
        console.log(`[SUCCESS] Connected to DB. Found ${userCount} users.`);
    } catch (e) {
        console.error('[FAILURE] DB Connection failed:', e.message);
        process.exit(1);
    }

    // 2. Check Recent Logs
    console.log('\n2. Checking Recent Device Sync Logs (Last 5)...');
    try {
        const logs = await prisma.device_sync_logs.findMany({
            take: 5,
            orderBy: { synced_at: 'desc' }
        });
        if (logs.length === 0) {
            console.log('[INFO] No device sync logs found.');
        } else {
            logs.forEach(log => {
                console.log(`- [${log.synced_at.toISOString()}] ${log.status}: ${log.response_message}`);
            });
        }
    } catch (e) {
        console.error('[FAILURE] Could not fetch logs:', e.message);
    }

    // 3. Simulate Attendance Push
    console.log('\n3. Simulating Attendance Push (Mock Device Sync)...');

    // Create a mock device if not exists
    let device = await prisma.biometric_devices.findFirst();
    if (!device) {
        console.log('[INFO] No device found, creating mock device...');
        device = await prisma.biometric_devices.create({
            data: {
                device_name: 'Diagnostic Mock Device',
                serial_number: 'DIAG-001',
                ip_address: '127.0.0.1',
                branch_id: 1 // Assuming branch 1 exists
            }
        });
    }

    // Create a mock user if not exists
    let user = await prisma.users.findFirst();
    if (!user) {
        console.log('[INFO] No user found but continuing with hardcoded ID check...');
    }

    const payload = {
        deviceId: device.id,
        logs: [
            {
                userId: '44824', // Samkit Modi (ID 12)
                timestamp: new Date().toISOString(),
                type: 'entry'
            }
        ]
    };

    try {
        console.log('Sending payload:', JSON.stringify(payload));
        const response = await axios.post('http://localhost:5000/api/biometrics/sync', payload, {
            // Mock auth headers if needed
        });
        console.log(`[SUCCESS] API Response: ${response.status}`, response.data);
    } catch (e) {
        console.error(`[FAILURE] API Request Failed:`, e.response ? e.response.data : e.message);
        if (e.response && e.response.status === 401) {
            console.log('[INFO] Authentication failed. This confirms the endpoint is protected. Actual devices need a valid token.');
        }
    }

    console.log('\n--- DIAGNOSIS COMPLETE ---');
}

diagnose()
    .catch(e => console.error(e))
    .finally(async () => {
        await prisma.$disconnect();
    });
