const prisma = require('../config/prismaClient');
const { success, error, paginated } = require('../utils/response');
const { ValidationError, NotFoundError } = require('../utils/errors');
const bcrypt = require('bcryptjs');
const SubscriptionEnforcementService = require('../services/SubscriptionEnforcementService');
const MainAppService = require('../services/MainAppService');

class EmployeeController {
    /**
     * Get all employees (paginated, sorted, filtered)
     * GET /api/employees
     */
    static async getAll(req, res) {
        try {
            const {
                page = 1,
                limit = 10,
                search = '',
                sortBy = 'created_at',
                sortOrder = 'desc',
                isActive
            } = req.query;

            const skip = (page - 1) * limit;

            // Build Where Clause
            const where = {
                user_roles: {
                    some: {
                        roles: {
                            name: { in: ['branch_manager', 'trainer', 'super_admin', 'admin'] }
                        }
                    }
                }
            };

            // Scoped Access
            if (!req.user.roles.includes('super_admin') && !req.user.roles.includes('admin') && !req.user.roles.includes('Administrator')) {
                where.user_branch_access = { some: { branch_id: { in: req.user.branch_ids || [] } } };
            } else if (req.query.branchId) {
                // Allow super_admin to filter by branch
                where.home_branch_id = parseInt(req.query.branchId);
            }

            if (search) {
                const searchTerms = search.trim().split(/\s+/);
                where.AND = searchTerms.map(term => ({
                    OR: [
                        { first_name: { contains: term, mode: 'insensitive' } },
                        { last_name: { contains: term, mode: 'insensitive' } },
                        { email: { contains: term, mode: 'insensitive' } }
                    ]
                }));
            }

            if (isActive !== undefined && isActive !== '') {
                where.is_active = (isActive === 'true');
            }

            // Mapped Sort
            const orderBy = {};
            if (sortBy === 'role') {
                // orderBy.roles = { name: sortOrder }; // disable direct sort by M-N
                orderBy.created_at = sortOrder; // fallback
            } else {
                orderBy[sortBy] = sortOrder;
            }

            const [employees, total] = await Promise.all([
                prisma.users.findMany({
                    where,
                    skip: parseInt(skip),
                    take: parseInt(limit),
                    orderBy,
                    include: {
                        user_roles: { include: { roles: true } },
                        user_branch_access: { include: { gym_branches: true } },
                        user_branches: { include: { gym_branches: true } },
                        shifts: true
                    }
                }),
                prisma.users.count({ where })
            ]);

            const mappedEmployees = employees.map(u => ({
                id: u.id,
                first_name: u.first_name,
                last_name: u.last_name,
                email: u.email,
                phone: u.phone,
                roles: u.user_roles.map(ur => ur.roles.name),
                role: u.user_roles[0]?.roles?.name, // Legacy support
                // Derive Home Branch
                home_branch_id: u.user_branches?.[0]?.branch_id || u.user_branch_access?.[0]?.branch_id || null,
                branch_name: u.user_branches?.[0]?.gym_branches?.name || u.user_branch_access?.[0]?.gym_branches?.name || 'N/A',
                profile_photo_url: u.profile_photo_url?.replace('/api/uploads', '/uploads'),
                is_active: u.is_active,
                created_at: u.created_at,
                shift_id: u.shift_id,
                shift_name: u.shifts?.name || null,
                // Reporting
                department: u.department,
                designation: u.designation,
                program: u.program,
                currentYear: u.current_year,
                fatherName: u.father_name,
                enrollmentNo: u.enrollment_no
            }));

            return paginated(res, mappedEmployees, {
                page: parseInt(page),
                limit: parseInt(limit),
                total,
                totalPages: Math.ceil(total / limit)
            }, 'Employees retrieved successfully');

        } catch (err) {
            console.error('Get employees error:', err);
            return error(res, 'Failed to fetch employees: ' + err.message);
        }
    }

