const pool = require('../config/db');

async function checkColumns() {
    try {
        console.log('Checking PACKAGES columns...');
        const pkg = await pool.query('SELECT * FROM packages LIMIT 1');
        if (pkg.rows.length > 0) {
            console.log('PACKAGES KEYS:', Object.keys(pkg.rows[0]));
        } else {
            // If empty, fallback to schema info again but cleaner
            const res = await pool.query("SELECT column_name FROM information_schema.columns WHERE table_name = 'packages'");
            console.log('PACKAGES SCHEMA:', res.rows.map(r => r.column_name));
        }

        console.log('Checking PAYMENTS columns...');
        const pay = await pool.query('SELECT * FROM payments LIMIT 1');
        if (pay.rows.length > 0) {
            console.log('PAYMENTS KEYS:', Object.keys(pay.rows[0]));
        } else {
            const res = await pool.query("SELECT column_name FROM information_schema.columns WHERE table_name = 'payments'");
            console.log('PAYMENTS SCHEMA:', res.rows.map(r => r.column_name));
        }

    } catch (err) {
        console.error('Error:', err);
    } finally {
        pool.end();
    }
}

checkColumns();
