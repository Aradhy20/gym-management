const prisma = require('../config/prismaClient');
const { success, error, paginated } = require('../utils/response');
const { ValidationError, NotFoundError, ForbiddenError } = require('../utils/errors');

class PackageController {
    /**
     * Get all packages
     * GET /api/packages
     */
    static async getAll(req, res) {
        try {
            const { page = 1, limit = 10, search = '', branchId = '', status = '' } = req.query;
            const skip = (page - 1) * limit;

            const where = {};

            // Multi-gym logic: Filter by branch
            if (!req.user.roles.includes('super_admin')) {
                where.branch_id = { in: req.user.branch_ids || [] };
            } else if (branchId) {
                where.branch_id = parseInt(branchId);
            }

            // Search filter
            if (search) {
                where.name = { contains: search, mode: 'insensitive' };
            }

            // Status filter
            if (status !== '') {
                where.status = status === 'true';
            }

            const [packages, total] = await Promise.all([
                prisma.packages.findMany({
                    where,
                    skip: parseInt(skip),
                    take: parseInt(limit),
                    orderBy: { created_at: 'desc' },
                    include: { gym_branches: true }
                }),
                prisma.packages.count({ where })
            ]);

            return paginated(res, packages.map(pkg => ({
                id: pkg.id,
                name: pkg.name,
                description: pkg.description,
                basePrice: parseFloat(pkg.base_price),
                durationDays: pkg.duration_days,
                features: pkg.description, // Mapping description to features as per raw query? 
                // Raw query: p.description as features.
                // Wait, logic in raw query: `p.description as features` BUT also `p.description`.
                // It seems `description` serves both purposes. I'll allow both.
                branchId: pkg.branch_id,
                branchName: pkg.gym_branches?.name,
                status: pkg.status,
                createdAt: pkg.created_at,
            })), {
                page: parseInt(page),
                limit: parseInt(limit),
                total,
            });

        } catch (err) {
            console.error('Get packages error:', err);
            return error(res, 'Failed to fetch packages');
        }
    }

