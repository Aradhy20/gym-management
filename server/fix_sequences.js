const { Pool } = require('pg');
const path = require('path');
const dotenv = require('dotenv');

dotenv.config({ path: path.join(__dirname, '.env.development') });
dotenv.config();

const pool = new Pool({
    connectionString: process.env.DATABASE_URL,
});

async function fixSequences() {
    const client = await pool.connect();
    try {
        console.log('Fixing sequences...');

        // Get all tables with an 'id' column
        const res = await client.query(`
      SELECT table_name 
      FROM information_schema.columns 
      WHERE table_schema = 'public' 
      AND column_name = 'id' 
      AND data_type IN ('integer', 'bigint');
    `);

        for (const row of res.rows) {
            const table = row.table_name;
            const validTables = [
                'users', 'attendance_logs', 'biometric_devices', 'device_sync_logs',
                'gym_branches', 'subscriptions', 'invoices', 'payments',
                'roles', 'packages', 'shifts'
            ];
            // safer to just try all or specific ones. 
            // Let's try dynamic check if sequence exists

            try {
                // This query resets the sequence to MAX(id) + 1
                const query = `SELECT setval(pg_get_serial_sequence('${table}', 'id'), COALESCE((SELECT MAX(id) + 1 FROM "${table}"), 1), false);`;
                await client.query(query);
                console.log(`Updated sequence for ${table}`);
            } catch (err) {
                // Ignore if no sequence (e.g. not serial)
                // console.warn(`Could not update sequence for ${table}:`, err.message);
            }
        }
        console.log('Sequences fixed.');
    } catch (e) {
        console.error('Sequence fix failed:', e);
    } finally {
        client.release();
        pool.end();
    }
}

fixSequences();
