const prisma = require('../config/prismaClient');

async function listUsers() {
    console.log('--- LISTING DB USERS ---');
    const users = await prisma.users.findMany({
        select: { id: true, first_name: true, last_name: true, university_code: true }
    });
    console.table(users);
}

listUsers()
    .catch(e => console.error(e))
    .finally(async () => {
        await prisma.$disconnect();
    });
