require('dotenv').config({ path: '../.env' }); // Load env from parent dir
const prisma = require('../config/prismaClient');
const SoapClient = require('../utils/soapClient');

const TARGET_PIN = '44824';

async function fetchUserLogs() {
    try {
        console.log(`Searching for logs for PIN: ${TARGET_PIN}...`);

        // 1. Get Active Devices
        const devices = await prisma.biometric_devices.findMany({
            where: { is_active: true }
        });

        if (devices.length === 0) {
            console.log('No active devices found.');
            return;
        }

        console.log(`Found ${devices.length} active devices.`);

        // 2. Define Time Range (Last 7 Days)
        const toDate = new Date();
        const fromDate = new Date();
        fromDate.setDate(fromDate.getDate() - 7);

        const fromStr = fromDate.toISOString().replace('T', ' ').split('.')[0];
        const toStr = toDate.toISOString().replace('T', ' ').split('.')[0];

        console.log(`Fetching logs from ${fromStr} to ${toStr}...`);

        // 3. Loop devices and fetch
        for (const device of devices) {
            console.log(`\nConnecting to device: ${device.device_name} (${device.ip_address})...`);

            try {
                const xmlBody = SoapClient.createGetTransactionsLogBody(fromStr, toStr, device);
                const soapRes = await SoapClient.sendRequest(device.ip_address, device.port, 'http://tempuri.org/GetTransactionsLog', xmlBody);

                if (!soapRes.success) {
                    console.error(`Failed to fetch from ${device.device_name}: ${soapRes.error}`);
                    continue;
                }

                const responseBody = soapRes.data['soap:Envelope']['soap:Body'][0]['GetTransactionsLogResponse'][0];
                const strDataList = responseBody['strDataList'] ? responseBody['strDataList'][0] : '';

                if (!strDataList) {
                    console.log('No data returned from device.');
                    continue;
                }

                // 4. Filter for Target PIN
                const lines = strDataList.split('\n');
                let foundCount = 0;

                console.log(`Scanning ${lines.length} log lines...`);

                lines.forEach(line => {
                    if (line.includes(`PIN=${TARGET_PIN}`)) {
                        console.log(`[MATCH] ${device.device_name}: ${line.trim()}`);
                        foundCount++;
                    }
                });

                if (foundCount === 0) {
                    console.log(`No logs found for PIN ${TARGET_PIN} on this device.`);
                } else {
                    console.log(`Found ${foundCount} records for user ${TARGET_PIN}.`);
                }

            } catch (err) {
                console.error(`Error processing device ${device.device_name}:`, err.message);
            }
        }

    } catch (e) {
        console.error('Fatal Error:', e);
    } finally {
        await prisma.$disconnect();
    }
}

fetchUserLogs();
