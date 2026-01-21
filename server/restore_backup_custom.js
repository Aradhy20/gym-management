const fs = require('fs');
const readline = require('readline');
const path = require('path');
const { Pool } = require('pg');
const dotenv = require('dotenv');

// Load env
dotenv.config({ path: path.join(__dirname, '.env.development') });
dotenv.config(); // fallback

const pool = new Pool({
    connectionString: process.env.DATABASE_URL,
});

const BACKUP_FILE = path.join(__dirname, '../db_backup.sql');

async function parseBackup() {
    const fileStream = fs.createReadStream(BACKUP_FILE);
    const rl = readline.createInterface({
        input: fileStream,
        crlfDelay: Infinity,
    });

    const tables = {};
    let currentTable = null;
    let parsingData = false;
    let columns = [];

    for await (const line of rl) {
        if (line.startsWith('COPY public.')) {
            // Parse table name and columns
            // Format: COPY public.users (col1, col2, ...) FROM stdin;
            const match = line.match(/^COPY public\.(\w+) \((.*)\) FROM stdin;$/);
            if (match) {
                currentTable = match[1];
                columns = match[2].split(', ').map((c) => c.trim());
                tables[currentTable] = { columns, rows: [] };
                parsingData = true;
                console.log(`Found table: ${currentTable} with columns: ${columns.length}`);
            }
        } else if (parsingData) {
            if (line.trim() === '\\.') {
                parsingData = false;
                currentTable = null;
            } else {
                // Parse row data
                // Tab-separated, \N is null
                const values = line.split('\t').map((v) => (v === '\\N' ? null : v));
                if (currentTable) {
                    tables[currentTable].rows.push(values);
                }
            }
        }
    }

    return tables;
}

async function restore() {
    const client = await pool.connect();
    try {
        const tables = await parseBackup();
        console.log('Backup parsed. Starting restoration...');

        await client.query('BEGIN');

        // Restoration Order
        const order = [
            'gym_branches',
            'roles',
            'shifts',
            'packages',
            // 'biometric_devices', // Insert later/now? it has no strict dependency on users usually, but attendance logs depend on it.
            'device_direction_enum_fix', // Not a table, but a step marker
        ];

        // We handle users specially, then user_roles

        // 1. Restore independent/base tables
        const baseTables = ['gym_branches', 'roles', 'shifts', 'packages', 'biometric_devices', 'food_library', 'exercise_library', 'workout_plans', 'diet_plans'];
        // Add others if they appear in backup and are independent

        for (const tableName of Object.keys(tables)) {
            if (baseTables.includes(tableName)) {
                await insertTable(client, tableName, tables[tableName]);
            }
        }

        // 2. Restore Users (Special handling)
        if (tables['users']) {
            await insertUsersAndRoles(client, tables['users']);
        }

        // 3. Restore Dependent tables
        const dependentTables = [
            'user_branches',
            'subscriptions',
            'invoices', // depends on subs?
            'payments',
            'attendance_logs',
            'branch_devices',
            'device_membership',
            'device_sync_logs',
            'user_branch_access',
            'member_diet_assignments',
            'member_workout_assignments',
            'diet_plan_details',
            'workout_plan_details'
        ];

        for (const tableName of dependentTables) {
            if (tables[tableName]) {
                await insertTable(client, tableName, tables[tableName]);
            }
        }

        // 4. Checking for any remaining tables not processed
        const processed = new Set([...baseTables, 'users', ...dependentTables]);
        for (const tableName of Object.keys(tables)) {
            if (!processed.has(tableName)) {
                console.log(`Processing remaining table: ${tableName}`);
                await insertTable(client, tableName, tables[tableName]);
            }
        }

        await client.query('COMMIT');
        console.log('Restoration completed successfully.');
    } catch (err) {
        await client.query('ROLLBACK');
        console.error('Restoration failed:', err);
        process.exit(1);
    } finally {
        client.release();
        pool.end();
    }
}

async function insertTable(client, tableName, tableData) {
    if (!tableData || tableData.rows.length === 0) {
        console.log(`Skipping ${tableName} (no data)`);
        return;
    }

    console.log(`Restoring ${tableName} (${tableData.rows.length} rows)...`);
    const columns = tableData.columns.map(c => `"${c}"`).join(', ');

    for (const row of tableData.rows) {
        // Basic INSERT
        const placeholders = row.map((_, i) => `$${i + 1}`).join(', ');
        const query = `INSERT INTO "${tableName}" (${columns}) VALUES (${placeholders}) ON CONFLICT DO NOTHING`; // specific conflict handling?
        // Using ON CONFLICT DO NOTHING to avoid duplicate errors if partial restore happened, 
        // BUT strictly we should have clean DB. Assuming clean DB or carefully handling matches.

        // For now, simpler:
        const insertQuery = `INSERT INTO "${tableName}" (${columns}) VALUES (${placeholders})`;

        try {
            await client.query(`SAVEPOINT sp_insert`);
            await client.query(insertQuery, row);
            await client.query(`RELEASE SAVEPOINT sp_insert`);
        } catch (e) {
            await client.query(`ROLLBACK TO SAVEPOINT sp_insert`);
            // Ignore duplicate key errors if we are loosely idempotent, otherwise rethrow
            if (e.code === '23505') { // unique_violation
                // console.warn(`Duplicate key for ${tableName}, skipping row.`);
            } else {
                console.error(`Error inserting into ${tableName}:`, e.message);
                // throw e; // Do not throw, continue
            }
        }
    }
}

async function insertUsersAndRoles(client, tableData) {
    console.log(`Restoring users (${tableData.rows.length} rows) and synthesizing user_roles...`);

    const { columns, rows } = tableData;
    // Identify indices
    const idIndex = columns.indexOf('id');
    const roleIdIndex = columns.indexOf('role_id');
    const roleIndex = columns.indexOf('role'); // legacy string role

    // Filter columns for users table (remove role, role_id)
    // Keep shift_id, auth_user_id
    const userColumns = [];
    const userColIndices = [];

    columns.forEach((col, idx) => {
        if (col !== 'role' && col !== 'role_id' && col !== 'home_branch_id') {
            userColumns.push(col);
            userColIndices.push(idx);
        }
    });

    const quotedUserCols = userColumns.map(c => `"${c}"`).join(', ');

    for (const row of rows) {
        const userId = row[idIndex];
        const roleId = row[roleIdIndex]; // Value for user_roles

        // Prepare User INSERT
        const userValues = userColIndices.map(idx => row[idx]);
        const placeholders = userValues.map((_, i) => `$${i + 1}`).join(', ');
        const userQuery = `INSERT INTO "users" (${quotedUserCols}) VALUES (${placeholders})`;

        try {
            await client.query('SAVEPOINT sp_user');
            await client.query(userQuery, userValues);
            await client.query('RELEASE SAVEPOINT sp_user');
        } catch (e) {
            await client.query('ROLLBACK TO SAVEPOINT sp_user');
            if (e.code === '23505') {
                // console.warn(`Duplicate user ${userId}, skipping.`);
            } else {
                console.error(`Error inserting user ${userId}:`, e.message);
                // throw e;
            }
        }

        // Prepare UserRole INSERT
        if (userId && roleId) {
            const userRoleQuery = `INSERT INTO "user_roles" ("user_id", "role_id") VALUES ($1, $2) ON CONFLICT DO NOTHING`;
            try {
                await client.query(userRoleQuery, [userId, roleId]);
            } catch (e) {
                console.error(`Error inserting user_role for user ${userId}:`, e.message);
                throw e;
            }
        }
    }
}

restore();
