const pool = require('../config/db');
const fs = require('fs');

async function checkColumns() {
    let output = '';
    try {
        const tables = ['users', 'payments', 'packages', 'subscriptions'];
        for (const table of tables) {
            const res = await pool.query(`SELECT column_name FROM information_schema.columns WHERE table_name = '${table}'`);
            output += `TABLE: ${table.toUpperCase()}\n`;
            output += res.rows.map(r => r.column_name).join(', ') + '\n\n';
        }
    } catch (err) {
        output += `Error: ${err.message}\n`;
    } finally {
        fs.writeFileSync('schema_log.txt', output);
        pool.end();
    }
}

checkColumns();
