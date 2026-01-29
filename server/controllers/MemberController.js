const prisma = require('../config/prismaClient');
const bcrypt = require('bcryptjs');
const { success, error, paginated } = require('../utils/response');
const { ValidationError, NotFoundError } = require('../utils/errors');
const MainAppService = require('../services/MainAppService');

class MemberController {
    /**
     * Create new member
     * POST /api/members
     */
    static async create(req, res) {
        try {
            let {
                email,
                password,
                firstName,
                lastName,
                phone,
                memberType,
                universityCode,
                employeeCode,
                sponsorEmployeeCode,
                relationshipType,
                dob,
                gender,
                address,
                emergencyContactName,
                emergencyContactPhone,
                heightCm,
                weightKg,
                bloodGroup,
                medicalHistory,
                biometricId, // Added biometricId
                heightFt,
                heightIn,
                // Main App Fields
                nationality,
                programme,
                batch,
                currentYear,
                admissionDate,
                designation,
                department,
                dateOfJoining,
                fatherName,
                enrollmentNo,
            } = req.body;

            // Handle Profile Photo
            let profilePhotoUrl = null;
            if (req.file) {
                console.log('[MemberCreate] File received:', req.file.filename);
                profilePhotoUrl = `/uploads/profile-pictures/${req.file.filename}`;
            } else {
                console.log('[MemberCreate] No file received in req.file');
            }

            // Handle branching logic for FormData (branchIds might be a string or array)
            // If sent as branchIds[] or multiple fields, multer/body-parser handles it as array.
            // If sent as JSON string, we need to parse.
            if (req.body.branchIds && typeof req.body.branchIds === 'string') {
                try {
                    // Try parsing as JSON (e.g. "[1,2]")
                    req.body.branchIds = JSON.parse(req.body.branchIds);
                } catch (e) {
                    // If it fails, maybe it's a single value "1", wrap in array
                    req.body.branchIds = [req.body.branchIds];
                }
            } else if (!req.body.branchIds) {
                req.body.branchIds = [];
            }

            // Height Conversion Logic
            let finalHeightCm = heightCm;
            if (!finalHeightCm && (heightFt || heightIn)) {
                const ft = parseFloat(heightFt) || 0;
                const inches = parseFloat(heightIn) || 0;
                finalHeightCm = (ft * 30.48) + (inches * 2.54);
            }

            // Validation
            // Validation
            const errors = [];
            if (!email) errors.push('Email is required');
            if (!password) errors.push('Password is required');
            if (!firstName) errors.push('First Name is required');
            if (!memberType) errors.push('Member Type is required');

            // Enhanced Validation
            if (!phone) errors.push('Phone number is required');
            if (!dob) errors.push('Date of Birth is required');
            if (!gender) errors.push('Gender is required');
            if (!emergencyContactName) errors.push('Emergency Contact Name is required');
            if (!emergencyContactPhone) errors.push('Emergency Contact Phone is required');

            // Indian Phone Validation
            const phoneRegex = /^[6-9]\d{9}$/;
            if (phone && !phoneRegex.test(phone)) {
                errors.push('Invalid Indian phone number. Must be 10 digits starting with 6-9.');
            }

            // Validate member type specific fields
            if (memberType === 'Student' && !universityCode) {
                errors.push('University Code is required for Student members');
            }

            if (memberType === 'Relative') {
                if (!sponsorEmployeeCode) errors.push('Sponsor Employee Code is required for Relative members');
                if (!relationshipType) errors.push('Relationship Type is required for Relative members');
            }

            if (errors.length > 0) {
                return error(res, 'Validation Failed', 400, errors);
            }

            // Start Local Duplicate Check
            // Check if email or phone already exists in local database

            // Check if email or phone already exists in local database
            const existingUsers = await prisma.users.findMany({
                where: {
                    OR: [
                        { email: email },
                        { phone: phone }
                    ]
                },
                select: { id: true, email: true, phone: true, is_active: true }
            });

            if (existingUsers.length > 0) {
                const activeConflicts = existingUsers.filter(u => u.is_active);
                const inactiveConflicts = existingUsers.filter(u => !u.is_active);

                // If collision with ACTIVE user -> Error
                if (activeConflicts.length > 0) {
                    const conflictErrors = [];
                    activeConflicts.forEach(user => {
                        if (user.email === email) {
                            conflictErrors.push(`Email '${email}' is already registered to active member (ID: ${user.id})`);
                        }
                        if (user.phone === phone) {
                            conflictErrors.push(`Phone '${phone}' is already registered to active member (ID: ${user.id})`);
                        }
                    });

                    if (conflictErrors.length > 0) {
                        return error(res, 'Validation Failed: Duplicate Entry', 400, conflictErrors);
                    }
                }

                // If collision with INACTIVE user -> Archive their credentials
                if (inactiveConflicts.length > 0) {
                    await Promise.all(inactiveConflicts.map(async (u) => {
                        const timestamp = Date.now();
                        const updateData = { updated_at: new Date() };

                        if (u.email === email) {
                            updateData.email = `${u.email}_del_${timestamp}`;
                        }

                        // Set phone to null for inactive users to free it up
                        if (u.phone === phone) {
                            updateData.phone = null;
                        }

                        try {
                            await prisma.users.update({
                                where: { id: u.id },
                                data: updateData
                            });
                        } catch (e) {
                            console.error(`[MemberCreate] Failed to archive inactive user ${u.id}:`, e);
                            throw new Error(`Failed to clean up inactive user ${u.id}: ${e.message}`);
                        }
                    }));
                }
            }



            // Hash password
            const passwordHash = await bcrypt.hash(password, 10);

            // ---------------------------------------------------------
            // Main App Integration
            // ---------------------------------------------------------
            let authUserId = null; // This will store the UUID from Main App

            // Only attempt Main App sync for Students (and potentially others if logic expands)
            // User requested: "if they are not we have to register them for both"
            // The constraint: "app users table id which is uuid in out users table auth_user_id"

            // Note: 'Relative' members might not be in Main App? 
            // The prompt says: "in register member/employee, not relative we need to also check our main app backend"
            if (memberType !== 'Relative') {
                try {
                    const mainAppService = new MainAppService(req.headers.authorization);

                    if (memberType === 'Student') {
                        // 1a. Check for Student
                        console.log(`[MemberCreate] Syncing Student with Main App. Code: ${universityCode}`);
                        const student = await mainAppService.findStudent({ email, phone, code: universityCode });
                        if (student) {
                            console.log(`[MemberCreate] Student found in Main App: ${student.user_id}`);
                            authUserId = student.user_id;

                            // Map Student Fields
                            if (student.userDetails) {
                                firstName = student.userDetails.firstName || firstName;
                                lastName = student.userDetails.lastName || lastName;
                                email = student.email || email;
                                phone = student.phone || phone;
                                gender = student.userDetails.gender || gender;
                                if (student.userDetails.dob) dob = student.userDetails.dob;
                                programme = student.userDetails.programme || programme;
                                batch = student.userDetails.batch || batch;
                                admissionDate = student.userDetails.admissionDate || admissionDate;
                                if (student.userDetails.year) currentYear = student.userDetails.year;
                                if (student.userDetails.nationality) nationality = student.userDetails.nationality;
                            }
                            // Map Reporting Fields (Normalized in MainAppService)
                            department = student.department || student.userDetails?.department || department;
                            designation = student.designation || student.userDetails?.designation || designation;
                            programme = student.program || student.userDetails?.programme || programme;
                            currentYear = student.currentYear || student.userDetails?.year || currentYear;
                            // fatherName not in body? We need to add it to destructured var or just usage.
                            // Let's assume we add it to destructured vars first or just use a new var.
                            // Since we didn't destructure fatherName, let's just use a new var, but we need to pass it to create.
                            // Actually, I should update the destructuring first.

                        }
                    } else if (memberType === 'Employee') {
                        // 1b. Check for Employee
                        console.log(`[MemberCreate] Syncing Employee with Main App. Code: ${employeeCode}`);
                        const employee = await mainAppService.findEmployee({ email, phone, code: employeeCode });
                        if (employee) {
                            console.log(`[MemberCreate] Employee found in Main App: ${employee.user_id}`);
                            authUserId = employee.user_id;

                            // Map Employee Fields
                            if (employee.userDetails) {
                                firstName = employee.userDetails.firstName || firstName;
                                lastName = employee.userDetails.lastName || lastName;
                                email = employee.email || email;
                                phone = employee.phone || phone;
                                gender = employee.userDetails.gender || gender;
                                if (employee.userDetails.dob) dob = employee.userDetails.dob;
                                designation = employee.userDetails.designation || designation;
                                department = employee.userDetails.department || department;
                                dateOfJoining = employee.userDetails.dateOfJoining || dateOfJoining;
                                if (employee.userDetails.nationality) nationality = employee.userDetails.nationality;
                            }
                            // Map Reporting Fields
                            department = employee.department || employee.userDetails?.department || department;
                            designation = employee.designation || employee.userDetails?.designation || designation;
                            fatherName = employee.fatherName || employee.userDetails?.fatherName || fatherName;
                            // For employee, program/course might not apply, but if they have it?
                            programme = employee.program || employee.userDetails?.programme || programme;
                            enrollmentNo = employee.enrollmentNo || employee.userDetails?.employeeId || enrollmentNo;
                        }
                    } else {
                        // Other types logic if needed, or skip
                        console.log('[MemberCreate] Skipping Main App find for relative/other');
                    }

                    if (authUserId) {
                        // User found, authUserId set above
                    } else {
                        // 2. If not found, create in Main App
                        // Only for Students currently supported by provided Main App snippet?
                        // Main App `createStudent` requires: email, phone, userCode, dateOfBirth, firstName
                        if (memberType === 'Student') {
                            console.log('[MemberCreate] User not found in Main App, creating...');

                            const mainAppData = {
                                email,
                                phone: (phone && !phone.startsWith('91')) ? `91${phone}` : phone,
                                userCode: universityCode || `TEMP-${Date.now()}`, // Fallback if missing
                                studentId: universityCode, // Optional
                                firstName,
                                lastName,
                                dateOfBirth: dob, // Main App expects format? Usually ISO or flexible.
                                gender,
                                nationality: nationality || 'India', // Default to India if not provided, or required?
                                programme,
                                batch,
                                year: currentYear, // Map currentYear to year
                                admissionDate,
                                password: password // Pass raw password so they can login
                            };

                            const created = await mainAppService.createStudent(mainAppData);
                            // Expect: { ok: true, student: { id: "USER_UUID", ... } }
                            if (created && created.student && created.student.id) {
                                authUserId = created.student.id;
                                console.log(`[MemberCreate] Student Created in Main App. Auth ID: ${authUserId}`);
                            }
                        } else if (memberType === 'Employee') {
                            console.log('[MemberCreate] Employee not found in Main App, creating...');

                            const mainAppData = {
                                email,
                                phone: (phone && !phone.startsWith('91')) ? `91${phone}` : phone,
                                userCode: employeeCode || `EMP-${Date.now()}`,
                                firstName,
                                lastName,
                                dateOfBirth: dob,
                                gender,
                                nationality: nationality || 'India',
                                designation,
                                department,
                                dateOfJoining,
                                password: password
                            };

                            const created = await mainAppService.createEmployee(mainAppData);
                            // Expect: { ok: true, employee: { id: "USER_UUID", ... } }
                            if (created && created.employee && created.employee.id) {
                                authUserId = created.employee.id;
                                console.log(`[MemberCreate] Employee Created in Main App. Auth ID: ${authUserId}`);
                            }
                        } else {
                            console.warn('[MemberCreate] Member is Relative/Other, skipping Main App creation.');
                        }
                    }

                    // Link user to role in Main App
                    if (authUserId) {
                        console.log(`[MemberCreate] Linking role in Main App for user ${authUserId}`);
                        await mainAppService.linkUserRole(authUserId, 'fa9a8e85-3bd0-47b5-b1b4-4b5cb6af282b');
                    }

                } catch (mainAppErr) {
                    console.error('[MemberCreate] Main App Sync Failed:', mainAppErr.message);
                    // Decide: Block registration or allow without auth_user_id?
                    // User requirement: "we need to also check... and register them"
                    // If this fails, we probably should Fail the request to maintain consistency.
                    return error(res, `Main App Integration Failed: ${mainAppErr.message}`, 500);
                }
            }


            // Handle Multi-Branch Logic
            // homeBranchId is required for Home Branch (user_branches)
            // branchIds array is required for Access Branches (user_branch_access)
            let rawBranchIds = req.body.branchIds;
            if (typeof rawBranchIds === 'string') {
                try {
                    rawBranchIds = JSON.parse(rawBranchIds);
                } catch (e) {
                    rawBranchIds = [];
                }
            }
            if (!Array.isArray(rawBranchIds)) rawBranchIds = [];

            let homeBranchId = req.body.homeBranchId ? parseInt(req.body.homeBranchId) : null;

            // Backward compatibility: If no homeBranchId but have branches, use first one
            if (!homeBranchId && rawBranchIds.length > 0) {
                homeBranchId = parseInt(rawBranchIds[0]);
            }
            // Try getting from logged in user if not super admin (and nothing sent)
            if (!homeBranchId && !rawBranchIds.length && !req.user.roles.includes('super_admin')) {
                const userBranches = req.user.branch_ids || [];
                if (userBranches.length > 0) {
                    homeBranchId = userBranches[0];
                    rawBranchIds = userBranches;
                }
            }

            if (!homeBranchId) {
                throw new ValidationError('Home Branch is required');
            }

            // Ensure Home Branch is in Access List
            const finalAccessBranchIds = new Set(rawBranchIds.map(id => parseInt(id)));
            finalAccessBranchIds.add(homeBranchId);
            const branchIds = Array.from(finalAccessBranchIds); // Array of numbers

            // Permission Check: Ensure creator has access to allow assigning these branches
            if (!req.user.roles.includes('super_admin')) {
                const userBranches = await prisma.user_branch_access.findMany({
                    where: { user_id: req.user.id },
                    select: { branch_id: true }
                });

                const allowedSet = new Set(userBranches.map(r => r.branch_id));
                // Add all user's branches to allowed set (often from token)
                (req.user.branch_ids || []).forEach(bid => allowedSet.add(bid));

                const invalid = branchIds.some(bid => !allowedSet.has(bid));
                if (invalid) {
                    throw new ValidationError('You cannot assign members to branches you do not have access to');
                }
            }

            // Create member with transaction to handle branches
            const member = await prisma.$transaction(async (tx) => {
                const newUser = await tx.users.create({
                    data: {
                        auth_user_id: authUserId,
                        email,
                        password_hash: passwordHash,
                        first_name: firstName,
                        last_name: lastName,
                        phone,
                        // role: removed
                        // role_id: removed
                        member_type: memberType,
                        university_code: universityCode || employeeCode || null,
                        sponsor_employee_code: sponsorEmployeeCode || null,
                        relationship_type: relationshipType || null,
                        dob: dob ? new Date(dob) : null,
                        gender: gender || null,
                        address: address || null,
                        emergency_contact_name: emergencyContactName || null,
                        emergency_contact_phone: emergencyContactPhone || null,
                        height_cm: finalHeightCm ? parseFloat(finalHeightCm) : null,
                        weight_kg: weightKg ? parseFloat(weightKg) : null,
                        blood_group: bloodGroup || null,
                        medical_history: medicalHistory || null,
                        profile_photo_url: profilePhotoUrl,
                        is_active: true,
                        // Reporting Fields
                        department: department || null,
                        designation: designation || null,
                        program: programme || null,
                        current_year: currentYear ? String(currentYear) : null,
                        father_name: fatherName || null,
                        enrollment_no: enrollmentNo || null,
                        biometric_id: biometricId || null // Added biometric_id
                    }
                });

                // Assign default member role
                const roleRec = await tx.roles.findUnique({ where: { name: 'member' } });
                if (roleRec) {
                    await tx.user_roles.create({
                        data: { user_id: newUser.id, role_id: roleRec.id }
                    });
                }

                // Add to user_branch_access
                // Add to user_branch_access
                const branchAccessData = branchIds.map(bid => ({
                    user_id: newUser.id,
                    branch_id: bid
                }));

                if (branchAccessData.length > 0) {
                    await tx.user_branch_access.createMany({
                        data: branchAccessData,
                        skipDuplicates: true
                    });

                    // Set Home Branch
                    const finalHomeBranchId = homeBranchId || branchIds[0];
                    await tx.user_branches.create({
                        data: {
                            user_id: newUser.id,
                            branch_id: finalHomeBranchId,
                            assigned_by: req.user.id
                        }
                    });
                }

                // Auto-generate numeric ID for Bio-metric (if not provided)
                // REMOVED at user request (Manual Entry Only)
                /*
                if (!universityCode && !employeeCode) {
                    // Format: 4 + 5-digit padded user ID (e.g., id 10 -> 400010)
                    const paddedId = String(newUser.id).padStart(5, '0');
                    const bioMetricId = `4${paddedId}`;
 
                    await tx.users.update({
                        where: { id: newUser.id },
                        data: { university_code: bioMetricId }
                    });
                    newUser.university_code = bioMetricId; // Update local object
                }
                */

                return newUser;
            });

            // Hook: Trigger Biometric Sync (Add)
            // Note: Original code had logic but commented/simplified. We'll leave it as is or simplified.

            // Simplified Response
            return res.status(201).json({
                success: true,
                code: 201,
                message: 'Member registered successfully',
                data: { id: member.id }
            });

        } catch (err) {
            console.error('[MemberCreate] Error:', err);

            if (err instanceof ValidationError) {
                return error(res, err.message, err.statusCode);
            }
            // Handle unique constraint error (P2002)
            if (err.code === 'P2002') {
                const target = err.meta?.target;
                return error(res, `Database Conflict: ${Array.isArray(target) ? target.join(', ') : target} already exists.`, 400, {
                    code: 'DUPLICATE_ENTRY',
                    meta: err.meta
                });
            }

            return error(res, `Registration Failed: ${err.message}`, 500, {
                originalError: err.message,
                stack: process.env.NODE_ENV === 'development' ? err.stack : undefined
            });
        }
    }

