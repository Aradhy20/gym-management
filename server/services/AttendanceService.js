const prisma = require('../config/prismaClient');
const SoapClient = require('../utils/soapClient');

class AttendanceService {
    /**
     * Parse the raw string data from eSSL
     * Format usually: "PIN=101\tTime=2024-01-01 10:00:00\tStatus=0\tVerify=1\tWorkCode=0\n..."
     * @param {string} strDataList 
     */
    static parseLogs(strDataList) {
        if (!strDataList || typeof strDataList !== 'string') return [];

        const logs = [];
        const lines = strDataList.split('\n');

        for (const line of lines) {
            const trimmed = line.trim();
            if (!trimmed) continue;

            // Simple parser for key=value format
            const entry = {};
            // Check if line contains Key=Value pairs
            if (trimmed.includes('=')) {
                const parts = trimmed.split('\t'); // Tab separated
                parts.forEach(p => {
                    const [key, val] = p.split('=');
                    if (key && val) entry[key] = val;
                });
            } else {
                // Fallback: Assume positional TSV: PIN [TAB] Time [TAB] Status(opt)
                const parts = trimmed.split('\t');
                if (parts.length >= 2) {
                    entry.PIN = parts[0];
                    entry.Time = parts[1];
                    entry.Status = parts[2] || '0';
                    entry.Verify = parts[3] || '1';
                }
            }

            if (entry.PIN && entry.Time) {
                logs.push({
                    pin: entry.PIN,
                    time: entry.Time,
                    status: entry.Status || '0', // 0=CheckIn/Gen, 1=CheckOut often
                    verify: entry.Verify || '1',
                    raw: entry // Keep raw parts or reconstructed object
                });
            }
        }
        return logs;
    }

    /**
     * Sync Logs for a specific device
     * @param {number} deviceId 
     */
    static async syncDeviceLogs(deviceId) {
        try {
            // Get device details
            const device = await prisma.biometric_devices.findUnique({
                where: { id: parseInt(deviceId) }
            });

            if (!device) throw new Error('Device not found');
            if (!device.is_active) return { success: false, message: 'Device inactive' };

            // Determine Time Range
            // Default to yesterday if first time, or last sync time
            let fromDate = new Date();
            fromDate.setDate(fromDate.getDate() - 1);
            fromDate.setHours(0, 0, 0, 0);

            if (device.last_sync_time) {
                fromDate = new Date(device.last_sync_time);
            }

            // Format for specific device requirement if needed
            // eSSL often accepts YYYY-MM-DD HH:mm:ss
            const fromStr = fromDate.toISOString().replace('T', ' ').split('.')[0];
            const toStr = new Date().toISOString().replace('T', ' ').split('.')[0]; // Now

            // Call SOAP API
            const xmlBody = SoapClient.createGetDeviceLogsBody(fromStr, toStr, device);
            const soapRes = await SoapClient.sendRequest(device.ip_address, device.port, 'http://tempuri.org/DeviceCommand_GetDeviceLogs', xmlBody);

            if (!soapRes.success) {
                console.error(`Failed to sync logs from device ${device.device_name}: ${soapRes.error}`);
                return { success: false, message: soapRes.error };
            }

            // Parse Response
            const responseBody = soapRes.data['soap:Envelope']['soap:Body'][0]['DeviceCommand_GetDeviceLogsResponse'][0];
            const strDataList = responseBody['DeviceCommand_GetDeviceLogsResult'] ? responseBody['DeviceCommand_GetDeviceLogsResult'][0] : '';
            // console.log('--- [DEBUG] Raw Device Data Start ---');
            // console.log(strDataList);
            // console.log('--- [DEBUG] Raw Device Data End ---');

            const logs = this.parseLogs(strDataList);
            console.log(`[Attendance] Fetched ${logs.length} logs from ${device.device_name}`);

            let insertedCount = 0;
            if (logs.length > 0) {
                // Bulk prepare data
                // We need to map PIN to User ID one by one or bulk fetch map
                // To be safe and handling text vs int pins, we iterate or optimize.

                // Optimization: Collect all unique PINs
                const uniquePins = [...new Set(logs.map(l => l.pin))];

                // Fetch users for these PINs
                const users = await prisma.users.findMany({
                    where: {
                        university_code: { in: uniquePins }
                    },
                    select: { id: true, university_code: true }
                });

                // Map PIN -> UserID
                const pinToUserId = {};
                users.forEach(u => {
                    if (u.university_code) pinToUserId[u.university_code] = u.id;
                });

                // Prepare records
                const recordsToInsert = [];
                for (const log of logs) {
                    const userId = pinToUserId[log.pin];
                    if (userId) {
                        recordsToInsert.push({
                            user_id: userId,
                            device_id: device.id,
                            punch_time: new Date(log.time), // Log time is usually local string
                            punch_type: log.status,
                            raw_data: JSON.stringify(log.raw || log)
                        });
                    }
                }

                if (recordsToInsert.length > 0) {
                    const result = await prisma.attendance_logs.createMany({
                        data: recordsToInsert,
                        skipDuplicates: true
                    });
                    insertedCount = result.count;
                }

                console.log(`[Attendance] Inserted ${insertedCount} new logs.`);
            }

            // Update Last Sync Time
            await prisma.biometric_devices.update({
                where: { id: device.id },
                data: { last_sync_time: new Date() }
            });

            return { success: true, count: logs.length, inserted: insertedCount };

        } catch (e) {
            console.error('[AttendanceService] Error:', e);
            throw e; // Or return error object
        }
    }

    /**
     * Sync All Active Devices
     */
    static async syncAllDevices() {
        console.log('[Attendance] Starting full sync cycle...');
        try {
            const devices = await prisma.biometric_devices.findMany({
                where: { is_active: true },
                select: { id: true }
            });

            const results = [];
            for (const dev of devices) {
                try {
                    const res = await this.syncDeviceLogs(dev.id);
                    results.push({ id: dev.id, ...res });
                } catch (e) {
                    results.push({ id: dev.id, success: false, error: e.message });
                }
            }
            return results;
        } catch (err) {
            console.error('[AttendanceService] Global Sync Error:', err);
            return [];
        }
    }
}

module.exports = AttendanceService;
