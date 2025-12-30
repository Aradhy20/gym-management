const { Pool } = require('pg');
require('dotenv').config();

async function addPermission() {
    const pool = new Pool({
        host: process.env.DB_HOST,
        port: process.env.DB_PORT,
        database: process.env.DB_NAME,
        user: process.env.DB_USER,
        password: process.env.DB_PASSWORD,
    });

    try {
        console.log('Adding data.access_all permission...');

        // 1. Create permission
        const permRes = await pool.query(`
            INSERT INTO permissions (slug, resource, action, description) 
            VALUES ('data.access_all', 'data', 'access_all', 'Access data across all branches')
            ON CONFLICT (slug) DO UPDATE SET slug=EXCLUDED.slug
            RETURNING id;
        `);
        const permId = permRes.rows[0].id;

        // 2. Assign to super_admin
        const roleRes = await pool.query("SELECT id FROM roles WHERE name = 'super_admin'");
        if (roleRes.rows.length > 0) {
            const roleId = roleRes.rows[0].id;
            await pool.query(`
                INSERT INTO role_permissions (role_id, permission_id)
                VALUES ($1, $2)
                ON CONFLICT DO NOTHING
            `, [roleId, permId]);
            console.log('Assigned data.access_all to super_admin');
        }

        await pool.end();
    } catch (err) {
        console.error('Error:', err);
        await pool.end();
    }
}

addPermission();
