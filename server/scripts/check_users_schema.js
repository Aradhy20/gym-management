const path = require('path');
require('dotenv').config({ path: path.join(__dirname, '../.env') });
const pool = require('../config/db');

const checkSchema = async () => {
    try {
        const res = await pool.query('SELECT * FROM users LIMIT 0');
        console.log('Columns:', res.fields.map(f => f.name));
        process.exit(0);
    } catch (err) {
        console.error(err);
        process.exit(1);
    }
};

checkSchema();
