const pool = require('../config/db');
const fs = require('fs');
const path = require('path');

const runMigration = async () => {
    const client = await pool.connect();
    try {
        console.log('Running v7_create_attendance_logs migration...');
        const sql = fs.readFileSync(path.join(__dirname, '../migrations/v7_create_attendance_logs.sql'), 'utf8');
        await client.query(sql);
        console.log('Migration completed successfully');
    } catch (err) {
        console.error('Migration failed:', err);
    } finally {
        client.release();
        process.exit();
    }
};

runMigration();
