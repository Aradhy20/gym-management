require('dotenv').config({ path: '../.env' });
const prisma = require('../config/prismaClient');
const SoapClient = require('../utils/soapClient');
const fs = require('fs');
const path = require('path');

async function dumpLog() {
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

        const dumpPath = path.join(__dirname, '../raw_log_dump.txt');
        fs.writeFileSync(dumpPath, strDataList || 'EMPTY_RESPONSE');

        console.log(`Dumped ${strDataList.length} chars to ${dumpPath}`);

    } catch (e) {
        console.error(e);
    } finally {
        await prisma.$disconnect();
    }
}

dumpLog();
