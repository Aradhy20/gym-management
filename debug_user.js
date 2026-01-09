
const prisma = require('./server/config/prismaClient');

async function checkUser() {
    try {
        const user = await prisma.users.findUnique({
            where: { id: 12 },
            include: {
                roles: true
            }
        });

        console.log('User 12:', JSON.stringify(user, null, 2));

        if (user) {
            console.log('role_id:', user.role_id);
            console.log('roles relation:', user.roles);
        }

    } catch (error) {
        console.error('Error:', error);
    } finally {
        await prisma.$disconnect();
    }
}

checkUser();
