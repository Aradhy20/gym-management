const prisma = require('./config/prismaClient');
const pool = require('./config/db');

async function checkUrls() {
    console.log('Prisma URL via .env (loaded by Prisma/dotenv):');
    // Prisma doesn't expose URL easily unless we read process.env.
    // But process.env might not be populated if Prisma loads it internally from prisma/.env.
    // However, check_branches.js didn't load dotenv, it just used prisma client.
    // Prisma client loads .env automatically.

    // We can try to print process.env.DATABASE_URL if populated.
    console.log('process.env.DATABASE_URL:', process.env.DATABASE_URL);

    try {
        const res = await pool.query('SELECT current_database()');
        console.log('PG Pool Database:', res.rows[0].current_database);

        // We can't easily query Prisma for DB name without raw query
        const prismaRes = await prisma.$queryRaw`SELECT current_database()`;
        console.log('Prisma Database:', prismaRes[0].current_database);

    } catch (e) {
        console.error(e);
    } finally {
        await prisma.$disconnect();
        await pool.end();
    }
}

checkUrls();
