const pool = require('./config/db');

async function createPackagesTable() {
    try {
        console.log('Creating packages table...');

        // Create packages table
        await pool.query(`
            CREATE TABLE IF NOT EXISTS packages (
                id SERIAL PRIMARY KEY,
                branch_id INT REFERENCES gym_branches(id),
                name VARCHAR(100) NOT NULL,
                duration_days INT NOT NULL,
                base_price DECIMAL(10,2) NOT NULL,
                description TEXT,
                status BOOLEAN DEFAULT TRUE,
                priority INT DEFAULT 0,
                created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
            );
        `);

        console.log('✓ Packages table created successfully');

        // Check if we already have packages
        const { rows } = await pool.query('SELECT COUNT(*) as count FROM packages');

        if (parseInt(rows[0].count) === 0) {
            console.log('Inserting sample packages...');

            await pool.query(`
                INSERT INTO packages (name, duration_days, base_price, description, status) VALUES
                ('Premium Package', 90, 5000.00, 'Full access to all facilities for 3 months', true),
                ('Standard Package', 30, 2000.00, 'Basic gym access for 1 month', true),
                ('Student Package', 60, 3000.00, 'Special discount for students - 2 months', true),
                ('Annual Package', 365, 18000.00, 'Best value - Full year membership', true),
                ('Trial Package', 7, 500.00, 'One week trial package', true);
            `);

            console.log('✓ Sample packages inserted successfully');
        } else {
            console.log(`✓ Table already has ${rows[0].count} packages, skipping sample data`);
        }

        console.log('\n✅ Migration completed successfully!');
        process.exit(0);

    } catch (error) {
        console.error('❌ Migration failed:', error.message);
        process.exit(1);
    }
}

createPackagesTable();
