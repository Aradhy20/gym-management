const { Pool } = require('pg');
require('dotenv').config();

const pool = new Pool({
    host: process.env.DB_HOST,
    port: process.env.DB_PORT,
    database: process.env.DB_NAME,
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
});

async function testGetById() {
    try {
        console.log('1. Fetching first employee to get an ID...');
        const listQuery = `
            SELECT u.id, u.first_name, r.name as role
            FROM users u
            LEFT JOIN roles r ON u.role_id = r.id
            WHERE r.name IN ('branch_manager', 'trainer')
            LIMIT 1
        `;
        const listRes = await pool.query(listQuery);

        if (listRes.rows.length === 0) {
            console.log('No employees found to test with.');
            return;
        }

        const testId = listRes.rows[0].id;
        console.log(`Found Employee: ${listRes.rows[0].first_name} (ID: ${testId})`);

        console.log('2. Testing getById Query...');
        const query = `
            SELECT u.id, u.first_name, u.last_name, u.email, u.phone, u.role, u.role_id, u.home_branch_id, u.is_active, u.created_at,
                   r.name as role_name, b.name as branch_name
            FROM users u
            LEFT JOIN roles r ON u.role_id = r.id
            LEFT JOIN branches b ON u.home_branch_id = b.id
            WHERE u.id = $1 AND r.name IN ('branch_manager', 'trainer', 'super_admin')
        `;

        const { rows } = await pool.query(query, [testId]);
        console.log('Result:', rows[0]);

    } catch (err) {
        console.error('❌ Query Failed:', err);
    } finally {
        await pool.end();
    }
}

testGetById();
