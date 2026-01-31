const fs = require('fs');
const path = require('path');
const ExcelJS = require('exceljs');
const bcrypt = require('bcryptjs');
const { PrismaClient } = require('@prisma/client');
const prisma = new PrismaClient();

const LOG_FILE = path.join(__dirname, 'import_errors.log');
const CSV_FILE = path.join(__dirname, 'members_data.csv');

// Helper to log errors
function logError(row, message) {
    const logMsg = `[${new Date().toISOString()}] Row ${row}: ${message}\n`;
    fs.appendFileSync(LOG_FILE, logMsg);
    console.error(message);
}

// Helper to parse date
function parseDate(dateStr) {
    if (!dateStr) return null;
    try {
        // Formats: '11-Aug-2005' or '1/1/1994' or '19-Jun-2025'
        const d = new Date(dateStr);
        if (isNaN(d.getTime())) return null;
        return d;
    } catch {
        return null;
    }
}

// Helper to get DDMMYYYY password
function getPasswordFromDob(dob) {
    if (!dob) return 'TMU@123'; // Fallback
    const d = new Date(dob);
    const day = String(d.getDate()).padStart(2, '0');
    const month = String(d.getMonth() + 1).padStart(2, '0');
    const year = d.getFullYear();
    return `${day}${month}${year}`;
}

async function main() {
    console.log('Starting bulk import...');

    // 1. Get Member Role
    const memberRole = await prisma.roles.findFirst({
        where: { name: { equals: 'member', mode: 'insensitive' } }
    });

    if (!memberRole) {
        console.error("Critical: 'member' role not found in DB.");
        return;
    }

    // 2. Read CSV
    const workbook = new ExcelJS.Workbook();
    let worksheet;
    try {
        await workbook.csv.readFile(CSV_FILE);
        worksheet = workbook.getWorksheet(1);
    } catch (err) {
        console.error("Failed to read CSV:", err);
        return;
    }

    let successCount = 0;
    let failCount = 0;
    let skipCount = 0;

    // Headers are in row 1, data starts row 2
    // Columns:
    // 1: Branch ID, 2: Enrollment No_, 3: Student No, 4: Course Code, 5: Batch, 6: Academic Year, 
    // 7: Date of Joining, 8: Student Name, 9: Last Name, 10: Fathers Name, 11: E-Mail Address, 
    // 12: Phone Number, 13: Gender, 14: Nationality, 15: Date of Birth, 16: Blood Group, 
    // 17: Emergency Contact No_, 18: Finger No_

    const rows = [];
    worksheet.eachRow((row, rowNumber) => {
        if (rowNumber === 1) return; // Skip header
        rows.push({ rowNumber, values: row.values });
    });

    for (const item of rows) {
        const r = item.values;
        // ExcelJS values array is 1-indexed based on columns
        // r[1] is Column 1 (Branch ID)

        const branchId = parseInt(r[1]) || 1;
        const enrollmentNo = r[2] ? String(r[2]).trim() : '';
        const studentNo = r[3] ? String(r[3]).trim() : ''; // University Code
        const courseCode = r[4] ? String(r[4]).trim() : ''; // Program
        // Batch r[5]
        const academicYear = r[6] ? String(r[6]).trim() : ''; // Current Year?
        // DOJ r[7]
        const studentName = r[8] ? String(r[8]).trim() : '';
        let lastName = r[9] ? String(r[9]).trim() : '';
        const fatherName = r[10] ? String(r[10]).trim() : '';
        const email = r[11] ? String(r[11]).trim() : '';
        const phone = r[12] ? String(r[12]).trim() : '';
        const genderRaw = r[13] ? String(r[13]).trim() : '';
        const nationality = r[14] ? String(r[14]).trim() : '';
        const dobRaw = r[15]; // might be object if Excel parses it, or string
        const bloodGroup = r[16] ? String(r[16]).trim() : '';
        // Emergency r[17]
        const fingerNo = r[18] ? String(r[18]).trim() : '';

        // Validation
        if (!studentNo && !email) {
            logError(item.rowNumber, "Skipped: Missing both Student No and Email");
            failCount++;
            continue;
        }

        // Duplicate Check
        const existing = await prisma.users.findFirst({
            where: {
                OR: [
                    { university_code: studentNo },
                    { email: email && email !== '' ? email : undefined }
                ]
            }
        });

        if (existing) {
            logError(item.rowNumber, `Skipped: Duplicate found (ID: ${existing.id}, Code: ${existing.university_code}, Email: ${existing.email})`);
            skipCount++;
            continue;
        }

        // Name Split logic
        let firstName = studentName;
        if (!lastName && studentName.includes(' ')) {
            const parts = studentName.split(' ');
            firstName = parts[0];
            lastName = parts.slice(1).join(' ');
        }

        // Gender Normalization
        let gender = null;
        if (genderRaw.toLowerCase() === 'male') gender = 'Male';
        else if (genderRaw.toLowerCase() === 'female') gender = 'Female';
        else if (genderRaw.toLowerCase()) gender = 'Other';

        // Password
        const dobDate = parseDate(dobRaw);
        const passwordPlain = getPasswordFromDob(dobDate);
        const passwordHash = await bcrypt.hash(passwordPlain, 10);

        try {
            await prisma.$transaction(async (tx) => {
                // Create User
                const newUser = await tx.users.create({
                    data: {
                        first_name: firstName,
                        last_name: lastName || null,
                        email: email || null,
                        phone: phone || null,
                        university_code: studentNo,
                        enrollment_no: enrollmentNo,
                        program: courseCode, // Course Code -> Program
                        current_year: academicYear,
                        father_name: fatherName,
                        gender: gender,
                        blood_group: bloodGroup || null,
                        dob: dobDate,
                        biometric_id: fingerNo || null,
                        password_hash: passwordHash,
                        member_type: 'Student', // Assuming Data is all students
                        is_active: true,
                        relationship_type: null
                    }
                });

                // Assign Role
                await tx.user_roles.create({
                    data: {
                        user_id: newUser.id,
                        role_id: memberRole.id
                    }
                });

                // Assign Home Branch
                // Default Branch ID 1 (Unisex Gym) if no valid ID provided
                // Try to find if branch exists?
                // Just inserting into user_branches
                await tx.user_branches.create({
                    data: {
                        user_id: newUser.id,
                        branch_id: branchId
                    }
                });

                // Add access also?
                // Usually duplicate of user_branches but `user_branch_access` might be used for permissions
                await tx.user_branch_access.create({
                    data: {
                        user_id: newUser.id,
                        branch_id: branchId
                    }
                });
            });
            successCount++;
        } catch (err) {
            logError(item.rowNumber, `Failed to create user ${studentNo}: ${err.message}`);
            failCount++;
        }
    }

    console.log(`Import Complete. Success: ${successCount}, Skipped: ${skipCount}, Failed: ${failCount}`);
    console.log(`Check ${LOG_FILE} for details.`);
}

main()
    .catch(e => console.error(e))
    .finally(async () => {
        await prisma.$disconnect();
    });
