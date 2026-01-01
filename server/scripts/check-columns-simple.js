const pool = require('../config/db');

async function checkColumns(tableName) {
    try {

        console.log('\nUSERS:');
        const usr = await pool.query('SELECT * FROM users LIMIT 1');
        if (usr.rows.length > 0) console.log(Object.keys(usr.rows[0]).join(', '));
        else {
            const res = await pool.query("SELECT column_name FROM information_schema.columns WHERE table_name = 'users'");
            console.log(res.rows.map(r => r.column_name).join(', '));
        }

    } catch (err) {
        console.error('Error:', err);
    } finally {
        pool.end();
    }
}

checkColumns();
