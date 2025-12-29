const pool = require('../config/db');

async function createSubscriptionsTables() {
    try {
        console.log('Creating subscriptions table...');

        // Create subscriptions table
        await pool.query(`
            CREATE TABLE IF NOT EXISTS subscriptions (
                id SERIAL PRIMARY KEY,
                member_id INT NOT NULL REFERENCES users(id),
                package_id INT NOT NULL REFERENCES packages(id),
                start_date DATE NOT NULL,
                end_date DATE NOT NULL,
                status VARCHAR(20) DEFAULT 'active' CHECK (status IN ('active', 'expired', 'frozen', 'cancelled')),
                created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
            );
        `);

        console.log('✓ Subscriptions table created successfully');

        // Create subscription_freezes table
        await pool.query(`
            CREATE TABLE IF NOT EXISTS subscription_freezes (
                id SERIAL PRIMARY KEY,
                subscription_id INT NOT NULL REFERENCES subscriptions(id),
                freeze_date TIMESTAMPTZ NOT NULL,
                unfreeze_date TIMESTAMPTZ,
                days_frozen INT,
                reason TEXT,
                created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
            );
        `);

        console.log('✓ Subscription freezes table created successfully');

        // Create indexes
        await pool.query(`
            CREATE INDEX IF NOT EXISTS idx_subscriptions_member_id ON subscriptions(member_id);
            CREATE INDEX IF NOT EXISTS idx_subscriptions_package_id ON subscriptions(package_id);
            CREATE INDEX IF NOT EXISTS idx_subscriptions_status ON subscriptions(status);
            CREATE INDEX IF NOT EXISTS idx_subscription_freezes_subscription_id ON subscription_freezes(subscription_id);
        `);

        console.log('✓ Indexes created successfully');

        console.log('\n✅ Subscriptions tables created successfully!');
        process.exit(0);

    } catch (error) {
        console.error('❌ Migration failed:', error.message);
        console.error('Error details:', error);
        process.exit(1);
    }
}

createSubscriptionsTables();
