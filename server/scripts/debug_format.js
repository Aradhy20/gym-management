require('dotenv').config({ path: '../.env' });
const prisma = require('../config/prismaClient');
const SoapClient = require('../utils/soapClient');

async function debugExactFormat() {
    try {
        const devices = await prisma.biometric_devices.findMany({ where: { is_active: true } });
        const device = devices[0];

        const toDate = new Date();
        const fromDate = new Date();
        fromDate.setDate(fromDate.getDate() - 2);

        const fromStr = fromDate.toISOString().replace('T', ' ').split('.')[0];
        const toStr = toDate.toISOString().replace('T', ' ').split('.')[0];

        const xmlBody = SoapClient.createGetTransactionsLogBody(fromStr, toStr, device);
        const soapRes = await SoapClient.sendRequest(device.ip_address, device.port, 'http://tempuri.org/GetTransactionsLog', xmlBody);

        const responseBody = soapRes.data['soap:Envelope']['soap:Body'][0]['GetTransactionsLogResponse'][0];
        const strDataList = responseBody['strDataList'] ? responseBody['strDataList'][0] : '';

        const lines = strDataList.split('\n').filter(l => l.trim().length > 0);

        console.log('--- FIRST 5 LINES EXACT CONTENT ---');
        lines.slice(0, 5).forEach((line, i) => {
            console.log(`[Line ${i}]: "${line}"`);
        });
        console.log('-----------------------------------');

    } catch (e) {
        console.error(e);
    } finally {
        await prisma.$disconnect();
    }
}

debugExactFormat();
