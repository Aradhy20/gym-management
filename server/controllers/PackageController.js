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
          p.id, p.name, p.description, p.price, p.duration_months, p.features,
          p.branch_id, p.is_active, p.created_at, p.updated_at,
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
                price: parseFloat(pkg.price),
                durationMonths: pkg.duration_months,
                features: pkg.features,
                branchId: pkg.branch_id,
                branchName: pkg.branch_name,
                isActive: pkg.is_active,
                createdAt: pkg.created_at,
                updatedAt: pkg.updated_at,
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
                price,
                durationMonths,
                features,
                branchId,
            } = req.body;

            // Validation
            if (!name || !price || !durationMonths) {
                throw new ValidationError('Name, price, and duration are required');
            }

            if (price <= 0) {
                throw new ValidationError('Price must be greater than 0');
            }

            if (durationMonths <= 0) {
                throw new ValidationError('Duration must be greater than 0');
            }

            // Determine branch ID
            let targetBranchId = branchId;
            if (req.user.role !== 'super_admin') {
                // Branch Managers can only create for their own branch
                targetBranchId = req.user.home_branch_id;
            } else if (!branchId) {
                throw new ValidationError('Branch ID is required for Super Admin');
            }

            const result = await pool.query(
                `INSERT INTO packages (
          name, description, price, duration_months, features, branch_id, is_active
        ) VALUES ($1, $2, $3, $4, $5, $6, true)
        RETURNING id, name, description, price, duration_months, features, branch_id, is_active, created_at`,
                [name, description || null, price, durationMonths, features || null, targetBranchId]
            );

            const pkg = result.rows[0];

            return success(res, {
                id: pkg.id,
                name: pkg.name,
                description: pkg.description,
                price: parseFloat(pkg.price),
                durationMonths: pkg.duration_months,
                features: pkg.features,
                branchId: pkg.branch_id,
                isActive: pkg.is_active,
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
                price,
                durationMonths,
                features,
                isActive,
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
            if (req.user.role !== 'super_admin' && req.user.home_branch_id !== checkResult.rows[0].branch_id) {
                throw new ForbiddenError('You can only update packages from your branch');
            }

            // Validate price and duration if provided
            if (price !== undefined && price <= 0) {
                throw new ValidationError('Price must be greater than 0');
            }

            if (durationMonths !== undefined && durationMonths <= 0) {
                throw new ValidationError('Duration must be greater than 0');
            }

            const result = await pool.query(
                `UPDATE packages SET
          name = COALESCE($1, name),
          description = $2,
          price = COALESCE($3, price),
          duration_months = COALESCE($4, duration_months),
          features = $5,
          is_active = COALESCE($6, is_active),
          updated_at = CURRENT_TIMESTAMP
        WHERE id = $7
        RETURNING id, name, description, price, duration_months, features, is_active, updated_at`,
                [name, description || null, price, durationMonths, features || null, isActive, id]
            );

            const pkg = result.rows[0];

            return success(res, {
                id: pkg.id,
                name: pkg.name,
                description: pkg.description,
                price: parseFloat(pkg.price),
                durationMonths: pkg.duration_months,
                features: pkg.features,
                isActive: pkg.is_active,
                updatedAt: pkg.updated_at,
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
                `UPDATE packages SET is_active = false, updated_at = CURRENT_TIMESTAMP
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
