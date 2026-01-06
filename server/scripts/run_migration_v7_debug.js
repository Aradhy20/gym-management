const pool = require('../config/db');
const fs = require('fs');
const path = require('path');

const runMigration = async () => {
    console.log('Current directory:', __dirname);
    const filePath = path.join(__dirname, '../migrations/v7_create_attendance_logs.sql');
    console.log('Reading file from:', filePath);

    if (!fs.existsSync(filePath)) {
        console.error('File does not exist!');
        process.exit(1);
    }

    const client = await pool.connect();
    try {
        console.log('Running v7_create_attendance_logs migration...');
        const sql = fs.readFileSync(filePath, 'utf8');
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
