const { Pool } = require('pg');
require('dotenv').config();

async function checkPermColumns() {
    const pool = new Pool({
        host: process.env.DB_HOST,
        port: process.env.DB_PORT,
        database: process.env.DB_NAME,
        user: process.env.DB_USER,
        password: process.env.DB_PASSWORD,
    });

    try {
        console.log('--- Columns in permissions table ---');
        const cols = await pool.query(`
            SELECT column_name, data_type 
            FROM information_schema.columns 
            WHERE table_name = 'permissions'
        `);
        console.log(cols.rows.map(r => `${r.column_name} (${r.data_type})`));
        await pool.end();
    } catch (err) {
        console.error('Error:', err);
        await pool.end();
    }
}

checkPermColumns();
