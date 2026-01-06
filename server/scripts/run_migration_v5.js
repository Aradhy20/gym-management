const { Pool } = require('pg');
const fs = require('fs');
const path = require('path');
require('dotenv').config();

const pool = new Pool({
    host: process.env.DB_HOST,
    port: process.env.DB_PORT,
    database: process.env.DB_NAME,
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
});

async function migrate() {
    try {
        console.log('🔄 Starting Migration V5 (Device Groups)...');

        const sqlPath = path.join(__dirname, '../migrations/v5_device_groups.sql');
        const sql = fs.readFileSync(sqlPath, 'utf8');

        await pool.query(sql);

        console.log('✅ Migration V5 completed successfully!');
    } catch (err) {
        console.error('❌ Migration V5 failed:', err);
    } finally {
        await pool.end();
    }
}

migrate();
