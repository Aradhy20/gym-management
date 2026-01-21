const { Client } = require('pg');
const fs = require('fs');
const path = require('path');
const readline = require('readline');

// Check if a connection string is provided as an argument
const connectionString = process.argv[2];

if (!connectionString) {
    console.error('Error: Please provide the connection string as an argument.');
    console.error('Usage: node restore_db.js "postgresql://user:password@host:port/dbname"');
    process.exit(1);
}

const backupFile = path.join(__dirname, 'backup_gym_erp.sql');

if (!fs.existsSync(backupFile)) {
    console.error(`Error: Backup file not found at ${backupFile}`);
    process.exit(1);
}

console.log('Using backup file:', backupFile);
console.log('Target Database:', connectionString.replace(/:([^:@]+)@/, ':****@')); // Hide password in logs

const client = new Client({
    connectionString: connectionString,
    ssl: {
        rejectUnauthorized: false // Often needed for hosted databases; adjust if necessary
    }
});

async function restore() {
    try {
        await client.connect();
        console.log('Connected to database.');

        const fileContent = fs.readFileSync(backupFile, 'utf8');

        // Remove psql meta-commands (lines starting with backslash)
        // AND remove 'transaction_timeout' which fails on older Postgres versions
        const sql = fileContent
            .split('\n')
            .filter(line => {
                const trimmed = line.trim();
                return !trimmed.startsWith('\\') && !trimmed.includes('transaction_timeout');
            })
            .join('\n');

        console.log('Restoring data... this may take a moment.');

        // In some pg versions, multiple statements are supported.
        // Let's execute.
        await client.query(sql);

        console.log('✅ Database restore completed successfully.');
    } catch (err) {
        console.error('❌ Error executing restore:', err);
    } finally {
        await client.end();
    }
}

// Confirmation
// Confirmation
const skipConfirmation = process.argv.includes('--yes') || process.argv.includes('-y');

if (skipConfirmation) {
    restore();
} else {
    const rl = readline.createInterface({
        input: process.stdin,
        output: process.stdout
    });

    rl.question('⚠️  WARNING: This will OVERWRITE the target database with local data. Are you sure? (yes/no): ', (answer) => {
        if (answer.toLowerCase() === 'yes') {
            restore();
        } else {
            console.log('Operation cancelled.');
            process.exit(0);
        }
        rl.close();
    });
}
