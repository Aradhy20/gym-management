require('dotenv').config({ path: '../.env' });
const prisma = require('../config/prismaClient');
const SoapClient = require('../utils/soapClient');

async function listPins() {
    try {
        const devices = await prisma.biometric_devices.findMany({ where: { is_active: true } });
        if (devices.length === 0) return;

        const device = devices[0]; // Check first device
        console.log(`Checking device: ${device.device_name}`);

        const toDate = new Date();
        const fromDate = new Date();
        fromDate.setDate(fromDate.getDate() - 2); // Check 48 hours to be safe

        const fromStr = fromDate.toISOString().replace('T', ' ').split('.')[0];
        const toStr = toDate.toISOString().replace('T', ' ').split('.')[0];

        const xmlBody = SoapClient.createGetTransactionsLogBody(fromStr, toStr, device);
        const soapRes = await SoapClient.sendRequest(device.ip_address, device.port, 'http://tempuri.org/GetTransactionsLog', xmlBody);

        if (!soapRes.success) {
            console.log('Failed to fetch.');
            return;
        }

        const responseBody = soapRes.data['soap:Envelope']['soap:Body'][0]['GetTransactionsLogResponse'][0];
        const strDataList = responseBody['strDataList'] ? responseBody['strDataList'][0] : '';

        const lines = strDataList.split('\n');
        const pins = new Set();

        lines.forEach(line => {
            const match = line.match(/PIN=(\w+)/);
            if (match && match[1]) {
                pins.add(match[1]);
            }
        });

        console.log(`Found ${pins.size} unique PINs in last 48h.`);
        console.log('--- Sample PINs ---');
        console.log(Array.from(pins).slice(0, 50).join(', '));

        if (pins.has('44824')) {
            console.log('\n✅ PIN 44824 FOUND in logs!');
        } else {
            console.log('\n❌ PIN 44824 NOT found in logs.');
        }

    } catch (e) {
        console.error(e);
    } finally {
        await prisma.$disconnect();
    }
}

listPins();