    /**
     * Create new employee
     * POST /api/employees
     */
    static async create(req, res) {
        try {
            console.log('[EmployeeController] Create Body:', req.body);
            console.log('[EmployeeController] Create File:', req.file);
            let {
                firstName,
                lastName,
                email,
                phone,
                password,
                role,
                homeBranchId,
                isActive = true,
                // Optional fields
                dob, gender, address, heightCm, weightKg, bloodGroup,
                emergencyContactName, emergencyContactPhone,
                // Reporting
                department, designation, program, currentYear, fatherName, enrollmentNo, employeeCode
            } = req.body;

            // Sanitize Phone: Remove '91' prefix if length is 12
            if (phone && phone.length === 12 && phone.startsWith('91')) {
                phone = phone.substring(2);
            }

            // Auto-generate password from DOB if missing
            let finalPassword = password;
            if (!finalPassword && dob) {
                const d = new Date(dob);
                if (!isNaN(d.getTime())) {
                    finalPassword = `${String(d.getDate()).padStart(2, '0')}${String(d.getMonth() + 1).padStart(2, '0')}${d.getFullYear()}`;
                }
            }

            // 1. Validation
            if (!firstName || !finalPassword || !role) {
                throw new ValidationError('First Name, Password and Role are required');
            }

            if (role === 'member') {
                throw new ValidationError('Cannot create a regular member here. Use Members module.');
            }

            const phoneRegex = /^[6-9]\d{9}$/;
            if (phone && !phoneRegex.test(phone)) {
                throw new ValidationError('Invalid Indian phone number. Must be 10 digits starting with 6-9.');
            }

            // Check Main App Database for duplicates first
            // Start Local Duplicate Check

            // Uniqueness Check in local database
            const whereOr = [];
            if (email) whereOr.push({ email });
            if (phone) whereOr.push({ phone });

            let existing = null;
            if (whereOr.length > 0) {
                existing = await prisma.users.findFirst({
                    where: {
                        OR: whereOr
                    }
                });
            }

            if (existing) {
                if (email && existing.email === email) throw new ValidationError('Email already registered');
                if (existing.phone === phone) throw new ValidationError('Phone number already registered');
            }

            // Resolve Role
            const roleRec = await prisma.roles.findUnique({ where: { name: role } });
            if (!roleRec) throw new ValidationError(`Invalid role: ${role}`);

            const passwordHash = await bcrypt.hash(finalPassword, 10);

            // ---------------------------------------------------------
            // Main App Integration (Employees)
            // ---------------------------------------------------------
            let authUserId = null;
            let userCodeToUse = employeeCode;
            if (!userCodeToUse) {
                // Generate GYM-EMP-XXXX
                const lastEmp = await prisma.users.findFirst({
                    where: {
                        university_code: {
                            startsWith: 'GYM-EMP-'
                        }
                    },
                    orderBy: {
                        university_code: 'desc'
                    }
                });

                let nextNum = 1;
                if (lastEmp && lastEmp.university_code) {
                    const parts = lastEmp.university_code.split('-');
                    if (parts.length === 3) {
                        const lastNum = parseInt(parts[2], 10);
                        if (!isNaN(lastNum)) {
                            nextNum = lastNum + 1;
                        }
                    }
                }
                userCodeToUse = `GYM-EMP-${String(nextNum).padStart(4, '0')}`;
            }

            try {
                const mainAppService = new MainAppService(req.headers.authorization);

                // 1. Check if user exists in Main App (Employees)
                // Note: MainAppService.findEmployee tries to search by phone/email if possible
                let mainAppUser = await mainAppService.findEmployee({ email, phone, code: userCodeToUse }); // Using phone as query

                // Fallback: Check if they exist as a Student? 
                // "check our main app backend if they are already registered or not"
                // If they are a student there, should we link them? 
                // Probably yes, auth_user_id is unique per human.
                if (!mainAppUser) {
                    const studentCheck = await mainAppService.findStudent({ email, phone });
                    if (studentCheck) {
                        mainAppUser = studentCheck;
                        console.log(`[EmployeeCreate] User exists as Student in Main App: ${mainAppUser.user_id}`);
                    }
                }

                if (mainAppUser) {
                    // Main App returns different structure maybe?
                    // SearchEmployees return: { user_id, employee_id, ... }
                    console.log(`[EmployeeCreate] Employee found in Main App: ${mainAppUser.user_id}`);
                    authUserId = mainAppUser.user_id || mainAppUser.user?.id; // Fallback to user.id if flattened match is awkward

                    // Map Reporting Fields
                    if (mainAppUser) {
                        department = mainAppUser.department || department;
                        designation = mainAppUser.designation || designation;
                        fatherName = mainAppUser.fatherName || fatherName;
                        program = mainAppUser.program || program;
                        currentYear = mainAppUser.currentYear || currentYear;
                        enrollmentNo = mainAppUser.enrollmentNo || mainAppUser.employeeCode || enrollmentNo;
                        // Also map basic fields if missing in body?
                        firstName = mainAppUser.firstName || firstName;
                        lastName = mainAppUser.lastName || lastName;
                    }
                }

                if (!mainAppUser) {
                    // 2. If not found, create in Main App
                    // Main App `createEmployee` requires: email, phone, userCode, dateOfBirth, firstName, designation...
                    // We don't have `userCode` in req.body usually?
                    // We'll generate one or use email prefix?
                    // "userCode" is usually the Employee ID.

                    console.log('[EmployeeCreate] User not found in Main App, creating...');

                    if (!email) {
                        const uniqueSuffix = Math.random().toString(36).substring(2, 7);
                        email = `dummy.${uniqueSuffix}@tmu.ac.in`;
                    }

                    const mainAppData = {
                        email,
                        phone,
                        userCode: userCodeToUse,
                        firstName,
                        lastName,
                        dateOfBirth: dob ? new Date(dob).toISOString() : new Date().toISOString(),
                        gender: gender || 'Other',
                        password: finalPassword,
                        // Employee specific - Dynamic
                        designation: req.body.designation || 'Trainer',
                        department: req.body.department || 'Gym',
                        nationality: req.body.nationality || 'India',
                        religion: req.body.religion || '',
                        address: req.body.address || '',
                        bloodGroup: req.body.bloodGroup || '',
                        joiningDate: req.body.dateOfJoining ? new Date(req.body.dateOfJoining).toISOString() : new Date().toISOString()
                    };

                    const created = await mainAppService.createEmployee(mainAppData);
                    // Expect: { ok: true, employee: { id: "USER_UUID", ... } }
                    if (created && created.employee && created.employee.id) {
                        authUserId = created.employee.id;
                        console.log(`[EmployeeCreate] Created in Main App. Auth ID: ${authUserId}`);
                    }
                }

                // Link user to role in Main App
                if (authUserId) {
                    console.log(`[EmployeeCreate] Linking role in Main App for user ${authUserId}`);
                    await mainAppService.linkUserRole(authUserId, 'fa9a8e85-3bd0-47b5-b1b4-4b5cb6af282b');
                }
            } catch (mainAppErr) {
                console.error('[EmployeeCreate] Main App Sync Failed:', mainAppErr.message);
                return error(res, `Main App Integration Failed: ${mainAppErr.message}`, 500);
            }

            // 2. Create User
            // Transaction to create user + branch access
            const newUser = await prisma.$transaction(async (tx) => {
                const user = await tx.users.create({
                    data: {
                        auth_user_id: authUserId,
                        first_name: firstName,
                        last_name: lastName,
                        email: email || null,
                        phone: phone || null,
                        password_hash: passwordHash,
                        university_code: userCodeToUse,
                        // role: role, // Removed
                        // role_id: roleRec.id, // Removed
                        // home_branch_id: parseInt(homeBranchId) || null, // REMOVED: Not in schema
                        is_active: isActive === 'true' || isActive === true,
                        member_type: 'Employee',
                        profile_photo_url: req.file ? `/uploads/profile-pictures/${req.file.filename}` : null,
                        // Optional fields
                        dob: dob ? new Date(dob) : null,
                        gender: gender || null,
                        address: address || null,
                        height_cm: heightCm ? parseFloat(heightCm) : null,
                        weight_kg: weightKg ? parseFloat(weightKg) : null,
                        blood_group: bloodGroup || null,
                        // Reporting
                        department: department || null,
                        designation: designation || null,
                        program: program || null,
                        current_year: currentYear || null,
                        father_name: fatherName || null,
                        enrollment_no: enrollmentNo || null,
                        emergency_contact_name: emergencyContactName || null,
                        emergency_contact_phone: emergencyContactPhone || null,
                        user_roles: {
                            create: { role_id: roleRec.id }
                        }
                    }
                });

                if (homeBranchId) {
                    await tx.user_branch_access.create({
                        data: {
                            user_id: user.id,
                            branch_id: parseInt(homeBranchId)
                        }
                    });
                }

                // Auto-generate numeric ID for Bio-metric
                // REMOVED at user request (Manual Entry Only)
                /*
                const paddedId = String(user.id).padStart(5, '0');
                const bioMetricId = `4${paddedId}`;

                await tx.users.update({
                    where: { id: user.id },
                    data: { university_code: bioMetricId }
                });
                user.university_code = bioMetricId;
                */

                return user;
            });

            // Hook: Trigger Biometric Sync
            await EmployeeController.#triggerBiometricSync(newUser.id, isActive);

            return success(res, {
                id: newUser.id,
                first_name: newUser.first_name,
                last_name: newUser.last_name,
                email: newUser.email,
                role: role
            }, 'Employee created successfully', 201);

        } catch (err) {
            console.error('Create employee error:', err);
            if (err instanceof ValidationError) return error(res, err.message, err.statusCode);
            if (err.code === 'P2002') return error(res, 'Email or Phone already exists');
            return error(res, 'Failed to create employee: ' + err.message);
        }
    }

