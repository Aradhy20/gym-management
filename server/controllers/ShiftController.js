const pool = require('../config/db');
const { success, error } = require('../utils/response');
const { ValidationError, NotFoundError, ForbiddenError } = require('../utils/errors');

class ShiftController {
    /**
     * Create a new shift
     * POST /api/shifts
     */
    static async createShift(req, res) {
        try {
            const { name, startTime, endTime, description, branchId } = req.body;

            if (!name || !startTime || !endTime) {
                throw new ValidationError('Name, start time, and end time are required');
            }

            // Determine branch ID
            let targetBranchId = branchId;
            const canAccessAll = req.user.permissions.includes('data.access_all');

            if (!canAccessAll) {
                targetBranchId = req.user.home_branch_id;
            } else if (!branchId) {
                // If admin doesn't specify branch, default to null? Or require it?
                // Let's require it for clarity if multi-branch
                throw new ValidationError('Branch ID is required');
            }

            const result = await pool.query(
                `INSERT INTO shifts (name, start_time, end_time, description, branch_id, status)
                 VALUES ($1, $2, $3, $4, $5, true)
                 RETURNING *`,
                [name, startTime, endTime, description, targetBranchId]
            );

            return success(res, result.rows[0], 'Shift created successfully', 201);

        } catch (err) {
            if (err instanceof ValidationError) return error(res, err.message, err.statusCode);
            console.error('Create shift error:', err);
            return error(res, 'Failed to create shift');
        }
    }

    /**
     * Get all shifts
     * GET /api/shifts
     */
    static async getShifts(req, res) {
        try {
            const { branchId } = req.query;
            let whereClause = 'WHERE status = true';
            const queryParams = [];

            // Permission check for filtering
            const canAccessAll = req.user.permissions.includes('data.access_all');

            if (!canAccessAll) {
                whereClause += ' AND branch_id = $1';
                queryParams.push(req.user.home_branch_id);
            } else if (branchId) {
                whereClause += ' AND branch_id = $1';
                queryParams.push(branchId);
            }

            const result = await pool.query(
                `SELECT * FROM shifts ${whereClause} ORDER BY created_at DESC`,
                queryParams
            );

            return success(res, result.rows);

        } catch (err) {
            console.error('Get shifts error:', err);
            return error(res, 'Failed to fetch shifts');
        }
    }

    /**
     * Update a shift
     * PUT /api/shifts/:id
     */
    static async updateShift(req, res) {
        try {
            const { id } = req.params;
            const { name, startTime, endTime, description, status } = req.body;

            // Check existence and permission
            const check = await pool.query('SELECT * FROM shifts WHERE id = $1', [id]);
            if (check.rows.length === 0) throw new NotFoundError('Shift not found');

            const shift = check.rows[0];
            const canAccessAll = req.user.permissions.includes('data.access_all');
            if (!canAccessAll && shift.branch_id !== req.user.home_branch_id) {
                throw new ForbiddenError('Access denied');
            }

            // Build update query dynamic
            const updates = [];
            const values = [id];
            let idx = 2;

            if (name) { updates.push(`name = $${idx++}`); values.push(name); }
            if (startTime) { updates.push(`start_time = $${idx++}`); values.push(startTime); }
            if (endTime) { updates.push(`end_time = $${idx++}`); values.push(endTime); }
            if (description !== undefined) { updates.push(`description = $${idx++}`); values.push(description); }
            if (status !== undefined) { updates.push(`status = $${idx++}`); values.push(status); }

            if (updates.length === 0) return success(res, shift, 'No changes made');

            const result = await pool.query(
                `UPDATE shifts SET ${updates.join(', ')} WHERE id = $1 RETURNING *`,
                values
            );

            return success(res, result.rows[0], 'Shift updated successfully');

        } catch (err) {
            if (err instanceof NotFoundError || err instanceof ForbiddenError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Update shift error:', err);
            return error(res, 'Failed to update shift');
        }
    }

    /**
     * Delete a shift (soft delete)
     * DELETE /api/shifts/:id
     */
    static async deleteShift(req, res) {
        try {
            const { id } = req.params;

            // Check existence and permission
            const check = await pool.query('SELECT * FROM shifts WHERE id = $1', [id]);
            if (check.rows.length === 0) throw new NotFoundError('Shift not found');

            const shift = check.rows[0];
            const canAccessAll = req.user.permissions.includes('data.access_all');
            if (!canAccessAll && shift.branch_id !== req.user.home_branch_id) {
                throw new ForbiddenError('Access denied');
            }

            // Soft delete by setting status false, or actually delete?
            // Usually soft delete. Let's just set status = false for safety, or actually delete if unused.
            // Let's do actual delete but catch FK constraint if used.

            try {
                await pool.query('DELETE FROM shifts WHERE id = $1', [id]);
                return success(res, { id }, 'Shift deleted successfully');
            } catch (dbErr) {
                if (dbErr.code === '23503') { // Foreign key violation
                    // Fallback to soft delete
                    await pool.query('UPDATE shifts SET status = false WHERE id = $1', [id]);
                    return success(res, { id }, 'Shift deactivated (in use by members)');
                }
                throw dbErr;
            }

        } catch (err) {
            if (err instanceof NotFoundError || err instanceof ForbiddenError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Delete shift error:', err);
            return error(res, 'Failed to delete shift');
        }
    }
}

module.exports = ShiftController;
