const path = require('path');
const fs = require('fs');

// Load environment variables
const envFile = path.join(__dirname, '../.env.development');
if (fs.existsSync(envFile)) {
    require('dotenv').config({ path: envFile });
    console.log(`Loaded environment from ${envFile}`);
} else {
    require('dotenv').config({ path: path.join(__dirname, '../.env') });
    console.log('Loaded environment from .env');
}

const prisma = require('../config/prismaClient');

async function fixImagePaths() {
    console.log('Starting image path migration...');

    try {
        const users = await prisma.users.findMany({
            where: {
                profile_photo_url: {
                    startsWith: '/uploads/'
                }
            }
        });

        console.log(`Found ${users.length} users with old image paths.`);

        let updated = 0;
        for (const user of users) {
            const newPath = user.profile_photo_url.replace('/uploads/', '/api/uploads/');
            await prisma.users.update({
                where: { id: user.id },
                data: { profile_photo_url: newPath }
            });
            updated++;
        }

        console.log(`Successfully updated ${updated} user profile paths.`);
    } catch (error) {
        console.error('Migration failed:', error);
    } finally {
        await prisma.$disconnect();
    }
}

fixImagePaths();