    /**
     * Get employee by ID
     * GET /api/employees/:id
     */
    static async getById(req, res) {
        try {
            const { id } = req.params;

            const user = await prisma.users.findUnique({
                where: { id: parseInt(id) },
                include: {
                    user_roles: { include: { roles: true } },
                    user_branch_access: { include: { gym_branches: true } },
                    user_branches: { include: { gym_branches: true } },
                    shifts: true
                }
            });

            if (!user) throw new NotFoundError('Employee not found');

            const userRoles = user.user_roles.map(ur => ur.roles.name);
            if (userRoles.includes('member') || (userRoles.includes('super_admin') && !req.user.roles.includes('super_admin'))) {
                // Hide members and restrict super admin view
                throw new NotFoundError('Employee not found');
            }

            return success(res, {
                id: user.id,
                first_name: user.first_name,
                last_name: user.last_name,
                email: user.email,
                phone: user.phone,
                roles: userRoles,
                role: userRoles[0], // Legacy
                // role_id: user.role_id, // Removed
                // role_id: user.role_id, // Removed
                home_branch_id: user.user_branches?.[0]?.branch_id || user.user_branch_access?.[0]?.branch_id || null,
                branch_name: user.user_branches?.[0]?.gym_branches?.name || user.user_branch_access?.[0]?.gym_branches?.name || 'N/A',
                is_active: user.is_active,
                created_at: user.created_at,
                shift_id: user.shift_id,
                shift_name: user.shifts?.name || null,
                // Reporting
                department: user.department,
                designation: user.designation,
                program: user.program,
                currentYear: user.current_year,
                fatherName: user.father_name,
                enrollmentNo: user.enrollment_no,
                // Optional fields
                universityCode: user.university_code,
                biometricId: user.biometric_id,
                dob: user.dob,
                gender: user.gender,
                address: user.address,
                height_cm: user.height_cm,
                weight_kg: user.weight_kg,
                blood_group: user.blood_group,
                emergency_contact_name: user.emergency_contact_name,
                emergency_contact_phone: user.emergency_contact_phone
            }, 'Employee details retrieved successfully');

        } catch (err) {
            console.error('Get employee error:', err);
            if (err instanceof NotFoundError) return error(res, err.message, err.statusCode);
            return error(res, 'Failed to fetch employee details');
        }
    }

