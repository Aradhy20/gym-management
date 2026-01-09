
require('dotenv').config();
const jwt = require('jsonwebtoken');
const { protectWithAppToken } = require('./middleware/appAuth'); // Adjust path as needed
const prisma = require('./config/prismaClient'); // Adjust path as needed

async function verifyFix() {
    console.log("Starting verification...");

    // 1. Setup Mock objects
    const req = {
        headers: {},
        user: null
    };

    const res = {
        status: function (code) {
            this.statusCode = code;
            return this;
        },
        json: function (data) {
            console.log("Response JSON:", data);
            return this;
        }
    };

    // 2. Get User 12 to get valid data for token
    const user = await prisma.users.findUnique({
        where: { id: 12 }
    });

    if (!user) {
        console.error("User 12 not found via Prisma. Cannot verify.");
        await prisma.$disconnect();
        return;
    }

    // 3. Generate a valid token
    // Payload matches what might be expected? appAuth looks for userId or authUserId
    // appAuth.js: const authUserId = decoded.userId;
    const payload = {
        userId: user.auth_user_id, // appAuth expects 'userId' in token to map to 'auth_user_id'
        email: user.email
    };

    if (!process.env.JWT_SECRET) {
        console.error("JWT_SECRET missing in env");
        await prisma.$disconnect();
        return;
    }

    const token = jwt.sign(payload, process.env.JWT_SECRET);
    req.headers.authorization = `Bearer ${token}`;

    // 4. Run Middleware
    const next = () => {
        console.log("Next called!");
        if (req.user && req.user.role_id) {
            console.log("SUCCESS: req.user.role_id is present:", req.user.role_id);
            console.log("req.user keys:", Object.keys(req.user));
        } else {
            console.error("FAILURE: req.user.role_id is MISSING or invalid");
            console.log("req.user:", req.user);
        }
    };

    try {
        await protectWithAppToken(req, res, next);
    } catch (e) {
        console.error("Middleware threw error:", e);
    } finally {
        await prisma.$disconnect();
    }
}

verifyFix();
