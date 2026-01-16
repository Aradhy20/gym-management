const prisma = require('../config/prismaClient');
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
            const canAccessAll = req.user.permissions?.includes('data.access_all') || req.user.roles.includes('super_admin');

            if (!canAccessAll) {
                targetBranchId = (req.user.branch_ids || [])[0] || null;
            } else if (!branchId) {
                throw new ValidationError('Branch ID is required');
            }

            // Parse timestamps for @db.Time
            const startDateTime = new Date(`1970-01-01T${startTime}:00Z`);
            const endDateTime = new Date(`1970-01-01T${endTime}:00Z`);

            // Validate dates
            if (isNaN(startDateTime.getTime()) || isNaN(endDateTime.getTime())) {
                throw new ValidationError('Invalid time format. Use HH:mm');
            }

            const shift = await prisma.shifts.create({
                data: {
                    name,
                    start_time: startDateTime,
                    end_time: endDateTime,
                    description,
                    branch_id: targetBranchId ? parseInt(targetBranchId) : null,
                    status: true
                }
            });

            return success(res, shift, 'Shift created successfully', 201);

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
            const where = { status: true };

            // Permission check for filtering
            const canAccessAll = req.user.permissions?.includes('data.access_all') || req.user.roles.includes('super_admin');

            if (!canAccessAll) {
                where.branch_id = { in: req.user.branch_ids || [] };
            } else if (branchId) {
                where.branch_id = parseInt(branchId);
            }

            const shifts = await prisma.shifts.findMany({
                where,
                orderBy: { created_at: 'desc' }
            });

            return success(res, shifts);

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
            const shiftId = parseInt(id);
            const { name, startTime, endTime, description, status } = req.body;

            // Check existence and permission
            const shiftCheck = await prisma.shifts.findUnique({
                where: { id: shiftId }
            });

            if (!shiftCheck) throw new NotFoundError('Shift not found');

            const canAccessAll = req.user.permissions?.includes('data.access_all') || req.user.roles.includes('super_admin');
            if (!canAccessAll && !(req.user.branch_ids || []).includes(shiftCheck.branch_id)) {
                throw new ForbiddenError('Access denied');
            }

            const data = { name, description, status };
            if (startTime) data.start_time = new Date(`1970-01-01T${startTime}:00Z`);
            if (endTime) data.end_time = new Date(`1970-01-01T${endTime}:00Z`);

            const shift = await prisma.shifts.update({
                where: { id: shiftId },
                data
            });

            return success(res, shift, 'Shift updated successfully');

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
            const shiftId = parseInt(id);

            // Check existence and permission
            const shiftCheck = await prisma.shifts.findUnique({
                where: { id: shiftId }
            });

            if (!shiftCheck) throw new NotFoundError('Shift not found');

            const canAccessAll = req.user.permissions?.includes('data.access_all') || req.user.roles.includes('super_admin');
            if (!canAccessAll && !(req.user.branch_ids || []).includes(shiftCheck.branch_id)) {
                throw new ForbiddenError('Access denied');
            }

            try {
                // Try hard delete
                await prisma.shifts.delete({
                    where: { id: shiftId }
                });
                return success(res, { id: shiftId }, 'Shift deleted successfully');
            } catch (dbErr) {
                if (dbErr.code === 'P2003') { // Foreign key constraint failed
                    // Fallback to soft delete
                    await prisma.shifts.update({
                        where: { id: shiftId },
                        data: { status: false }
                    });
                    return success(res, { id: shiftId }, 'Shift deactivated (in use by members)');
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
