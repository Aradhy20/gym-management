const pool = require('../config/db');

async function addTaxColumns() {
    const client = await pool.connect();
    try {
        console.log('Adding tax columns to invoices table...');

        // Add tax_percentage column
        await client.query(`
      ALTER TABLE invoices 
      ADD COLUMN IF NOT EXISTS tax_percentage DECIMAL(5,2) DEFAULT 0.00;
    `);
        console.log('Added tax_percentage column.');

        // Add tax_type column
        await client.query(`
      ALTER TABLE invoices 
      ADD COLUMN IF NOT EXISTS tax_type VARCHAR(50) DEFAULT NULL;
    `);
        console.log('Added tax_type column.');

        console.log('Migration completed successfully.');
    } catch (err) {
        console.error('Migration failed:', err);
    } finally {
        client.release();
        pool.end();
    }
}

addTaxColumns();
