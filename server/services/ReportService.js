const prisma = require('../config/prismaClient');

class ReportService {
    /**
     * Enrich a list of users with Branch Name, Plan Details, etc.
     *Optimized to fetch related data in bulk where possible or use relation includes.
     */
    static async enrichUserData(users) {
        // Users' branches are accessed via user_branch_access join table
        // We need to fetch current active subscription for plan details.

        // Fetch active subscriptions for these users
        const userIds = users.map(u => u.id);

        const subscriptions = await prisma.subscriptions.findMany({
            where: {
                user_id: { in: userIds }
            },
            orderBy: { end_date: 'desc' },
            include: {
                packages: true
            }
        });

        // Also fetch all accessible branches for these users
        const branchAccess = await prisma.user_branch_access.findMany({
            where: { user_id: { in: userIds } },
            include: { gym_branches: true }
        });

        const usersWithData = users.map(user => {
            // 1. Resolve Branches
            const homeBranchName = user.user_branches?.[0]?.gym_branches?.name || 'N/A';

            const userAccess = branchAccess.filter(ba => ba.user_id === user.id);
            const accessBranchNames = userAccess.map(ba => ba.gym_branches.name);
            // Ensure home branch is in the list or noted
            const allBranches = [...new Set([homeBranchName, ...accessBranchNames])].join(', ');

            // 2. Resolve Current Plan
            // Strategy: Active sub with latest end date, else latest sub by end date
            const userSubs = subscriptions.filter(s => s.user_id === user.id);
            const activeSub = userSubs.find(s => s.status === 'active' && new Date(s.end_date) >= new Date());
            const latestSub = userSubs[0]; // Already ordered by desc

            const currentSub = activeSub || latestSub;

            let planName = 'No Plan';
            let planExpiry = 'N/A';
            let subStatus = 'N/A';

            if (currentSub) {
                planName = currentSub.packages?.name || 'Unknown Plan';
                planExpiry = new Date(currentSub.end_date).toLocaleDateString();
                subStatus = currentSub.status;
            }

            return {
                ...user,
                enrichment: {
                    homeBranch: homeBranchName,
                    allBranches: allBranches,
                    currentPlan: planName,
                    planExpiry: planExpiry,
                    subStatus: subStatus,
                    currentPlanPrice: currentSub?.packages?.base_price || 0,
                    currentPlanStart: currentSub ? new Date(currentSub.start_date).toLocaleDateString() : 'N/A',
                    currentPlanEnd: currentSub ? new Date(currentSub.end_date).toLocaleDateString() : 'N/A'
                }
            };
        });

        return usersWithData;
    }

    static async getPaymentTotals(startDate, endDate, branchId = null) {
        const where = {
            paid_at: {
                gte: startDate,
                lte: endDate
            }
        };

        if (branchId) {
            // Payments link to invoices -> users -> user_branch_access 
            // This is a bit complex in Prisma aggregate, might need raw query or include filter if possible
            // Prisma doesn't support deep filtering in aggregate easily.
            // We will fetch grouped by method and filter manually if performance allows, 
            // OR we use groupBy with a where clause if the relation allows.
            // Invoices -> Users -> HomeBranch

            // Allow simplified approach: Filter by Invoice's user's branch
            where.invoices = {
                users: {
                    user_branch_access: { some: { branch_id: parseInt(branchId) } }
                }
            };
        }

        const totals = await prisma.payments.groupBy({
            by: ['method'],
            where: where,
            _sum: {
                amount: true
            }
        });

        // Calculate Grand Total
        const grandTotal = totals.reduce((sum, t) => sum + (Number(t._sum.amount) || 0), 0);

        return {
            byMethod: totals.map(t => ({ method: t.method, amount: Number(t._sum.amount) || 0 })),
            grandTotal: grandTotal
        };
    }
}

module.exports = ReportService;
