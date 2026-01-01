const pool = require('../config/db');
const { success, error } = require('../utils/response');

class DashboardController {
    /**
     * Get dashboard statistics
     * GET /api/dashboard/stats
     */
    static async getStats(req, res) {
        try {
            const userId = req.user.id;
            const userRole = req.user.role;
            const branchId = req.user.home_branch_id;

            // Branch filter based on role
            let branchFilter = '';
            const queryParams = [];
            if (userRole !== 'super_admin') {
                branchFilter = 'AND home_branch_id = $1';
                queryParams.push(branchId);
            }

            // 1. Member Statistics
            const memberStats = await pool.query(`
                SELECT 
                    COUNT(*) as total,
                    COUNT(CASE WHEN is_active = true THEN 1 END) as active,
                    COUNT(CASE WHEN created_at >= CURRENT_DATE - INTERVAL '30 days' THEN 1 END) as new_this_month,
                    COUNT(CASE WHEN member_type = 'Student' THEN 1 END) as students,
                    COUNT(CASE WHEN member_type = 'Employee' THEN 1 END) as employees,
                    COUNT(CASE WHEN member_type = 'Relative' THEN 1 END) as relatives
                FROM users
                WHERE role = 'member' ${branchFilter}
            `, queryParams);

            // 2. Subscription Statistics
            let subscriptionStats = { rows: [{ active: 0, expiring_soon: 0, revenue_this_month: 0 }] };
            try {
                subscriptionStats = await pool.query(`
                    SELECT 
                        COUNT(*) as active,
                        COUNT(CASE WHEN s.end_date <= CURRENT_DATE + INTERVAL '7 days' AND s.end_date >= CURRENT_DATE THEN 1 END) as expiring_soon,
                        COALESCE(SUM(CASE WHEN s.created_at >= CURRENT_DATE - INTERVAL '30 days' THEN p.base_price ELSE 0 END), 0) as revenue_this_month
                    FROM subscriptions s
                    JOIN packages p ON s.package_id = p.id
                    JOIN users u ON s.user_id = u.id
                    WHERE s.status = 'active' ${branchFilter.replace('home_branch_id', 'u.home_branch_id')}
                `, queryParams);
            } catch (err) {
                console.error('Subscription stats error:', err);
            }

            // 3. Package Distribution
            let packageDistribution = { rows: [] };
            try {
                packageDistribution = await pool.query(`
                    SELECT 
                        p.name,
                        COUNT(s.id) as count
                    FROM packages p
                    LEFT JOIN subscriptions s ON p.id = s.package_id AND s.status = 'active'
                    LEFT JOIN users u ON s.user_id = u.id
                    WHERE 1=1 ${branchFilter.replace('home_branch_id', 'p.branch_id')}
                    GROUP BY p.id, p.name
                    ORDER BY count DESC
                    LIMIT 5
                `, queryParams);
            } catch (err) {
                console.error('Package stats error:', err);
            }

            // 4. Revenue Trend (Last 7 days)
            let revenueTrend = { rows: [] };
            try {
                revenueTrend = await pool.query(`
                    SELECT 
                        DATE(p.paid_at) as date,
                        COALESCE(SUM(p.amount), 0) as revenue
                    FROM payments p
                    JOIN invoices i ON p.invoice_id = i.id
                    JOIN users u ON i.user_id = u.id
                    WHERE p.paid_at >= CURRENT_DATE - INTERVAL '7 days'
                      ${branchFilter.replace('home_branch_id', 'u.home_branch_id')}
                    GROUP BY DATE(p.paid_at)
                    ORDER BY date ASC
                `, queryParams);
            } catch (err) {
                console.error('Revenue trend error:', err);
            }

            // 5. Recent Activities
            let recentActivities = { rows: [] };
            try {
                recentActivities = await pool.query(`
                    SELECT 
                        u.id,
                        u.first_name,
                        u.last_name,
                        u.member_type,
                        u.created_at,
                        'new_member' as type
                    FROM users u
                    WHERE u.role = 'member' ${branchFilter}
                    ORDER BY u.created_at DESC
                    LIMIT 10
                `, queryParams);
            } catch (err) {
                console.error('Recent activities error:', err);
            }

            // 6. Today's Revenue
            let todayRevenue = { rows: [{ revenue: 0 }] };
            try {
                todayRevenue = await pool.query(`
                    SELECT COALESCE(SUM(p.amount), 0) as revenue
                    FROM payments p
                    JOIN invoices i ON p.invoice_id = i.id
                    JOIN users u ON i.user_id = u.id
                    WHERE DATE(p.paid_at) = CURRENT_DATE
                      ${branchFilter.replace('home_branch_id', 'u.home_branch_id')}
                `, queryParams);
            } catch (err) {
                console.error('Today revenue error:', err);
            }

            // 7. This Week's Revenue
            let weekRevenue = { rows: [{ revenue: 0 }] };
            try {
                weekRevenue = await pool.query(`
                    SELECT COALESCE(SUM(p.amount), 0) as revenue
                    FROM payments p
                    JOIN invoices i ON p.invoice_id = i.id
                    JOIN users u ON i.user_id = u.id
                    WHERE p.paid_at >= CURRENT_DATE - INTERVAL '7 days'
                      ${branchFilter.replace('home_branch_id', 'u.home_branch_id')}
                `, queryParams);
            } catch (err) {
                console.error('Week revenue error:', err);
            }

            // Format response
            const stats = {
                members: {
                    total: parseInt(memberStats.rows[0].total),
                    active: parseInt(memberStats.rows[0].active),
                    newThisMonth: parseInt(memberStats.rows[0].new_this_month),
                    byType: {
                        Student: parseInt(memberStats.rows[0].students),
                        Employee: parseInt(memberStats.rows[0].employees),
                        Relative: parseInt(memberStats.rows[0].relatives),
                    },
                },
                subscriptions: {
                    active: parseInt(subscriptionStats.rows[0].active),
                    expiringSoon: parseInt(subscriptionStats.rows[0].expiring_soon),
                    revenueThisMonth: parseFloat(subscriptionStats.rows[0].revenue_this_month),
                },
                packages: packageDistribution.rows.map(p => ({
                    name: p.name,
                    count: parseInt(p.count),
                })),
                revenue: {
                    today: parseFloat(todayRevenue.rows[0].revenue),
                    thisWeek: parseFloat(weekRevenue.rows[0].revenue),
                    thisMonth: parseFloat(subscriptionStats.rows[0].revenue_this_month),
                    trend: revenueTrend.rows.map(r => ({
                        date: r.date,
                        revenue: parseFloat(r.revenue),
                    })),
                },
                recentActivities: recentActivities.rows.map(a => ({
                    id: a.id,
                    type: a.type,
                    title: 'New member registered',
                    description: `${a.first_name} ${a.last_name} joined as ${a.member_type}`,
                    timestamp: a.created_at,
                })),
            };

            return success(res, stats);

        } catch (err) {
            console.error('Get dashboard stats error:', err);
            return error(res, 'Failed to fetch dashboard statistics');
        }
    }
}

module.exports = DashboardController;
