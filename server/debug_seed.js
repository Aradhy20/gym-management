const pool = require('./config/db');

async function debug() {
    try {
        console.log('Truncating gym_branches cascade...');
        await pool.query('TRUNCATE TABLE gym_branches RESTART IDENTITY CASCADE');
        console.log('Success');
        process.exit(0);
    } catch (e) {
        console.error(e);
        process.exit(1);
    }
}
debug();
