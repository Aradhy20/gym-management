const fs = require('fs');
const path = require('path');
const { runUserSync } = require('../cron/userSyncJob');
const prisma = require('../config/prismaClient');

// Robust Env Loading
const envPathDev = path.join(__dirname, '..', '.env.development');
const envPath = path.join(__dirname, '..', '.env');

if (fs.existsSync(envPathDev)) {
    require('dotenv').config({ path: envPathDev });
    console.error(`[Test] Loaded env from ${envPathDev}`);
} else if (fs.existsSync(envPath)) {
    require('dotenv').config({ path: envPath });
    console.error(`[Test] Loaded env from ${envPath}`);
} else {
    console.error('[Test] No .env file found!');
}

async function main() {
    console.error('[Test] Running User Sync Test...');
    console.error(`[Test] APP_API_BASE_URL: ${process.env.APP_API_BASE_URL}`);
    console.error(`[Test] SYSTEM_AUTH_TOKEN: ${process.env.SYSTEM_AUTH_TOKEN ? 'Set (Hidden)' : 'NOT SET'}`);

    if (!process.env.APP_API_BASE_URL) {
        console.error('[Test] Error: APP_API_BASE_URL not set.');
        return;
    }

    try {
        await runUserSync();
    } catch (e) {
        console.error('[Test] runUserSync failed:', e);
    }

    console.error('[Test] Test Complete.');
    await prisma.$disconnect();
    // Force exit to avoid hanging on DB pool
    process.exit(0);
}

main().catch(err => {
    console.error('[Test] Script crashed:', err);
    process.exit(1);
});
