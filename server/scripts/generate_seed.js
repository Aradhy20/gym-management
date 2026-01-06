const path = require('path');
require('dotenv').config({ path: path.join(__dirname, '../.env.development') });
const prisma = require('../config/prismaClient');
const fs = require('fs');

async function generateSeed() {
    try {
        console.log('--- Generating Seed File from Database ---');

        console.log('Fetching Permissions...');
        const permissions = await prisma.permissions.findMany();

        console.log('Fetching Roles...');
        const roles = await prisma.roles.findMany();

        console.log('Fetching RolePermissions...');
        const rolePermissions = await prisma.role_permissions.findMany();

        console.log('Fetching Gym Branches...');
        const branches = await prisma.gym_branches.findMany();

        console.log('Fetching Shifts...');
        const shifts = await prisma.shifts.findMany();

        console.log('Fetching Users...');
        const users = await prisma.users.findMany();

        console.log('Fetching Biometric Devices...');
        const devices = await prisma.biometric_devices.findMany();

        console.log('Fetching Branch Devices...');
        const branchDevices = await prisma.branch_devices.findMany();

        console.log('Fetching Packages...');
        const packages = await prisma.packages.findMany();

        console.log('Fetching Subscriptions...');
        const subscriptions = await prisma.subscriptions.findMany();

        // Helper to format values for Prisma
        const formatValue = (key, val) => {
            if (val === null || val === undefined) return 'null';
            if (val instanceof Date) return `new Date("${val.toISOString()}")`;
            if (typeof val === 'string') return `"${val.replace(/"/g, '\\"').replace(/\n/g, '\\n')}"`;
            if (typeof val === 'object') return JSON.stringify(val); // For JSON fields
            return val;
        };

        let scriptContent = `const { PrismaClient } = require('@prisma/client');
const prisma = new PrismaClient();

async function main() {
console.log('--- Seeding Database ---');
`;

        // 1. Permissions
        if (permissions.length > 0) {
            scriptContent += `\n  // Seeding Permissions
  await prisma.permissions.createMany({
    data: [\n`;
            permissions.forEach(p => {
                scriptContent += `      { ${Object.keys(p).map(k => `${k}: ${formatValue(k, p[k])}`).join(', ')} },\n`;
            });
            scriptContent += `    ],\n    skipDuplicates: true,\n  });\n`;
        }

        // 2. Roles
        if (roles.length > 0) {
            scriptContent += `\n  // Seeding Roles
  await prisma.roles.createMany({
    data: [\n`;
            roles.forEach(r => {
                scriptContent += `      { ${Object.keys(r).map(k => `${k}: ${formatValue(k, r[k])}`).join(', ')} },\n`;
            });
            scriptContent += `    ],\n    skipDuplicates: true,\n  });\n`;
        }

        // 3. Role Permissions
        if (rolePermissions.length > 0) {
            scriptContent += `\n  // Seeding Role Permissions
  await prisma.role_permissions.createMany({
    data: [\n`;
            rolePermissions.forEach(rp => {
                scriptContent += `      { ${Object.keys(rp).map(k => `${k}: ${formatValue(k, rp[k])}`).join(', ')} },\n`;
            });
            scriptContent += `    ],\n    skipDuplicates: true,\n  });\n`;
        }

        // 4. Gym Branches
        if (branches.length > 0) {
            scriptContent += `\n  // Seeding Gym Branches
  await prisma.gym_branches.createMany({
    data: [\n`;
            branches.forEach(b => {
                scriptContent += `      { ${Object.keys(b).map(k => `${k}: ${formatValue(k, b[k])}`).join(', ')} },\n`;
            });
            scriptContent += `    ],\n    skipDuplicates: true,\n  });\n`;
        }

        // 5. Shifts (Users depend on shifts sometimes, but shifts depend on branches)
        if (shifts.length > 0) {
            scriptContent += `\n  // Seeding Shifts
    await prisma.shifts.createMany({
        data: [\n`;
            shifts.forEach(s => {
                scriptContent += `      { ${Object.keys(s).map(k => `${k}: ${formatValue(k, s[k])}`).join(', ')} },\n`;
            });
            scriptContent += `    ],\n    skipDuplicates: true,\n  });\n`;
        }

        // 6. Users (Order matters! Users depend on branches, roles, shifts)
        // We must handle self-relations? Users might refer to creators?
        // createMany handles simple data. Self-relations are fine as long as the ID is explicitly set and all users are inserted.
        // However, if we insert all users at once by ID, it accepts foreign keys effectively if constraints are checked *after*?
        // Prisma createMany is just SQL INSERT.
        if (users.length > 0) {
            scriptContent += `\n  // Seeding Users
  await prisma.users.createMany({
    data: [\n`;
            users.forEach(u => {
                scriptContent += `      { ${Object.keys(u).map(k => `${k}: ${formatValue(k, u[k])}`).join(', ')} },\n`;
            });
            scriptContent += `    ],\n    skipDuplicates: true,\n  });\n`;
        }

        // 7. Biometric Devices
        if (devices.length > 0) {
            scriptContent += `\n  // Seeding Biometric Devices
    await prisma.biometric_devices.createMany({
        data: [\n`;
            devices.forEach(d => {
                scriptContent += `      { ${Object.keys(d).map(k => `${k}: ${formatValue(k, d[k])}`).join(', ')} },\n`;
            });
            scriptContent += `    ],\n    skipDuplicates: true,\n  });\n`;
        }

        // 8. Branch Devices (link table)
        if (branchDevices.length > 0) {
            scriptContent += `\n  // Seeding Branch Devices
    await prisma.branch_devices.createMany({
        data: [\n`;
            branchDevices.forEach(bd => {
                scriptContent += `      { ${Object.keys(bd).map(k => `${k}: ${formatValue(k, bd[k])}`).join(', ')} },\n`;
            });
            scriptContent += `    ],\n    skipDuplicates: true,\n  });\n`;
        }

        // 9. Packages
        if (packages.length > 0) {
            scriptContent += `\n  // Seeding Packages
    await prisma.packages.createMany({
        data: [\n`;
            packages.forEach(pkg => {
                scriptContent += `      { ${Object.keys(pkg).map(k => `${k}: ${formatValue(k, pkg[k])}`).join(', ')} },\n`;
            });
            scriptContent += `    ],\n    skipDuplicates: true,\n  });\n`;
        }

        // 10. Subscriptions
        if (subscriptions.length > 0) {
            scriptContent += `\n  // Seeding Subscriptions
    await prisma.subscriptions.createMany({
        data: [\n`;
            subscriptions.forEach(sub => {
                scriptContent += `      { ${Object.keys(sub).map(k => `${k}: ${formatValue(k, sub[k])}`).join(', ')} },\n`;
            });
            scriptContent += `    ],\n    skipDuplicates: true,\n  });\n`;
        }

        scriptContent += `
  console.log('Seeding finished.');
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
`;

        const seedPath = path.join(__dirname, '../prisma/generated_seed.js');
        fs.writeFileSync(seedPath, scriptContent);
        console.log(`Seed file generated at: ${seedPath}`);

    } catch (e) {
        console.error('Error generating seed:', e);
    } finally {
        await prisma.$disconnect();
    }
}

generateSeed();
