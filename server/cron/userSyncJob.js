const cron = require('node-cron');
const prisma = require('../config/prismaClient');
const MainAppService = require('../services/MainAppService');

/**
 * Syncs details for a single user from Main App to Gym Database
 * @param {Object} user - Prisma user object
 * @param {MainAppService} mainAppService 
 * @returns {Promise<boolean>} true if updated, false otherwise
 */
async function syncUser(user, mainAppService) {
    try {
        console.log('[Debug] Fetching details for', user.auth_user_id);
        const details = await mainAppService.getUserDetails(user.auth_user_id);
        console.log('[Debug] Details exist?', !!details);

        if (!details || !details.user || !details.details) {
            // User might be deleted or not found in Main App
            return false;
        }

        const appUser = details.user;
        const appDetails = details.details;

        // Prepare update data
        const updateData = {};
        let needsUpdate = false;

        // Helper to check and update field
        const check = (key, newVal) => {
            console.log(`[Debug] Checking ${key}: Current '${user[key]}' vs New '${newVal}'`);
            // Simple equality check (loose for string/numbers)
            if (newVal != null && user[key] != newVal) {
                console.log(`[Debug] Updating ${key} for user ${user.id} to '${newVal}'`);
                updateData[key] = newVal;
                needsUpdate = true;
            }
        };

        // Name might be in user OR details object depending on API version
        check('first_name', appUser.firstName || appUser.first_name || appDetails.firstName || appDetails.first_name);
        check('last_name', appUser.lastName || appUser.last_name || appDetails.lastName || appDetails.last_name);
        check('email', appUser.email);
        check('phone', appUser.phone);

        // Profile details
        check('dob', appDetails.dateOfBirth ? new Date(appDetails.dateOfBirth) : null); // Ensure Date object
        check('gender', appDetails.gender);
        // check('profile_photo_url', appUser.profilePhotoUrl); // careful with URL formats

        // Codes
        if (appDetails.studentId) check('university_code', appDetails.studentId);
        if (appDetails.employeeId) check('sponsor_employee_code', appDetails.employeeId);

        if (needsUpdate) {
            await prisma.users.update({
                where: { id: user.id },
                data: updateData
            });
            return true;
        }

    } catch (err) {
        console.error(`[UserSync] Failed for user ${user.id} (${user.email}):`, err.message);
        if (err.code === 'P2002') {
            console.error(`[UserSync] Unique constraint violation on field: ${err.meta?.target}`);
        }
    }
    return false;
}

/**
 * Runs the user sync process
 */
async function runUserSync() {
    console.log('[Cron] Starting Nightly User Sync...');

    // 1. Check for Config
    if (!process.env.APP_API_BASE_URL) {
        console.error('[Cron] APP_API_BASE_URL missing. Skipping sync.');
        return;
    }
    if (!process.env.SYSTEM_AUTH_TOKEN) {
        console.warn('[Cron] SYSTEM_AUTH_TOKEN missing in .env. MainAppService might fail if auth is required.');
    }

    const mainAppService = new MainAppService(); // Will use SYSTEM_AUTH_TOKEN by default

    try {
        // 2. Fetch Active Users linked to Main App
        // We only care about users who have an auth_user_id
        const users = await prisma.users.findMany({
            where: {
                auth_user_id: { not: null },
                is_active: true
            },
            select: {
                id: true,
                auth_user_id: true,
                first_name: true,
                last_name: true,
                email: true,
                phone: true,
                dob: true,
                gender: true,
                university_code: true,
                sponsor_employee_code: true
                // Add other fields we compare
            }
        });

        console.log(`[Cron] Found ${users.length} users to check.`);

        // 3. Process in chunks to avoid overwhelming Main App or hitting limits
        let updatedCount = 0;
        let processedCount = 0;
        const CHUNK_SIZE = 10;

        for (let i = 0; i < users.length; i += CHUNK_SIZE) {
            const chunk = users.slice(i, i + CHUNK_SIZE);
            const promises = chunk.map(user => syncUser(user, mainAppService));

            const results = await Promise.all(promises);
            updatedCount += results.filter(Boolean).length;
            processedCount += chunk.length;

            // Optional: small delay between chunks?
        }

        console.log(`[Cron] User Sync Completed. Checked: ${processedCount}, Updated: ${updatedCount}`);

    } catch (err) {
        console.error('[Cron] User Sync Job Failed:', err);
    }
}

/**
 * Starts the User Sync Cron Job
 * Schedule: 2:00 AM daily
 */
function startUserSyncCron() {
    // Schedule: "0 2 * * *" = At 02:00.
    cron.schedule('0 2 * * *', () => {
        runUserSync();
    });
    console.log('[Cron] User Sync Job scheduled for 2:00 AM daily.');
}

module.exports = { startUserSyncCron, runUserSync }; // Export runUserSync for testing
