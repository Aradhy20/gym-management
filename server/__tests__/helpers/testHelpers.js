const jwt = require('jsonwebtoken');
const { PrismaClient } = require('@prisma/client');
const bcrypt = require('bcryptjs');
const crypto = require('crypto');

const prisma = new PrismaClient();

/**
 * Generate App-style JWT token for testing
 * This mimics the token structure from the external app
 * @param {string} authUserId - The auth_user_id from the app
 * @param {string} email - User email
 * @param {string} phone - User phone
 * @returns {string} JWT token
 */
function generateAppToken(authUserId, email = 'test@test.com', phone = '+91-9999999999') {
    return jwt.sign(
        {
            userId: authUserId,  // Note: 'userId' not 'id' - required by protectWithAppToken
            email: email,
            phone: phone
        },
        process.env.JWT_SECRET,
        { expiresIn: '24h' }
    );
}

/**
 * Create a test user with proper auth_user_id and role
 * @param {Object} options - User creation options
 * @returns {Object} { user, authToken }
 */
async function createTestUser(options = {}) {
    const {
        authUserId = crypto.randomUUID(),  // Generate proper UUID
        email = 'test@test.com',
        firstName = 'Test',
        lastName = 'User',
        roleName = 'super_admin',
        branchId = null,
        isActive = true
    } = options;

    // Find or create role
    let role = await prisma.roles.findUnique({ where: { name: roleName } });
    if (!role) {
        role = await prisma.roles.create({
            data: {
                name: roleName,
                description: roleName.replace('_', ' ').toUpperCase()
            }
        });
    }

    // Create user
    const hashedPassword = await bcrypt.hash('Test@123', 10);
    const user = await prisma.users.create({
        data: {
            auth_user_id: authUserId,
            email: email,
            password_hash: hashedPassword,
            first_name: firstName,
            last_name: lastName,
            is_active: isActive,
            home_branch_id: branchId,
            user_roles: {
                create: {
                    role_id: role.id
                }
            }
        }
    });

    // Generate token
    const authToken = generateAppToken(authUserId, email);

    return { user, authToken, role };
}

/**
 * Create a test branch
 * @param {Object} options - Branch creation options
 * @returns {Object} Branch object
 */
async function createTestBranch(options = {}) {
    const {
        name = 'Test Branch ' + Date.now(),
        code = 'TB' + Date.now().toString().slice(-6),
        address = '123 Test Street',
        status = true
    } = options;

    return await prisma.gym_branches.create({
        data: { name, code, address, status }
    });
}

/**
 * Create a test package
 * @param {number} branchId - Branch ID
 * @param {Object} options - Package options
 * @returns {Object} Package object
 */
async function createTestPackage(branchId, options = {}) {
    const {
        name = 'Test Package',
        basePrice = 1000,
        durationDays = 30,
        status = true
    } = options;

    return await prisma.packages.create({
        data: {
            name,
            base_price: basePrice,
            duration_days: durationDays,
            branch_id: branchId,
            status
        }
    });
}

/**
 * Clean up test data
 */
async function cleanupTestData() {
    await prisma.payments.deleteMany({});
    await prisma.invoices.deleteMany({});
    await prisma.subscription_freezes.deleteMany({});
    await prisma.subscriptions.deleteMany({});
    await prisma.packages.deleteMany({});
    await prisma.attendance_logs.deleteMany({});
    await prisma.user_roles.deleteMany({});
    await prisma.users.deleteMany({});
    await prisma.gym_branches.deleteMany({});
    await prisma.roles.deleteMany({});
}

module.exports = {
    generateAppToken,
    createTestUser,
    createTestBranch,
    createTestPackage,
    cleanupTestData,
    prisma
};
