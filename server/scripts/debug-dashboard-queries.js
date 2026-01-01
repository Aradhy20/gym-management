const pool = require('../config/db');

async function testQueries() {
    const branchFilter = ''; // Super admin
    const queryParams = [];

    console.log('Testing Queries...');

    try {
        console.log('1. Member Stats...');
        await pool.query(`
            SELECT COUNT(*) as total FROM users WHERE role = 'member' ${branchFilter}
        `, queryParams);
        console.log('✅ Member Stats Passed');
    } catch (e) { console.error('❌ Member Stats Failed', e.message); }

    try {
        console.log('2. Subscription Stats...');
        await pool.query(`
            SELECT 
                COUNT(*) as active,
                COUNT(CASE WHEN s.end_date <= CURRENT_DATE + INTERVAL '7 days' AND s.end_date >= CURRENT_DATE THEN 1 END) as expiring_soon,
                COALESCE(SUM(CASE WHEN s.created_at >= CURRENT_DATE - INTERVAL '30 days' THEN p.base_price ELSE 0 END), 0) as revenue_this_month
            FROM subscriptions s
            JOIN packages p ON s.package_id = p.id
            JOIN users u ON s.user_id = u.id
            WHERE s.status = 'active'
        `, queryParams);
        console.log('✅ Subscription Stats Passed');
    } catch (e) { console.error('❌ Subscription Stats Failed', e.message); }

    try {
        console.log('3. Package Distribution...');
        await pool.query(`
            SELECT 
                p.name,
                COUNT(s.id) as count
            FROM packages p
            LEFT JOIN subscriptions s ON p.id = s.package_id AND s.status = 'active'
            LEFT JOIN users u ON s.user_id = u.id
            WHERE 1=1
            GROUP BY p.id, p.name
            ORDER BY count DESC
            LIMIT 5
        `, queryParams);
        console.log('✅ Package Distribution Passed');
    } catch (e) { console.error('❌ Package Distribution Failed', e.message); }

    try {
        console.log('4. Revenue Trend...');
        await pool.query(`
           SELECT 
                DATE(p.paid_at) as date,
                COALESCE(SUM(p.amount), 0) as revenue
            FROM payments p
            JOIN invoices i ON p.invoice_id = i.id
            JOIN users u ON i.user_id = u.id
            WHERE p.paid_at >= CURRENT_DATE - INTERVAL '7 days'
            GROUP BY DATE(p.paid_at)
            ORDER BY date ASC
        `, queryParams);
        console.log('✅ Revenue Trend Passed');
    } catch (e) { console.error('❌ Revenue Trend Failed', e.message); }

    // Test Today Revenue too
    try {
        console.log('6. Today Revenue...');
        await pool.query(`
            SELECT COALESCE(SUM(p.amount), 0) as revenue
            FROM payments p
            JOIN invoices i ON p.invoice_id = i.id
            JOIN users u ON i.user_id = u.id
            WHERE DATE(p.paid_at) = CURRENT_DATE
        `, queryParams);
        console.log('✅ Today Revenue Passed');
    } catch (e) { console.error('❌ Today Revenue Failed', e.message); }

    process.exit();
}

testQueries();
