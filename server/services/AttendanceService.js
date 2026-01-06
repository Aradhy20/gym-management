const pool = require('../config/db');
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
            const parts = trimmed.split('\t'); // Tab separated
            parts.forEach(p => {
                const [key, val] = p.split('=');
                if (key && val) entry[key] = val;
            });

            if (entry.PIN && entry.Time) {
                logs.push({
                    pin: entry.PIN,
                    time: entry.Time,
                    status: entry.Status || '0', // 0=CheckIn/Gen, 1=CheckOut often
                    verify: entry.Verify || '1'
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
        const client = await pool.connect();
        try {
            // Get device details
            const devRes = await client.query('SELECT * FROM biometric_devices WHERE id = $1', [deviceId]);
            if (devRes.rows.length === 0) throw new Error('Device not found');
            const device = devRes.rows[0];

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
            const xmlBody = SoapClient.createGetTransactionsLogBody(fromStr, toStr, device);
            const soapRes = await SoapClient.sendRequest(device.ip_address, device.port, 'http://tempuri.org/GetTransactionsLog', xmlBody);

            if (!soapRes.success) {
                console.error(`Failed to sync logs from device ${device.device_name}: ${soapRes.error}`);
                return { success: false, message: soapRes.error };
            }

            // Parse Response
            // Response path: soap:Envelope > soap:Body > GetTransactionsLogResponse > strDataList
            // Note: xml2js handling requires careful path navigation
            const responseBody = soapRes.data['soap:Envelope']['soap:Body'][0]['GetTransactionsLogResponse'][0];
            const strDataList = responseBody['strDataList'] ? responseBody['strDataList'][0] : '';

            const logs = this.parseLogs(strDataList);
            console.log(`[Attendance] Fetched ${logs.length} logs from ${device.device_name}`);

            if (logs.length > 0) {
                // Insert logs
                let insertedCount = 0;
                for (const log of logs) {
                    // Match PIN to User ID (PIN is university_code OR id if fallback)
                    // We try matching university_code first
                    const userRes = await client.query(
                        'SELECT id FROM users WHERE university_code = $1 OR id::text = $1 LIMIT 1',
                        [log.pin]
                    );

                    if (userRes.rows.length > 0) {
                        const userId = userRes.rows[0].id;

                        // Insert
                        await client.query(
                            `INSERT INTO attendance_logs (user_id, device_id, punch_time, punch_type, raw_data)
                             VALUES ($1, $2, $3, $4, $5)
                             ON CONFLICT (user_id, punch_time) DO NOTHING`,
                            [userId, device.id, log.time, log.status, JSON.stringify(log)]
                        );
                        insertedCount++;
                    }
                }
                console.log(`[Attendance] Inserted ${insertedCount} new logs.`);
            }

            // Update Last Sync Time
            await client.query('UPDATE biometric_devices SET last_sync_time = NOW() WHERE id = $1', [device.id]);

            return { success: true, count: logs.length };

        } catch (e) {
            console.error('[AttendanceService] Error:', e);
            throw e;
        } finally {
            client.release();
        }
    }

    /**
     * Sync All Active Devices
     */
    static async syncAllDevices() {
        console.log('[Attendance] Starting full sync cycle...');
        const devRes = await pool.query('SELECT id FROM biometric_devices WHERE is_active = true');
        const results = [];

        for (const row of devRes.rows) {
            try {
                const res = await this.syncDeviceLogs(row.id);
                results.push({ id: row.id, ...res });
            } catch (e) {
                results.push({ id: row.id, success: false, error: e.message });
            }
        }
        return results;
    }
}

module.exports = AttendanceService;
