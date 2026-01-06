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
            const {
                page = 1,
                limit = 10,
                status = '',
                memberId = '',
                branchId = '',
                packageId = '',
                sortBy = 'newest'
            } = req.query;

            console.log('GET ALL SUBSCRIPTIONS - Query params:', req.query);
            console.log('Extracted values - packageId:', packageId, 'branchId:', branchId, 'status:', status, 'sortBy:', sortBy);

            const offset = (page - 1) * limit;

            let whereClause = '';
            const queryParams = [];
            let paramIndex = 1;

            // Multi-gym/Member filtering
            if (req.user.role === 'member') {
                whereClause = `WHERE s.user_id = $${paramIndex}`;
                queryParams.push(req.user.id);
                paramIndex++;
            } else if (req.user.role !== 'super_admin') {
                whereClause = `WHERE p.branch_id = $${paramIndex}`;
                queryParams.push(req.user.home_branch_id);
                paramIndex++;
            } else if (branchId) {
                whereClause = `WHERE p.branch_id = $${paramIndex}`;
                queryParams.push(parseInt(branchId)); // Parse to integer
                paramIndex++;
            }

            // Status filter
            if (status) {
                const statusFilter = whereClause ? ` AND s.status = $${paramIndex}` : `WHERE s.status = $${paramIndex}`;
                whereClause += statusFilter;
                queryParams.push(status);
                paramIndex++;
            }

            // Member filter
            if (memberId) {
                const memberFilter = whereClause ? ` AND s.user_id = $${paramIndex}` : `WHERE s.user_id = $${paramIndex}`;
                whereClause += memberFilter;
                queryParams.push(memberId);
                paramIndex++;
            }

            // Package filter
            if (packageId) {
                const packageFilter = whereClause ? ` AND s.package_id = $${paramIndex}` : `WHERE s.package_id = $${paramIndex}`;
                whereClause += packageFilter;
                queryParams.push(parseInt(packageId)); // Parse to integer
                paramIndex++;
            }

            // Determine sort order
            const orderBy = sortBy === 'oldest' ? 'ASC' : 'DESC';

            // Get total count
            const countQuery = `
        SELECT COUNT(*) 
        FROM subscriptions s
        JOIN packages p ON s.package_id = p.id
        ${whereClause}
      `;
            console.log('COUNT QUERY:', countQuery);
            console.log('COUNT PARAMS:', queryParams);
            const countResult = await pool.query(countQuery, queryParams);
            const total = parseInt(countResult.rows[0].count);

            // Get subscriptions with pagination
            // Note: We need to append limit and offset to a COPY of queryParams
            // to avoid messing up the parameter indices
            const paginatedParams = [...queryParams, limit, offset];
            const subsQuery = `
        SELECT 
          s.id, s.user_id, s.package_id, s.start_date, s.end_date,
          s.status, s.created_at,
          u.first_name, u.last_name, u.email,
          p.name as package_name, p.base_price, p.duration_days,
          i.id as invoice_id, i.invoice_number
        FROM subscriptions s
        JOIN users u ON s.user_id = u.id
        JOIN packages p ON s.package_id = p.id
        LEFT JOIN invoices i ON i.subscription_id = s.id
        ${whereClause}
        ORDER BY s.created_at ${orderBy}
        LIMIT $${paramIndex} OFFSET $${paramIndex + 1}
      `;

            console.log('SUBS QUERY:', subsQuery);
            console.log('SUBS PARAMS:', paginatedParams);
            const subscriptions = await pool.query(subsQuery, paginatedParams);

            // Calculate enhanced pagination metadata
            const totalPages = Math.ceil(total / limit);
            const currentPage = parseInt(page);
            const hasNextPage = currentPage < totalPages;
            const hasPreviousPage = currentPage > 1;

            return paginated(res, subscriptions.rows.map(sub => ({
                id: sub.id,
                memberId: sub.user_id,
                memberName: `${sub.first_name} ${sub.last_name}`,
                memberEmail: sub.email,
                packageId: sub.package_id,
                packageName: sub.package_name,
                price: parseFloat(sub.base_price),
                durationDays: sub.duration_days,
                startDate: sub.start_date,
                endDate: sub.end_date,
                status: sub.status,
                createdAt: sub.created_at,
                invoiceId: sub.invoice_id,
                invoiceNumber: sub.invoice_number,
            })), {
                page: currentPage,
                limit: parseInt(limit),
                total,
                totalPages,
                hasNextPage,
                hasPreviousPage,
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
          s.id, s.user_id, s.package_id, s.start_date, s.end_date,
          s.status, s.created_at,
          u.first_name, u.last_name, u.email, u.phone,
          p.name as package_name, p.base_price, p.duration_days, p.description, p.branch_id
        FROM subscriptions s
        JOIN users u ON s.user_id = u.id
        JOIN packages p ON s.package_id = p.id
        WHERE s.id = $1`,
                [id]
            );

            if (result.rows.length === 0) {
                throw new NotFoundError('Subscription not found');
            }

            const sub = result.rows[0];

            // Check permission
            // Check permission
            // Allow super_admin, branch manager of correct branch, or the member themselves
            const isOwner = req.user.id === sub.user_id;
            const isBranchManager = req.user.role !== 'super_admin' && req.user.home_branch_id === sub.branch_id;

            if (req.user.role !== 'super_admin' && !isBranchManager && !isOwner) {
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
                    id: sub.user_id,
                    name: `${sub.first_name} ${sub.last_name}`,
                    email: sub.email,
                    phone: sub.phone,
                },
                package: {
                    id: sub.package_id,
                    name: sub.package_name,
                    price: parseFloat(sub.base_price),
                    durationDays: sub.duration_days,
                    description: sub.description,
                },
                startDate: sub.start_date,
                endDate: sub.end_date,
                status: sub.status,
                createdAt: sub.created_at,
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
     * Create subscription (assign package to member) with invoice and payment
     * POST /api/subscriptions
     */
    static async create(req, res) {
        const client = await pool.connect();
        try {
            await client.query('BEGIN');

            const {
                memberId,
                packageId,
                startDate,
                paymentMethod = 'cash',
                discountAmount = 0,
                transactionRef = '',
                paymentNotes = '',
                taxes = [] // Expecting array of { type: string, percentage: number }
            } = req.body;

            // Validation
            if (!memberId || !packageId) {
                throw new ValidationError('Member ID and Package ID are required');
            }

            if (!['cash', 'card', 'upi', 'bank_transfer'].includes(paymentMethod)) {
                throw new ValidationError('Invalid payment method');
            }

            // Get package details
            const packageResult = await client.query(
                'SELECT id, name, base_price, duration_days, branch_id FROM packages WHERE id = $1 AND status = true',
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
            const memberResult = await client.query(
                'SELECT id, home_branch_id, first_name, last_name FROM users WHERE id = $1 AND role = $2',
                [memberId, 'member']
            );

            if (memberResult.rows.length === 0) {
                throw new ValidationError('Member not found');
            }

            if (memberResult.rows[0].home_branch_id !== pkg.branch_id) {
                throw new ValidationError('Member and package must be from the same branch');
            }

            // Check for existing active or frozen subscription
            const existingSubCheck = await client.query(
                `SELECT id, status FROM subscriptions 
         WHERE user_id = $1 AND status IN ('active', 'frozen')`,
                [memberId]
            );

            if (existingSubCheck.rows.length > 0) {
                const status = existingSubCheck.rows[0].status;
                throw new ValidationError(
                    `Member already has ${status === 'active' ? 'an active' : 'a frozen'} subscription. ` +
                    `Please ${status === 'frozen' ? 'unfreeze or cancel' : 'cancel'} the existing subscription before assigning a new one.`
                );
            }

            // Calculate amounts
            const subtotal = parseFloat(pkg.base_price);
            const discount = parseFloat(discountAmount) || 0;

            // Calculate total tax
            let totalTaxAmount = 0;
            const processedTaxes = [];

            if (Array.isArray(taxes)) {
                taxes.forEach(tax => {
                    const pct = parseFloat(tax.percentage) || 0;
                    const amt = (subtotal * pct) / 100;
                    totalTaxAmount += amt;
                    processedTaxes.push({
                        type: tax.type,
                        percentage: pct,
                        amount: amt
                    });
                });
            }

            const totalAmount = subtotal + totalTaxAmount - discount;

            if (discount < 0 || discount > (subtotal + totalTaxAmount)) {
                throw new ValidationError('Invalid discount amount');
            }

            // Calculate dates
            const start = startDate ? new Date(startDate) : new Date();
            const end = new Date(start);
            end.setDate(end.getDate() + pkg.duration_days);

            // Generate unique invoice number (INV-YYYYMMDD-####)
            const today = new Date().toISOString().split('T')[0].replace(/-/g, '');
            const prefix = `INV-${today}`;

            const lastInvoiceResult = await client.query(
                `SELECT invoice_number FROM invoices 
                 WHERE invoice_number LIKE $1 
                 ORDER BY id DESC LIMIT 1`,
                [`${prefix}%`]
            );

            let sequence = 1;
            if (lastInvoiceResult.rows.length > 0) {
                const lastNumber = lastInvoiceResult.rows[0].invoice_number;
                sequence = parseInt(lastNumber.split('-')[2]) + 1;
            }

            const invoiceNumber = `${prefix}-${String(sequence).padStart(4, '0')}`;

            // Create subscription
            const subResult = await client.query(
                `INSERT INTO subscriptions (
          user_id, package_id, start_date, end_date, status
        ) VALUES ($1, $2, $3, $4, 'active')
        RETURNING id, user_id, package_id, start_date, end_date, status, created_at`,
                [memberId, packageId, start, end]
            );

            const subscription = subResult.rows[0];

            // Create invoice
            const invoiceResult = await client.query(
                `INSERT INTO invoices (
          invoice_number, user_id, subscription_id, 
          subtotal, tax_amount, discount_amount, total_amount, 
          paid_amount, status, generated_at, taxes
        ) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, CURRENT_TIMESTAMP, $10)
        RETURNING id, invoice_number, total_amount, paid_amount, status`,
                [
                    invoiceNumber,
                    memberId,
                    subscription.id,
                    subtotal,
                    totalTaxAmount,
                    discount,
                    totalAmount,
                    totalAmount, // paid_amount = total_amount (100% upfront)
                    'Paid',
                    JSON.stringify(processedTaxes)
                ]
            );

            const invoice = invoiceResult.rows[0];

            // Record payment
            await client.query(
                `INSERT INTO payments (
          invoice_id, amount, method, transaction_ref, paid_at
        ) VALUES ($1, $2, $3, $4, CURRENT_TIMESTAMP)`,
                [invoice.id, totalAmount, paymentMethod, transactionRef || null]
            );

            await client.query('COMMIT');

            return success(res, {
                subscription: {
                    id: subscription.id,
                    memberId: subscription.user_id,
                    memberName: `${memberResult.rows[0].first_name} ${memberResult.rows[0].last_name}`,
                    packageId: subscription.package_id,
                    packageName: pkg.name,
                    startDate: subscription.start_date,
                    endDate: subscription.end_date,
                    status: subscription.status,
                    createdAt: subscription.created_at,
                },
                invoice: {
                    id: invoice.id,
                    invoiceNumber: invoice.invoice_number,
                    subtotal: subtotal,
                    discount: discount,
                    totalAmount: parseFloat(invoice.total_amount),
                    paidAmount: parseFloat(invoice.paid_amount),
                    status: invoice.status,
                    paymentMethod: paymentMethod,
                    transactionRef: transactionRef
                }
            }, 'Subscription created and payment recorded successfully', 201);

            // Hook: Trigger Biometric Sync (Access Granted)
            try {
                const SubscriptionEnforcementService = require('../services/SubscriptionEnforcementService');

                // Get user code
                const userCodeRes = await client.query('SELECT university_code FROM users WHERE id = $1', [memberId]);
                const userCode = userCodeRes.rows[0]?.university_code || memberId.toString();

                // Find Branch Devices
                const bParams = [pkg.branch_id];
                // Note: user home branch should effectively be same due to validation above, but pkg.branch_id is safer source of truth for access

                const devices = await client.query(`
                        SELECT bd.*, brd.branch_id as associated_branch_id 
                        FROM biometric_devices bd
                        JOIN branch_devices brd ON bd.id = brd.device_id
                        WHERE brd.branch_id = $1 AND bd.is_active = true
                `, bParams);

                for (const dev of devices.rows) {
                    SubscriptionEnforcementService.enqueue({
                        type: 'sync',
                        userId: memberId,
                        userCode: userCode,
                        deviceId: dev.id,
                        branchId: dev.associated_branch_id
                    });
                    // Also ensure unblock
                    SubscriptionEnforcementService.enqueue({
                        type: 'unblock',
                        userId: memberId,
                        userCode: userCode,
                        deviceId: dev.id,
                        branchId: dev.associated_branch_id
                    });
                }
            } catch (e) {
                console.error('Auto-biometric hook error (sub create):', e);
            }

        } catch (err) {
            await client.query('ROLLBACK');
            if (err instanceof ValidationError || err instanceof ForbiddenError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Create subscription error:', err);
            return error(res, 'Failed to create subscription');
        } finally {
            client.release();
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
                `SELECT s.id, s.status, p.branch_id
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

            // Update subscription status and set frozen_start_date
            await pool.query(
                `UPDATE subscriptions 
                 SET status = 'frozen', 
                     frozen_start_date = CURRENT_DATE,
                     freeze_reason = $2,
                     updated_at = CURRENT_TIMESTAMP 
                 WHERE id = $1`,
                [id, reason || 'No reason provided']
            );

            // Log freeze in freeze history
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

            // Use DATE comparison to avoid timezone issues
            // Calculate days frozen using date difference, not timestamp difference
            const freezeDateStr = freeze.freeze_date;
            const freezeDate = new Date(freezeDateStr);
            const now = new Date();

            // Reset time to midnight for accurate day calculation
            const freezeDateOnly = new Date(freezeDate.getFullYear(), freezeDate.getMonth(), freezeDate.getDate());
            const nowDateOnly = new Date(now.getFullYear(), now.getMonth(), now.getDate());

            // Calculate difference in days
            const daysFrozen = Math.max(0, Math.ceil((nowDateOnly - freezeDateOnly) / (1000 * 60 * 60 * 24)));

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
         SET status = 'active', end_date = $1, frozen_end_date = CURRENT_DATE,
             updated_at = CURRENT_TIMESTAMP
         WHERE id = $2`,
                [newEndDate, id]
            );

            return success(res, {
                id,
                status: 'active',
                daysFrozen,
                newEndDate
            }, 'Subscription unfrozen successfully');

            // Hook: Trigger Biometric Sync (Access Restored)
            try {
                const SubscriptionEnforcementService = require('../services/SubscriptionEnforcementService');
                const userCodeRes = await pool.query('SELECT university_code FROM users WHERE id = $1', [sub.user_id]);
                const userCode = userCodeRes.rows[0]?.university_code || sub.user_id.toString();

                const devices = await pool.query(`
                        SELECT bd.*, brd.branch_id as associated_branch_id 
                        FROM biometric_devices bd
                        JOIN branch_devices brd ON bd.id = brd.device_id
                        WHERE brd.branch_id = $1 AND bd.is_active = true
                `, [sub.branch_id]);

                for (const dev of devices.rows) {
                    SubscriptionEnforcementService.enqueue({
                        type: 'sync', // Updates expiry date
                        userId: sub.user_id,
                        userCode: userCode,
                        deviceId: dev.id,
                        branchId: dev.associated_branch_id
                    });
                    SubscriptionEnforcementService.enqueue({
                        type: 'unblock',
                        userId: sub.user_id,
                        userCode: userCode,
                        deviceId: dev.id,
                        branchId: dev.associated_branch_id
                    });
                }
            } catch (e) {
                console.error('Auto-biometric hook error (unfreeze):', e);
            }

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
          p.name as package_name, p.base_price, p.duration_days, p.description
        FROM subscriptions s
        JOIN packages p ON s.package_id = p.id
        WHERE s.user_id = $1 AND s.status = 'active'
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
                    price: parseFloat(sub.base_price),
                    durationDays: sub.duration_days,
                    description: sub.description,
                },
                startDate: sub.start_date,
                endDate: sub.end_date,
                status: sub.status,
            });

        } catch (err) {
            console.error('Get member subscription error:', err);
            return error(res, 'Failed to fetch member subscription');
        }
    }

    /**
     * Renew subscription
     * POST /api/subscriptions/:id/renew
     */
    static async renew(req, res) {
        try {
            const { id } = req.params;
            const { paymentMethod = 'cash', discountAmount = 0 } = req.body;

            // Get subscription details
            const subResult = await pool.query(
                `SELECT s.id, s.user_id, s.package_id, s.end_date, s.status,
                        p.name as package_name, p.base_price, p.duration_days, p.branch_id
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

            // Calculate new dates
            const oldEndDate = new Date(sub.end_date);
            const newStartDate = oldEndDate > new Date() ? oldEndDate : new Date();
            const newEndDate = new Date(newStartDate);
            newEndDate.setDate(newEndDate.getDate() + sub.duration_days);

            const finalAmount = sub.base_price - discountAmount;

            // Create new subscription
            const renewResult = await pool.query(
                `INSERT INTO subscriptions (
                  user_id, package_id, start_date, end_date, status
                ) VALUES ($1, $2, $3, $4, 'active')
                RETURNING id, user_id, package_id, start_date, end_date, status, created_at`,
                [sub.user_id, sub.package_id, newStartDate, newEndDate]
            );

            const newSubscription = renewResult.rows[0];

            // Update old subscription to expired
            await pool.query(
                `UPDATE subscriptions SET status = 'expired' WHERE id = $1`,
                [id]
            );

            return success(res, {
                id: newSubscription.id,
                memberId: newSubscription.user_id,
                packageId: newSubscription.package_id,
                startDate: newSubscription.start_date,
                endDate: newSubscription.end_date,
                status: newSubscription.status,
                amount: finalAmount,
                createdAt: newSubscription.created_at,
            }, 'Subscription renewed successfully', 201);

            // Hook: Trigger Biometric Sync (Access Extended)
            try {
                const SubscriptionEnforcementService = require('../services/SubscriptionEnforcementService');
                const userCodeRes = await pool.query('SELECT university_code FROM users WHERE id = $1', [sub.user_id]);
                const userCode = userCodeRes.rows[0]?.university_code || sub.user_id.toString();

                const devices = await pool.query(`
                        SELECT bd.*, brd.branch_id as associated_branch_id 
                        FROM biometric_devices bd
                        JOIN branch_devices brd ON bd.id = brd.device_id
                        WHERE brd.branch_id = $1 AND bd.is_active = true
                `, [sub.branch_id]);

                for (const dev of devices.rows) {
                    SubscriptionEnforcementService.enqueue({
                        type: 'sync', // New expiry date
                        userId: sub.user_id,
                        userCode: userCode,
                        deviceId: dev.id,
                        branchId: dev.associated_branch_id
                    });
                    SubscriptionEnforcementService.enqueue({
                        type: 'unblock',
                        userId: sub.user_id,
                        userCode: userCode,
                        deviceId: dev.id,
                        branchId: dev.associated_branch_id
                    });
                }
            } catch (e) {
                console.error('Auto-biometric hook error (renew):', e);
            }

        } catch (err) {
            if (err instanceof NotFoundError || err instanceof ForbiddenError || err instanceof ValidationError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Renew subscription error:', err);
            return error(res, 'Failed to renew subscription');
        }
    }

    /**
     * Cancel subscription
     * DELETE /api/subscriptions/:id
     */
    static async cancel(req, res) {
        try {
            const { id } = req.params;
            const { reason = 'No reason provided' } = req.body;

            // Get subscription
            const subResult = await pool.query(
                `SELECT s.id, s.status, p.branch_id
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

            if (sub.status === 'cancelled') {
                throw new ValidationError('Subscription already cancelled');
            }

            // Update subscription to cancelled
            await pool.query(
                `UPDATE subscriptions 
                 SET status = 'cancelled'
                 WHERE id = $1`,
                [id]
            );

            return success(res, { id, status: 'cancelled', reason }, 'Subscription cancelled successfully');

        } catch (err) {
            if (err instanceof NotFoundError || err instanceof ForbiddenError || err instanceof ValidationError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Cancel subscription error:', err);
            return error(res, 'Failed to cancel subscription');
        }
    }
}

module.exports = SubscriptionController;
