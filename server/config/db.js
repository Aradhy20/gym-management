const { Pool } = require('pg');
const path = require('path');
const dotenv = require('dotenv');

// Try loading .env.development if .env doesn't exist or as fallback
dotenv.config({ path: path.join(__dirname, '../.env.development') });
dotenv.config(); // Standard .env override


const pool = new Pool({
    connectionString: process.env.DATABASE_URL,
});

module.exports = pool;
