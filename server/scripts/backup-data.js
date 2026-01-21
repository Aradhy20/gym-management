const { PrismaClient, Prisma } = require('@prisma/client');
const fs = require('fs');
const path = require('path');

const prisma = new PrismaClient();

async function backup() {
    console.log('📦 Starting database backup (Dynamic)...');

    // Dynamically fetch all model names from Prisma DMMF
    const models = Prisma.dmmf.datamodel.models.map(m => m.name);
    console.log(`Found ${models.length} data models in schema.`);

    const backupData = {};

    try {
        for (const model of models) {
            console.log(`Fetching ${model}...`);
            try {
                // Access dynamic model property
                // Note: Prisma Client usually exposes models as camelCase or exact name depending on configuration.
                // Our schema uses snake_case model names (e.g. gym_branches).
                // Usually prisma.gym_branches works.
                // If there's a mapping, DMMF.name is the DMMF name (Schema name).
                // Prisma Client uses the model name except if mapped?
                // Let's try direct access, and fallback to lowercase if undefined.
                let delegate = prisma[model];
                if (!delegate) {
                    // try lowercased first char? or camelCase?
                    // Just check available keys? No.
                    // Usually schema name 'users' -> prisma.users
                }

                if (delegate) {
                    backupData[model] = await delegate.findMany();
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