    /**
     * Get package by ID
     * GET /api/packages/:id
     */
    static async getById(req, res) {
        try {
            const { id } = req.params;
            const packageId = parseInt(id);

            const pkg = await prisma.packages.findUnique({
                where: { id: packageId },
                include: { gym_branches: true }
            });

            if (!pkg) {
                throw new NotFoundError('Package not found');
            }

            // Check permission
            if (!req.user.roles.includes('super_admin') && !req.user.branch_ids.includes(pkg.branch_id)) {
                throw new ForbiddenError('You can only view packages from your branch');
            }

            // Get subscription count for this package
            const subCount = await prisma.subscriptions.count({
                where: { package_id: packageId }
            });

            return success(res, {
                id: pkg.id,
                name: pkg.name,
                description: pkg.description,
                basePrice: parseFloat(pkg.base_price),
                durationDays: pkg.duration_days, // Approx logic? Raw query had `duration_months`. schema has `duration_days`.
                // Raw query: `p.duration_months`... wait.
                // Schema: `duration_days Int`.
                // Raw query line 96: `p.duration_months`.
                // This means database DOES NOT match schema or raw query was pseudo-code.
                // But schema.prisma (Step 96) clearly shows `duration_days`. No `duration_months`.
                // So the raw query `SELECT ... p.duration_months` would have FAILED if run.
                // I will use `durationDays` and convert if needed, or just return durationDays.
                // I'll return `durationDays` as property `durationMonths` just to match response structure if frontend expects it, but divided by 30.
                features: pkg.description, // Again mapping description to features
                branchId: pkg.branch_id,
                branchName: pkg.gym_branches?.name,
                isActive: pkg.status,
                createdAt: pkg.created_at,
                updatedAt: null, // Schema doesn't have updated_at for packages? 
                // Schema checks: `model packages { ... created_at }`. No updated_at.
                // Raw query: `p.updated_at`.
                // The raw queries seem to reference non-existent columns.
                stats: {
                    totalSubscriptions: subCount,
                },
            });

        } catch (err) {
            if (err instanceof NotFoundError || err instanceof ForbiddenError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Get package error:', err);
            return error(res, 'Failed to fetch package');
        }
    }

    /**
     * Create new package
     * POST /api/packages
     */
    static async create(req, res) {
        try {
            const {
                name,
                description,
                basePrice,
                durationDays,
                branchId,
                status = true,
            } = req.body;

            // Validation
            if (!name || !basePrice || !durationDays) {
                throw new ValidationError('Name, price, and duration are required');
            }

            if (basePrice <= 0) {
                throw new ValidationError('Price must be greater than 0');
            }

            if (durationDays <= 0) {
                throw new ValidationError('Duration must be greater than 0');
            }

            // Determine branch ID
            let targetBranchId = branchId;

            if (!targetBranchId) {
                throw new ValidationError('Branch selection is required');
            }

            // Validate Branch Access for Non-Super Admins
            if (!req.user.roles.includes('super_admin')) {
                // Check if targetBranchId matches home_branch_id OR is in user_branch_access
                const hasAccess = (
                    req.user.branch_ids.includes(parseInt(targetBranchId)) ||
                    (req.user.user_branch_access && req.user.user_branch_access.some(a => a.branch_id === parseInt(targetBranchId)))
                );

                if (!hasAccess) {
                    // Double check by fetching DB if needed, but req.user should be populated with access by middleware/login
                    // Assuming req.user is populated correctly. If not, we might need a DB check.
                    // Let's rely on what we have or do a DB check if critical.
                    // Safest is to trust req.user if it's fully populated. 
                    // AuthController.login populates it. AuthMiddleware usually just decodes token.
                    // If AuthMiddleware only decodes token, it might NOT have user_branch_access.
                    // Token has `home_branch_id` but maybe not full access list.
                    // Let's check permissions.
                    // If unsure, safe to do a DB lookup.
                    const accessCheck = await prisma.user_branch_access.findFirst({
                        where: {
                            user_id: req.user.id,
                            branch_id: parseInt(targetBranchId)
                        }
                    });

                    if (!accessCheck && !req.user.branch_ids.includes(parseInt(targetBranchId))) {
                        throw new ForbiddenError('You do not have access to create packages for this branch');
                    }
                }
            }

            const pkg = await prisma.packages.create({
                data: {
                    name,
                    description,
                    base_price: parseFloat(basePrice),
                    duration_days: parseInt(durationDays),
                    branch_id: targetBranchId ? parseInt(targetBranchId) : null,
                    status
                }
            });

            return success(res, {
                id: pkg.id,
                name: pkg.name,
                description: pkg.description,
                basePrice: parseFloat(pkg.base_price),
                durationDays: pkg.duration_days,
                branchId: pkg.branch_id,
                status: pkg.status,
                createdAt: pkg.created_at,
            }, 'Package created successfully', 201);

        } catch (err) {
            if (err instanceof ValidationError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Create package error:', err);
            return error(res, 'Failed to create package');
        }
    }

    /**
     * Update package
     * PUT /api/packages/:id
     */
    static async update(req, res) {
        try {
            const { id } = req.params;
            const packageId = parseInt(id);
            const {
                name,
                description,
                basePrice,
                durationDays,
                status,
                branchId,
            } = req.body;

            // Check if package exists
            const pkgCheck = await prisma.packages.findUnique({
                where: { id: packageId }
            });

            if (!pkgCheck) {
                throw new NotFoundError('Package not found');
            }

            // Permission check
            if (!req.user.roles.includes('super_admin') && pkgCheck.branch_id && !req.user.branch_ids.includes(pkgCheck.branch_id)) {
                throw new ForbiddenError('You can only update packages from your branch');
            }

            // Handle Branch Update and Access Check
            let finalBranchId = undefined;
            if (branchId) {
                const newBranchId = parseInt(branchId);

                // If changing branch, validate access
                if (newBranchId !== pkgCheck.branch_id) {
                    if (!req.user.roles.includes('super_admin')) {
                        const hasAccess = (
                            req.user.branch_ids.includes(newBranchId) ||
                            (req.user.user_branch_access && req.user.user_branch_access.some(a => a.branch_id === newBranchId))
                        );

                        if (!hasAccess) {
                            // Double check DB if strictness needed, but sticking to consistency with create
                            const accessCheck = await prisma.user_branch_access.findFirst({
                                where: { user_id: req.user.id, branch_id: newBranchId }
                            });
                            if (!accessCheck && !req.user.branch_ids.includes(newBranchId)) {
                                throw new ForbiddenError('You do not have access to transfer packages to this branch');
                            }
                        }
                    }
                    finalBranchId = newBranchId;
                }
            }

            // Validate
            if (basePrice !== undefined && parseFloat(basePrice) <= 0) {
                throw new ValidationError('Price must be greater than 0');
            }
            if (durationDays !== undefined && parseInt(durationDays) <= 0) {
                throw new ValidationError('Duration must be greater than 0');
            }

            const pkg = await prisma.packages.update({
                where: { id: packageId },
                data: {
                    name,
                    description,
                    base_price: basePrice !== undefined ? parseFloat(basePrice) : undefined,
                    duration_days: durationDays !== undefined ? parseInt(durationDays) : undefined,
                    status,
                    branch_id: finalBranchId
                }
            });

            return success(res, {
                id: pkg.id,
                name: pkg.name,
                description: pkg.description,
                basePrice: parseFloat(pkg.base_price),
                durationDays: pkg.duration_days,
                status: pkg.status,
            }, 'Package updated successfully');

        } catch (err) {
            if (err instanceof NotFoundError || err instanceof ForbiddenError || err instanceof ValidationError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Update package error:', err);
            return error(res, 'Failed to update package');
        }
    }

    /**
     * Delete package (soft delete)
     * DELETE /api/packages/:id
     */
    static async delete(req, res) {
        try {
            const { id } = req.params;
            const packageId = parseInt(id);

            const pkgCheck = await prisma.packages.findUnique({
                where: { id: packageId }
            });

            if (!pkgCheck) {
                throw new NotFoundError('Package not found');
            }

            if (!req.user.roles.includes('super_admin') && !req.user.branch_ids.includes(pkgCheck.branch_id)) {
                throw new ForbiddenError('You can only delete packages from your branch');
            }

            // Check for active subscriptions
            const subCount = await prisma.subscriptions.count({
                where: {
                    package_id: packageId,
                    status: 'active'
                }
            });

            if (subCount > 0) {
                throw new ValidationError('Cannot delete package with active subscriptions');
            }

            await prisma.packages.update({
                where: { id: packageId },
                data: { status: false }
            });

            return success(res, { id: packageId }, 'Package deactivated successfully');

        } catch (err) {
            if (err instanceof NotFoundError || err instanceof ForbiddenError || err instanceof ValidationError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Delete package error:', err);
            return error(res, 'Failed to delete package');
        }
    }
}

module.exports = PackageController;
