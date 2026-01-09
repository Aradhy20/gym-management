const axios = require('axios');
const prisma = require('../config/prismaClient');
const { parseStringPromise } = require('xml2js');

class SoapClient {
  /**
   * Generic SOAP Request
   * @param {string} ip - Device IP
   * @param {number} port - Device Port (default 80 or user defined)
   * @param {string} action - SOAPAction (e.g., "http://tempuri.org/UpdateEmployeeEx")
   * @param {string} body - The inner XML body (inside soap:Body)
   */
  static async sendRequest(ip, port, action, body) {
    // Construct the full SOAP Envelope
    const xml = `<?xml version="1.0" encoding="utf-8"?>
<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">
  <soap:Body>
    ${body}
  </soap:Body>
</soap:Envelope>`;

    let baseUrl = ip;
    if (!baseUrl.startsWith('http://') && !baseUrl.startsWith('https://')) {
      baseUrl = `http://${baseUrl}`;
    }
    const url = `${baseUrl}:${port || 80}/iclock/WebAPIService.asmx`;

    let status = 'pending';
    let responseData = '';

    try {
      console.log('\n\n\n================================================================================');
      console.log('🚀 SENDING SOAP REQUEST TO DEVICE');
      console.log('================================================================================');
      console.log(`[SOAP] Sending to ${url} | Action: ${action}`);
      console.log('--------------------------------------------------------------------------------');
      console.log(xml);
      console.log('--------------------------------------------------------------------------------\n\n\n');

      const response = await axios.post(url, xml, {
        headers: {
          'Content-Type': 'text/xml; charset=utf-8',
          'SOAPAction': action
        },
        timeout: 30000 // 30s timeout
      });

      status = 'success';
      responseData = JSON.stringify(response.data);

      const result = await parseStringPromise(response.data);

      // Extract Serial Number from XML Body
      const serialMatch = body.match(/<SerialNumber>(.*?)<\/SerialNumber>/);
      const serialNumber = serialMatch ? serialMatch[1] : null;

      // Async Log (don't block)
      prisma.device_sync_logs.create({
        data: {
          biometric_id: serialNumber,
          command_type: action.split('/').pop(),
          endpoint: url,
          request_xml: xml,
          response_message: responseData.substring(0, 1000), // Truncate if needed
          status: status
        }
      }).catch(e => console.error('Log Error:', e));

      return {
        success: true,
        data: result
      };

    } catch (error) {
      status = 'error';
      responseData = error.response ? JSON.stringify(error.response.data) : error.message;

      console.error(`[SOAP ERROR] ${error.message} URL: ${url}`);

      // Extract Serial Number from XML Body (even on error)
      const serialMatch = body.match(/<SerialNumber>(.*?)<\/SerialNumber>/);
      const serialNumber = serialMatch ? serialMatch[1] : null;

      prisma.device_sync_logs.create({
        data: {
          biometric_id: serialNumber,
          command_type: action.split('/').pop(),
          endpoint: url,
          request_xml: xml,
          response_message: responseData.substring(0, 1000),
          status: status
        }
      }).catch(e => console.error('Log Error:', e));

      if (error.response) {
        console.error('[SOAP FAULT]', error.response.data);
        try {
          const fs = require('fs');
          const path = require('path');
          fs.writeFileSync(path.join(__dirname, '../last_soap_error.html'), error.response.data);
        } catch (e) { }
        return { success: false, error: error.response.data };
      }
      return { success: false, error: error.message };
    }
  }

  static createSetUserInfoBody(user, device) {
    return `<SetUserInfo xmlns="http://tempuri.org/">
      <ArgComKey>${process.env.BIOMETRIC_API_KEY || 0}</ArgComKey>
      <ArgID>${user.employeeCode}</ArgID>
      <ArgName>${user.name}</ArgName>
      <ArgPassword></ArgPassword>
      <ArgPrivilege>0</ArgPrivilege>
      <ArgEnabled>true</ArgEnabled>
      <ArgCardNo>${user.cardNumber || ''}</ArgCardNo>
    </SetUserInfo>`;
  }

  static createAddEmployeeBody(user, device) {
    const commandId = Math.floor(Date.now() / 1000);

    return `<AddEmployeeByCompanyShortName xmlns="http://tempuri.org/">
      <APIKey>${process.env.BIOMETRIC_API_KEY || ''}</APIKey>
      <EmployeeCode>${user.employeeCode}</EmployeeCode>
      <EmployeeName>${user.name}</EmployeeName>
      <CardNumber>${user.cardNumber || ''}</CardNumber>
      <GroupId>${user.groupId || 1}</GroupId>
      <CompanyCode>WOWDASH</CompanyCode> 
      <SerialNumber>${device.serial_number}</SerialNumber>
      <UserName>${device.username || 'admin'}</UserName>
      <UserPassword>${device.password || ''}</UserPassword>
      <CommandId>${commandId}</CommandId>
    </AddEmployeeByCompanyShortName>`;
  }

  static createBlockUnblockBody(user, device, block) {
    const commandId = Math.floor(Date.now() / 1000);

    return `<BlockUnblockUser xmlns="http://tempuri.org/">
      <APIKey>${process.env.BIOMETRIC_API_KEY || ''}</APIKey>
      <EmployeeCode>${user.employeeCode}</EmployeeCode>
      <EmployeeName>${user.name}</EmployeeName>
      <SerialNumber>${device.serial_number || device.device_name}</SerialNumber>
      <IsBlock>${block}</IsBlock>
      <UserName>${device.username || 'admin'}</UserName>
      <UserPassword>${device.password || ''}</UserPassword>
      <CommandId>${commandId}</CommandId>
    </BlockUnblockUser>`;
  }

  static createGetTransactionsLogBody(fromDate, toDate, device) {
    return `<GetTransactionsLog xmlns="http://tempuri.org/">
      <FromDateTime>${fromDate}</FromDateTime>
      <ToDateTime>${toDate}</ToDateTime>
      <SerialNumber>${device.serial_number || device.device_name}</SerialNumber>
      <UserName>${device.username || 'admin'}</UserName>
      <UserPassword>${device.password || ''}</UserPassword>
      <strDataList></strDataList>
    </GetTransactionsLog>`;
  }
}

module.exports = SoapClient;
