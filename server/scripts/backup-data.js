const { PrismaClient } = require('@prisma/client');
const fs = require('fs');
const path = require('path');

const prisma = new PrismaClient();

async function backup() {
    console.log('📦 Starting database backup...');

    const models = [
        'gym_branches',
        'roles',
        'permissions',
        'role_permissions',
        'shifts',
        'users', // Depends on roles, branches, shifts
        'biometric_devices', // Depends on branches
        'attendance_logs', // Depends on users, biometric_devices
        'branch_devices', // Depends on branches, biometric_devices
        'device_shift_groups', // Depends on devices, shifts
        'packages', // Depends on branches
        'subscriptions', // Depends on users, packages
        'invoices', // Depends on users, subscriptions
        'payments', // Depends on invoices
        'food_library',
        'exercise_library',
        'diet_plans', // Depends on users (creator)
        'workout_plans', // Depends on users (creator)
        'diet_plan_details',
        'workout_plan_details',
        'member_diet_assignments',
        'member_workout_assignments',
        'user_branch_access',
        'user_branches',
        'device_membership',
        'subscription_freezes'
    ];

    const backupData = {};

    try {
        for (const model of models) {
            console.log(`Fetching ${model}...`);
            try {
                // Prisma Client model names are usually camelCase of the table name or mapped name
                // Our schema uses exact names for models as the tables (mapped in snake_case maybe?)
                // Let's try to access prisma[model].
                // In schema.prisma: model gym_branches { ... } -> prisma.gym_branches
                if (prisma[model]) {
                    backupData[model] = await prisma[model].findMany();
                    console.log(`✅ Fetched ${backupData[model].length} records from ${model}`);
                } else {
                    console.warn(`⚠️ Model ${model} not found on Prisma Client instance.`);
                }
            } catch (err) {
                console.error(`❌ Error fetching ${model}:`, err.message);
            }
        }

        const backupPath = path.join(__dirname, '../prisma/data_backup.json');
        fs.writeFileSync(backupPath, JSON.stringify(backupData, null, 2));
        console.log(`\n🎉 Backup saved to ${backupPath}`);
    } catch (error) {
        console.error('Backup failed:', error);
    } finally {
        await prisma.$disconnect();
    }
}

backup();
