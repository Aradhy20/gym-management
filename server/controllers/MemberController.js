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
            if (!finalHeightCm) errors.push('Height is required');
            if (!weightKg) errors.push('Weight is required');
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

            // Check if email or phone already exists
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

                    // 1. Check if user exists in Main App
                    console.log(`[MemberCreate] Syncing with Main App. Code: ${universityCode}, Email: ${email}, Phone: ${phone}`);

                    let mainAppUser = await mainAppService.findStudent({ email, phone, code: universityCode });
                    console.log(`[MemberCreate] Find Result:`, mainAppUser ? `Found User ${mainAppUser.user_id}` : 'Not Found');

                    if (mainAppUser) {
                        console.log(`[MemberCreate] User found in Main App: ${mainAppUser.user_id}`);
                        authUserId = mainAppUser.user_id; // Main App returns { user_id: "uuid", ... }

                        // Enforce Read-Only values from Main App
                        if (mainAppUser.userDetails) {
                            firstName = mainAppUser.userDetails.firstName || firstName;
                            lastName = mainAppUser.userDetails.lastName || lastName;
                            email = mainAppUser.email || email; // Main App root has email/phone
                            phone = mainAppUser.phone || phone;
                            gender = mainAppUser.userDetails.gender || gender;
                            // DOB format from Main App might be ISO string? MemberController expects string?
                            // Prisma expects Date object or ISO string.
                            // MainAppService usually keeps it as string/Date from API.
                            if (mainAppUser.userDetails.dob) {
                                dob = mainAppUser.userDetails.dob;
                            }
                            // Also update extra fields if available?
                            if (memberType === 'Student') {
                                programme = mainAppUser.userDetails.programme || programme;
                                batch = mainAppUser.userDetails.batch || batch;
                                admissionDate = mainAppUser.userDetails.admissionDate || admissionDate;
                                // currentYear mapping?
                                if (mainAppUser.userDetails.year) currentYear = mainAppUser.userDetails.year;
                            } else if (memberType === 'Employee') {
                                designation = mainAppUser.userDetails.designation || designation;
                                department = mainAppUser.userDetails.department || department;
                                dateOfJoining = mainAppUser.userDetails.dateOfJoining || dateOfJoining;
                            }
                            if (mainAppUser.userDetails.nationality) nationality = mainAppUser.userDetails.nationality;
                        }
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

                } catch (mainAppErr) {
                    console.error('[MemberCreate] Main App Sync Failed:', mainAppErr.message);
                    // Decide: Block registration or allow without auth_user_id?
                    // User requirement: "we need to also check... and register them"
                    // If this fails, we probably should Fail the request to maintain consistency.
                    return error(res, `Main App Integration Failed: ${mainAppErr.message}`, 500);
                }
            }


            // Handle Multi-Branch Logic
            let branchIds = req.body.branchIds || [];
            if (!branchIds.length && req.body.homeBranchId) {
                branchIds = [req.body.homeBranchId];
            } else if (!branchIds.length) {
                // Try getting from logged in user if not super admin
                if (!req.user.roles.includes('super_admin')) {
                    branchIds = [req.user.home_branch_id];
                }
            }

            if (!branchIds.length) {
                throw new ValidationError('At least one branch must be selected');
            }

            // Permission Check: Ensure creator has access to allow assigning these branches
            if (!req.user.roles.includes('super_admin')) {
                const userBranches = await prisma.user_branch_access.findMany({
                    where: { user_id: req.user.id },
                    select: { branch_id: true }
                });

                const allowedSet = new Set(userBranches.map(r => r.branch_id));
                if (req.user.home_branch_id) allowedSet.add(req.user.home_branch_id);

                const invalid = branchIds.some(bid => !allowedSet.has(parseInt(bid)));
                if (invalid) {
                    throw new ValidationError('You cannot assign members to branches you do not have access to');
                }
            }

            // Use the first selected branch as the "Home Branch"
            const homeBranchId = parseInt(branchIds[0]);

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
                        home_branch_id: homeBranchId,
                        dob: dob ? new Date(dob) : null,
                        gender: gender || null,
                        address: address || null,
                        emergency_contact_name: emergencyContactName,
                        emergency_contact_phone: emergencyContactPhone,
                        height_cm: finalHeightCm ? parseFloat(finalHeightCm) : null,
                        weight_kg: weightKg ? parseFloat(weightKg) : null,
                        blood_group: bloodGroup || null,
                        medical_history: medicalHistory || null,
                        profile_photo_url: profilePhotoUrl,
                        is_active: true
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
                const branchAccessData = branchIds.map(bid => ({
                    user_id: newUser.id,
                    branch_id: parseInt(bid)
                }));

                if (branchAccessData.length > 0) {
                    await tx.user_branch_access.createMany({
                        data: branchAccessData,
                        skipDuplicates: true
                    });
                }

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

            // Build where clause
            const where = { user_roles: { some: { roles: { name: 'member' } } } };

            // Multi-gym logic
            if (!req.user.roles.includes('super_admin')) {
                where.home_branch_id = req.user.home_branch_id;
            } else if (branchId) {
                where.home_branch_id = parseInt(branchId);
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
                        gym_branches: { select: { name: true } }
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
                homeBranchId: m.home_branch_id,
                branchName: m.gym_branches?.name,
                dob: m.dob,
                gender: m.gender,
                bloodGroup: m.blood_group,
                isActive: m.is_active,
                profilePhotoUrl: m.profile_photo_url?.replace('/api/uploads', '/uploads'),
                createdAt: m.created_at,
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
                    id: memberId,
                    user_roles: { some: { roles: { name: 'member' } } }
                },
                include: {
                    gym_branches: { select: { name: true } }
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
                if (req.user.home_branch_id) reqAllowed.add(req.user.home_branch_id);

                const hasAccess = memberBranchIds.some(bid => reqAllowed.has(bid)) || reqAllowed.has(member.home_branch_id);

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
                sponsorEmployeeCode: member.sponsor_employee_code,
                relationshipType: member.relationship_type,
                homeBranchId: member.home_branch_id,
                branchName: member.gym_branches?.name,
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
                where: { id: memberId, user_roles: { some: { roles: { name: 'member' } } } }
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
                if (req.user.home_branch_id) reqAllowed.add(req.user.home_branch_id);

                const hasAccess = memberBranchIds.some(bid => reqAllowed.has(bid)) || reqAllowed.has(currentMember.home_branch_id);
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
            if (bloodGroup !== undefined) updates.blood_group = bloodGroup;
            if (medicalHistory !== undefined) updates.medical_history = medicalHistory;
            if (isActive !== undefined) updates.is_active = (isActive === 'true' || isActive === true);

            // Transaction
            const member = await prisma.$transaction(async (tx) => {
                // If branchIds provided, update access
                if (branchIds && Array.isArray(branchIds)) {
                    let finalBranchIds = [];

                    if (!req.user.roles.includes('super_admin')) {
                        // Get current branches
                        const currentBranches = await tx.user_branch_access.findMany({
                            where: { user_id: memberId },
                            select: { branch_id: true }
                        });
                        const currentIds = currentBranches.map(r => r.branch_id);

                        // Get requester allowed branches
                        const reqBranches = await tx.user_branch_access.findMany({
                            where: { user_id: req.user.id },
                            select: { branch_id: true }
                        });
                        const reqAllowed = new Set(reqBranches.map(r => r.branch_id));
                        if (req.user.home_branch_id) reqAllowed.add(req.user.home_branch_id);

                        const preserved = currentIds.filter(bid => !reqAllowed.has(bid));
                        const requestedIncluded = branchIds.filter(bid => reqAllowed.has(parseInt(bid))).map(b => parseInt(b));

                        finalBranchIds = [...new Set([...preserved, ...requestedIncluded])];
                    } else {
                        finalBranchIds = branchIds.map(b => parseInt(b));
                    }

                    if (finalBranchIds.length === 0) {
                        throw new ValidationError('Member must belong to at least one branch');
                    }

                    const newHomeBranchId = finalBranchIds[0];
                    updates.home_branch_id = newHomeBranchId;

                    // Update user_branch_access
                    await tx.user_branch_access.deleteMany({ where: { user_id: memberId } });

                    if (finalBranchIds.length > 0) {
                        await tx.user_branch_access.createMany({
                            data: finalBranchIds.map(bid => ({ user_id: memberId, branch_id: bid })),
                            skipDuplicates: true
                        });
                    }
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
                    if (member.home_branch_id) bIds.push(member.home_branch_id);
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
            const where = { id: memberId, user_roles: { some: { roles: { name: 'member' } } } };
            if (!req.user.roles.includes('super_admin')) {
                where.home_branch_id = req.user.home_branch_id;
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
}

module.exports = MemberController;
