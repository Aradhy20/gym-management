require('dotenv').config({ path: '../.env.development' });
const prisma = require('../config/prismaClient');
const MainAppService = require('../services/MainAppService');

async function check() {
    console.log("STARTING DEBUG SCRIPT");

    // 1. Get User
    const users = await prisma.users.findMany({
        where: { auth_user_id: { not: null } },
        take: 1
    });

    if (users.length === 0) {
        console.log("No users found");
        return;
    }

    const user = users[0];
    console.log("Found User:", user.email, user.auth_user_id);

    // 2. MainAppService
    const service = new MainAppService(process.env.SYSTEM_AUTH_TOKEN); // Explicitly pass it
    console.log("Service created. URL:", process.env.APP_API_BASE_URL);

    try {
        console.log("Fetching details...");
        const details = await service.getUserDetails(user.auth_user_id);
        console.log("Details fetched:", JSON.stringify(details, null, 2));

        if (!details) {
            console.log("Details are null");
            return;
        }

        const appDetails = details.details;
        const appUser = details.user || {}; // Handle missing user obj if any

        console.log("App First Name:", appDetails?.firstName);
        console.log("DB First Name:", user.first_name);

        if (appDetails?.firstName !== user.first_name) {
            console.log("MISMATCH FOUND!");
        } else {
            console.log("MATCH!");
        }

    } catch (e) {
        console.error("ERROR:", e);
    }
}

check().then(() => prisma.$disconnect());
