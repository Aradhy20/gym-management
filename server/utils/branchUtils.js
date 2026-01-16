const prisma = require('../config/prismaClient');

/**
 * Get all branch IDs that a user has access to
 * @param {number} userId - User ID
 * @returns {Promise<number[]>} Array of branch IDs
 */
async function getUserBranchIds(userId) {
    const branches = await prisma.user_branch_access.findMany({
        where: { user_id: userId },
        select: { branch_id: true }
    });

    return branches.map(b => b.branch_id);
}

/**
 * Get user's primary branch ID (first one from user_branches)
 * @param {number} userId - User ID
 * @returns {Promise<number|null>} Primary branch ID or null
 */
async function getUserPrimaryBranchId(userId) {
    const branch = await prisma.user_branches.findFirst({
        where: { user_id: userId },
        select: { branch_id: true },
        orderBy: { assigned_at: 'asc' } // First assigned branch
    });

    return branch?.branch_id || null;
}

/**
 * Check if user has access to a specific branch
 * @param {number} userId - User ID
 * @param {number} branchId - Branch ID to check
 * @returns {Promise<boolean>} True if user has access
 */
async function userHasBranchAccess(userId, branchId) {
    const access = await prisma.user_branch_access.findUnique({
        where: {
            user_id_branch_id: {
                user_id: userId,
                branch_id: branchId
            }
        }
    });

    return !!access;
}

module.exports = {
    getUserBranchIds,
    getUserPrimaryBranchId,
    userHasBranchAccess
};
