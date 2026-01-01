const pool = require('../config/db');

async function updateTaxStructure() {
    const client = await pool.connect();
    try {
        console.log('Updating tax structure in invoices table...');

        await client.query('BEGIN');

        // Drop old columns if they exist
        await client.query(`
      ALTER TABLE invoices 
      DROP COLUMN IF EXISTS tax_percentage,
      DROP COLUMN IF EXISTS tax_type;
    `);
        console.log('Dropped old tax columns.');

        // Add new taxes JSONB column
        await client.query(`
      ALTER TABLE invoices 
      ADD COLUMN IF NOT EXISTS taxes JSONB DEFAULT '[]'::jsonb;
    `);
        console.log('Added taxes JSONB column.');

        await client.query('COMMIT');
        console.log('Migration completed successfully.');
    } catch (err) {
        await client.query('ROLLBACK');
        console.error('Migration failed:', err);
    } finally {
        client.release();
        pool.end();
    }
}

updateTaxStructure();
