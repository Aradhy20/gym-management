const { Pool } = require('pg');
const fs = require('fs');
const path = require('path');
require('dotenv').config();

async function runMigration() {
    const pool = new Pool({
        host: process.env.DB_HOST,
        port: process.env.DB_PORT,
        database: process.env.DB_NAME,
        user: process.env.DB_USER,
        password: process.env.DB_PASSWORD,
    });

    try {
        console.log('📄 Reading migration file...');
        const migrationPath = path.join(__dirname, '../migrations/v2_rbac_migration.sql');
        const migrationSql = fs.readFileSync(migrationPath, 'utf8');

        console.log('🔨 Executing migration...');
        await pool.query(migrationSql);

        console.log('✅ Migration executed successfully!');

        await pool.end();
        process.exit(0);
    } catch (error) {
        console.error('❌ Migration failed:', error.message);
        console.error('');
        console.error('Full error:', error);
        await pool.end();
        process.exit(1);
    }
}

runMigration();
