const pool = require('../config/db');

const updateUserAndCheckDevice = async () => {
    try {
        // 1. Update User 12 with university_code '44824'
        const updateRes = await pool.query(
            "UPDATE users SET university_code = '44824' WHERE id = 12 RETURNING id, first_name, university_code, home_branch_id"
        );
        console.log('Updated User:', updateRes.rows[0]);

        // 2. Check Devices for this user's branch
        const branchId = updateRes.rows[0].home_branch_id;
        const deviceRes = await pool.query(
            "SELECT * FROM biometric_devices WHERE branch_id = $1",
            [branchId]
        );
        console.log('Devices in Branch:', deviceRes.rows);

    } catch (err) {
        console.error('Error:', err);
    } finally {
        pool.end();
    }
};

updateUserAndCheckDevice();
