const { Pool } = require('pg');
require('dotenv').config();

async function checkColumns() {
    const pool = new Pool({
        host: process.env.DB_HOST,
        port: process.env.DB_PORT,
        database: process.env.DB_NAME,
        user: process.env.DB_USER,
        password: process.env.DB_PASSWORD,
    });

    try {
        console.log('--- Columns in users table ---');
        const userCols = await pool.query(`
            SELECT column_name, data_type 
            FROM information_schema.columns 
            WHERE table_name = 'users'
        `);
        console.log(userCols.rows.map(r => `${r.column_name} (${r.data_type})`));

        console.log('--- Roles count ---');
        const rolesCount = await pool.query('SELECT count(*) FROM roles');
        console.log('Roles count:', rolesCount.rows[0].count);

        console.log('--- Permissions count ---');
        try {
            const permsCount = await pool.query('SELECT count(*) FROM permissions');
            console.log('Permissions count:', permsCount.rows[0].count);
        } catch (e) { console.log('Permissions table error:', e.message); }

        await pool.end();
    } catch (err) {
        console.error('Error:', err);
        await pool.end();
    }
}

checkColumns();
