const { Pool } = require('pg');
require('dotenv').config();

async function addGlobalPerm() {
    const pool = new Pool({
        host: process.env.DB_HOST,
        port: process.env.DB_PORT,
        database: process.env.DB_NAME,
        user: process.env.DB_USER,
        password: process.env.DB_PASSWORD,
    });

    try {
        // Check if exists
        const res = await pool.query("SELECT id FROM permissions WHERE slug = 'data.access_all'");
        let permId;

        if (res.rows.length === 0) {
            console.log('Creating permission...');
            const ins = await pool.query(`
                INSERT INTO permissions (slug, resource, action, description) 
                VALUES ('data.access_all', 'data', 'bypass_ownership', 'Access data across all branches')
                RETURNING id
             `);
            permId = ins.rows[0].id;
        } else {
            console.log('Permission exists.');
            permId = res.rows[0].id;
        }

        // Grant to super_admin
        const roleRes = await pool.query("SELECT id FROM roles WHERE name = 'super_admin'");
        if (roleRes.rows.length > 0) {
            const roleId = roleRes.rows[0].id;
            console.log('Granting to role', roleId);

            await pool.query(`
                INSERT INTO role_permissions (role_id, permission_id)
                VALUES ($1, $2)
                ON CONFLICT DO NOTHING
            `, [roleId, permId]);
            console.log('Done.');
        }

        await pool.end();
    } catch (err) {
        console.error('Error:', err);
        await pool.end();
    }
}

addGlobalPerm();
