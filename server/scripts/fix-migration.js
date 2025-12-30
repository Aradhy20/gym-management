const { Pool } = require('pg');
require('dotenv').config();

async function fixMigration() {
    const pool = new Pool({
        host: process.env.DB_HOST,
        port: process.env.DB_PORT,
        database: process.env.DB_NAME,
        user: process.env.DB_USER,
        password: process.env.DB_PASSWORD,
    });

    try {
        console.log('Fixing permissions table...');

        // 1. Drop tables (cascade to role_permissions)
        await pool.query('DROP TABLE IF EXISTS role_permissions CASCADE');
        await pool.query('DROP TABLE IF EXISTS permissions CASCADE');

        // 2. Create Permissions Table (NEW Schema)
        console.log('Creating new permissions table...');
        await pool.query(`
            CREATE TABLE permissions (
                id SERIAL PRIMARY KEY,
                slug VARCHAR(100) UNIQUE NOT NULL,
                resource VARCHAR(50) NOT NULL,
                action VARCHAR(50) NOT NULL,
                description TEXT,
                status BOOLEAN DEFAULT TRUE,
                created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
                updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
            );
        `);

        // 3. Create Role-Permissions Join Table
        console.log('Creating role_permissions table...');
        await pool.query(`
            CREATE TABLE role_permissions (
                role_id INT REFERENCES roles(id) ON DELETE CASCADE,
                permission_id INT REFERENCES permissions(id) ON DELETE CASCADE,
                created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
                PRIMARY KEY (role_id, permission_id)
            );
        `);

        // 4. Seed Permissions
        console.log('Seeding permissions...');
        await pool.query(`
            INSERT INTO permissions (slug, resource, action, description) VALUES
            ('data.access_all', 'data', 'bypass_ownership', 'Access data across all branches'),
            ('biometric.sync', 'biometric', 'sync', 'Sync biometric devices'),
            ('biometric.read', 'biometric', 'read', 'View biometric devices and logs'),
            ('biometric.create', 'biometric', 'create', 'Register biometric devices'),
            ('biometric.block', 'biometric', 'block', 'Block/Unblock users'),
            ('report.read', 'report', 'read', 'View reports'),
            ('branch.view', 'branch', 'view', 'View branch details'),
            ('member.view', 'member', 'view', 'View members')
            ON CONFLICT (slug) DO NOTHING;
        `);

        // 5. Grant all to Super Admin
        console.log('Granting permissions to super_admin...');
        // First ensure roles exist (they should, but just in case)
        // Then grant
        await pool.query(`
            INSERT INTO role_permissions (role_id, permission_id)
            SELECT r.id, p.id
            FROM roles r
            CROSS JOIN permissions p
            WHERE r.name = 'super_admin'
            ON CONFLICT DO NOTHING;
        `);

        console.log('✅ Fix completed successfully.');
        await pool.end();
    } catch (err) {
        console.error('Error:', err);
        await pool.end();
    }
}

fixMigration();
