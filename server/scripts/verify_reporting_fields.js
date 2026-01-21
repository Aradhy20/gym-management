const prisma = require('../config/prismaClient');
const crypto = require('crypto');

async function verifyReportingFields() {
    console.log('Starting verification of reporting fields...');
    const uniqueId = Date.now().toString();
    const testEmail = `verify_rep_${uniqueId}@test.com`;
    const testPhone = `99${uniqueId.slice(-8)}`;

    try {
        // 1. Create User with new fields and unique constraints
        // auth_user_id must be UUID
        const authUserId = crypto.randomUUID();

        console.log('Creating user...', { email: testEmail, phone: testPhone });

        const user = await prisma.users.create({
            data: {
                email: testEmail,
                first_name: 'Verification',
                last_name: 'User',
                password_hash: 'hash',
                is_active: true,
                phone: testPhone,
                auth_user_id: authUserId,
                biometric_id: `BIO_${uniqueId}`,
                university_code: `UNI_${uniqueId}`,

                // Reporting Fields
                department: 'Engineering',
                designation: 'Senior Developer',
                program: 'B.Tech',
                current_year: '4th Year',
                father_name: 'John Doe',
                enrollment_no: 'EN123456789'
            }
        });

        console.log(`User created with ID: ${user.id}`);

        // 2. Fetch User
        const fetchedUser = await prisma.users.findUnique({
            where: { id: user.id }
        });

        if (!fetchedUser) {
            console.error('User created but not found!');
            process.exit(1);
        }

        // 3. Check fields
        const checks = [
            { field: 'department', expected: 'Engineering' },
            { field: 'designation', expected: 'Senior Developer' },
            { field: 'program', expected: 'B.Tech' },
            { field: 'current_year', expected: '4th Year' },
            { field: 'father_name', expected: 'John Doe' },
            { field: 'enrollment_no', expected: 'EN123456789' }
        ];

        let failed = false;
        checks.forEach(check => {
            if (fetchedUser[check.field] !== check.expected) {
                console.error(`❌ Mismatch for ${check.field}: Expected '${check.expected}', got '${fetchedUser[check.field]}'`);
                failed = true;
            } else {
                console.log(`✅ ${check.field} matches.`);
            }
        });

        // 4. Cleanup
        await prisma.users.delete({ where: { id: user.id } });
        console.log('Test user deleted.');

        if (failed) {
            console.error('Verification FAILED.');
            process.exit(1);
        } else {
            console.log('Verification PASSED.');
            process.exit(0);
        }

    } catch (e) {
        console.error('VERIFICATION_ERROR:', JSON.stringify(e));
        console.error('ERROR_MESSAGE:', e.message);
        console.error('ERROR_CODE:', e.code);
        console.error('ERROR_META:', e.meta);

        // Try cleanup
        try {
            // If connection is lost, reconnect? 
            // prisma client handles it.
            const u = await prisma.users.findUnique({ where: { email: testEmail } });
            if (u) await prisma.users.delete({ where: { id: u.id } });
        } catch (cleanupErr) {
            console.error('Cleanup failed:', cleanupErr.message);
        }
        process.exit(1);
    }
}

verifyReportingFields();
