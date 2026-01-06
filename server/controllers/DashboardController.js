const prisma = require('../config/prismaClient');
const { success, error } = require('../utils/response');

class DashboardController {
    /**
     * Get dashboard statistics
     * GET /api/dashboard/stats
     */
    static async getStats(req, res) {
        try {
            const userRole = req.user.role;
            const branchId = req.user.home_branch_id;

            // 1. Member Statistics
            // Filtering base
            const memberWhere = { role: 'member' };
            if (userRole !== 'super_admin' && branchId) {
                memberWhere.home_branch_id = branchId;
            }

            // Parallelize counting
            const [
                totalMembers,
                activeMembers,
                newMembers,
                studentMembers,
                employeeMembers,
                relativeMembers
            ] = await Promise.all([
                prisma.users.count({ where: memberWhere }),
                prisma.users.count({ where: { ...memberWhere, is_active: true } }),
                prisma.users.count({
                    where: {
                        ...memberWhere,
                        created_at: { gte: new Date(new Date().setDate(new Date().getDate() - 30)) } // 30 days ago
                    }
                }),
                prisma.users.count({ where: { ...memberWhere, member_type: 'Student' } }),
                prisma.users.count({ where: { ...memberWhere, member_type: 'Employee' } }),
                prisma.users.count({ where: { ...memberWhere, member_type: 'Relative' } })
            ]);

            // 2. Subscription Statistics
            const subWhere = { status: 'active' };
            if (userRole !== 'super_admin' && branchId) {
                subWhere.users = { home_branch_id: branchId };
            }

            const weekFromNow = new Date();
            weekFromNow.setDate(weekFromNow.getDate() + 7);

            const [
                activeSubs,
                expiringSubs,
                revenueThisMonth
            ] = await Promise.all([
                prisma.subscriptions.count({ where: subWhere }),
                prisma.subscriptions.count({
                    where: {
                        ...subWhere,
                        end_date: {
                            gte: new Date(),
                            lte: weekFromNow
                        }
                    }
                }),
                // Revenue: fetch payments directly?
                // Original query summed `base_price` of packages for subscriptions created in last 30 days.
                // This is an ESTIMATE of revenue (accrual basis on creation).
                // But better to use Payments table for actual revenue?
                // The original code used `p.base_price` from subscription joined to package.
                // I will replicate that logic for consistency, or improved.
                // Let's replicate "New Business Value" (Subscriptions created * Price)
                prisma.subscriptions.findMany({
                    where: {
                        ...subWhere,
                        created_at: { gte: new Date(new Date().setDate(new Date().getDate() - 30)) }
                    },
                    include: { packages: true }
                }).then(subs => subs.reduce((sum, s) => sum + parseFloat(s.packages.base_price || 0), 0))
            ]);

            // 3. Package Distribution
            // Top 5 packages by active subscriptions
            const packageStats = await prisma.packages.findMany({
                where: userRole !== 'super_admin' ? { branch_id: branchId } : {},
                include: {
                    _count: {
                        select: {
                            subscriptions: { where: { status: 'active' } }
                        }
                    }
                },
                take: 5,
                orderBy: {
                    subscriptions: { _count: 'desc' }
                }
            });

            // 4. Revenue Trend (Last 7 days) - Payments based
            let trends = [];
            // 6. Today & 7. Week Revenue
            let revenueToday = 0;
            let revenueWeek = 0;
            let revenueMonth = 0; // for the stats object

            if (userRole === 'super_admin') {
                const now = new Date();
                const sevenDaysAgo = new Date();
                sevenDaysAgo.setDate(now.getDate() - 7);
                const thirtyDaysAgo = new Date();
                thirtyDaysAgo.setDate(now.getDate() - 30);

                // Fetch all payments in range and process in JS (easier than complex GroupBy with Relations filters)
                // Filter by branch? No, super_admin sees all usually.
                // But original code allowed branch filtering via params (not implemented fully in my reading of original code? line 18 check role).
                // Assuming Super Admin sees Global.

                const payments = await prisma.payments.findMany({
                    where: {
                        paid_at: { gte: thirtyDaysAgo }
                    },
                    select: { amount: true, paid_at: true }
                });

                // Today
                revenueToday = payments
                    .filter(p => new Date(p.paid_at).toDateString() === now.toDateString())
                    .reduce((sum, p) => sum + parseFloat(p.amount), 0);

                // Week
                revenueWeek = payments
                    .filter(p => new Date(p.paid_at) >= sevenDaysAgo)
                    .reduce((sum, p) => sum + parseFloat(p.amount), 0);

                // Month (for comparison with subscription value stats above, or replacement?)
                // The dashboard returns `revenueThisMonth` in `subscription.revenueThisMonth`
                // But also `revenue.thisMonth` for admin.
                // Original code: `revenue_this_month` was calculated from subscription package prices.
                // My `revenueThisMonth` variable calculates that.
                // `revenue.thisMonth` in original code (line 185) used the SAME variable.
                // So I will use `revenueThisMonth` (Projected) for consistency OR use actual payments.
                // Original used Projected in line 45.
                // I'll stick to Projected `revenueThisMonth` for that field, but for `trends` use actual payments.

                // Trend
                const trendMap = {};
                payments.filter(p => new Date(p.paid_at) >= sevenDaysAgo).forEach(p => {
                    const d = new Date(p.paid_at).toISOString().split('T')[0];
                    trendMap[d] = (trendMap[d] || 0) + parseFloat(p.amount);
                });
                trends = Object.entries(trendMap).map(([date, revenue]) => ({ date, revenue })).sort((a, b) => a.date.localeCompare(b.date));
            }

            // 5. Recent Activities (New Members)
            const recentMembers = await prisma.users.findMany({
                where: {
                    role: 'member',
                    ...(userRole !== 'super_admin' && branchId ? { home_branch_id: branchId } : {})
                },
                orderBy: { created_at: 'desc' },
                take: 15,
                select: {
                    id: true,
                    first_name: true,
                    last_name: true,
                    member_type: true,
                    created_at: true
                }
            });

            // Format response
            const stats = {
                members: {
                    total: totalMembers,
                    active: activeMembers,
                    newThisMonth: newMembers,
                    byType: {
                        Student: studentMembers,
                        Employee: employeeMembers,
                        Relative: relativeMembers,
                    },
                },
                subscriptions: {
                    active: activeSubs,
                    expiringSoon: expiringSubs,
                    revenueThisMonth: userRole === 'super_admin' ? revenueThisMonth : 0,
                },
                packages: packageStats.map(p => ({
                    name: p.name,
                    count: p._count.subscriptions,
                })),
                recentActivities: recentMembers.map(a => ({
                    id: a.id,
                    type: 'new_member',
                    title: 'New member registered',
                    description: `${a.first_name} ${a.last_name || ''} joined as ${a.member_type}`,
                    timestamp: a.created_at,
                })),
            };

            if (userRole === 'super_admin') {
                stats.revenue = {
                    today: revenueToday,
                    thisWeek: revenueWeek,
                    thisMonth: revenueThisMonth, // Using the projected one matching original?
                    // Original code used `revenue_this_month` from query 2 for line 165 AND 185.
                    // So yes.
                    trend: trends,
                };
            }

            return success(res, stats);

        } catch (err) {
            console.error('Get dashboard stats error:', err);
            return error(res, 'Failed to fetch dashboard statistics');
        }
    }
}

module.exports = DashboardController;