    /**
     * Update employee
     * PUT /api/employees/:id
     */
    static async update(req, res) {
        try {
            const { id } = req.params;
            const {
                firstName,
                lastName,
                email,
                phone,
                role,
                shiftId,
                homeBranchId,
                isActive,
                branchIds, // Array of branch IDs
                password,
                // Optional fields
                dob, gender, address, heightCm, weightKg, bloodGroup,
                emergencyContactName, emergencyContactPhone,
                // Reporting
                department, designation, program, currentYear, fatherName, enrollmentNo
            } = req.body;

            const userCheck = await prisma.users.findUnique({ where: { id: parseInt(id) } });
            if (!userCheck) throw new NotFoundError('Employee not found');

            const data = {};
            if (firstName) data.first_name = firstName;
            if (lastName) data.last_name = lastName;
            if (email) data.email = email;
            if (email) data.email = email;
            if (phone) {
                const phoneRegex = /^[6-9]\d{9}$/;
                if (!phoneRegex.test(phone)) {
                    throw new ValidationError('Invalid Indian phone number. Must be 10 digits starting with 6-9.');
                }
                data.phone = phone;
            }
            // if (homeBranchId) data.home_branch_id = parseInt(homeBranchId); // Removed
            if (isActive !== undefined) data.is_active = (isActive === 'true' || isActive === true);
            if (shiftId) data.shift_id = parseInt(shiftId);
            if (shiftId === '') data.shift_id = null; // Allow unsetting

            // Add universityCode support
            if (req.body.universityCode !== undefined) data.university_code = req.body.universityCode || null;
            // Add biometricId support
            if (req.body.biometricId !== undefined) data.biometric_id = req.body.biometricId || null;

            // Optional fields updates
            if (dob !== undefined) data.dob = dob ? new Date(dob) : null;
            if (gender !== undefined) data.gender = gender || null;
            if (address !== undefined) data.address = address || null;
            if (heightCm !== undefined) data.height_cm = heightCm ? parseFloat(heightCm) : null;
            if (weightKg !== undefined) data.weight_kg = weightKg ? parseFloat(weightKg) : null;
            if (bloodGroup !== undefined) data.blood_group = bloodGroup || null;
            if (emergencyContactName !== undefined) data.emergency_contact_name = emergencyContactName || null;
            if (emergencyContactName !== undefined) data.emergency_contact_name = emergencyContactName || null;
            if (emergencyContactPhone !== undefined) data.emergency_contact_phone = emergencyContactPhone || null;
            // Reporting
            if (department !== undefined) data.department = department || null;
            if (designation !== undefined) data.designation = designation || null;
            if (program !== undefined) data.program = program || null;
            if (currentYear !== undefined) data.current_year = currentYear || null;
            if (fatherName !== undefined) data.father_name = fatherName || null;
            if (enrollmentNo !== undefined) data.enrollment_no = enrollmentNo || null;

            // Handle branching logic for FormData (branchIds might be a string or array)
            let finalBranchIds = [];
            if (branchIds) {
                if (typeof branchIds === 'string') {
                    try {
                        // Try parsing as JSON (e.g. "[1,2]")
                        finalBranchIds = JSON.parse(branchIds).map(Number);
                    } catch (e) {
                        // If it fails, maybe it's a single value "1", wrap in array
                        finalBranchIds = [parseInt(branchIds)];
                    }
                } else if (Array.isArray(branchIds)) {
                    finalBranchIds = branchIds.map(Number);
                }
            }

            // Handle Profile Photo
            if (req.file) {
                data.profile_photo_url = `/uploads/profile-pictures/${req.file.filename}`;
            }

            if (role) {
                if (role === 'member') throw new ValidationError('Cannot degrade employee to member via this API');
                const roleRec = await prisma.roles.findUnique({ where: { name: role } });
                if (!roleRec) throw new ValidationError(`Invalid role: ${role}`);
                // data.role = role; // Removed
                // data.role_id = roleRec.id; // Removed
                // Store roleRec for transaction usage
                req.newRoleRec = roleRec;
            }

            if (password) {
                data.password_hash = await bcrypt.hash(password, 10);
            }

            // Update with transaction to handle branch access
            const updatedUser = await prisma.$transaction(async (tx) => {
                const u = await tx.users.update({
                    where: { id: parseInt(id) },
                    data
                });

                // Handle single role update if provided
                if (role && req.newRoleRec) {
                    await tx.user_roles.deleteMany({ where: { user_id: u.id } });
                    await tx.user_roles.create({
                        data: { user_id: u.id, role_id: req.newRoleRec.id }
                    });
                }

                if (finalBranchIds.length > 0 || (branchIds && branchIds.length === 0)) { // Update if array provided (empty or not)
                    await tx.user_branch_access.deleteMany({ where: { user_id: u.id } });
                    if (finalBranchIds.length > 0) {
                        await tx.user_branch_access.createMany({
                            data: finalBranchIds.map(bid => ({ user_id: u.id, branch_id: parseInt(bid) }))
                        });
                    }
                } else if (homeBranchId) {
                    const hBid = parseInt(homeBranchId);
                    // Ensure home branch exists in access
                    await tx.user_branch_access.upsert({
                        where: {
                            user_id_branch_id: {
                                user_id: u.id,
                                branch_id: hBid
                            }
                        },
                        create: { user_id: u.id, branch_id: hBid },
                        update: {}
                    });

                    // If user is a branch_manager, ensure user_branches is updated too?
                    // Let's check their role.
                    // We can re-fetch or use `req.newRoleRec` or existing role.
                    // For simplicity, if they are branch manager, update their managed branch.
                    const userRoles = await tx.user_roles.findMany({ where: { user_id: u.id }, include: { roles: true } });
                    const isManager = userRoles.some(ur => ur.roles.name === 'branch_manager');

                    if (isManager) {
                        // Clear previous managed branches? Maybe? Usually 1 manager -> 1 branch
                        // Strict rule: Manager manages this home branch.
                        await tx.user_branches.deleteMany({ where: { user_id: u.id } });
                        await tx.user_branches.create({
                            data: { user_id: u.id, branch_id: hBid }
                        });
                    }
                }
                return u;
            });

            // Biometric Sync Hook
            const shouldSync = (firstName || lastName || homeBranchId || role || (Array.isArray(branchIds) && branchIds.length > 0));
            if (shouldSync || isActive !== undefined) {
                await EmployeeController.#triggerBiometricSync(updatedUser.id, isActive !== undefined ? isActive : updatedUser.is_active, shouldSync);
            }

            return success(res, updatedUser, 'Employee updated successfully');

        } catch (err) {
            console.error('Update employee error:', err);
            if (err instanceof ValidationError || err instanceof NotFoundError) {
                return error(res, err.message, err.statusCode);
            }
            if (err.code === 'P2002') return error(res, 'Email or Phone already exists');
            return error(res, 'Failed to update employee');
        }
    }

