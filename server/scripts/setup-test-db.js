const { Client } = require('pg');
require('dotenv').config({ path: '.env.test' });

async function createTestDatabase() {
    // Parse the DATABASE_URL to get connection details
    const dbUrl = process.env.DATABASE_URL;
    const match = dbUrl.match(/postgresql:\/\/([^:]+):([^@]+)@([^:]+):(\d+)\/(.+)/);

    if (!match) {
        console.error('❌ Invalid DATABASE_URL format');
        process.exit(1);
    }

    const [, user, password, host, port, database] = match;

    // Connect to postgres database (default database)
    const client = new Client({
        user,
        password,
        host,
        port: parseInt(port),
        database: 'postgres', // Connect to default postgres database
    });

    try {
        await client.connect();
        console.log('✅ Connected to PostgreSQL');

        // Check if test database exists
        const checkDb = await client.query(
            `SELECT 1 FROM pg_database WHERE datname = $1`,
            [database]
        );

        if (checkDb.rows.length > 0) {
            console.log(`✅ Database "${database}" already exists`);
        } else {
            // Create the test database
            await client.query(`CREATE DATABASE "${database}"`);
            console.log(`✅ Created database "${database}"`);
        }

        await client.end();
        console.log('✅ Test database setup complete!');

        // Now push the schema
        console.log('\n📦 Pushing Prisma schema to test database...');
        const { execSync } = require('child_process');
        execSync('npx prisma db push --skip-generate', {
            stdio: 'inherit',
            env: { ...process.env, DATABASE_URL: dbUrl }
        });

        console.log('✅ Schema pushed successfully!');
        console.log('\n🎉 Test database is ready! You can now run: npm test');

    } catch (error) {
        console.error('❌ Error setting up test database:', error.message);
        process.exit(1);
    }
}

createTestDatabase();
