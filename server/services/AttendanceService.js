const prisma = require('../config/prismaClient');
const SoapClient = require('../utils/soapClient');

class AttendanceService {
    /**
     * Parse the raw string data from eSSL
     * Format usually: "PIN=101\tTime=2024-01-01 10:00:00\tStatus=0\tVerify=1\tWorkCode=0\n..."
     * @param {string} strDataList 
     */
    /**
     * Parse the CSV-like string data from GetDeviceLogs
     * Format: "2026-02-02 17:49:50,24059153,Physical EDUCATION,UNISEX-GYM,INOUT;"
     */
    static parseLogs(strDataList) {
        if (!strDataList || typeof strDataList !== 'string') return [];

        const logs = [];
        // Split by semicolon first (based on observed output ending with ;)
        // Or split by newline if applicable? Ideally the format seems to be one line or separated by newlines/semicolons.
        // Debug output showed newlines. Let's split by newline first.
        const lines = strDataList.split(/[\r\n]+/);

        for (const line of lines) {
            const trimmed = line.trim();
            if (!trimmed) continue;

            // Expected: Date Time, UserID, Dept, Location, Type;
            // Remove trailing semicolon if exists
            const cleanLine = trimmed.replace(/;$/, '');
            const parts = cleanLine.split(',');

            if (parts.length >= 4) {
                // parts[0] = Timestamp (2026-02-02 17:49:50)
                // parts[1] = UserID / EmpCode
                // parts[2] = Dept
                // parts[3] = Location
                // parts[4] = Type (INOUT) - Optional?

                const timeStr = parts[0].trim();
                const userId = parts[1].trim();
                const type = parts[4] ? parts[4].trim() : '0';

                if (timeStr && userId) {
                    logs.push({
                        pin: userId,
                        time: timeStr,
                        status: type, // 'INOUT' or raw status
                        verify: '1', // Default
                        raw: cleanLine
                    });
                }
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

            // Fetch logs for TODAY (and maybe yesterday if near midnight? Let's stick to Today as requested first)
            // Format: DD-MMM-YYYY (e.g. 02-Feb-2026)
            const dateObj = new Date();
            const year = dateObj.getFullYear();
            const monthNames = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
            const month = monthNames[dateObj.getMonth()];
            const day = String(dateObj.getDate()).padStart(2, '0');
            const dateStr = `${day}-${month}-${year}`;

            console.log(`[Attendance Sync] Querying Device: ${device.device_name} for Date: ${dateStr}`);

            const soapRes = await SoapClient.getDeviceLogs(device, dateStr);

            if (!soapRes.success) {
                console.error(`Failed to sync logs from device ${device.device_name}: ${soapRes.error}`);
                return { success: false, message: soapRes.error };
            }

            // Parse Response: The result is in GetDeviceLogsResult
            const responseBody = soapRes.data['soap:Envelope']['soap:Body'][0]['GetDeviceLogsResponse'][0];
            const resultStr = responseBody['GetDeviceLogsResult'] ? responseBody['GetDeviceLogsResult'][0] : '';

            const logs = this.parseLogs(resultStr);
            console.log(`[Attendance] Fetched ${logs.length} logs from ${device.device_name}`);

            let insertedCount = 0;
            if (logs.length > 0) {
                // Bulk prepare data
                // Optimization: Collect all unique PINs
                const uniquePins = [...new Set(logs.map(l => l.pin))];

                // Fetch users for these PINs
                // Device uses biometric_id (EmployeeCode), not university_code
                const users = await prisma.users.findMany({
                    where: {
                        biometric_id: { in: uniquePins }
                    },
                    select: { id: true, biometric_id: true }
                });

                // Map PIN -> UserID
                const pinToUserId = {};
                users.forEach(u => {
                    if (u.biometric_id) pinToUserId[u.biometric_id] = u.id;
                });

                // Prepare records
                const recordsToInsert = [];
                for (const log of logs) {
                    const userId = pinToUserId[log.pin];
                    if (userId) {
                        recordsToInsert.push({
                            user_id: userId,
                            device_id: device.id,
                            punch_time: new Date(log.time), // Log time is usually local string, Date parse handles ISO-like
                            punch_type: log.status,
                            raw_data: JSON.stringify(log.raw)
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
