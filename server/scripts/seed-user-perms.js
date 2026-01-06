const { Pool } = require('pg');
require('dotenv').config();

const rawData = [
    { role: "super_admin", resource: "data", action: "access_all" },
    { role: "super_admin", resource: "profile", action: "read" },
    { role: "super_admin", resource: "profile", action: "update" },
    { role: "super_admin", resource: "invoice", action: "read" },
    { role: "super_admin", resource: "invoice", action: "create" },
    { role: "super_admin", resource: "branch", action: "create" },
    { role: "super_admin", resource: "branch", action: "read" },
    { role: "super_admin", resource: "branch", action: "update" },
    { role: "super_admin", resource: "branch", action: "delete" },
    { role: "super_admin", resource: "member", action: "create" },
    { role: "super_admin", resource: "member", action: "read" },
    { role: "super_admin", resource: "member", action: "update" },
    { role: "super_admin", resource: "member", action: "delete" },
    { role: "super_admin", resource: "package", action: "create" },
    { role: "super_admin", resource: "package", action: "read" },
    { role: "super_admin", resource: "package", action: "update" },
    { role: "super_admin", resource: "package", action: "delete" },
    { role: "super_admin", resource: "subscription", action: "create" },
    { role: "super_admin", resource: "subscription", action: "read" },
    { role: "super_admin", resource: "subscription", action: "update" },
    { role: "super_admin", resource: "diet", action: "create" },
    { role: "super_admin", resource: "diet", action: "read" },
    { role: "super_admin", resource: "diet", action: "assign" },
    { role: "super_admin", resource: "workout", action: "create" },
    { role: "super_admin", resource: "workout", action: "read" },
    { role: "super_admin", resource: "workout", action: "assign" },
    { role: "super_admin", resource: "biometric", action: "manage" },
    { role: "super_admin", resource: "attendance", action: "read" },
    { role: "branch_manager", resource: "branch", action: "read" },
    { role: "branch_manager", resource: "member", action: "create" },
    { role: "branch_manager", resource: "profile", action: "read" },
    { role: "branch_manager", resource: "profile", action: "update" },
    { role: "branch_manager", resource: "invoice", action: "read" },
    { role: "branch_manager", resource: "member", action: "read" },
    { role: "branch_manager", resource: "member", action: "update" },
    { role: "branch_manager", resource: "package", action: "create" },
    { role: "branch_manager", resource: "package", action: "read" },
    { role: "branch_manager", resource: "package", action: "update" },
    { role: "branch_manager", resource: "subscription", action: "create" },
    { role: "branch_manager", resource: "subscription", action: "read" },
    { role: "branch_manager", resource: "subscription", action: "update" },
    { role: "branch_manager", resource: "biometric", action: "manage" },
    { role: "branch_manager", resource: "attendance", action: "read" },
    { role: "trainer", resource: "member", action: "read" },
    { role: "trainer", resource: "profile", action: "read" },
    { role: "trainer", resource: "profile", action: "update" },
    { role: "trainer", resource: "diet", action: "create" },
    { role: "trainer", resource: "diet", action: "read" },
    { role: "trainer", resource: "diet", action: "assign" },
    { role: "trainer", resource: "workout", action: "create" },
    { role: "trainer", resource: "workout", action: "read" },
    { role: "trainer", resource: "workout", action: "assign" },
    { role: "trainer", resource: "attendance", action: "read" },
    { role: "member", resource: "member", action: "read" },
    { role: "member", resource: "profile", action: "read" },
    { role: "member", resource: "profile", action: "update" },
    { role: "member", resource: "subscription", action: "read" },
    { role: "member", resource: "invoice", action: "read" },
    { role: "member", resource: "diet", action: "read" },
    { role: "member", resource: "workout", action: "read" },
    { role: "super_admin", resource: "employee", action: "create" },
    { role: "super_admin", resource: "employee", action: "read" },
    { role: "super_admin", resource: "employee", action: "update" },
    { role: "super_admin", resource: "employee", action: "delete" },
    { role: "member", resource: "attendance", action: "read" },
    // New Permissions for Shift and Biometric Control
    { role: "super_admin", resource: "shift", action: "manage" },
    { role: "super_admin", resource: "biometric", action: "sync" },
    { role: "super_admin", resource: "biometric", action: "block" }
];

async function seedPermissions() {
    const pool = new Pool({
        host: process.env.DB_HOST,
        port: process.env.DB_PORT,
        database: process.env.DB_NAME,
        user: process.env.DB_USER,
        password: process.env.DB_PASSWORD,
    });

    try {
        console.log('🌱 Seeding permissions from user list...');

        for (const item of rawData) {
            const slug = `${item.resource}.${item.action}`;

            // 1. Ensure Permission Exists
            const permRes = await pool.query(`
                INSERT INTO permissions (slug, resource, action, description)
                VALUES ($1, $2, $3, $4)
                ON CONFLICT (slug) DO UPDATE SET slug=EXCLUDED.slug -- update nothing, just returning id
                RETURNING id;
            `, [slug, item.resource, item.action, `Permission to ${item.action} ${item.resource}`]);

            const permissionId = permRes.rows[0].id;

            // 2. Ensure Role Exists (it should, but safety first)
            const roleRes = await pool.query(`SELECT id FROM roles WHERE name = $1`, [item.role]);
            if (roleRes.rows.length === 0) {
                console.warn(`⚠️ Role '${item.role}' not found. Skipping.`);
                continue;
            }
            const roleId = roleRes.rows[0].id;

            // 3. Link Role to Permission
            await pool.query(`
                INSERT INTO role_permissions (role_id, permission_id)
                VALUES ($1, $2)
                ON CONFLICT (role_id, permission_id) DO NOTHING;
            `, [roleId, permissionId]);
        }


        // 4. Assign ALL permissions to super_admin to ensure full access
        console.log('👑 Assigning ALL permissions to super_admin...');

        // Get super_admin role id
        const superAdminRes = await pool.query(`SELECT id FROM roles WHERE name = 'super_admin'`);
        if (superAdminRes.rows.length > 0) {
            const superAdminId = superAdminRes.rows[0].id;

            // Get all permission ids
            const allPermsRes = await pool.query(`SELECT id FROM permissions`);

            for (const perm of allPermsRes.rows) {
                await pool.query(`
                    INSERT INTO role_permissions (role_id, permission_id)
                    VALUES ($1, $2)
                    ON CONFLICT (role_id, permission_id) DO NOTHING;
                 `, [superAdminId, perm.id]);
            }
            console.log(`   Granted ${allPermsRes.rows.length} permissions to super_admin.`);
        }

        console.log('✅ Seeding completed successfully.');
        await pool.end();
    } catch (err) {
        console.error('❌ Error seeding permissions:', err);
        await pool.end();
    }
}

seedPermissions();
