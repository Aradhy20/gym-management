const { Pool } = require('pg');
const fs = require('fs');
const path = require('path');
require('dotenv').config();

async function runSchema() {
    const pool = new Pool({
        host: process.env.DB_HOST,
        port: process.env.DB_PORT,
        database: process.env.DB_NAME,
        user: process.env.DB_USER,
        password: process.env.DB_PASSWORD,
    });

    try {
        console.log('📄 Reading schema file...');
        const schemaPath = path.join(__dirname, '../schema/schema.sql');
        const schema = fs.readFileSync(schemaPath, 'utf8');

        console.log('🔨 Executing schema...');
        await pool.query(schema);

        console.log('✅ Schema executed successfully!');
        console.log('');
        console.log('Database tables created:');
        console.log('  ✓ gym_branches');
        console.log('  ✓ users');
        console.log('  ✓ permissions');
        console.log('  ✓ packages');
        console.log('  ✓ subscriptions');
        console.log('  ✓ invoices');
        console.log('  ✓ payments');
        console.log('  ✓ attendance_logs');
        console.log('  ✓ device_sync_logs');
        console.log('  ✓ food_library');
        console.log('  ✓ diet_plans');
        console.log('  ✓ diet_plan_details');
        console.log('  ✓ member_diet_assignments');
        console.log('  ✓ exercise_library');
        console.log('  ✓ workout_plans');
        console.log('  ✓ workout_plan_details');
        console.log('  ✓ member_workout_assignments');
        console.log('');

        await pool.end();
        process.exit(0);
    } catch (error) {
        console.error('❌ Schema execution failed:', error.message);
        console.error('');
        console.error('Full error:', error);
        await pool.end();
        process.exit(1);
    }
}

runSchema();
