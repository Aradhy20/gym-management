const prisma = require('./config/prismaClient');

async function checkBranches() {
    try {
        const count = await prisma.gym_branches.count();
        console.log(`Gym Branches Count: ${count}`);
        const users = await prisma.users.count();
        console.log(`Users Count: ${users}`);
    } catch (error) {
        console.error(error);
    } finally {
        await prisma.$disconnect();
    }
}

checkBranches();