    /**
     * Get all members
     * GET /api/members
     */
    static async getAll(req, res) {
        try {
            const { page = 1, limit = 10, search = '', memberType = '', branchId = '', gender = '', isActive = '' } = req.query;
            const skip = (page - 1) * limit;

            // Build where clause - Allow members AND super_admins (so the list isn't empty initially)
            const where = {
                user_roles: {
                    some: {
                        roles: {
                            name: { in: ['member', 'super_admin'] }
                        }
                    }
                }
            };

            // Multi-gym logic - use user_branch_access for filtering
            if (!req.user.roles.includes('super_admin')) {
                // Non-admin: filter by user's accessible branches
                where.user_branch_access = {
                    some: {
                        branch_id: { in: req.user.branch_ids || [] }
                    }
                };
            } else if (branchId) {
                // Admin with specific branch filter
                where.user_branch_access = {
                    some: {
                        branch_id: parseInt(branchId)
                    }
                };
            }

            // Search filter
            if (search) {
                const searchTerms = search.trim().split(/\s+/);
                where.AND = searchTerms.map(term => ({
                    OR: [
                        { first_name: { contains: term, mode: 'insensitive' } },
                        { last_name: { contains: term, mode: 'insensitive' } },
                        { email: { contains: term, mode: 'insensitive' } },
                        { phone: { contains: term, mode: 'insensitive' } }
                    ]
                }));
            }

            // Other filters
            if (memberType) where.member_type = memberType;
            if (gender) where.gender = gender;
            if (isActive !== '') where.is_active = (isActive === 'true');

            const [members, total] = await Promise.all([
                prisma.users.findMany({
                    where,
                    skip: parseInt(skip),
                    take: parseInt(limit),
                    orderBy: { created_at: 'desc' },
                    include: {
                        user_branches: {
                            include: {
                                gym_branches: { select: { name: true } }
                            }
                        },
                        shifts: true
                    }
                }),
                prisma.users.count({ where })
            ]);

            return paginated(res, members.map(m => ({
                id: m.id,
                email: m.email,
                firstName: m.first_name,
                lastName: m.last_name,
                phone: m.phone,
                memberType: m.member_type,
                universityCode: m.university_code,
                sponsorEmployeeCode: m.sponsor_employee_code,
                relationshipType: m.relationship_type,
                dob: m.dob,
                gender: m.gender,
                bloodGroup: m.blood_group,
                isActive: m.is_active,
                profilePhotoUrl: m.profile_photo_url?.replace('/api/uploads', '/uploads'),
                branchName: m.user_branches?.[0]?.gym_branches?.name,
                createdAt: m.created_at,
                shiftId: m.shift_id,
                shiftName: m.shifts?.name || null,
                // Reporting
                department: m.department,
                designation: m.designation,
                program: m.program,
                currentYear: m.current_year,
                fatherName: m.father_name,
                enrollmentNo: m.enrollment_no
            })), {
                page: parseInt(page),
                limit: parseInt(limit),
                total,
            });

        } catch (err) {
            console.error('Get members error:', err);
            return error(res, 'Failed to fetch members');
        }
    }

