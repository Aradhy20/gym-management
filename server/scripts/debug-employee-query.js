const { Pool } = require('pg');
require('dotenv').config();

const pool = new Pool({
    host: process.env.DB_HOST,
    port: process.env.DB_PORT,
    database: process.env.DB_NAME,
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
});

async function testQuery() {
    try {
        console.log('Testing Employee Query...');

        const queryParams = [];
        let whereClause = "WHERE r.name IN ('branch_manager', 'trainer')";

        // Simulate defaults
        const limit = 10;
        const offset = 0;
        const sortBy = 'u.created_at';
        const sortOrder = 'desc';

        const listQuery = `
            SELECT u.id, u.first_name, u.last_name, u.email, u.phone, r.name as role, u.home_branch_id, u.is_active, u.created_at
            FROM users u
            LEFT JOIN roles r ON u.role_id = r.id
            ${whereClause}
            ORDER BY ${sortBy} ${sortOrder}
            LIMIT $${queryParams.length + 1} OFFSET $${queryParams.length + 2}
        `;

        const listParams = [...queryParams, limit, offset];

        console.log('Query:', listQuery);
        console.log('Params:', listParams);

        const res = await pool.query(listQuery, listParams);
        console.log('Success! Rows:', res.rows);
    } catch (err) {
        console.error('❌ Query Failed:', err);
    } finally {
        await pool.end();
    }
}

testQuery();
