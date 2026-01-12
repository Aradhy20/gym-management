const prisma = require('../config/prismaClient');
const { success, error, paginated } = require('../utils/response');
const { ValidationError, NotFoundError } = require('../utils/errors');
const bcrypt = require('bcryptjs');
const SubscriptionEnforcementService = require('../services/SubscriptionEnforcementService');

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
                            name: { in: ['branch_manager', 'trainer'] }
                        }
                    }
                }
            };

            // Scoped Access
            if (!req.user.roles.includes('super_admin')) {
                where.home_branch_id = req.user.home_branch_id;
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
                        gym_branches: true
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
                home_branch_id: u.home_branch_id,
                branch_name: u.gym_branches?.name,
                profile_photo_url: u.profile_photo_url?.replace('/api/uploads', '/uploads'),
                is_active: u.is_active,
                created_at: u.created_at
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
            const {
                firstName,
                lastName,
                email,
                phone,
                password,
                role,
                homeBranchId,
                isActive = true
            } = req.body;

            // 1. Validation
            if (!firstName || !email || !password || !role) {
                throw new ValidationError('First Name, Email, Password and Role are required');
            }

            if (role === 'member') {
                throw new ValidationError('Cannot create a regular member here. Use Members module.');
            }

            const phoneRegex = /^[6-9]\d{9}$/;
            if (phone && !phoneRegex.test(phone)) {
                throw new ValidationError('Invalid Indian phone number. Must be 10 digits starting with 6-9.');
            }

            // Uniqueness Check
            const existing = await prisma.users.findFirst({
                where: {
                    OR: [
                        { email: email },
                        // Phone is optional but if provided must be unique
                        ...(phone ? [{ phone: phone }] : [])
                    ]
                }
            });

            if (existing) {
                if (existing.email === email) throw new ValidationError('Email already registered');
                if (existing.phone === phone) throw new ValidationError('Phone number already registered');
            }

            // Resolve Role
            const roleRec = await prisma.roles.findUnique({ where: { name: role } });
            if (!roleRec) throw new ValidationError(`Invalid role: ${role}`);

            const passwordHash = await bcrypt.hash(password, 10);

            // 2. Create User
            // Transaction to create user + branch access
            const newUser = await prisma.$transaction(async (tx) => {
                const user = await tx.users.create({
                    data: {
                        first_name: firstName,
                        last_name: lastName,
                        email,
                        phone,
                        password_hash: passwordHash,
                        // role: role, // Removed
                        // role_id: roleRec.id, // Removed
                        home_branch_id: parseInt(homeBranchId) || null,
                        is_active: isActive,
                        member_type: 'Employee',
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
                    user_roles: { include: { role: true } },
                    gym_branches: true,
                    user_branch_access: true
                }
            });

            const userRoles = user.user_roles.map(ur => ur.role.name);
            if (!user || userRoles.includes('member') || (userRoles.includes('super_admin') && !req.user.roles.includes('super_admin'))) {
                // Should restrict seeing super admin? Or maybe just ensure found and valid role
                if (!user) throw new NotFoundError('Employee not found');
            }
            if (userRoles.includes('member')) {
                throw new NotFoundError('Employee not found'); // Hide members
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
                home_branch_id: user.home_branch_id,
                branch_name: user.gym_branches?.name,
                is_active: user.is_active,
                created_at: user.created_at,
                branch_ids: user.user_branch_access.map(a => a.branch_id)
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
                homeBranchId,
                isActive,
                branchIds, // Array of branch IDs
                password
            } = req.body;

            const userCheck = await prisma.users.findUnique({ where: { id: parseInt(id) } });
            if (!userCheck) throw new NotFoundError('Employee not found');

            const data = {};
            if (firstName) data.first_name = firstName;
            if (lastName) data.last_name = lastName;
            if (email) data.email = email;
            if (phone) data.phone = phone;
            if (homeBranchId) data.home_branch_id = parseInt(homeBranchId);
            if (isActive !== undefined) data.is_active = isActive;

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

                if (Array.isArray(branchIds)) {
                    await tx.user_branch_access.deleteMany({ where: { user_id: u.id } });
                    if (branchIds.length > 0) {
                        await tx.user_branch_access.createMany({
                            data: branchIds.map(bid => ({ user_id: u.id, branch_id: parseInt(bid) }))
                        });
                    }
                } else if (homeBranchId) {
                    // Ensure home branch exists in access
                    // Upsert? createMany skipDuplicates?
                    // Prisma createMany skipDuplicates works.
                    await tx.user_branch_access.upsert({
                        where: {
                            user_id_branch_id: {
                                user_id: u.id,
                                branch_id: parseInt(homeBranchId)
                            }
                        },
                        create: { user_id: u.id, branch_id: parseInt(homeBranchId) },
                        update: {}
                    });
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
                select: { home_branch_id: true, university_code: true }
            });

            const bIds = [...access.map(a => a.branch_id), user.home_branch_id].filter(Boolean);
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
}

module.exports = EmployeeController;
