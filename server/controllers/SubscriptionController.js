const pool = require('../config/db');
const { success, error, paginated } = require('../utils/response');
const { ValidationError, NotFoundError, ForbiddenError } = require('../utils/errors');

class SubscriptionController {
    /**
     * Get all subscriptions
     * GET /api/subscriptions
     */
    static async getAll(req, res) {
        try {
            const { page = 1, limit = 10, status = '', memberId = '', branchId = '' } = req.query;
            const offset = (page - 1) * limit;

            let whereClause = '';
            const queryParams = [];
            let paramIndex = 1;

            // Multi-gym filtering
            if (req.user.role !== 'super_admin') {
                whereClause = `WHERE p.branch_id = $${paramIndex}`;
                queryParams.push(req.user.home_branch_id);
                paramIndex++;
            } else if (branchId) {
                whereClause = `WHERE p.branch_id = $${paramIndex}`;
                queryParams.push(branchId);
                paramIndex++;
            }

            // Status filter
            if (status) {
                const statusFilter = whereClause ? `AND s.status = $${paramIndex}` : `WHERE s.status = $${paramIndex}`;
                whereClause += statusFilter;
                queryParams.push(status);
                paramIndex++;
            }

            // Member filter
            if (memberId) {
                const memberFilter = whereClause ? `AND s.member_id = $${paramIndex}` : `WHERE s.member_id = $${paramIndex}`;
                whereClause += memberFilter;
                queryParams.push(memberId);
                paramIndex++;
            }

            // Get total count
            const countQuery = `
        SELECT COUNT(*) 
        FROM subscriptions s
        JOIN packages p ON s.package_id = p.id
        ${whereClause}
      `;
            const countResult = await pool.query(countQuery, queryParams);
            const total = parseInt(countResult.rows[0].count);

            // Get subscriptions with pagination
            queryParams.push(limit, offset);
            const subsQuery = `
        SELECT 
          s.id, s.member_id, s.package_id, s.start_date, s.end_date,
          s.status, s.payment_status, s.freeze_days_remaining, s.created_at,
          u.first_name, u.last_name, u.email,
          p.name as package_name, p.price, p.duration_months
        FROM subscriptions s
        JOIN users u ON s.member_id = u.id
        JOIN packages p ON s.package_id = p.id
        ${whereClause}
        ORDER BY s.created_at DESC
        LIMIT $${paramIndex} OFFSET $${paramIndex + 1}
      `;

            const subscriptions = await pool.query(subsQuery, queryParams);

            return paginated(res, subscriptions.rows.map(sub => ({
                id: sub.id,
                memberId: sub.member_id,
                memberName: `${sub.first_name} ${sub.last_name}`,
                memberEmail: sub.email,
                packageId: sub.package_id,
                packageName: sub.package_name,
                price: parseFloat(sub.price),
                durationMonths: sub.duration_months,
                startDate: sub.start_date,
                endDate: sub.end_date,
                status: sub.status,
                paymentStatus: sub.payment_status,
                freezeDaysRemaining: sub.freeze_days_remaining,
                createdAt: sub.created_at,
            })), {
                page: parseInt(page),
                limit: parseInt(limit),
                total,
            });

        } catch (err) {
            console.error('Get subscriptions error:', err);
            return error(res, 'Failed to fetch subscriptions');
        }
    }