    /**
     * Private helper for biometric sync
     */
    static async #triggerBiometricSync(userId, isActive, isUpdateForSync = true) {
        try {
            // Get all associated branches
            const access = await prisma.user_branch_access.findMany({
                where: { user_id: userId },
                select: { branch_id: true }
            });
            const user = await prisma.users.findUnique({
                where: { id: userId },
                select: { university_code: true }
            });

            const bIds = access.map(a => a.branch_id);
            const distinctBIds = [...new Set(bIds)];

            if (distinctBIds.length === 0) return;

            const devices = await prisma.biometric_devices.findMany({
                where: {
                    is_active: true,
                    branch_devices: {
                        some: { branch_id: { in: distinctBIds } }
                    }
                },
                include: {
                    branch_devices: { where: { branch_id: { in: distinctBIds } } }
                }
            });

            const userCode = user.university_code || userId.toString();

            for (const dev of devices) {
                const associatedBranchId = dev.branch_devices[0]?.branch_id;

                if (isUpdateForSync && isActive) {
                    SubscriptionEnforcementService.enqueue({
                        type: 'sync',
                        userId,
                        userCode,
                        deviceId: dev.id,
                        branchId: associatedBranchId
                    });
                }

                // If explicitly setting active status
                if (isActive !== undefined) {
                    const action = isActive ? 'unblock' : 'block';
                    SubscriptionEnforcementService.enqueue({
                        type: action,
                        userId,
                        userCode,
                        deviceId: dev.id,
                        branchId: associatedBranchId
                    });
                }
            }
        } catch (e) {
            console.error('Auto-biometric hook error:', e);
        }
    }

    /**
     * Upload profile picture
     * POST /api/employees/:id/upload-photo
     */
    static async uploadProfilePicture(req, res) {
        try {
            const { id } = req.params;
            const employeeId = parseInt(id);

            // Check if file was uploaded
            if (!req.file) {
                throw new ValidationError('No file uploaded');
            }

            // Check existence
            const user = await prisma.users.findUnique({ where: { id: employeeId } });
            if (!user) throw new NotFoundError('Employee not found');

            // Generate URL
            const photoUrl = `/uploads/profile-pictures/${req.file.filename}`;

            // Update database
            const updatedUser = await prisma.users.update({
                where: { id: employeeId },
                data: {
                    profile_photo_url: photoUrl,
                    updated_at: new Date()
                }
            });

            return success(res, {
                id: updatedUser.id,
                profilePhotoUrl: updatedUser.profile_photo_url,
            }, 'Profile picture uploaded successfully');

        } catch (err) {
            console.error('Upload profile picture error:', err);
            if (err instanceof ValidationError || err instanceof NotFoundError) {
                return error(res, err.message, err.statusCode);
            }
            return error(res, 'Failed to upload profile picture');
        }
    }
}

module.exports = EmployeeController;
