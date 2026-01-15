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
  static async sendRequest(ip, port, action, body, backupIp) {
    // Construct the full SOAP Envelope
    const xml = `<?xml version="1.0" encoding="utf-8"?>
<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">
  <soap:Body>
    ${body}
  </soap:Body>
</soap:Envelope>`;

    const makeRequest = async (targetIp) => {
      let baseUrl = targetIp;
      if (!baseUrl.startsWith('http://') && !baseUrl.startsWith('https://')) {
        baseUrl = `http://${baseUrl}`;
      }
      const url = `${baseUrl}:${port || 80}/iclock/WebAPIService.asmx`;

      console.log(`[SOAP] Sending to ${url} | Action: ${action}`);
      return axios.post(url, xml, {
        headers: {
          'Content-Type': 'text/xml; charset=utf-8',
          'SOAPAction': action
        },
        timeout: 15000 // Reduced timeout for failover (15s)
      });
    };

    let response;
    let usedIp = ip;
    let status = 'pending';
    let responseData = '';
    let errorMsg = '';

    try {
      console.log('\n================================================================================');
      console.log('🚀 SENDING SOAP REQUEST');
      console.log('================================================================================');

      try {
        response = await makeRequest(ip);
      } catch (primaryErr) {
        console.warn(`[SOAP] Primary IP ${ip} failed: ${primaryErr.message}`);
        if (backupIp) {
          console.log(`[SOAP] Attempting Backup IP ${backupIp}...`);
          usedIp = backupIp;
          response = await makeRequest(backupIp);
        } else {
          throw primaryErr;
        }
      }

      status = 'success';
      responseData = JSON.stringify(response.data);

      const result = await parseStringPromise(response.data);

      // Extract Serial Number from XML Body
      const serialMatch = body.match(/<SerialNumber>(.*?)<\/SerialNumber>/);
      const serialNumber = serialMatch ? serialMatch[1] : null;

      // Async Log
      prisma.device_sync_logs.create({
        data: {
          biometric_id: serialNumber,
          command_type: action.split('/').pop(),
          endpoint: usedIp,
          request_xml: xml,
          response_message: responseData.substring(0, 1000),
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

      console.error(`[SOAP ERROR] All attempts failed. Last error: ${error.message}`);

      // Extract Serial Number
      const serialMatch = body.match(/<SerialNumber>(.*?)<\/SerialNumber>/);
      const serialNumber = serialMatch ? serialMatch[1] : null;

      prisma.device_sync_logs.create({
        data: {
          biometric_id: serialNumber,
          command_type: action.split('/').pop(),
          endpoint: usedIp, // The last attempted IP
          request_xml: xml,
          response_message: responseData.substring(0, 1000),
          status: status
        }
      }).catch(e => console.error('Log Error:', e));

      if (error.response) {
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
