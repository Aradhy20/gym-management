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
        console.log('🔄 Starting Migration V4 (Many-to-Many)...');

        const sqlPath = path.join(__dirname, '../migrations/v4_many_to_many.sql');
        const sql = fs.readFileSync(sqlPath, 'utf8');

        await pool.query(sql);

        console.log('✅ Migration V4 completed successfully!');
    } catch (err) {
        console.error('❌ Migration V4 failed:', err);
    } finally {
        await pool.end();
    }
}

migrate();
