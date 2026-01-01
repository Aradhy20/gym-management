const path = require('path');
require('dotenv').config({ path: path.join(__dirname, '../.env') });
const pool = require('../config/db');

const createTableAndMigrate = async () => {
    const client = await pool.connect();
    try {
        await client.query('BEGIN');

        // 1. Create the new join table
        const createTableQuery = `
      CREATE TABLE IF NOT EXISTS user_branch_access (
        user_id INT REFERENCES users(id) ON DELETE CASCADE,
        branch_id INT REFERENCES gym_branches(id) ON DELETE CASCADE,
        created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
        PRIMARY KEY (user_id, branch_id)
      );
    `;
        await client.query(createTableQuery);
        console.log("Table 'user_branch_access' created/verified.");

        // 2. Migrate existing home_branch_id data
        // We select users who have a home_branch_id and insert it into the new table
        // ON CONFLICT DO NOTHING ensures we don't duplicate if run multiple times
        const migrateQuery = `
      INSERT INTO user_branch_access (user_id, branch_id)
      SELECT id, home_branch_id FROM users 
      WHERE home_branch_id IS NOT NULL
      ON CONFLICT (user_id, branch_id) DO NOTHING;
    `;
        const res = await client.query(migrateQuery);
        console.log(`Migrated ${res.rowCount} existing user-branch relationships.`);

        await client.query('COMMIT');
        console.log("Migration completed successfully.");
    } catch (err) {
        await client.query('ROLLBACK');
        console.error("Migration failed:", err);
    } finally {
        client.release();
        process.exit();
    }
};

createTableAndMigrate();
