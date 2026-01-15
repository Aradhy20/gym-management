
const prisma = require('./server/config/prismaClient');

async function checkPackage() {
    const pkg = await prisma.packages.findFirst({
        where: { name: 'test' },
        include: { gym_branches: true }
    });
    console.log('Package:', pkg);
}

checkPackage()
    .catch(e => console.error(e))
    .finally(() => prisma.$disconnect());
