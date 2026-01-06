require('dotenv').config({ path: '../.env' });
const prisma = require('../config/prismaClient');
const SoapClient = require('../utils/soapClient');

async function debugRecentLogs() {
    try {
        console.log('--- Debugging Recent Logs ---');

        const devices = await prisma.biometric_devices.findMany({
            where: { is_active: true }
        });

        console.log(`Found ${devices.length} active devices.`);

        for (const device of devices) {
            console.log(`\nDevice: ${device.device_name} (ID: ${device.id})`);
            console.log(`Last Sync Time in DB: ${device.last_sync_time}`);

            // Fetch last 24 hours
            const toDate = new Date();
            const fromDate = new Date();
            fromDate.setDate(fromDate.getDate() - 1);

            const fromStr = fromDate.toISOString().replace('T', ' ').split('.')[0];
            const toStr = toDate.toISOString().replace('T', ' ').split('.')[0];

            console.log(`Fetching logs from ${fromStr} to ${toStr} ...`);

            const xmlBody = SoapClient.createGetTransactionsLogBody(fromStr, toStr, device);
            const soapRes = await SoapClient.sendRequest(device.ip_address, device.port, 'http://tempuri.org/GetTransactionsLog', xmlBody);

            if (!soapRes.success) {
                console.error(`Request Failed: ${soapRes.error}`);
                continue;
            }

            const responseBody = soapRes.data['soap:Envelope']['soap:Body'][0]['GetTransactionsLogResponse'][0];
            const strDataList = responseBody['strDataList'] ? responseBody['strDataList'][0] : '';

            if (!strDataList) {
                console.log('Response: NO DATA (strDataList is empty)');
            } else {
                console.log('Response: DATA RECEIVED');
                console.log('--- PREVIEW (First 500 chars) ---');
                console.log(strDataList.substring(0, 500));
                console.log('---------------------------------');

                // Count lines
                const lines = strDataList.split('\n').filter(l => l.trim().length > 0);
                console.log(`Total records received: ${lines.length}`);
            }
        }

    } catch (e) {
        console.error('Fatal Error:', e);
    } finally {
        await prisma.$disconnect();
    }
}

debugRecentLogs();
