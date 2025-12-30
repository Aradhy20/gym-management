const { Pool } = require('pg');
require('dotenv').config();

async function checkDb() {
    const pool = new Pool({
        host: process.env.DB_HOST,
        port: process.env.DB_PORT,
        database: process.env.DB_NAME,
        user: process.env.DB_USER,
        password: process.env.DB_PASSWORD,
    });

    try {
        const res = await pool.query(`
            SELECT table_name 
            FROM information_schema.tables 
            WHERE table_schema = 'public'
        `);
        console.log('Tables:', res.rows.map(r => r.table_name));
        await pool.end();
    } catch (err) {
        console.error('Error:', err);
        await pool.end();
    }
}

checkDb();
