const { Pool } = require('pg');
require('dotenv').config();

const pool = new Pool({
    host: process.env.DB_HOST,
    port: process.env.DB_PORT,
    database: process.env.DB_NAME,
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
});

async function verify() {
    try {
        console.log('Verifying branches table...');
        const res = await pool.query("SELECT to_regclass('public.branches')");
        if (res.rows[0].to_regclass) {
            console.log('✅ Table "branches" EXISTS');
            const cols = await pool.query("SELECT column_name FROM information_schema.columns WHERE table_name = 'branches'");
            console.log('Columns:', cols.rows.map(r => r.column_name).join(', '));
        } else {
            console.log('❌ Table "branches" DOES NOT EXIST');
        }
    } catch (err) {
        console.error('Error:', err);
    } finally {
        await pool.end();
    }
}

verify();
