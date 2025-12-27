const pool = require('../config/db');
const { success, error, paginated } = require('../utils/response');
const { ValidationError, NotFoundError, ForbiddenError } = require('../utils/errors');

class PackageController {
    /**
     * Get all packages
     * GET /api/packages
     */
    static async getAll(req, res) {
        try {
            const { page = 1, limit = 10, search = '', branchId = '' } = req.query;
            const offset = (page - 1) * limit;

            // Multi-gym logic: Filter by branch
            let branchFilter = '';
            const queryParams = [];
            let paramIndex = 1;

            if (req.user.role !== 'super_admin') {
                branchFilter = `WHERE p.branch_id = $${paramIndex}`;
                queryParams.push(req.user.home_branch_id);
                paramIndex++;
            } else if (branchId) {
                branchFilter = `WHERE p.branch_id = $${paramIndex}`;
                queryParams.push(branchId);
                paramIndex++;
            }

            // Search filter
            let searchFilter = '';
            if (search) {
                searchFilter = branchFilter ? `AND p.name ILIKE $${paramIndex}` : `WHERE p.name ILIKE $${paramIndex}`;
                queryParams.push(`%${search}%`);
                paramIndex++;
            }

            // Get total count
            const countQuery = `
        SELECT COUNT(*) 
        FROM packages p
        ${branchFilter} ${searchFilter}
      `;
            const countResult = await pool.query(countQuery, queryParams);
            const total = parseInt(countResult.rows[0].count);

            // Get packages with pagination
            queryParams.push(limit, offset);
            const packagesQuery = `
        SELECT 
          p.id, p.name, p.description, p.base_price, p.duration_days, p.description as features,
          p.branch_id, p.status, p.created_at,
          gb.name as branch_name
        FROM packages p
        LEFT JOIN gym_branches gb ON p.branch_id = gb.id
        ${branchFilter} ${searchFilter}
        ORDER BY p.created_at DESC
        LIMIT $${paramIndex} OFFSET $${paramIndex + 1}
      `;

            const packages = await pool.query(packagesQuery, queryParams);

            return paginated(res, packages.rows.map(pkg => ({
                id: pkg.id,
                name: pkg.name,
                description: pkg.description,
                basePrice: parseFloat(pkg.base_price),
                durationDays: pkg.duration_days,
                features: pkg.features,
                branchId: pkg.branch_id,
                branchName: pkg.branch_name,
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

            const result = await pool.query(
                `SELECT 
          p.id, p.name, p.description, p.price, p.duration_months, p.features,
          p.branch_id, p.is_active, p.created_at, p.updated_at,
          gb.name as branch_name
        FROM packages p
        LEFT JOIN gym_branches gb ON p.branch_id = gb.id
        WHERE p.id = $1`,
                [id]
            );

            if (result.rows.length === 0) {
                throw new NotFoundError('Package not found');
            }

            const pkg = result.rows[0];

            // Check permission
            if (req.user.role !== 'super_admin' && req.user.home_branch_id !== pkg.branch_id) {
                throw new ForbiddenError('You can only view packages from your branch');
            }

            // Get subscription count for this package
            const subCount = await pool.query(
                'SELECT COUNT(*) FROM subscriptions WHERE package_id = $1',
                [id]
            );

            return success(res, {
                id: pkg.id,
                name: pkg.name,
                description: pkg.description,
                price: parseFloat(pkg.price),
                durationMonths: pkg.duration_months,
                features: pkg.features,
                branchId: pkg.branch_id,
                branchName: pkg.branch_name,
                isActive: pkg.is_active,
                createdAt: pkg.created_at,
                updatedAt: pkg.updated_at,
                stats: {
                    totalSubscriptions: parseInt(subCount.rows[0].count),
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
            if (req.user.role !== 'super_admin') {
                // Branch Managers can only create for their own branch
                targetBranchId = req.user.home_branch_id;
            }

            const result = await pool.query(
                `INSERT INTO packages (
          name, description, base_price, duration_days, branch_id, status
        ) VALUES ($1, $2, $3, $4, $5, $6)
        RETURNING id, name, description, base_price, duration_days, branch_id, status, created_at`,
                [name, description || null, basePrice, durationDays, targetBranchId || null, status]
            );

            const pkg = result.rows[0];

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
            const {
                name,
                description,
                basePrice,
                durationDays,
                status,
            } = req.body;

            // Check if package exists and user has permission
            const checkResult = await pool.query(
                'SELECT branch_id FROM packages WHERE id = $1',
                [id]
            );

            if (checkResult.rows.length === 0) {
                throw new NotFoundError('Package not found');
            }

            // Permission check
            if (req.user.role !== 'super_admin' && checkResult.rows[0].branch_id && req.user.home_branch_id !== checkResult.rows[0].branch_id) {
                throw new ForbiddenError('You can only update packages from your branch');
            }

            // Validate price and duration if provided
            if (basePrice !== undefined && basePrice <= 0) {
                throw new ValidationError('Price must be greater than 0');
            }

            if (durationDays !== undefined && durationDays <= 0) {
                throw new ValidationError('Duration must be greater than 0');
            }

            const result = await pool.query(
                `UPDATE packages SET
          name = COALESCE($1, name),
          description = $2,
          base_price = COALESCE($3, base_price),
          duration_days = COALESCE($4, duration_days),
          status = COALESCE($5, status)
        WHERE id = $6
        RETURNING id, name, description, base_price, duration_days, status`,
                [name, description || null, basePrice, durationDays, status, id]
            );

            const pkg = result.rows[0];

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

            // Check if package exists and has permission
            const checkResult = await pool.query(
                'SELECT branch_id FROM packages WHERE id = $1',
                [id]
            );

            if (checkResult.rows.length === 0) {
                throw new NotFoundError('Package not found');
            }

            // Permission check
            if (req.user.role !== 'super_admin' && req.user.home_branch_id !== checkResult.rows[0].branch_id) {
                throw new ForbiddenError('You can only delete packages from your branch');
            }

            // Check for active subscriptions
            const subCheck = await pool.query(
                `SELECT COUNT(*) FROM subscriptions 
         WHERE package_id = $1 AND status = 'active'`,
                [id]
            );

            if (parseInt(subCheck.rows[0].count) > 0) {
                throw new ValidationError('Cannot delete package with active subscriptions');
            }

            // Soft delete
            const result = await pool.query(
                `UPDATE packages SET status = false
         WHERE id = $1
         RETURNING id`,
                [id]
            );

            return success(res, { id: result.rows[0].id }, 'Package deactivated successfully');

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
