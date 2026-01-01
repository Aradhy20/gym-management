const pool = require('../config/db');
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
            const offset = (page - 1) * limit;

            // Super Admin sees all, others see only their accessible branches
            let whereClause = '';
            let joinClause = '';
            const queryParams = [];

            if (req.user.role !== 'super_admin') {
                joinClause = 'INNER JOIN user_branch_access uba ON uba.branch_id = gym_branches.id';
                whereClause = 'WHERE uba.user_id = $1';
                queryParams.push(req.user.id);
            }

            // Search filter
            let searchFilter = '';
            if (search) {
                const searchParam = queryParams.length + 1;
                const prefix = whereClause ? 'AND' : 'WHERE';
                searchFilter = `${prefix} (gym_branches.name ILIKE $${searchParam} OR gym_branches.location ILIKE $${searchParam})`;
                queryParams.push(`%${search}%`);
            }

            // Get total count
            const countQuery = `SELECT COUNT(DISTINCT gym_branches.id) FROM gym_branches ${joinClause} ${whereClause} ${searchFilter}`;
            const countResult = await pool.query(countQuery, queryParams);
            const total = parseInt(countResult.rows[0].count);

            // Get branches with pagination
            queryParams.push(limit, offset);
            const paramIndexLimit = queryParams.length - 1;
            const paramIndexOffset = queryParams.length;

            const branchesQuery = `
        SELECT DISTINCT
          gym_branches.id, gym_branches.name, gym_branches.code, gym_branches.address, gym_branches.phone, gym_branches.email, gym_branches.manager_name, 
          gym_branches.status, gym_branches.priority, gym_branches.created_at, gym_branches.updated_at
        FROM gym_branches
        ${joinClause}
        ${whereClause} ${searchFilter}
        ORDER BY gym_branches.name ASC
        LIMIT $${paramIndexLimit} OFFSET $${paramIndexOffset}
      `;

            const branches = await pool.query(branchesQuery, queryParams);

            return paginated(res, branches.rows.map(b => ({
                id: b.id,
                name: b.name,
                code: b.code,
                address: b.address,
                phone: b.phone,
                email: b.email,
                managerName: b.manager_name,
                status: b.status,
                priority: b.priority,
                createdAt: b.created_at,
                updatedAt: b.updated_at,
            })), {
                page: parseInt(page),
                limit: parseInt(limit),
                total,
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

            // Check permission
            if (req.user.role !== 'super_admin' && req.user.home_branch_id !== parseInt(id)) {
                throw new ForbiddenError('You can only view your own branch');
            }

            const result = await pool.query(
                `SELECT 
          id, name, location, contact_number, email, manager_name, 
          capacity, facilities, operating_hours, is_active, created_at, updated_at
        FROM gym_branches
        WHERE id = $1`,
                [id]
            );

            if (result.rows.length === 0) {
                throw new NotFoundError('Branch not found');
            }

            const branch = result.rows[0];

            // Get member count for this branch
            const memberCount = await pool.query(
                'SELECT COUNT(*) FROM users WHERE role = $1 AND home_branch_id = $2',
                ['member', id]
            );

            // Get package count for this branch
            const packageCount = await pool.query(
                'SELECT COUNT(*) FROM packages WHERE branch_id = $1',
                [id]
            );

            return success(res, {
                id: branch.id,
                name: branch.name,
                location: branch.location,
                contactNumber: branch.contact_number,
                email: branch.email,
                managerName: branch.manager_name,
                capacity: branch.capacity,
                facilities: branch.facilities,
                operatingHours: branch.operating_hours,
                isActive: branch.is_active,
                createdAt: branch.created_at,
                updatedAt: branch.updated_at,
                stats: {
                    totalMembers: parseInt(memberCount.rows[0].count),
                    totalPackages: parseInt(packageCount.rows[0].count),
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
                capacity,
                facilities,
                operatingHours,
            } = req.body;

            // Validation
            if (!name || !location) {
                throw new ValidationError('Name and location are required');
            }

            // Check if branch name already exists
            const existing = await pool.query(
                'SELECT id FROM gym_branches WHERE name = $1',
                [name]
            );

            if (existing.rows.length > 0) {
                throw new ValidationError('Branch name already exists');
            }

            const result = await pool.query(
                `INSERT INTO gym_branches (
          name, location, contact_number, email, manager_name, 
          capacity, facilities, operating_hours, is_active
        ) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, true)
        RETURNING id, name, location, contact_number, email, manager_name, 
                  capacity, facilities, operating_hours, is_active, created_at`,
                [
                    name, location, contactNumber || null, email || null,
                    managerName || null, capacity || null, facilities || null,
                    operatingHours || null
                ]
            );

            const branch = result.rows[0];

            return success(res, {
                id: branch.id,
                name: branch.name,
                location: branch.location,
                contactNumber: branch.contact_number,
                email: branch.email,
                managerName: branch.manager_name,
                capacity: branch.capacity,
                facilities: branch.facilities,
                operatingHours: branch.operating_hours,
                isActive: branch.is_active,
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
            const {
                name,
                location,
                contactNumber,
                email,
                managerName,
                capacity,
                facilities,
                operatingHours,
                isActive,
            } = req.body;

            // Check if branch exists
            const checkResult = await pool.query(
                'SELECT id FROM gym_branches WHERE id = $1',
                [id]
            );

            if (checkResult.rows.length === 0) {
                throw new NotFoundError('Branch not found');
            }

            const result = await pool.query(
                `UPDATE gym_branches SET
          name = COALESCE($1, name),
          location = COALESCE($2, location),
          contact_number = $3,
          email = $4,
          manager_name = $5,
          capacity = $6,
          facilities = $7,
          operating_hours = $8,
          is_active = COALESCE($9, is_active),
          updated_at = CURRENT_TIMESTAMP
        WHERE id = $10
        RETURNING id, name, location, contact_number, email, manager_name,
                  capacity, facilities, operating_hours, is_active, updated_at`,
                [
                    name, location, contactNumber || null, email || null,
                    managerName || null, capacity || null, facilities || null,
                    operatingHours || null, isActive, id
                ]
            );

            const branch = result.rows[0];

            return success(res, {
                id: branch.id,
                name: branch.name,
                location: branch.location,
                contactNumber: branch.contact_number,
                email: branch.email,
                managerName: branch.manager_name,
                capacity: branch.capacity,
                facilities: branch.facilities,
                operatingHours: branch.operating_hours,
                isActive: branch.is_active,
                updatedAt: branch.updated_at,
            }, 'Branch updated successfully');

        } catch (err) {
            if (err instanceof NotFoundError) {
                return error(res, err.message, err.statusCode);
            }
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

            // Check if branch has active members
            const memberCheck = await pool.query(
                'SELECT COUNT(*) FROM users WHERE role = $1 AND home_branch_id = $2 AND is_active = true',
                ['member', id]
            );

            if (parseInt(memberCheck.rows[0].count) > 0) {
                throw new ValidationError('Cannot delete branch with active members');
            }

            // Soft delete (set is_active to false)
            const result = await pool.query(
                `UPDATE gym_branches SET is_active = false, updated_at = CURRENT_TIMESTAMP
         WHERE id = $1
         RETURNING id`,
                [id]
            );

            if (result.rows.length === 0) {
                throw new NotFoundError('Branch not found');
            }

            return success(res, { id: result.rows[0].id }, 'Branch deactivated successfully');

        } catch (err) {
            if (err instanceof NotFoundError || err instanceof ValidationError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Delete branch error:', err);
            return error(res, 'Failed to delete branch');
        }
    }
}

module.exports = BranchController;
