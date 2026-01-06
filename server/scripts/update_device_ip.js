const pool = require('../config/db');

const updateDeviceIP = async () => {
    try {
        const res = await pool.query(
            "UPDATE biometric_devices SET ip_address = '192.168.1.201', port = 4370 WHERE device_name = 'E-BTC' RETURNING *"
        );
        console.log('Updated Device:', res.rows[0]);
    } catch (err) {
        console.error('Error:', err);
    } finally {
        pool.end();
    }
};

updateDeviceIP();
