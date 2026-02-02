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
      // Sanitize IP: Remove protocol and trailing slashes
      let cleanIp = targetIp.replace(/^https?:\/\//, '').replace(/\/$/, '');

      const url = `http://${cleanIp}:${port || 80}/iclock/webservice.asmx`;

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

      // Check if response is HTML (Login page interception)
      if (typeof response.data === 'string' && (response.data.trim().startsWith('<!DOCTYPE html') || response.data.trim().startsWith('<html'))) {
        throw new Error(`Device returned HTML Login Page instead of SOAP XML. Check Device IP/Auth configuration. (Endpoint: ${usedIp})`);
      }

      status = 'success';
      // Sanitize response: Escape ampersands that aren't already part of an entity
      const cleanXml = response.data.replace(/&(?!(amp;|lt;|gt;|quot;|apos;|#\d+;))/g, "&amp;");

      responseData = cleanXml; // Store clean XML in logs if needed, or origin? Storing origin might be better for debug, but clean for parsing.
      // Let's store the raw response in logs for truth, but use clean for parsing.
      // Actually, responseData used for logging below uses raw JSON stringify of response usually? 
      // The original code was: responseData = JSON.stringify(response.data);
      // But response.data is string. 
      // Let's keep responseData as the raw string for debug logging.
      responseData = typeof response.data === 'string' ? response.data : JSON.stringify(response.data);

      console.log('[DEBUG] Raw SOAP Response:', responseData);

      const result = await parseStringPromise(cleanXml);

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
      // Also log the actual response data if available to see parsing errors
      if (error.response && error.response.data) {
        console.error(`[SOAP ERROR RESPONSE]`, error.response.data);
      }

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

  static escapeXml(unsafe) {
    if (unsafe === null || unsafe === undefined) return '';
    return unsafe.toString()
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;')
      .replace(/'/g, '&apos;');
  }

  static createUpdateEmployeeExBody(user, device) {
    // EmployeeCode should already be sanitized (alphanumeric only) via biometric_id
    const safeCode = this.escapeXml(user.employeeCode);

    // Build XML parts
    let xml = `<UpdateEmployeeEx xmlns="http://tempuri.org/">
      <UserName>${this.escapeXml(device.username || 'admin')}</UserName>
      <Password>${this.escapeXml(device.password || '')}</Password>
      <EmployeeCode>${safeCode}</EmployeeCode>
      <EmployeeName>${this.escapeXml(user.name)}</EmployeeName>
      <EmployeeLocation>${this.escapeXml(user.location || 'WEB-01')}</EmployeeLocation>
      <EmployeeRole>${this.escapeXml(user.role || 'Member')}</EmployeeRole>
      <EmployeeVerificationType>${this.escapeXml(user.verificationType || '1,2,3,4')}</EmployeeVerificationType>
      <EmployeeExpiryFrom>${this.escapeXml(user.expiryFrom ? user.expiryFrom + 'T00:00:00' : '')}</EmployeeExpiryFrom>
      <EmployeeExpiryTo>${this.escapeXml(user.expiryTo ? user.expiryTo + 'T23:59:59' : '')}</EmployeeExpiryTo>
      <EmployeeCardNumber>${this.escapeXml(user.cardNumber || safeCode)}</EmployeeCardNumber>
      <GroupId>${this.escapeXml(user.groupId || 1)}</GroupId>
      <EmployeePhoto>${this.escapeXml(user.photoBase64 || '')}</EmployeePhoto>`;

    xml += `</UpdateEmployeeEx>`;

    return xml;
  }

  static createBlockUnblockBody(user, device, block) {
    return `<DeviceCommand_BlockUnBlockUser xmlns="http://tempuri.org/">
      <UserName>${this.escapeXml(device.username || 'admin')}</UserName>
      <Password>${this.escapeXml(device.password || '')}</Password>
      <DeviceSerialNumber>${this.escapeXml(device.serial_number || device.device_name)}</DeviceSerialNumber>
      <EmployeeCode>${this.escapeXml(user.employeeCode)}</EmployeeCode>
      <BlockUser>${this.escapeXml(block)}</BlockUser>
    </DeviceCommand_BlockUnBlockUser>`;
  }

  static createGetDeviceLogsBody(fromDate, toDate, device) {
    return `<DeviceCommand_GetDeviceLogs xmlns="http://tempuri.org/">
      <UserName>${this.escapeXml(device.username || 'admin')}</UserName>
      <Password>${this.escapeXml(device.password || '')}</Password>
      <DeviceSerialNumber>${this.escapeXml(device.serial_number || device.device_name)}</DeviceSerialNumber>
      <varFromDate>${this.escapeXml(fromDate)}</varFromDate>
      <varToDate>${this.escapeXml(toDate)}</varToDate>
    </DeviceCommand_GetDeviceLogs>`;
  }
  static async getDeviceLogs(device, dateStr) {
    // Determine Location: Use uppercase device name as fallback if no location field
    // In future we might want to store 'location_string' in DB
    const location = device.device_name ? device.device_name.toUpperCase() : 'UNISEX-GYM';

    const xml = `<?xml version="1.0" encoding="utf-8"?>
<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
               xmlns:xsd="http://www.w3.org/2001/XMLSchema"
               xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">
  <soap:Body>
    <GetDeviceLogs xmlns="http://tempuri.org/">
      <UserName>${this.escapeXml(device.username || 'admin')}</UserName>
      <Password>${this.escapeXml(device.password || '')}</Password>
      <Location>${this.escapeXml(location)}</Location>
      <LogDate>${this.escapeXml(dateStr)}</LogDate>
    </GetDeviceLogs>
  </soap:Body>
</soap:Envelope>`;

    const action = 'http://tempuri.org/GetDeviceLogs';

    // logic similar to sendRequest but specialized for this return type
    // We can reuse sendRequest if we pass the body, but sendRequest wraps in Envelope which we just built manually?
    // Wait, sendRequest takes BODY (contents of soap:Body).
    // so I should just construct the INNER part.

    const innerBody = `<GetDeviceLogs xmlns="http://tempuri.org/">
      <UserName>${this.escapeXml(device.username || 'admin')}</UserName>
      <Password>${this.escapeXml(device.password || '')}</Password>
      <Location>${this.escapeXml(location)}</Location>
      <LogDate>${this.escapeXml(dateStr)}</LogDate>
    </GetDeviceLogs>`;

    return this.sendRequest(device.ip_address, device.port || 80, action, innerBody);
  }
}

module.exports = SoapClient;