    /**
     * Get subscription by ID
     * GET /api/subscriptions/:id
     */
    static async getById(req, res) {
        try {
            const { id } = req.params;

            const result = await pool.query(
                `SELECT 
          s.id, s.member_id, s.package_id, s.start_date, s.end_date,
          s.status, s.payment_status, s.freeze_days_remaining, s.created_at, s.updated_at,
          u.first_name, u.last_name, u.email, u.phone,
          p.name as package_name, p.price, p.duration_months, p.features, p.branch_id
        FROM subscriptions s
        JOIN users u ON s.member_id = u.id
        JOIN packages p ON s.package_id = p.id
        WHERE s.id = $1`,
                [id]
            );

            if (result.rows.length === 0) {
                throw new NotFoundError('Subscription not found');
            }

            const sub = result.rows[0];

            // Check permission
            if (req.user.role !== 'super_admin' && req.user.home_branch_id !== sub.branch_id) {
                throw new ForbiddenError('Access denied');
            }

            // Get freeze history
            const freezeHistory = await pool.query(
                `SELECT freeze_date, unfreeze_date, days_frozen, reason
         FROM subscription_freezes
         WHERE subscription_id = $1
         ORDER BY freeze_date DESC`,
                [id]
            );

            return success(res, {
                id: sub.id,
                member: {
                    id: sub.member_id,
                    name: `${sub.first_name} ${sub.last_name}`,
                    email: sub.email,
                    phone: sub.phone,
                },
                package: {
                    id: sub.package_id,
                    name: sub.package_name,
                    price: parseFloat(sub.price),
                    durationMonths: sub.duration_months,
                    features: sub.features,
                },
                startDate: sub.start_date,
                endDate: sub.end_date,
                status: sub.status,
                paymentStatus: sub.payment_status,
                freezeDaysRemaining: sub.freeze_days_remaining,
                createdAt: sub.created_at,
                updatedAt: sub.updated_at,
                freezeHistory: freezeHistory.rows,
            });

        } catch (err) {
            if (err instanceof NotFoundError || err instanceof ForbiddenError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Get subscription error:', err);
            return error(res, 'Failed to fetch subscription');
        }
    }

    /**
     * Create subscription (assign package to member)
     * POST /api/subscriptions
     */
    static async create(req, res) {
        try {
            const { memberId, packageId, startDate } = req.body;

            // Validation
            if (!memberId || !packageId) {
                throw new ValidationError('Member ID and Package ID are required');
            }

            // Get package details
            const packageResult = await pool.query(
                'SELECT id, price, duration_months, branch_id FROM packages WHERE id = $1 AND is_active = true',
                [packageId]
            );

            if (packageResult.rows.length === 0) {
                throw new ValidationError('Package not found or inactive');
            }

            const pkg = packageResult.rows[0];

            // Check permission for branch
            if (req.user.role !== 'super_admin' && req.user.home_branch_id !== pkg.branch_id) {
                throw new ForbiddenError('You can only create subscriptions for your branch');
            }

            // Check if member exists and belongs to the same branch
            const memberResult = await pool.query(
                'SELECT id, home_branch_id FROM users WHERE id = $1 AND role = $2',
                [memberId, 'member']
            );

            if (memberResult.rows.length === 0) {
                throw new ValidationError('Member not found');
            }

            if (memberResult.rows[0].home_branch_id !== pkg.branch_id) {
                throw new ValidationError('Member and package must be from the same branch');
            }

            // Check for existing active subscription
            const activeSubCheck = await pool.query(
                `SELECT id FROM subscriptions 
         WHERE member_id = $1 AND status = 'active'`,
                [memberId]
            );

            if (activeSubCheck.rows.length > 0) {
                throw new ValidationError('Member already has an active subscription');
            }

            // Calculate dates
            const start = startDate ? new Date(startDate) : new Date();
            const end = new Date(start);
            end.setMonth(end.getMonth() + pkg.duration_months);

            // Create subscription
            const subResult = await pool.query(
                `INSERT INTO subscriptions (
          member_id, package_id, start_date, end_date, status, 
          payment_status, freeze_days_remaining
        ) VALUES ($1, $2, $3, $4, 'active', 'pending', 0)
        RETURNING id, member_id, package_id, start_date, end_date, status, payment_status, created_at`,
                [memberId, packageId, start, end]
            );

            const subscription = subResult.rows[0];

            return success(res, {
                id: subscription.id,
                memberId: subscription.member_id,
                packageId: subscription.package_id,
                startDate: subscription.start_date,
                endDate: subscription.end_date,
                status: subscription.status,
                paymentStatus: subscription.payment_status,
                createdAt: subscription.created_at,
            }, 'Subscription created successfully', 201);

        } catch (err) {
            if (err instanceof ValidationError || err instanceof ForbiddenError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Create subscription error:', err);
            return error(res, 'Failed to create subscription');
        }
    }

    /**
     * Freeze subscription
     * POST /api/subscriptions/:id/freeze
     */
    static async freeze(req, res) {
        try {
            const { id } = req.params;
            const { reason } = req.body;

            // Get subscription
            const subResult = await pool.query(
                `SELECT s.id, s.status, s.freeze_days_remaining, p.branch_id
         FROM subscriptions s
         JOIN packages p ON s.package_id = p.id
         WHERE s.id = $1`,
                [id]
            );

            if (subResult.rows.length === 0) {
                throw new NotFoundError('Subscription not found');
            }

            const sub = subResult.rows[0];

            // Check permission
            if (req.user.role !== 'super_admin' && req.user.home_branch_id !== sub.branch_id) {
                throw new ForbiddenError('Access denied');
            }

            if (sub.status !== 'active') {
                throw new ValidationError('Can only freeze active subscriptions');
            }

            if (sub.freeze_days_remaining <= 0) {
                throw new ValidationError('No freeze days remaining');
            }

            // Update subscription status
            await pool.query(
                `UPDATE subscriptions SET status = 'frozen', updated_at = CURRENT_TIMESTAMP WHERE id = $1`,
                [id]
            );

            // Log freeze
            await pool.query(
                `INSERT INTO subscription_freezes (subscription_id, freeze_date, reason)
         VALUES ($1, CURRENT_TIMESTAMP, $2)`,
                [id, reason || 'No reason provided']
            );

            return success(res, { id, status: 'frozen' }, 'Subscription frozen successfully');

        } catch (err) {
            if (err instanceof NotFoundError || err instanceof ForbiddenError || err instanceof ValidationError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Freeze subscription error:', err);
            return error(res, 'Failed to freeze subscription');
        }
    }

    /**
     * Unfreeze subscription
     * POST /api/subscriptions/:id/unfreeze
     */
    static async unfreeze(req, res) {
        try {
            const { id } = req.params;

            // Get subscription
            const subResult = await pool.query(
                `SELECT s.id, s.status, s.end_date, p.branch_id
         FROM subscriptions s
         JOIN packages p ON s.package_id = p.id
         WHERE s.id = $1`,
                [id]
            );

            if (subResult.rows.length === 0) {
                throw new NotFoundError('Subscription not found');
            }

            const sub = subResult.rows[0];

            // Check permission
            if (req.user.role !== 'super_admin' && req.user.home_branch_id !== sub.branch_id) {
                throw new ForbiddenError('Access denied');
            }

            if (sub.status !== 'frozen') {
                throw new ValidationError('Subscription is not frozen');
            }

            // Get last freeze
            const freezeResult = await pool.query(
                `SELECT id, freeze_date FROM subscription_freezes 
         WHERE subscription_id = $1 AND unfreeze_date IS NULL
         ORDER BY freeze_date DESC LIMIT 1`,
                [id]
            );

            if (freezeResult.rows.length === 0) {
                throw new ValidationError('No active freeze found');
            }

            const freeze = freezeResult.rows[0];
            const freezeDate = new Date(freeze.freeze_date);
            const now = new Date();
            const daysFrozen = Math.ceil((now - freezeDate) / (1000 * 60 * 60 * 24));

            // Update freeze record
            await pool.query(
                `UPDATE subscription_freezes 
         SET unfreeze_date = CURRENT_TIMESTAMP, days_frozen = $1
         WHERE id = $2`,
                [daysFrozen, freeze.id]
            );

            // Extend end date
            const newEndDate = new Date(sub.end_date);
            newEndDate.setDate(newEndDate.getDate() + daysFrozen);

            // Update subscription
            await pool.query(
                `UPDATE subscriptions 
         SET status = 'active', end_date = $1, 
             freeze_days_remaining = freeze_days_remaining - $2,
             updated_at = CURRENT_TIMESTAMP
         WHERE id = $3`,
                [newEndDate, daysFrozen, id]
            );

            return success(res, {
                id,
                status: 'active',
                daysFrozen,
                newEndDate
            }, 'Subscription unfrozen successfully');

        } catch (err) {
            if (err instanceof NotFoundError || err instanceof ForbiddenError || err instanceof ValidationError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Unfreeze subscription error:', err);
            return error(res, 'Failed to unfreeze subscription');
        }
    }

    /**
     * Get member's active subscription
     * GET /api/members/:memberId/subscription
     */
    static async getMemberSubscription(req, res) {
        try {
            const { memberId } = req.params;

            const result = await pool.query(
                `SELECT 
          s.id, s.package_id, s.start_date, s.end_date, s.status, 
          s.payment_status, s.freeze_days_remaining,
          p.name as package_name, p.price, p.duration_months, p.features
        FROM subscriptions s
        JOIN packages p ON s.package_id = p.id
        WHERE s.member_id = $1 AND s.status = 'active'
        ORDER BY s.created_at DESC LIMIT 1`,
                [memberId]
            );

            if (result.rows.length === 0) {
                return success(res, null, 'No active subscription found');
            }

            const sub = result.rows[0];

            return success(res, {
                id: sub.id,
                package: {
                    id: sub.package_id,
                    name: sub.package_name,
                    price: parseFloat(sub.price),
                    durationMonths: sub.duration_months,
                    features: sub.features,
                },
                startDate: sub.start_date,
                endDate: sub.end_date,
                status: sub.status,
                paymentStatus: sub.payment_status,
                freezeDaysRemaining: sub.freeze_days_remaining,
            });

        } catch (err) {
            console.error('Get member subscription error:', err);
            return error(res, 'Failed to fetch member subscription');
        }
    }
}

module.exports = SubscriptionController;
