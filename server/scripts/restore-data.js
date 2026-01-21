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

    // Dynamic Restore
    // We will use 'session_replication_role = replica' to disable foreign key checks during restore.
    // This allows us to insert tables in any order.

    try {
        await prisma.$executeRawUnsafe("SET session_replication_role = 'replica';");
        console.log("🔓 constraints disabled (replication role set to replica)");

        // Get all models from the backup file
        const models = Object.keys(backupData);
        console.log(`Found ${models.length} tables in backup.`);

        for (const model of models) {
            const records = backupData[model];
            if (records && records.length > 0) {
                console.log(`Restoring ${model} (${records.length} records)...`);
                try {
                    // Check if model exists in current Prisma Client
                    if (!prisma[model]) {
                        console.warn(`⚠️ Model '${model}' not found in current Prisma Client. Skipping.`);
                        continue;
                    }

                    // Use createMany
                    await prisma[model].createMany({
                        data: records,
                        skipDuplicates: true
                    });
                    console.log(`✅ Restored ${model}`);
                } catch (err) {
                    console.error(`❌ Error restoring ${model}:`, err.message);
                }
            }
        }

        console.log('🔄 Resetting sequences...');
        // Dynamic sequence reset
        for (const model of models) {
            // Heuristic: table name + _id_seq is standard, but keeping to convention mapping if needed.
            // We can just try standard convention.
            const seqName = `${model}_id_seq`;
            try {
                // Check if table has an 'id' column that is int/bigint? 
                // We just try validation query.
                const maxIdResult = await prisma.$queryRawUnsafe(`SELECT MAX(id) as max_id FROM "${model}"`);
                const maxId = maxIdResult[0]?.max_id;
                if (maxId) {
                    await prisma.$queryRawUnsafe(`SELECT setval('${seqName}', ${maxId})`);
                    console.log(`  Updated sequence ${seqName} to ${maxId}`);
                }
            } catch (e) {
                // Ignore errors (e.g. valid UUID tables, or no sequence)
            }
        }

        console.log('\n🎉 Restore completed successfully!');

    } catch (error) {
        console.error('Restore failed:', error);
    } finally {
        // Re-enable constraints (reset to default)
        await prisma.$executeRawUnsafe("SET session_replication_role = 'origin';");
        console.log("🔒 constraints enabled (replication role set to origin)");
        await prisma.$disconnect();
    }
}

restore();
