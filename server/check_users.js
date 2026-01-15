const prisma = require('./config/prismaClient');

async function checkUsers() {
    try {
        const count = await prisma.users.count();
        console.log(`Users table exists. Count: ${count}`);
    } catch (error) {
        console.error('Error accessing users table:', error.message);
    } finally {
        await prisma.$disconnect();
    }
}

checkUsers();
