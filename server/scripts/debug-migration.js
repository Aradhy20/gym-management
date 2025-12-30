const { Pool } = require('pg');
require('dotenv').config();

const queries = [
    `CREATE TABLE IF NOT EXISTS roles (
        id SERIAL PRIMARY KEY,
        name VARCHAR(50) UNIQUE NOT NULL,
        display_name VARCHAR(100),
        description TEXT,
        status BOOLEAN DEFAULT TRUE,
        created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
    );`,
    `CREATE TABLE IF NOT EXISTS permissions (
        id SERIAL PRIMARY KEY,
        slug VARCHAR(100) UNIQUE NOT NULL,
        resource VARCHAR(50) NOT NULL,
        action VARCHAR(50) NOT NULL,
        description TEXT,
        status BOOLEAN DEFAULT TRUE,
        created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
    );`,
    `CREATE TABLE IF NOT EXISTS role_permissions (
        role_id INT REFERENCES roles(id) ON DELETE CASCADE,
        permission_id INT REFERENCES permissions(id) ON DELETE CASCADE,
        created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
        PRIMARY KEY (role_id, permission_id)
    );`,
    `INSERT INTO roles (name, display_name, description) VALUES
        ('super_admin', 'Super Administrator', 'Full access to all system features'),
        ('branch_manager', 'Branch Manager', 'Manages specific branch operations'),
        ('trainer', 'Trainer', 'Gym trainer with access to assigned members and workouts'),
        ('member', 'Member', 'Standard gym member')
        ON CONFLICT (name) DO NOTHING;`,
    `ALTER TABLE users ADD COLUMN IF NOT EXISTS role_id INT REFERENCES roles(id);`,
    `UPDATE users SET role_id = (SELECT id FROM roles WHERE name = users.role::text);`,
    `INSERT INTO permissions (slug, resource, action, description) VALUES
        ('dashboard.view', 'dashboard', 'view', 'View dashboard statistics'),
        ('branch.view', 'branch', 'view', 'View branch details'),
        ('branch.create', 'branch', 'create', 'Create new branches'),
        ('branch.edit', 'branch', 'edit', 'Edit branch details'),
        ('branch.delete', 'branch', 'delete', 'Delete branches'),
        ('member.view', 'member', 'view', 'View member list'),
        ('member.create', 'member', 'create', 'Register new members'),
        ('member.edit', 'member', 'edit', 'Edit member details'),
        ('member.delete', 'member', 'delete', 'Delete members')
        ON CONFLICT (slug) DO NOTHING;`,
    `INSERT INTO role_permissions (role_id, permission_id)
        SELECT r.id, p.id
        FROM roles r
        CROSS JOIN permissions p
        WHERE r.name = 'super_admin'
        ON CONFLICT DO NOTHING;`
];

async function runDebug() {
    const pool = new Pool({
        host: process.env.DB_HOST,
        port: process.env.DB_PORT,
        database: process.env.DB_NAME,
        user: process.env.DB_USER,
        password: process.env.DB_PASSWORD,
    });

    for (let i = 0; i < queries.length; i++) {
        try {
            console.log(`Executing Query ${i + 1}...`);
            await pool.query(queries[i]);
            console.log(`✅ Query ${i + 1} success.`);
        } catch (error) {
            console.error(`❌ Query ${i + 1} failed:`);
            console.error(error.message);
            await pool.end();
            process.exit(1);
        }
    }

    console.log('All queries executed.');
    await pool.end();
}

runDebug();
