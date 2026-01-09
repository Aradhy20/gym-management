const { PrismaClient } = require('@prisma/client');
const fs = require('fs');
const path = require('path');

const prisma = new PrismaClient();

async function restore() {
    console.log('🌱 Starting database restore...');
    const backupPath = path.join(__dirname, '../prisma/data_backup.json');

    if (!fs.existsSync(backupPath)) {
        console.error('❌ Backup file not found at:', backupPath);
        process.exit(1);
    }

    const backupData = JSON.parse(fs.readFileSync(backupPath, 'utf8'));

    // Order matters due to foreign keys!
    const restoreOrder = [
        'gym_branches',
        'roles',
        'permissions',
        'shifts',
        'role_permissions', // needs roles, permissions
        'biometric_devices', // needs branches
        'branch_devices', // needs branches, devices
        'device_shift_groups', // needs devices, shifts
        'users', // needs branches, roles, shifts
        'user_branch_access', // needs users, branches
        'user_branches', // needs users, branches
        'packages', // needs branches
        'subscriptions', // needs users, packages
        'invoices', // needs users, subscriptions
        'payments', // needs invoices
        'food_library',
        'exercise_library',
        'diet_plans', // needs users
        'workout_plans', // needs users
        'diet_plan_details', // needs diet_plans, food_library
        'workout_plan_details', // needs workout_plans, exercise_library
        'member_diet_assignments', // needs users, diet_plans
        'member_workout_assignments', // needs users, workout_plans
        'attendance_logs', // needs users, devices
        'device_membership', // needs users, devices
        'subscription_freezes' // needs subscriptions
    ];

    try {
        // Optional: Clean database first?
        // Since migration reset wipes it, we assume it's empty. 
        // But if we run this manually, we might want to clean.
        // For now, simple createMany.

        for (const model of restoreOrder) {
            if (backupData[model] && backupData[model].length > 0) {
                console.log(`Restoring ${model} (${backupData[model].length} records)...`);
                try {
                    // Filter out duplicate IDs if necessary?
                    // createMany skipsDuplicates is not supported on all databases, but Postgres supports it.
                    // However, we want to maintain IDs, so we just insert.
                    // Prisama createMany doesn't return created records with IDs if we provide them?
                    // We are providing IDs in the backup data.

                    await prisma[model].createMany({
                        data: backupData[model],
                        skipDuplicates: true
                    });
                    console.log(`✅ Restored ${model}`);
                } catch (err) {
                    console.error(`❌ Error restoring ${model}:`, err.message);
                }
            } else {
                // Console log just for info
                // console.log(`ℹ️ No data for ${model}`);
            }
        }

        // Reset sequences?
        // If we insert with IDs, Postgres sequences might be out of sync.
        // We should update sequences.
        console.log('🔄 Resetting sequences...');
        const sequences = [
            'users_id_seq', 'gym_branches_id_seq', 'invoices_id_seq', 'subscriptions_id_seq', 'payments_id_seq',
            // Add other sequences as needed. Usually table_id_seq
        ];

        // A helper to reset scalar sequences
        for (const model of restoreOrder) {
            // Heuristic: table name + _id_seq
            const seqName = `${model}_id_seq`;
            try {
                // Check if max id exists
                const maxIdResult = await prisma.$queryRawUnsafe(`SELECT MAX(id) as max_id FROM "${model}"`);
                const maxId = maxIdResult[0]?.max_id;
                if (maxId) {
                    await prisma.$queryRawUnsafe(`SELECT setval('${seqName}', ${maxId})`);
                    console.log(`  Updated sequence ${seqName} to ${maxId}`);
                }
            } catch (e) {
                // Sequence might not exist or table doesn't have id
            }
        }

        console.log('\n🎉 Restore completed successfully!');
    } catch (error) {
        console.error('Restore failed:', error);
    } finally {
        await prisma.$disconnect();
    }
}

restore();