    /**
     * Get member by ID
     * GET /api/members/:id
     */
    static async getById(req, res) {
        try {
            const { id } = req.params;
            const memberId = parseInt(id);

            const member = await prisma.users.findFirst({
                where: {
                    id: memberId
                },
                include: {
                    user_branches: {
                        include: {
                            gym_branches: { select: { id: true, name: true } }
                        }
                    },
                    user_branch_access: {
                        include: {
                            gym_branches: { select: { id: true, name: true } }
                        }
                    },
                    shifts: true
                }
            });

            if (!member) {
                throw new NotFoundError('Member not found');
            }

            // Check permissions
            if (!req.user.roles.includes('super_admin')) {
                // Fetch member's branches
                const memberBranches = await prisma.user_branch_access.findMany({
                    where: { user_id: memberId },
                    select: { branch_id: true }
                });
                const memberBranchIds = memberBranches.map(r => r.branch_id);

                // Fetch requester's branches
                const reqBranches = await prisma.user_branch_access.findMany({
                    where: { user_id: req.user.id },
                    select: { branch_id: true }
                });
                const reqAllowed = new Set(reqBranches.map(r => r.branch_id));
                (req.user.branch_ids || []).forEach(bid => reqAllowed.add(bid));

                const hasAccess = memberBranchIds.some(bid => reqAllowed.has(bid));

                if (!hasAccess) {
                    throw new NotFoundError('Member not found or access denied');
                }
            }

            return success(res, {
                id: member.id,
                email: member.email,
                firstName: member.first_name,
                lastName: member.last_name,
                phone: member.phone,
                memberType: member.member_type,
                universityCode: member.university_code,
                biometricId: member.biometric_id, // Added this line
                sponsorEmployeeCode: member.sponsor_employee_code,
                relationshipType: member.relationship_type,
                homeBranchId: member.user_branches?.[0]?.branch_id || null,
                homeBranch: member.user_branches?.[0]?.gym_branches ? {
                    id: member.user_branches[0].gym_branches.id,
                    name: member.user_branches[0].gym_branches.name
                } : null,
                // Flatten access branches
                accessBranches: member.user_branch_access?.map(uba => ({
                    id: uba.gym_branches.id,
                    name: uba.gym_branches.name
                })) || [],
                // Backward compatibility / convenience
                branchName: member.user_branches?.[0]?.gym_branches?.name || 'N/A',
                branchIds: member.user_branch_access?.map(uba => uba.gym_branches.id) || [],

                dob: member.dob,
                gender: member.gender,
                address: member.address,
                emergencyContactName: member.emergency_contact_name,
                emergencyContactPhone: member.emergency_contact_phone,
                heightCm: member.height_cm,
                weightKg: member.weight_kg,
                bloodGroup: member.blood_group,
                medicalHistory: member.medical_history,
                profilePhotoUrl: member.profile_photo_url?.replace('/api/uploads', '/uploads'),
                isActive: member.is_active,
                createdAt: member.created_at,
                shiftId: member.shift_id,
                shiftName: member.shifts?.name || null,
                // Reporting
                department: member.department,
                designation: member.designation,
                program: member.program,
                currentYear: member.current_year,
                fatherName: member.father_name,
                enrollmentNo: member.enrollment_no
            });

        } catch (err) {
            if (err instanceof NotFoundError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Get member error:', err);
            return error(res, 'Failed to fetch member');
        }
    }

    /**
     * Update member
     * PUT /api/members/:id
     */
    static async update(req, res) {
        try {
            const { id } = req.params;
            const memberId = parseInt(id);
            const {
                firstName,
                lastName,
                phone,
                memberType,
                universityCode,
                sponsorEmployeeCode,
                relationshipType,
                dob,
                gender,
                address,
                emergencyContactName,
                emergencyContactPhone,
                heightCm,
                weightKg,
                bloodGroup,
                medicalHistory,
                isActive,
                branchIds,
                email,
                heightFt,
                heightIn,
                shiftId,
                // Reporting
                department, designation, program, currentYear, fatherName, enrollmentNo
            } = req.body;

            // Height Conversion Logic
            let finalHeightCm = heightCm;
            if (!finalHeightCm && (heightFt || heightIn)) {
                const ft = parseFloat(heightFt) || 0;
                const inches = parseFloat(heightIn) || 0;
                finalHeightCm = (ft * 30.48) + (inches * 2.54);
            }

            // Check existence
            const currentMember = await prisma.users.findFirst({
                where: { id: memberId },
                include: { user_branches: true }
            });

            if (!currentMember) {
                throw new NotFoundError('Member not found');
            }

            // Permission Check
            if (!req.user.roles.includes('super_admin')) {
                const memberBranches = await prisma.user_branch_access.findMany({
                    where: { user_id: memberId },
                    select: { branch_id: true }
                });
                const memberBranchIds = memberBranches.map(r => r.branch_id);

                const reqBranches = await prisma.user_branch_access.findMany({
                    where: { user_id: req.user.id },
                    select: { branch_id: true }
                });
                const reqAllowed = new Set(reqBranches.map(r => r.branch_id));
                (req.user.branch_ids || []).forEach(bid => reqAllowed.add(bid));

                const currentHomeBranchId = currentMember.user_branches?.[0]?.branch_id;
                const hasAccess = memberBranchIds.some(bid => reqAllowed.has(bid)) || (currentHomeBranchId && reqAllowed.has(currentHomeBranchId));
                if (!hasAccess) {
                    throw new NotFoundError('Member not found or access denied');
                }
            }

            // Prepare Update Data
            const updates = { updated_at: new Date() };
            if (firstName) updates.first_name = firstName;
            if (lastName) updates.last_name = lastName;
            if (phone) updates.phone = phone;
            if (memberType) updates.member_type = memberType;
            if (universityCode !== undefined) updates.university_code = universityCode;
            if (req.body.biometricId !== undefined) updates.biometric_id = req.body.biometricId;
            if (sponsorEmployeeCode !== undefined) updates.sponsor_employee_code = sponsorEmployeeCode;
            if (relationshipType !== undefined) updates.relationship_type = relationshipType;
            if (dob) updates.dob = new Date(dob);
            if (gender) updates.gender = gender;
            if (address !== undefined) updates.address = address;
            if (emergencyContactName !== undefined) updates.emergency_contact_name = emergencyContactName;
            if (emergencyContactPhone !== undefined) updates.emergency_contact_phone = emergencyContactPhone;
            if (emergencyContactName !== undefined) updates.emergency_contact_name = emergencyContactName;
            if (emergencyContactPhone !== undefined) updates.emergency_contact_phone = emergencyContactPhone;
            if (finalHeightCm !== undefined) updates.height_cm = finalHeightCm ? parseFloat(finalHeightCm) : null;
            else if (heightCm !== undefined) updates.height_cm = parseFloat(heightCm);
            if (weightKg !== undefined) updates.weight_kg = weightKg ? parseFloat(weightKg) : null;
            if (bloodGroup !== undefined) updates.blood_group = bloodGroup;
            if (medicalHistory !== undefined) updates.medical_history = medicalHistory;
            if (isActive !== undefined) updates.is_active = (isActive === 'true' || isActive === true);
            if (shiftId) updates.shift_id = parseInt(shiftId);
            if (shiftId === '') updates.shift_id = null;
            // Reporting Fields
            if (department !== undefined) updates.department = department || null;
            if (designation !== undefined) updates.designation = designation || null;
            if (program !== undefined) updates.program = program || null;
            if (currentYear !== undefined) updates.current_year = currentYear ? String(currentYear) : null;
            if (fatherName !== undefined) updates.father_name = fatherName || null;
            if (enrollmentNo !== undefined) updates.enrollment_no = enrollmentNo || null;


            // Transaction
            const member = await prisma.$transaction(async (tx) => {
                // If specific branch update requested
                const homeBranchIdStr = req.body.homeBranchId;
                const branchIdsRaw = req.body.branchIds; // can be undefined if not updating branches

                // Determine if we need to update branches
                // If homeBranchIdStr OR branchIdsRaw is present, we update logic.
                if (homeBranchIdStr !== undefined || branchIdsRaw !== undefined) {
                    let newHomeBranchId = homeBranchIdStr ? parseInt(homeBranchIdStr) : undefined;
                    let newAccessBranchIds = [];

                    // Parse access branches
                    if (branchIdsRaw) {
                        let raw = branchIdsRaw;
                        if (typeof raw === 'string') {
                            try { raw = JSON.parse(raw); } catch (e) { raw = []; }
                        }
                        if (Array.isArray(raw)) newAccessBranchIds = raw.map(x => parseInt(x));
                    }

                    // If branchIdsRaw === undefined, we keep existing access but ensure new home is added/validated.
                    // If branchIdsRaw IS sent, we replace access.

                    if (branchIdsRaw === undefined) {
                        // Keep existing access
                        const currentAccess = await tx.user_branch_access.findMany({ where: { user_id: memberId } });
                        newAccessBranchIds = currentAccess.map(r => r.branch_id);
                    }

                    if (homeBranchIdStr === undefined && newHomeBranchId === undefined) {
                        // Keep existing home
                        const currentHomeRel = await tx.user_branches.findFirst({ where: { user_id: memberId } });
                        newHomeBranchId = currentHomeRel?.branch_id;
                    }

                    // Validation
                    if (!newHomeBranchId) {
                        // Fallback to first access?
                        if (newAccessBranchIds.length > 0) newHomeBranchId = newAccessBranchIds[0];
                    }

                    if (!newHomeBranchId) throw new ValidationError('Home Branch is required');

                    // Ensure Home in Access
                    const finalAccessSet = new Set(newAccessBranchIds);
                    finalAccessSet.add(newHomeBranchId);
                    const finalBranchIds = Array.from(finalAccessSet);

                    // Permission Check for NEW branches
                    if (!req.user.roles.includes('super_admin')) {
                        const reqBranches = await tx.user_branch_access.findMany({ where: { user_id: req.user.id } });
                        const allowed = new Set(reqBranches.map(r => r.branch_id));
                        (req.user.branch_ids || []).forEach(bid => allowed.add(bid));

                        const invalid = finalBranchIds.some(bid => !allowed.has(bid));
                        if (invalid) {
                            throw new ValidationError('You cannot assign members to branches you do not have access to');
                        }
                    }

                    // Update DB
                    // Update Access
                    await tx.user_branch_access.deleteMany({ where: { user_id: memberId } });
                    await tx.user_branch_access.createMany({
                        data: finalBranchIds.map(bid => ({ user_id: memberId, branch_id: bid })),
                        skipDuplicates: true
                    });

                    // Update Home
                    await tx.user_branches.deleteMany({ where: { user_id: memberId } });
                    await tx.user_branches.create({
                        data: {
                            user_id: memberId,
                            branch_id: newHomeBranchId,
                            assigned_by: req.user.id
                        }
                    });
                }

                // Check Uniqueness
                if (email || phone) {
                    const check = await tx.users.findFirst({
                        where: {
                            AND: [
                                { id: { not: memberId } },
                                { OR: [{ email: email }, { phone: phone }] }
                            ]
                        }
                    });
                    if (check) {
                        if (check.email === email) throw new ValidationError('Email already registered');
                        if (check.phone === phone) throw new ValidationError('Phone number already registered');
                    }
                }

                return tx.users.update({
                    where: { id: memberId },
                    data: updates
                });
            });

            // Hooks for Biometrics
            if (isActive !== undefined) {
                try {
                    const SubscriptionEnforcementService = require('../services/SubscriptionEnforcementService');
                    const action = (isActive === 'true' || isActive === true) ? 'unblock' : 'block';

                    // Fetch relevant branches - using user_branch_access for consistency
                    const branchRes = await prisma.user_branch_access.findMany({
                        where: { user_id: memberId },
                        select: { branch_id: true }
                    });
                    const bIds = branchRes.map(r => r.branch_id);
                    // member.home_branch_id is invalid, fetch from user_branches if needed, 
                    // but user_branch_access should contain it anyway due to our logic.
                    // If we want to be safe:
                    const homeRes = await prisma.user_branches.findFirst({ where: { user_id: memberId } });
                    if (homeRes) bIds.push(homeRes.branch_id);

                    const distinctBIds = [...new Set(bIds)]; // dedupe

                    if (distinctBIds.length > 0) {
                        const devices = await prisma.biometric_devices.findMany({
                            where: {
                                is_active: true,
                                branch_devices: {
                                    some: { branch_id: { in: distinctBIds } }
                                }
                            },
                            include: {
                                branch_devices: {
                                    where: { branch_id: { in: distinctBIds } }
                                }
                            }
                        });

                        for (const dev of devices) {
                            const associatedBranchId = dev.branch_devices[0]?.branch_id;
                            SubscriptionEnforcementService.enqueue({
                                type: action,
                                userId: memberId,
                                userCode: member.university_code || member.id.toString(),
                                deviceId: dev.id,
                                branchId: associatedBranchId
                            });
                        }
                    }
                } catch (e) { console.error('Auto-biometric hook error:', e); }
            }

            return success(res, {
                id: member.id,
                email: member.email,
                firstName: member.first_name,
                lastName: member.last_name,
                phone: member.phone,
                memberType: member.member_type,
                isActive: member.is_active,
                updatedAt: member.updated_at,
            }, 'Member updated successfully');

        } catch (err) {
            if (err instanceof NotFoundError || err instanceof ValidationError) {
                return error(res, err.message, err.statusCode);
            }
            if (err.code === 'P2002') return error(res, 'Email or Phone already registered', 400);

            console.error('Update member error:', err);
            return error(res, 'Failed to update member');
        }
    }

    /**
     * Delete member (soft delete)
     * DELETE /api/members/:id
     */
    static async delete(req, res) {
        try {
            const { id } = req.params;
            const memberId = parseInt(id);

            // Check existence and permission
            const where = { id: memberId };
            if (!req.user.roles.includes('super_admin')) {
                where.user_branch_access = { some: { branch_id: { in: req.user.branch_ids || [] } } };
            }

            // Soft Delete
            const member = await prisma.users.update({
                where,
                data: { is_active: false, updated_at: new Date() }
            });

            // Hooks for Biometrics (Block)
            try {
                const SubscriptionEnforcementService = require('../services/SubscriptionEnforcementService');
                const branchRes = await prisma.user_branch_access.findMany({
                    where: { user_id: memberId },
                    select: { branch_id: true }
                });
                const bIds = branchRes.map(r => r.branch_id);
                if (member.home_branch_id) bIds.push(member.home_branch_id);
                const distinctBIds = [...new Set(bIds)];

                if (distinctBIds.length > 0) {
                    const devices = await prisma.biometric_devices.findMany({
                        where: {
                            is_active: true,
                            branch_devices: {
                                some: { branch_id: { in: distinctBIds } }
                            }
                        },
                        include: {
                            branch_devices: {
                                where: { branch_id: { in: distinctBIds } }
                            }
                        }
                    });

                    for (const dev of devices) {
                        const associatedBranchId = dev.branch_devices[0]?.branch_id;
                        SubscriptionEnforcementService.enqueue({
                            type: 'block',
                            userId: memberId,
                            userCode: member.university_code || member.id.toString(),
                            deviceId: dev.id,
                            branchId: associatedBranchId
                        });
                    }
                }
            } catch (e) { /* ignore */ }

            return success(res, { id: member.id }, 'Member deactivated successfully');

        } catch (err) {
            if (err.code === 'P2025') { // Record not found
                return error(res, 'Member not found or access denied', 404);
            }
            console.error('Delete member error:', err);
            return error(res, 'Failed to deactivate member');
        }
    }

    /**
     * Upload profile picture
     * POST /api/members/:id/upload-photo
     */
    static async uploadProfilePicture(req, res) {
        try {
            const { id } = req.params;
            const memberId = parseInt(id);

            // Check if file was uploaded
            if (!req.file) {
                throw new ValidationError('No file uploaded');
            }

            // Check permission
            if (!req.user.roles.includes('super_admin') && !req.user.roles.includes('branch_manager') && memberId !== req.user.id) {
                throw new ValidationError('You can only upload your own profile picture');
            }

            // Generate URL
            const photoUrl = `/uploads/profile-pictures/${req.file.filename}`;

            // Update database
            const user = await prisma.users.update({
                where: { id: memberId },
                data: {
                    profile_photo_url: photoUrl,
                    updated_at: new Date()
                }
            });

            return success(res, {
                id: user.id,
                profilePhotoUrl: user.profile_photo_url,
            }, 'Profile picture uploaded successfully');

        } catch (err) {
            if (err instanceof ValidationError) return error(res, err.message, err.statusCode);
            if (err.code === 'P2025') return error(res, 'User not found', 404);
            console.error('Upload profile picture error:', err);
            return error(res, 'Failed to upload profile picture');
        }
    }

    /**
     * Download Bulk Upload Template
     * GET /api/members/bulk-template
     */
    static async downloadBulkTemplate(req, res) {
        try {
            const ExcelJS = require('exceljs');
            const workbook = new ExcelJS.Workbook();
            const worksheet = workbook.addWorksheet('Members Template');

            worksheet.columns = [
                { header: 'FirstName', key: 'firstName', width: 15 },
                { header: 'LastName', key: 'lastName', width: 15 },
                { header: 'Email', key: 'email', width: 25 },
                { header: 'Phone', key: 'phone', width: 15 },
                { header: 'MemberType', key: 'memberType', width: 15 }, // Student, Employee, Relative
                { header: 'Gender', key: 'gender', width: 10 },
                { header: 'DOB', key: 'dob', width: 15 }, // YYYY-MM-DD
                { header: 'Code', key: 'code', width: 15 }, // University Code or Employee Code
                { header: 'HomeBranchID', key: 'homeBranchId', width: 15 },
                { header: 'Designation', key: 'designation', width: 15 }, // Staff/Employee Only
                { header: 'Department', key: 'department', width: 15 }, // Staff/Employee Only
                { header: 'BiometricID', key: 'biometricId', width: 15 },
                { header: 'SponsorCode', key: 'sponsorCode', width: 15 }, // Relative Only
                { header: 'Relation', key: 'relation', width: 15 } // Relative Only
            ];

            // Add example row
            worksheet.addRow({
                firstName: 'John',
                lastName: 'Doe',
                email: 'john@example.com',
                phone: '9876543210',
                memberType: 'Student',
                gender: 'Male',
                dob: '2000-01-01',
                code: 'STU12345',
                homeBranchId: '1',
                biometricId: '101'
            });

            res.setHeader('Content-Type', 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
            res.setHeader('Content-Disposition', 'attachment; filename=Members_Import_Template.xlsx');

            await workbook.xlsx.write(res);
            res.end();
        } catch (e) {
            console.error('[BulkTemplate] Error:', e);
            error(res, 'Failed to generate template', 500);
        }
    }

    /**
     * Bulk Upload Members
     * POST /api/members/bulk-upload
     */
    static async bulkUpload(req, res) {
        if (!req.file) return error(res, 'No file uploaded', 400);

        const ExcelJS = require('exceljs');
        const workbook = new ExcelJS.Workbook();

        const results = {
            total: 0,
            success: 0,
            failed: 0,
            errors: []
        };

        try {
            await workbook.xlsx.load(req.file.buffer);
            const worksheet = workbook.getWorksheet(1);

            if (!worksheet) return error(res, 'Invalid Excel file', 400);

            // Process rows
            const rows = [];
            worksheet.eachRow((row, rowNumber) => {
                if (rowNumber === 1) return; // Skip header

                // Map columns safely (assuming fixed order from template, but safer to use keys if possible)
                // Since user might download template, let's assume columns match.
                // Col 1: FirstName, 2: LastName, 3: Email ...
                const rowData = {
                    firstName: row.getCell(1).value,
                    lastName: row.getCell(2).value,
                    email: row.getCell(3).text, // Use text for email/links
                    phone: String(row.getCell(4).value || ''),
                    memberType: row.getCell(5).value,
                    gender: row.getCell(6).value,
                    dob: row.getCell(7).value,
                    code: String(row.getCell(8).value || ''),
                    homeBranchId: row.getCell(9).value,
                    designation: row.getCell(10).value,
                    department: row.getCell(11).value,
                    biometricId: String(row.getCell(12).value || ''),
                    sponsorCode: String(row.getCell(13).value || ''),
                    relationshipType: row.getCell(14).value
                };

                // Only add if row has minimal data
                if (rowData.email || rowData.phone) {
                    rows.push({ rowNumber, data: rowData });
                }
            });

            results.total = rows.length;

            // Process each row sequentially (to avoid race conditions on DB or Main App rate limits)
            for (const { rowNumber, data } of rows) {
                try {
                    // 1. Basic Validation
                    if (!data.email || !data.phone || !data.firstName || !data.memberType) {
                        throw new Error('Missing required fields (Email, Phone, Name, Type)');
                    }

                    // 2. Check Local Duplicates
                    const existing = await prisma.users.findFirst({
                        where: {
                            OR: [
                                { email: data.email },
                                { phone: data.phone }
                            ]
                        }
                    });

                    if (existing) {
                        throw new Error(`User already exists (ID: ${existing.id})`);
                    }

                    // 3. Prepare User Data
                    let authUserId = null;
                    let enrollmentNo = null;

                    // 4. Main App Sync (Try to find or create)
                    if (data.memberType !== 'Relative') {
                        const mainAppService = new MainAppService(req.headers.authorization);
                        let mainAppUser = null;

                        // Try finding
                        if (data.memberType === 'Student') {
                            mainAppUser = await mainAppService.findStudent({
                                email: data.email,
                                phone: data.phone,
                                code: data.code
                            });
                        } else if (data.memberType === 'Employee') {
                            mainAppUser = await mainAppService.findEmployee({
                                email: data.email,
                                phone: data.phone,
                                code: data.code
                            });
                        }

                        // If found, user ID
                        if (mainAppUser && mainAppUser.user) {
                            authUserId = mainAppUser.user.id;
                            enrollmentNo = mainAppUser.enrollmentNo || mainAppUser.studentId || mainAppUser.employeeId;
                            // Update local details from Main App if empty in excel? 
                            // For now, respect Excel but link ID.
                        } else {
                            // Valid attempt to create if not found?
                            // Or just Log that we couldn't sync
                            // Let's NOT auto-create in Main App from Bulk Upload unless heavily requested, 
                            // as headers might miss required Main App fields.
                            // We will flag it as unsynced (authUserId null).
                        }
                    }

                    // 5. Create Local User
                    const newUser = await prisma.users.create({
                        data: {
                            auth_user_id: authUserId, // Might be null
                            first_name: data.firstName,
                            last_name: data.lastName,
                            email: data.email,
                            phone: data.phone,
                            password_hash: await bcrypt.hash(data.dob ? String(data.dob) : '123456', 10), // Default pass
                            member_type: data.memberType,
                            gender: data.gender,
                            dob: data.dob ? new Date(data.dob) : new Date(),
                            home_branch_id: data.homeBranchId ? parseInt(data.homeBranchId) : null,
                            university_code: data.memberType === 'Student' ? data.code : null,
                            sponsor_employee_code: data.memberType === 'Relative' ? data.sponsorCode : null,
                            relationship_type: data.relationshipType,
                            biometric_id: data.biometricId || null,
                            department: data.department,
                            designation: data.designation,
                            enrollment_no: enrollmentNo,
                            // Grant access to home branch
                            user_branch_access: data.homeBranchId ? {
                                create: { branch_id: parseInt(data.homeBranchId) }
                            } : undefined
                        }
                    });

                    results.success++;

                } catch (err) {
                    results.failed++;
                    results.errors.push({
                        row: rowNumber,
                        email: data.email,
                        message: err.message
                    });
                }
            }

            res.json({ success: true, results });

        } catch (e) {
            console.error('[BulkUpload] Error:', e);
            error(res, 'Bulk upload failed', 500);
        }
    }

    /**
     * Sync User with Main App
     * POST /api/members/:id/sync
     */
    static async syncWithMainApp(req, res) {
        const { id } = req.params;
        try {
            const user = await prisma.users.findUnique({ where: { id: parseInt(id) } });
            if (!user) return error(res, 'User not found', 404);

            if (user.auth_user_id) {
                return success(res, 'User is already synced', { authUserId: user.auth_user_id });
            }

            if (user.member_type === 'Relative') {
                return error(res, 'Relative members cannot be synced with Main App', 400);
            }

            const mainAppService = new MainAppService(req.headers.authorization);
            let mainAppUser = null;
            let updatedData = {};

            // 1. Try Finding
            if (user.member_type === 'Student') {
                mainAppUser = await mainAppService.findStudent({
                    email: user.email,
                    phone: user.phone,
                    code: user.university_code
                });
            } else if (user.member_type === 'Employee') {
                mainAppUser = await mainAppService.findEmployee({
                    email: user.email,
                    phone: user.phone,
                    code: user.university_code
                });
            }

            // 2. If Not Found, Create
            if (!mainAppUser) {
                const createPayload = {
                    firstName: user.first_name,
                    lastName: user.last_name,
                    email: user.email,
                    phone: user.phone,
                    gender: user.gender,
                    dob: user.dob,
                    // Student specific
                    universityCode: user.university_code,
                    program: user.program,
                    currentYear: user.current_year,
                    // Employee specific
                    employeeCode: user.university_code, // Assuming map
                    designation: user.designation,
                    department: user.department,
                    password: 'ChangeMe@123' // Temp password for main app? Or generate random
                };

                try {
                    if (user.member_type === 'Student') {
                        const result = await mainAppService.createStudent(createPayload);
                        // Result: { student: { id... }, user: { id: UUID } }
                        if (result?.user?.id) {
                            updatedData.auth_user_id = result.user.id;
                            updatedData.enrollment_no = result.student.enrollmentNo || result.student.studentId;
                        }
                    } else if (user.member_type === 'Employee') {
                        const result = await mainAppService.createEmployee(createPayload);
                        if (result?.user?.id) {
                            updatedData.auth_user_id = result.user.id;
                            updatedData.enrollment_no = result.employee?.employeeId;
                        }
                    }
                } catch (createErr) {
                    console.error('[Sync] Create Failed:', createErr.message);
                    return error(res, `Sync Failed: ${createErr.message}`, 400);
                }
            } else if (mainAppUser.user) {
                // Link existing
                updatedData.auth_user_id = mainAppUser.user.id;
                updatedData.enrollment_no = mainAppUser.enrollmentNo || mainAppUser.studentId || mainAppUser.employeeId;
            }

            // 3. Update Local User
            if (updatedData.auth_user_id) {
                const finalUser = await prisma.users.update({
                    where: { id: user.id },
                    data: updatedData
                });
                return success(res, 'User synced successfully', finalUser);
            } else {
                return error(res, 'Failed to retrieve Auth ID from Main App', 500);
            }

        } catch (e) {
            console.error('[Sync] Error:', e);
            error(res, 'Sync failed', 500);
        }
    }
}

module.exports = MemberController;
