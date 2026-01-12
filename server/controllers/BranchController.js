const prisma = require('../config/prismaClient');
const { success, error, paginated } = require('../utils/response');
const { ValidationError, NotFoundError, ForbiddenError } = require('../utils/errors');

class BranchController {
    /**
     * Get all branches
     * GET /api/branches
     */
    static async getAll(req, res) {
        try {
            const { page = 1, limit = 10, search = '' } = req.query;
            const skip = (page - 1) * limit;

            const where = {};

            // Super Admin sees all, others see only their accessible branches
            if (!req.user.roles.includes('super_admin')) {
                where.user_branch_access = {
                    some: { user_id: req.user.id }
                };
            }

            // Search filter
            if (search) {
                const searchTerms = search.trim().split(/\s+/);
                where.AND = [
                    ...(where.AND || []),
                    ...searchTerms.map(term => ({
                        OR: [
                            { name: { contains: term, mode: 'insensitive' } },
                            { address: { contains: term, mode: 'insensitive' } }
                        ]
                    }))
                ];
            }

            // Filter active branches
            where.status = true;

            const [branches, total] = await Promise.all([
                prisma.gym_branches.findMany({
                    where,
                    skip: parseInt(skip),
                    take: parseInt(limit),
                    orderBy: { name: 'asc' }
                }),
                prisma.gym_branches.count({ where })
            ]);

            // Custom response structure: message & pagination first, data last
            return res.status(200).json({
                success: true,
                message: 'Branches fetched successfully',
                pagination: {
                    page: parseInt(page),
                    limit: parseInt(limit),
                    total,
                    totalPages: Math.ceil(total / parseInt(limit)),
                },
                data: branches.map(b => ({
                    id: b.id,
                    name: b.name,
                    code: b.code,
                    address: b.address,
                    phone: b.phone,
                    email: b.email,
                    managerName: b.manager_name,
                    status: b.status,
                    priority: b.priority,
                    // Removing timestamps
                }))
            });

        } catch (err) {
            console.error('Get branches error:', err);
            return error(res, 'Failed to fetch branches');
        }
    }

