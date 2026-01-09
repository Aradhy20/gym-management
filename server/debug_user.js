
const prisma = require('./config/prismaClient');

async function checkUser() {
    try {
        const user = await prisma.users.findUnique({
            where: { id: 12 },
            include: {
                roles: true
            }
        });

        if (user) {
            console.log('role_id:', user.role_id);
            console.log('roles:', JSON.stringify(user.roles, null, 2));
        } else {
            console.log('User 12 not found');
        }

    } catch (error) {
        console.error('Error:', error);
    } finally {
        await prisma.$disconnect();
    }
}

checkUser();
