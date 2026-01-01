const pool = require('../config/db');

async function checkSchema() {
    try {
        const tables = ['users', 'packages', 'subscriptions', 'payments'];
        for (const table of tables) {
            const res = await pool.query(`SELECT column_name FROM information_schema.columns WHERE table_name = '${table}'`);
            console.log(`\nTABLE: ${table.toUpperCase()}`);
            console.log(JSON.stringify(res.rows.map(r => r.column_name)));
        }
    } catch (err) {
        console.error('Error:', err);
    } finally {
        pool.end();
    }
}

checkSchema();
