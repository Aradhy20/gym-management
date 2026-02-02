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
            if (!firstName) errors.push('First Name is required');
            if (!memberType) errors.push('Member Type is required');

            // Enhanced Validation
            if (!phone) errors.push('Phone number is required');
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
            const code = universityCode || employeeCode || null;
            const whereOr = [{ phone: phone }];
            if (email) {
                whereOr.push({ email: email });
            }
            if (code) {
                whereOr.push({ university_code: code });
            }

            const existingUsers = await prisma.users.findMany({
                where: {
                    OR: whereOr
                },
                select: { id: true, email: true, phone: true, university_code: true, is_active: true }
            });

            if (existingUsers.length > 0) {
                const activeConflicts = existingUsers.filter(u => u.is_active);
                const inactiveConflicts = existingUsers.filter(u => !u.is_active);

                // If collision with ACTIVE user -> Error
                if (activeConflicts.length > 0) {
                    const conflictErrors = [];
                    activeConflicts.forEach(user => {
                        if (email && user.email === email) {
                            conflictErrors.push(`Email '${email}' is already registered to active member (ID: ${user.id})`);
                        }
                        if (user.phone === phone) {
                            conflictErrors.push(`Phone '${phone}' is already registered to active member (ID: ${user.id})`);
                        }
                        if (code && user.university_code === code) {
                            conflictErrors.push(`University/Employee Code '${code}' is already registered to active member (ID: ${user.id})`);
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
            // Use provided password or default to phone number
            const finalPassword = password || phone;
            if (!finalPassword) {
                return error(res, 'Password or Phone is required to generate account credentials', 400);
            }
            const passwordHash = await bcrypt.hash(finalPassword, 10);

            // ---------------------------------------------------------
            // Main App Integration (MOVED after transaction)
            // ---------------------------------------------------------
            let authUserId = null;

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
                        email: email || null,
                        password_hash: passwordHash,
                        first_name: firstName,
                        last_name: lastName,
                        phone: phone || null,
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
                const roleRec = await tx.roles.findFirst({
                    where: { name: { equals: 'member', mode: 'insensitive' } }
                });

                if (roleRec) {
                    await tx.user_roles.create({
                        data: { user_id: newUser.id, role_id: roleRec.id }
                    });
                } else {
                    throw new Error("Critical Error: Default 'member' role not found in database. Please contact support.");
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

            // ---------------------------------------------------------
            // Main App Integration (Sync)
            // ---------------------------------------------------------
            if (memberType !== 'Relative') {
                try {
                    const mainAppService = new MainAppService(req.headers.authorization);
                    let syncedAuthUserId = null;

                    if (memberType === 'Student') {
                        // 1a. Check for Student
                        console.log(`[MemberCreate] Syncing Student with Main App. Code: ${universityCode}`);
                        const student = await mainAppService.findStudent({ email, phone, code: universityCode });
                        if (student) {
                            console.log(`[MemberCreate] Student found in Main App: ${student.user_id}`);
                            syncedAuthUserId = student.user_id;
                        }
                    } else if (memberType === 'Employee') {
                        // 1b. Check for Employee
                        console.log(`[MemberCreate] Syncing Employee with Main App. Code: ${employeeCode}`);
                        const employee = await mainAppService.findEmployee({ email, phone, code: employeeCode });
                        if (employee) {
                            console.log(`[MemberCreate] Employee found in Main App: ${employee.user_id}`);
                            syncedAuthUserId = employee.user_id;
                        }
                    }

                    // 2. If not found, create in Main App
                    if (!syncedAuthUserId) {
                        if (memberType === 'Student') {
                            console.log('[MemberCreate] User not found in Main App, creating...');
                            const mainAppData = {
                                email,
                                phone: (phone && !phone.startsWith('91')) ? `91${phone}` : phone,
                                userCode: universityCode || `TEMP-${Date.now()}`,
                                studentId: universityCode,
                                firstName,
                                lastName,
                                dateOfBirth: dob,
                                gender,
                                nationality: nationality || 'India',
                                programme,
                                batch,
                                year: currentYear,
                                admissionDate,
                                password: password
                            };
                            const created = await mainAppService.createStudent(mainAppData);
                            if (created && created.student && created.student.id) {
                                syncedAuthUserId = created.student.id;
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
                                nationality: 'India',
                                designation,
                                department,
                                dateOfJoining,
                                password: password
                            };
                            const created = await mainAppService.createEmployee(mainAppData);
                            if (created && created.employee && created.employee.id) {
                                syncedAuthUserId = created.employee.id;
                            }
                        }
                    }

                    // 3. Update Local User if Synced
                    if (syncedAuthUserId) {
                        console.log(`[MemberCreate] Updating local user ${member.id} with Auth ID: ${syncedAuthUserId}`);
                        await prisma.users.update({
                            where: { id: member.id },
                            data: { auth_user_id: syncedAuthUserId }
                        });
                        // Link role
                        await mainAppService.linkUserRole(syncedAuthUserId, 'fa9a8e85-3bd0-47b5-b1b4-4b5cb6af282b');
                    }

                } catch (mainAppErr) {
                    console.error('[MemberCreate] Main App Sync Failed (Non-blocking):', mainAppErr.message);
                    // Swallowed: Do not fail the request
                }
            }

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
            // Build where clause - Allow members AND super_admins (so the list isn't empty initially)
            const where = {
                AND: [
                    {
                        user_roles: {
                            some: {
                                roles: {
                                    name: { in: ['member'] }
                                }
                            }
                        }
                    },
                    {
                        user_roles: {
                            none: {
                                roles: {
                                    name: { in: ['super_admin', 'admin', 'branch_manager', 'trainer'] }
                                }
                            }
                        }
                    }
                ]
            };

            // Multi-gym logic - use user_branch_access for filtering
            if (!req.user.roles.includes('super_admin') && !req.user.roles.includes('admin') && !req.user.roles.includes('Administrator')) {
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
            // Search filter
            if (search) {
                const searchTerms = search.trim().split(/\s+/);
                // Fix: Ensure we don't overwrite the existing AND array (which contains role filters)
                if (!where.AND) where.AND = []; // Should exist, but safety first

                const searchConditions = searchTerms.map(term => ({
                    OR: [
                        { first_name: { contains: term, mode: 'insensitive' } },
                        { last_name: { contains: term, mode: 'insensitive' } },
                        { email: { contains: term, mode: 'insensitive' } },
                        { phone: { contains: term, mode: 'insensitive' } }
                    ]
                }));

                where.AND.push(...searchConditions);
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
                authUserId: m.auth_user_id,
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
                authUserId: member.auth_user_id,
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
                department, designation, program, currentYear, fatherName, enrollmentNo,
                // System/Auth
                authUserId, password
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
            if (universityCode !== undefined) updates.university_code = universityCode || null;
            if (req.body.biometricId !== undefined) updates.biometric_id = req.body.biometricId || null;
            if (sponsorEmployeeCode !== undefined) updates.sponsor_employee_code = sponsorEmployeeCode || null;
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

            // System/Auth Updates
            if (authUserId !== undefined) updates.auth_user_id = authUserId || null;
            if (email !== undefined) updates.email = email || null; // Uniqueness checked in transaction or before
            if (password) {
                updates.password_hash = await bcrypt.hash(password, 10);
            }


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
                const orConditions = [];
                // ONLY check if value is provided and not null/empty
                if (email) orConditions.push({ email: email });
                if (phone) orConditions.push({ phone: phone });
                if (universityCode) orConditions.push({ university_code: universityCode });
                // Note: sponsor_employee_code is NOT unique

                if (orConditions.length > 0) {
                    const check = await tx.users.findFirst({
                        where: {
                            AND: [
                                { id: { not: memberId } }, // Ignore self
                                { OR: orConditions }
                            ]
                        }
                    });
                    if (check) {
                        if (email && check.email === email) throw new ValidationError(`Email '${email}' is already registered`);
                        if (phone && check.phone === phone) throw new ValidationError(`Phone number '${phone}' is already registered`);
                        if (universityCode && check.university_code === universityCode) throw new ValidationError(`University Code '${universityCode}' is already registered`);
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
            if (err.code === 'P2002') {
                const target = err.meta?.target;
                if (target) {
                    return error(res, `${target} already registered`, 400);
                }
                return error(res, 'Duplicate entry found', 400);
            }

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
    static async uploadPhoto(req, res) {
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
    /**
     * Download Bulk Upload Template
     * GET /api/members/bulk-template
     */
    static async downloadBulkTemplate(req, res) {
        try {
            const ExcelJS = require('exceljs');
            const workbook = new ExcelJS.Workbook();
            const worksheet = workbook.addWorksheet('Members Template');

            // Columns matching User's Data Format exactly + optional system fields
            worksheet.columns = [
                { header: 'Enrollment No_', key: 'enrollmentNo', width: 15 },
                { header: 'Student No', key: 'code', width: 15 },
                { header: 'Course Code', key: 'program', width: 15 },
                { header: 'Batch', key: 'batch', width: 10 },
                { header: 'Academic Year', key: 'currentYear', width: 12 },
                { header: 'Date of Joining', key: 'doj', width: 15 },
                { header: 'Student Name', key: 'firstName', width: 20 },
                { header: 'Last Name', key: 'lastName', width: 20 },
                { header: 'Fathers Name', key: 'fatherName', width: 20 },
                { header: 'E-Mail Address', key: 'email', width: 25 },
                { header: 'Phone Number', key: 'phone', width: 15 },
                { header: 'Gender', key: 'gender', width: 10 },
                { header: 'Nationality', key: 'nationality', width: 15 },
                { header: 'Date of Birth', key: 'dob', width: 15 },
                { header: 'Blood Group', key: 'bloodGroup', width: 10 },
                { header: 'Designation', key: 'designation', width: 15 },
                { header: 'Department', key: 'department', width: 15 },
                { header: 'Emergency Contact No_', key: 'emergencyPhone', width: 20 },
                { header: 'Finger No_', key: 'biometricId', width: 15 },
                { header: 'Member Type', key: 'memberType', width: 15 }, // Optional
                { header: 'Branch ID', key: 'branchId', width: 10 },      // Optional
                { header: 'Shift Name', key: 'shiftName', width: 20 }
            ];

            // Add example row based on user pattern
            worksheet.addRow({
                enrollmentNo: 'TCA22590xx',
                code: 'ST/0467xx',
                program: 'BTECH-022',
                batch: '',
                currentYear: '25-26',
                doj: '30-Sep-2022',
                firstName: 'JOHN DOE',
                lastName: '',
                fatherName: 'ROBERT DOE',
                email: 'john.doe@example.com',
                phone: '9876543210',
                gender: 'Male',
                nationality: 'IND',
                dob: '11-Aug-2005',
                bloodGroup: 'O+',
                designation: 'Assistant Student',
                department: 'CSE',
                emergencyPhone: '9876543211',
                biometricId: '220467xx',
                memberType: 'Student',
                biometricId: '220467xx',
                memberType: 'Student',
                memberType: 'Student',
                branchId: 1,
                shiftName: 'Morning Shift'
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
        const { parse } = require('csv-parse/sync');

        const results = {
            total: 0,
            success: 0,
            failed: 0,
            skipped: 0,
            errors: []
        };

        const LOG_PREFIX = `[BulkUpload_${Date.now()}]`;

        try {
            let rows = [];

            // 1. Parse File (CSV or XLSX)
            const isCsv = req.file.mimetype === 'text/csv' ||
                req.file.originalname.toLowerCase().endsWith('.csv');

            if (isCsv) {
                // Parse CSV
                const fileContent = req.file.buffer.toString('utf-8');
                const parsedRecords = parse(fileContent, {
                    columns: true,
                    skip_empty_lines: true,
                    trim: true,
                    relax_column_count: true,
                    skip_records_with_empty_values: false
                });
                rows = parsedRecords.map((record, index) => ({
                    rowNumber: index + 2,
                    data: record
                }));
            } else {
                // Parse XLSX
                const workbook = new ExcelJS.Workbook();
                await workbook.xlsx.load(req.file.buffer);
                const worksheet = workbook.getWorksheet(1);

                if (!worksheet) return error(res, 'Invalid Excel file', 400);

                // Extract headers from first row
                const headers = [];
                worksheet.getRow(1).eachCell((cell, colNumber) => {
                    headers[colNumber] = cell.text ? cell.text.trim() : '';
                });

                worksheet.eachRow((row, rowNumber) => {
                    if (rowNumber === 1) return; // Skip header
                    const rowData = {};
                    row.eachCell((cell, colNumber) => {
                        const header = headers[colNumber];
                        if (header) {
                            rowData[header] = cell.type === ExcelJS.ValueType.Hyperlink ? (cell.text || cell.value.text) : (cell.text || cell.value);
                        }
                    });
                    // Only add if not empty
                    if (Object.keys(rowData).length > 0) {
                        rows.push({ rowNumber, data: rowData });
                    }
                });
            }

            results.total = rows.length;
            console.log(`${LOG_PREFIX} Parsed ${rows.length} rows.`);

            // 2. Fetch Helper Data
            const memberRole = await prisma.roles.findFirst({
                where: { name: { equals: 'member', mode: 'insensitive' } }
            });
            if (!memberRole) throw new Error("Critical: Default 'member' role not found in DB.");

            // 3. Process Rows
            for (const { rowNumber, data } of rows) {
                try {
                    // Robust helper to get value case-insensitively and ignoring special chars
                    const getValue = (keys) => {
                        if (!Array.isArray(keys)) keys = [keys];
                        const dataKeys = Object.keys(data);

                        for (const key of keys) {
                            // 1. Exact match
                            if (data[key] !== undefined && data[key] !== null && String(data[key]).trim() !== '') return String(data[key]).trim();

                            // 2. Loose match (case-insensitive, strip non-alphanumeric)
                            // e.g. 'Student Name' matches 'studentname', 'student_name', 'Student  Name'
                            const searchKeyNorm = key.replace(/[^a-zA-Z0-9]/g, '').toLowerCase();

                            const foundKey = dataKeys.find(k => {
                                const dataKeyNorm = k.replace(/[^a-zA-Z0-9]/g, '').toLowerCase();
                                return dataKeyNorm === searchKeyNorm;
                            });

                            if (foundKey && data[foundKey] !== undefined && data[foundKey] !== null) {
                                const val = String(data[foundKey]).trim();
                                if (val !== '') return val;
                            }
                        }
                        return '';
                    };

                    // --- MAPPING ---
                    // Branch ID
                    const branchIdRaw = getValue(['Branch ID', 'BranchId', 'branch_id']);
                    const branchId = branchIdRaw ? parseInt(branchIdRaw) : 1; // Default to 1

                    // Member Type
                    let memberType = getValue(['Member Type', 'Type', 'member_type']);
                    // Normalize Member Type
                    if (memberType.toLowerCase() === 'employee') memberType = 'Employee';
                    else if (memberType.toLowerCase() === 'relative') memberType = 'Relative';
                    else memberType = 'Student'; // Default

                    // IDs
                    const enrollmentNo = getValue(['Enrollment No_', 'Enrollment No', 'enrollment_no', 'EnrollmentNo']);
                    // Student No / University Code / Employee Code
                    // Re-use logic: "Student No" column maps to university_code
                    const universityCode = getValue(['Code', 'Student No', 'University Code', 'university_code', 'Employee Code', 'employee_code', 'StudentNo']);
                    const biometricId = getValue(['Finger No_', 'Finger No', 'Fingerprint ID', 'biometric_id', 'fingerno']);

                    // Personal Info
                    const studentName = getValue(['Student Name', 'Name', 'first_name', 'StudentName', 'FirstName']); // Full name or First Name
                    let firstName = studentName;
                    let lastName = getValue(['Last Name', 'last_name', 'LastName', 'Surname']);

                    // Split name if last name missing
                    if (!lastName && firstName.includes(' ')) {
                        const parts = firstName.split(' ').filter(Boolean);
                        if (parts.length > 0) {
                            firstName = parts[0];
                            if (parts.length > 1) {
                                lastName = parts.slice(1).join(' ');
                            }
                        }
                    }

                    const fatherName = getValue(['Fathers Name', 'Father Name', 'father_name', 'FathersName']);
                    const email = getValue(['E-Mail Address', 'Email', 'email', 'EmailAddress']);
                    const phone = getValue(['Phone Number', 'Phone', 'phone', 'PhoneNumber', 'Mobile']);
                    const genderRaw = getValue(['Gender', 'gender']);
                    const nationality = getValue(['Nationality', 'nationality']);
                    // Date Parsing - Try to match 'dd-MMM-yyyy' or 'dd-mm-yyyy' or Excel dates
                    let dobRaw = getValue(['Date of Birth', 'DOB', 'dob', 'DateOfBirth']);

                    const bloodGroup = getValue(['Blood Group', 'blood_group', 'BloodGroup']);
                    const emergencyPhone = getValue(['Emergency Contact No_', 'Emergency Contact No', 'emergency_contact_phone', 'EmergencyContactNo']);
                    const designation = getValue(['Designation', 'designation']);
                    const department = getValue(['Department', 'department']);

                    // Meta
                    const courseCode = getValue(['Course Code', 'Program', 'program', 'CourseCode']);
                    const batch = getValue(['Batch', 'batch']);
                    const academicYear = getValue(['Academic Year', 'current_year', 'AcademicYear']);
                    const doJ = getValue(['Date of Joining', 'doj']);

                    // Shift
                    const shiftNameVal = getValue(['Shift Name', 'ShiftName', 'shift', 'Shift']);

                    // --- VALIDATION ---
                    if (!universityCode && !email) {
                        throw new Error('Skipped: Missing both ID (Student No) and Email');
                    }
                    if (!firstName) {
                        throw new Error('Skipped: Missing Name');
                    }

                    // --- DUPLICATE CHECK ---
                    // Check local DB
                    const whereConditions = [];
                    if (universityCode) whereConditions.push({ university_code: universityCode });
                    if (email) whereConditions.push({ email: email });
                    if (enrollmentNo) {
                        whereConditions.push({ enrollment_no: enrollmentNo });
                        whereConditions.push({ university_code: enrollmentNo });
                    }

                    const existing = await prisma.users.findFirst({
                        where: { OR: whereConditions }
                    });

                    if (existing) {
                        results.skipped++;
                        results.errors.push({
                            row: rowNumber,
                            message: `Skipped: Duplicate found (ID: ${existing.university_code}, Enroll: ${existing.enrollment_no}, Email: ${existing.email})`,
                            data: { name: firstName, code: universityCode, email, enrollmentNo }
                        });
                        continue;
                    }

                    // --- FORMATTING ---
                    // Gender
                    let gender = 'Male'; // Fallback
                    if (genderRaw.toLowerCase().includes('female')) gender = 'Female';
                    else if (genderRaw.toLowerCase().includes('other')) gender = 'Other';
                    else if (genderRaw.toLowerCase().includes('male')) gender = 'Male';
                    else gender = null;

                    // Date Parsing
                    const parseDate = (dStr) => {
                        if (!dStr) return null;
                        try {
                            const d = new Date(dStr);
                            return isNaN(d.getTime()) ? null : d;
                        } catch { return null; }
                    };
                    const dobDate = parseDate(dobRaw);
                    const dojDate = parseDate(doJ);

                    // Password Generation (ddmmyyyy)
                    let passwordPlain = 'TMU@123';
                    if (dobDate) {
                        const d = String(dobDate.getDate()).padStart(2, '0');
                        const m = String(dobDate.getMonth() + 1).padStart(2, '0');
                        const y = dobDate.getFullYear();
                        passwordPlain = `${d}${m}${y}`;
                    }
                    const passwordHash = await bcrypt.hash(passwordPlain, 10);

                    // --- LOOKUP SHIFT & PACKAGE ---
                    let foundShiftId = null;
                    if (shiftNameVal) {
                        const shift = await prisma.shifts.findFirst({
                            where: {
                                name: { equals: shiftNameVal, mode: 'insensitive' },
                                branch_id: branchId // strict check for branch
                            }
                        });
                        if (shift) foundShiftId = shift.id;
                    }



                    // --- DB INSERTION ---
                    await prisma.$transaction(async (tx) => {
                        const newUser = await tx.users.create({
                            data: {
                                first_name: firstName,
                                last_name: lastName || null,
                                email: email || null,
                                phone: phone || null,
                                university_code: universityCode || null,
                                enrollment_no: enrollmentNo || null,
                                biometric_id: biometricId || null,
                                password_hash: passwordHash,
                                member_type: memberType,
                                gender: gender,
                                dob: dobDate,
                                father_name: fatherName || null,
                                blood_group: bloodGroup || null,
                                // nationality: nationality || 'India',
                                emergency_contact_phone: emergencyPhone || null,

                                // Meta
                                program: courseCode || null,
                                current_year: academicYear || null,
                                department: department || null,
                                designation: designation || null,
                                // batch? Not in schema, ignoring

                                is_active: true,
                                shift_id: foundShiftId || null,
                                created_at: new Date()
                            }
                        });

                        // Role
                        await tx.user_roles.create({
                            data: {
                                user_id: newUser.id,
                                role_id: memberRole.id
                            }
                        });

                        // Branch Access (Home Branch)
                        await tx.user_branches.createMany({
                            data: [{
                                user_id: newUser.id,
                                branch_id: branchId
                            }],
                            skipDuplicates: true
                        });

                        // Add Access
                        await tx.user_branch_access.createMany({
                            data: [{
                                user_id: newUser.id,
                                branch_id: branchId
                            }],
                            skipDuplicates: true
                        });


                    });

                    results.success++;

                } catch (rowError) {
                    console.error(`${LOG_PREFIX} Row ${rowNumber} failed:`, rowError.message);
                    results.failed++;
                    results.errors.push({
                        row: rowNumber,
                        message: rowError.message,
                        data: data
                    });
                }
            }

            return success(res, `Bulk upload processed. Success: ${results.success}, Skipped: ${results.skipped}, Failed: ${results.failed}`, results);

        } catch (e) {
            console.error(`${LOG_PREFIX} Fatal Error:`, e);
            return error(res, 'Bulk upload failed: ' + e.message, 500);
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
                    code: user.university_code
                });
            } else if (user.member_type === 'Employee') {
                mainAppUser = await mainAppService.findEmployee({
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