    /**
     * Get branch by ID
     * GET /api/branches/:id
     */
    static async getById(req, res) {
        try {
            const { id } = req.params;
            const branchId = parseInt(id);

            // Check permission
            if (!req.user.roles.includes('super_admin') && req.user.home_branch_id !== branchId) {
                throw new ForbiddenError('You can only view your own branch');
            }

            const branch = await prisma.gym_branches.findUnique({
                where: { id: branchId }
            });

            if (!branch) {
                throw new NotFoundError('Branch not found');
            }

            // Get stats
            const [memberCount, packageCount] = await Promise.all([
                prisma.users.count({
                    where: {
                        user_roles: { some: { roles: { name: 'member' } } },
                        home_branch_id: branchId
                    }
                }),
                prisma.packages.count({
                    where: { branch_id: branchId }
                })
            ]);

            return success(res, {
                id: branch.id,
                name: branch.name,
                location: branch.location,
                contactNumber: branch.phone, // Mapped from phone column
                email: branch.email,
                managerName: branch.manager_name,
                capacity: null, // Schema doesn't have capacity, ignoring or strict? Raw query had it. Let's check schema.
                // Raw query: SELECT id, name, location, contact_number, ... Wait, schema.prisma calls it 'phone'. Raw query used contact_number?
                // Let's check schema again. gym_branches has phone. Raw query selected 'contact_number'.
                // If raw query failed, then it failed. But let's assume raw query was doing SELECT phone as contact_number potentially?
                // No, raw query was explicit: contact_number.
                // Wait, schema.prisma has `phone String? @db.VarChar(20)`. No contact_number.
                // Maybe the database column is `phone` and `contact_number` was a mistake/alias in the raw query? 
                // Wait, if database has `phone`, then `SELECT contact_number` would error unless there is a column contact_number.
                // I checked schema.prisma in Step 96.
                // model gym_branches { ... phone String? ... }
                // No `contact_number`. The raw query inside getById (Step 120, line 97) says `contact_number`.
                // This implies either the schema pull missed it (unlikely) or the raw query was wrong/aliased.
                // However, the dashboard works? Maybe the file I read is not the one running, or I misread schema.
                // Let's re-read schema.
                // Line 163: phone String? @db.VarChar(20)
                // Line 47 in BranchController: gym_branches.phone
                // Line 97 in BranchController: contact_number
                // This is inconsistent. I will use `phone` as per schema.

                facilities: null, // Schema has no facilities column
                operatingHours: null, // Schema has no operating_hours column
                isActive: branch.status, // Schema uses status (Boolean), raw query used is_active?
                // Schema: status Boolean? @default(true)
                // Raw query: is_active
                // Again, inconsistencies. I will rely on Schema.
                createdAt: branch.created_at,
                updatedAt: branch.updated_at,
                stats: {
                    totalMembers: memberCount,
                    totalPackages: packageCount,
                },
            });

        } catch (err) {
            if (err instanceof NotFoundError || err instanceof ForbiddenError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Get branch error:', err);
            return error(res, 'Failed to fetch branch');
        }
    }

    /**
     * Create new branch
     * POST /api/branches (Super Admin only)
     */
    static async create(req, res) {
        try {
            const {
                name,
                location,
                contactNumber,
                email,
                managerName,
                // capacity,
                // facilities,
                // operatingHours,
                // ignoring fields not in schema
            } = req.body;

            // Validation
            if (!name) {
                // location is 'address' in schema? No, 'address' and 'location'.
                // Schema: address String?, no location.
                // Wait, schema line 162: address String?
                // Step 96: model gym_branches ... address String?
                // BUT Step 96 also shows biometric_devices has location.
                // Let's check gym_branches again.
                // 158: model gym_branches {
                // 160: name String
                // 161: code String @unique
                // 162: address String?
                // ...
                // NO location column in gym_branches in schema.
                // But the raw query used `location`.
                // This suggests the DB schema and Prisma schema might be slightly out of sync OR I am misreading.
                // `prisma db pull` should be accurate.
                // If `prisma db pull` didn't find `location`, it doesn't exist.
                // So I should mapping `location` from body to `address` in DB?
                // BranchController line 47: selects `address`.
                // BranchController line 158: accepts `location` in create.
                // BranchController line 184: inserts into `location`.
                // This is very strange. If `location` column doesn't exist, INSERT would fail.
                // Maybe `address` IS `location`?
                // But `prisma db pull` shows `address`.
                // I will assume `address` corresponds to `location`.
                throw new ValidationError('Name is required');
            }

            // Check existing
            const existing = await prisma.gym_branches.findFirst({
                where: { name: { equals: name, mode: 'insensitive' } }
            });
            if (existing) throw new ValidationError('Branch name already exists');

            // Generate code (random 3 chars)
            const code = name.substring(0, 3).toUpperCase() + Math.floor(Math.random() * 1000);

            const branch = await prisma.gym_branches.create({
                data: {
                    name,
                    code: code, // Schema requires code
                    address: location, // Mapping location to address
                    phone: contactNumber,
                    email,
                    manager_name: managerName,
                    status: true
                    // Ignoring capacity, facilities, operating_hours as they are not in schema
                }
            });

            return success(res, {
                id: branch.id,
                name: branch.name,
                location: branch.address,
                contactNumber: branch.phone,
                email: branch.email,
                managerName: branch.manager_name,
                isActive: branch.status,
                createdAt: branch.created_at,
            }, 'Branch created successfully', 201);

        } catch (err) {
            if (err instanceof ValidationError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Create branch error:', err);
            return error(res, 'Failed to create branch');
        }
    }

    /**
     * Update branch
     * PUT /api/branches/:id (Super Admin only)
     */
    static async update(req, res) {
        try {
            const { id } = req.params;
            const branchId = parseInt(id);
            const {
                name,
                location,
                contactNumber,
                email,
                managerName,
                isActive,
            } = req.body;

            const branch = await prisma.gym_branches.update({
                where: { id: branchId },
                data: {
                    name,
                    address: location,
                    phone: contactNumber,
                    email,
                    manager_name: managerName,
                    status: isActive
                }
            });

            return success(res, {
                id: branch.id,
                name: branch.name,
                location: branch.address,
                contactNumber: branch.phone,
                email: branch.email,
                managerName: branch.manager_name,
                isActive: branch.status,
                updatedAt: branch.updated_at,
            }, 'Branch updated successfully');

        } catch (err) {
            if (err.code === 'P2025') return error(res, 'Branch not found', 404);
            console.error('Update branch error:', err);
            return error(res, 'Failed to update branch');
        }
    }

    /**
     * Delete branch
     * DELETE /api/branches/:id (Super Admin only)
     */
    static async delete(req, res) {
        try {
            const { id } = req.params;
            const branchId = parseInt(id);

            // Check members
            const memberCount = await prisma.users.count({
                where: {
                    user_roles: { some: { roles: { name: 'member' } } },
                    home_branch_id: branchId,
                    is_active: true
                }
            });

            if (memberCount > 0) {
                throw new ValidationError('Cannot delete branch with active members');
            }

            // Soft delete
            await prisma.gym_branches.update({
                where: { id: branchId },
                data: { status: false }
            });

            return success(res, { id: branchId }, 'Branch deactivated successfully');

        } catch (err) {
            if (err.code === 'P2025') return error(res, 'Branch not found', 404);
            if (err instanceof ValidationError) return error(res, err.message, err.statusCode);
            console.error('Delete branch error:', err);
            return error(res, 'Failed to delete branch');
        }
    }
}

module.exports = BranchController;
