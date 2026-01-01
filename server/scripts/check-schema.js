const pool = require('../config/db');

async function checkSchema() {
    try {
        const subs = await pool.query("SELECT column_name FROM information_schema.columns WHERE table_name = 'subscriptions'");
        console.log('SUBS_COLS: ' + subs.rows.map(r => r.column_name).join(', '));

        const payments = await pool.query("SELECT column_name FROM information_schema.columns WHERE table_name = 'payments'");
        console.log('PAYMENTS_COLS: ' + payments.rows.map(r => r.column_name).join(', '));

    } catch (err) {
        console.error('Error:', err);
    } finally {
        pool.end();
    }
}

checkSchema();
