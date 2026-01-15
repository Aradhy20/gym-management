const { Pool } = require('pg');
const path = require('path');
const dotenv = require('dotenv');

dotenv.config({ path: path.join(__dirname, '.env.development') });
dotenv.config();

const pool = new Pool({
    connectionString: process.env.DATABASE_URL,
});

async function verify() {
    const client = await pool.connect();
    try {
        const usersCount = await client.query('SELECT count(*) FROM users');
        const userRolesCount = await client.query('SELECT count(*) FROM user_roles');
        const gymBranchesCount = await client.query('SELECT count(*) FROM gym_branches');
        const devicesCount = await client.query('SELECT count(*) FROM biometric_devices');

        // Check auth_user_id
        const nullAuth = await client.query('SELECT count(*) FROM users WHERE auth_user_id IS NULL');

        // Check direction
        const devices = await client.query('SELECT id, direction FROM biometric_devices');

        console.log('--- Verification Results ---');
        console.log(`Users: ${usersCount.rows[0].count}`);
        console.log(`User Roles: ${userRolesCount.rows[0].count}`);
        console.log(`Gym Branches: ${gymBranchesCount.rows[0].count}`);
        console.log(`Biometric Devices: ${devicesCount.rows[0].count}`);
        console.log(`Users with NULL auth_user_id: ${nullAuth.rows[0].count}`);
        console.log('Devices:', devices.rows);

    } catch (e) {
        console.error('Verification failed:', e);
    } finally {
        client.release();
        pool.end();
    }
}

verify();
