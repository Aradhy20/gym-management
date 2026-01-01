const pool = require('../config/db');
const { success, error, paginated } = require('../utils/response');
const { ValidationError, NotFoundError, ForbiddenError } = require('../utils/errors');

class PaymentController {
    /**
     * Get all payments
     * GET /api/payments
     */
    static async getAll(req, res) {
        try {
            const { page = 1, limit = 10, branchId = '', memberId = '', startDate = '', endDate = '' } = req.query;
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

            // Member filter
            if (memberId) {
                const memberFilter = whereClause ? `AND p.member_id = $${paramIndex}` : `WHERE p.member_id = $${paramIndex}`;
                whereClause += memberFilter;
                queryParams.push(memberId);
                paramIndex++;
            }

            // Date range filter
            if (startDate) {
                const dateFilter = whereClause ? `AND p.payment_date >= $${paramIndex}` : `WHERE p.payment_date >= $${paramIndex}`;
                whereClause += dateFilter;
                queryParams.push(startDate);
                paramIndex++;
            }

            if (endDate) {
                const dateFilter = whereClause ? `AND p.payment_date <= $${paramIndex}` : `WHERE p.payment_date <= $${paramIndex}`;
                whereClause += dateFilter;
                queryParams.push(endDate);
                paramIndex++;
            }

            // Get total count
            const countQuery = `SELECT COUNT(*) FROM payments p ${whereClause}`;
            const countResult = await pool.query(countQuery, queryParams);
            const total = parseInt(countResult.rows[0].count);

            // Get payments with pagination
            queryParams.push(limit, offset);
            const paymentsQuery = `
        SELECT 
          p.id, p.member_id, p.subscription_id, p.amount, p.payment_date,
          p.payment_method, p.transaction_id, p.notes, p.created_at,
          u.first_name, u.last_name, u.email
        FROM payments p
        JOIN users u ON p.member_id = u.id
        ${whereClause}
        ORDER BY p.payment_date DESC
        LIMIT $${paramIndex} OFFSET $${paramIndex + 1}
      `;

            const payments = await pool.query(paymentsQuery, queryParams);

            return paginated(res, payments.rows.map(pay => ({
                id: pay.id,
                memberId: pay.member_id,
                memberName: `${pay.first_name} ${pay.last_name}`,
                memberEmail: pay.email,
                subscriptionId: pay.subscription_id,
                amount: parseFloat(pay.amount),
                paymentDate: pay.payment_date,
                paymentMethod: pay.payment_method,
                transactionId: pay.transaction_id,
                notes: pay.notes,
                createdAt: pay.created_at,
            })), {
                page: parseInt(page),
                limit: parseInt(limit),
                total,
            });

        } catch (err) {
            console.error('Get payments error:', err);
            return error(res, 'Failed to fetch payments');
        }
    }

    /**
     * Record payment
     * POST /api/payments
     */
    static async create(req, res) {
        try {
            const {
                memberId,
                subscriptionId,
                amount,
                paymentMethod,
                paymentDate,
                transactionId,
                notes,
            } = req.body;

            // Validation
            if (!memberId || !subscriptionId || !amount || !paymentMethod) {
                throw new ValidationError('Member ID, subscription ID, amount, and payment method are required');
            }

            if (amount <= 0) {
                throw new ValidationError('Amount must be greater than 0');
            }

            // Validate payment method
            const validMethods = ['cash', 'card', 'upi', 'net_banking', 'other'];
            if (!validMethods.includes(paymentMethod)) {
                throw new ValidationError('Invalid payment method');
            }

            // Get subscription details
            const subResult = await pool.query(
                `SELECT s.id, s.member_id, pkg.branch_id
         FROM subscriptions s
         JOIN packages pkg ON s.package_id = pkg.id
         WHERE s.id = $1`,
                [subscriptionId]
            );

            if (subResult.rows.length === 0) {
                throw new ValidationError('Subscription not found');
            }

            const sub = subResult.rows[0];

            // Check permission
            if (req.user.role !== 'super_admin' && req.user.home_branch_id !== sub.branch_id) {
                throw new ForbiddenError('Access denied');
            }

            // Verify member matches
            if (sub.member_id !== parseInt(memberId)) {
                throw new ValidationError('Member does not match subscription');
            }

            // Record payment
            const payDate = paymentDate ? new Date(paymentDate) : new Date();
            const result = await pool.query(
                `INSERT INTO payments (
          member_id, subscription_id, amount, payment_date, payment_method,
          transaction_id, notes, branch_id
        ) VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
        RETURNING id, amount, payment_date, payment_method, transaction_id, created_at`,
                [memberId, subscriptionId, amount, payDate, paymentMethod,
                    transactionId || null, notes || null, sub.branch_id]
            );

            const payment = result.rows[0];

            // Update subscription payment status
            await pool.query(
                `UPDATE subscriptions SET payment_status = 'paid', updated_at = CURRENT_TIMESTAMP WHERE id = $1`,
                [subscriptionId]
            );

            return success(res, {
                id: payment.id,
                amount: parseFloat(payment.amount),
                paymentDate: payment.payment_date,
                paymentMethod: payment.payment_method,
                transactionId: payment.transaction_id,
                createdAt: payment.created_at,
            }, 'Payment recorded successfully', 201);

        } catch (err) {
            if (err instanceof ValidationError || err instanceof ForbiddenError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Create payment error:', err);
            return error(res, 'Failed to record payment');
        }
    }

    /**
     * Generate invoice for subscription
     * POST /api/invoices/generate
     */
    static async generateInvoice(req, res) {
        try {
            const { subscriptionId } = req.body;

            if (!subscriptionId) {
                throw new ValidationError('Subscription ID is required');
            }

            // Get subscription details
            const subResult = await pool.query(
                `SELECT 
          s.id, s.member_id, s.start_date, s.end_date,
          u.first_name, u.last_name, u.email, u.phone,
          pkg.name as package_name, pkg.price, pkg.duration_months,
          pkg.branch_id, gb.name as branch_name
        FROM subscriptions s
        JOIN users u ON s.member_id = u.id
        JOIN packages pkg ON s.package_id = pkg.id
        JOIN gym_branches gb ON pkg.branch_id = gb.id
        WHERE s.id = $1`,
                [subscriptionId]
            );

            if (subResult.rows.length === 0) {
                throw new NotFoundError('Subscription not found');
            }

            const sub = subResult.rows[0];

            // Check permission
            if (req.user.role !== 'super_admin' && req.user.home_branch_id !== sub.branch_id) {
                throw new ForbiddenError('Access denied');
            }

            // Check if invoice already exists
            const existingInvoice = await pool.query(
                'SELECT id FROM invoices WHERE subscription_id = $1',
                [subscriptionId]
            );

            if (existingInvoice.rows.length > 0) {
                return success(res, {
                    invoiceId: existingInvoice.rows[0].id,
                    message: 'Invoice already exists',
                });
            }

            // Generate invoice number
            const invoiceNumber = `INV-${sub.branch_id}-${Date.now()}`;

            // Create invoice
            const invoiceResult = await pool.query(
                `INSERT INTO invoices (
          invoice_number, subscription_id, member_id, amount,
          issue_date, due_date, status, branch_id
        ) VALUES ($1, $2, $3, $4, CURRENT_DATE, CURRENT_DATE + INTERVAL '7 days', 'pending', $5)
        RETURNING id, invoice_number, amount, issue_date, due_date, status, created_at`,
                [invoiceNumber, subscriptionId, sub.member_id, sub.price, sub.branch_id]
            );

            const invoice = invoiceResult.rows[0];

            return success(res, {
                id: invoice.id,
                invoiceNumber: invoice.invoice_number,
                subscriptionId,
                member: {
                    id: sub.member_id,
                    name: `${sub.first_name} ${sub.last_name}`,
                    email: sub.email,
                    phone: sub.phone,
                },
                package: {
                    name: sub.package_name,
                    price: parseFloat(sub.price),
                    durationMonths: sub.duration_months,
                },
                branch: {
                    name: sub.branch_name,
                },
                amount: parseFloat(invoice.amount),
                issueDate: invoice.issue_date,
                dueDate: invoice.due_date,
                status: invoice.status,
                createdAt: invoice.created_at,
            }, 'Invoice generated successfully', 201);

        } catch (err) {
            if (err instanceof ValidationError || err instanceof NotFoundError || err instanceof ForbiddenError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Generate invoice error:', err);
            return error(res, 'Failed to generate invoice');
        }
    }

    /**
     * Get all invoices
     * GET /api/invoices
     */
    static async getAllInvoices(req, res) {
        try {
            const {
                page = 1,
                limit = 10,
                status = '',
                startDate = '',
                endDate = '',
                search = '',
                sortBy = 'newest'
            } = req.query;

            const offset = (page - 1) * limit;
            const queryParams = [];
            let paramIndex = 1;
            let whereClause = '';

            // Scoped access control
            if (req.user.permissions.includes('data.access_all')) {
                // Super admin can filter by branch if provided
                if (req.query.branchId) {
                    whereClause = `WHERE i.branch_id = $${paramIndex}`;
                    queryParams.push(parseInt(req.query.branchId));
                    paramIndex++;
                }
            } else if (req.user.permissions.includes('branch.read')) {
                // Branch manager sees invoices of users in their branch
                whereClause = `WHERE u.home_branch_id = $${paramIndex}`;
                queryParams.push(req.user.home_branch_id);
                paramIndex++;
            } else {
                // Members see only their own invoices
                whereClause = `WHERE i.user_id = $${paramIndex}`;
                queryParams.push(req.user.id);
                paramIndex++;
            }

            // Status filter
            if (status) {
                const prefix = whereClause ? ' AND' : 'WHERE';
                whereClause += `${prefix} i.status = $${paramIndex}`;
                queryParams.push(status);
                paramIndex++;
            }

            // Date range filter
            if (startDate) {
                const prefix = whereClause ? ' AND' : 'WHERE';
                whereClause += `${prefix} i.generated_at >= $${paramIndex}`;
                queryParams.push(startDate);
                paramIndex++;
            }

            if (endDate) {
                const prefix = whereClause ? ' AND' : 'WHERE';
                whereClause += `${prefix} i.generated_at <= $${paramIndex}`;
                queryParams.push(endDate);
                paramIndex++;
            }

            // Search filter (invoice number or user name)
            if (search) {
                const prefix = whereClause ? ' AND' : 'WHERE';
                whereClause += `${prefix} (i.invoice_number ILIKE $${paramIndex} OR u.first_name ILIKE $${paramIndex} OR u.last_name ILIKE $${paramIndex})`;
                queryParams.push(`%${search}%`);
                paramIndex++;
            }

            // Sort order
            const orderBy = sortBy === 'oldest' ? 'ASC' : 'DESC';

            // Get total count
            const countQuery = `
                SELECT COUNT(*) 
                FROM invoices i
                JOIN users u ON i.user_id = u.id
                ${whereClause}
            `;
            const countResult = await pool.query(countQuery, queryParams);
            const total = parseInt(countResult.rows[0].count);

            // Get invoices
            const paginatedParams = [...queryParams, limit, offset];
            const invoicesQuery = `
                SELECT 
                    i.id, i.invoice_number, i.total_amount, i.paid_amount, 
                    i.status, i.generated_at, i.due_amount,
                    u.first_name, u.last_name, u.email,
                    gb.name as branch_name
                FROM invoices i
                JOIN users u ON i.user_id = u.id
                JOIN subscriptions s ON i.subscription_id = s.id
                JOIN packages pkg ON s.package_id = pkg.id
                JOIN gym_branches gb ON pkg.branch_id = gb.id
                ${whereClause}
                ORDER BY i.generated_at ${orderBy}
                LIMIT $${paramIndex} OFFSET $${paramIndex + 1}
            `;

            const invoices = await pool.query(invoicesQuery, paginatedParams);

            const totalPages = Math.ceil(total / limit);
            const currentPage = parseInt(page);

            return paginated(res, invoices.rows.map(inv => ({
                id: inv.id,
                invoiceNumber: inv.invoice_number,
                memberName: `${inv.first_name} ${inv.last_name}`,
                email: inv.email,
                branchName: inv.branch_name,
                totalAmount: parseFloat(inv.total_amount),
                paidAmount: parseFloat(inv.paid_amount),
                dueAmount: parseFloat(inv.due_amount),
                status: inv.status,
                generatedAt: inv.generated_at,
            })), {
                page: currentPage,
                limit: parseInt(limit),
                total,
                totalPages,
                hasNextPage: currentPage < totalPages,
                hasPreviousPage: currentPage > 1,
            });

        } catch (err) {
            console.error('Get all invoices error:', err);
            return error(res, 'Failed to fetch invoices');
        }
    }

    /**
     * Get invoice by ID
     * GET /api/invoices/:id
     */
    static async getInvoice(req, res) {
        try {
            const { id } = req.params;

            // Fetch invoice with all related data
            const result = await pool.query(
                `SELECT 
                    i.id, i.invoice_number, i.subscription_id, i.user_id,
                    i.subtotal, i.tax_amount, i.discount_amount, i.total_amount, i.taxes, 
                    i.paid_amount, i.due_amount, i.status, i.generated_at,
                    u.first_name, u.last_name, u.email, u.phone, u.address,
                    u.home_branch_id,
                    s.start_date, s.end_date, s.status as subscription_status,
                    pkg.id as package_id, pkg.name as package_name, 
                    pkg.duration_days, pkg.base_price as package_price,
                    gb.name as branch_name, gb.address as branch_address, 
                    gb.phone as branch_phone, gb.email as branch_email
                FROM invoices i
                JOIN users u ON i.user_id = u.id
                JOIN subscriptions s ON i.subscription_id = s.id
                JOIN packages pkg ON s.package_id = pkg.id
                JOIN gym_branches gb ON pkg.branch_id = gb.id
                WHERE i.id = $1`,
                [id]
            );

            if (result.rows.length === 0) {
                throw new NotFoundError('Invoice not found');
            }

            const inv = result.rows[0];

            // Check permission

            // Check permissions for access
            const hasSuperAccess = req.user.permissions.includes('data.access_all');
            const hasBranchAccess = req.user.permissions.includes('branch.read') && req.user.home_branch_id === inv.home_branch_id;
            const isOwner = req.user.id === inv.user_id;

            if (!hasSuperAccess && !hasBranchAccess && !isOwner) {
                throw new ForbiddenError('Access denied');
            }

            // Fetch payment history for this invoice
            const paymentsResult = await pool.query(
                `SELECT id, amount, method, transaction_ref, paid_at
                 FROM payments
                 WHERE invoice_id = $1
                 ORDER BY paid_at DESC`,
                [id]
            );

            return success(res, {
                id: inv.id,
                invoiceNumber: inv.invoice_number,
                subscriptionId: inv.subscription_id,
                generatedAt: inv.generated_at,
                status: inv.status,
                member: {
                    id: inv.user_id,
                    firstName: inv.first_name,
                    lastName: inv.last_name,
                    name: `${inv.first_name} ${inv.last_name}`,
                    email: inv.email,
                    phone: inv.phone,
                    address: inv.address,
                },
                subscription: {
                    id: inv.subscription_id,
                    startDate: inv.start_date,
                    endDate: inv.end_date,
                    status: inv.subscription_status,
                },
                package: {
                    id: inv.package_id,
                    name: inv.package_name,
                    durationDays: inv.duration_days,
                    basePrice: parseFloat(inv.package_price),
                },
                branch: {
                    name: inv.branch_name,
                    address: inv.branch_address,
                    phone: inv.branch_phone,
                    email: inv.branch_email,
                },
                amounts: {
                    subtotal: parseFloat(inv.subtotal),
                    taxAmount: parseFloat(inv.tax_amount),
                    discountAmount: parseFloat(inv.discount_amount),
                    totalAmount: parseFloat(inv.total_amount),
                    paidAmount: parseFloat(inv.paid_amount),
                    dueAmount: parseFloat(inv.due_amount),
                    taxes: inv.taxes || [], // Return taxes array
                },
                payments: paymentsResult.rows.map(p => ({
                    id: p.id,
                    amount: parseFloat(p.amount),
                    method: p.method,
                    transactionRef: p.transaction_ref,
                    paidAt: p.paid_at,
                })),
            });

        } catch (err) {
            if (err instanceof NotFoundError || err instanceof ForbiddenError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Get invoice error:', err);
            return error(res, 'Failed to fetch invoice');
        }
    }

    /**
     * Get revenue report
     * GET /api/reports/revenue
     */
    static async getRevenueReport(req, res) {
        try {
            const { branchId = '', startDate = '', endDate = '' } = req.query;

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

            // Date range filter
            if (startDate) {
                const filter = whereClause ? `AND p.payment_date >= $${paramIndex}` : `WHERE p.payment_date >= $${paramIndex}`;
                whereClause += filter;
                queryParams.push(startDate);
                paramIndex++;
            }

            if (endDate) {
                const filter = whereClause ? `AND p.payment_date <= $${paramIndex}` : `WHERE p.payment_date <= $${paramIndex}`;
                whereClause += filter;
                queryParams.push(endDate);
                paramIndex++;
            }

            const revenueQuery = `
        SELECT 
          COUNT(*) as total_payments,
          SUM(p.amount) as total_revenue,
          AVG(p.amount) as average_payment,
          p.payment_method,
          COUNT(CASE WHEN p.payment_method = 'cash' THEN 1 END) as cash_count,
          SUM(CASE WHEN p.payment_method = 'cash' THEN p.amount ELSE 0 END) as cash_revenue,
          COUNT(CASE WHEN p.payment_method = 'card' THEN 1 END) as card_count,
          SUM(CASE WHEN p.payment_method = 'card' THEN p.amount ELSE 0 END) as card_revenue,
          COUNT(CASE WHEN p.payment_method = 'upi' THEN 1 END) as upi_count,
          SUM(CASE WHEN p.payment_method = 'upi' THEN p.amount ELSE 0 END) as upi_revenue
        FROM payments p
        ${whereClause}
        GROUP BY p.payment_method
      `;

            const result = await pool.query(revenueQuery, queryParams);

            let totalRevenue = 0;
            let totalPayments = 0;
            const byMethod = {};

            result.rows.forEach(row => {
                totalRevenue += parseFloat(row.total_revenue || 0);
                totalPayments += parseInt(row.total_payments || 0);

                if (row.payment_method) {
                    byMethod[row.payment_method] = {
                        count: parseInt(row.total_payments),
                        revenue: parseFloat(row.total_revenue),
                    };
                }
            });

            return success(res, {
                totalRevenue,
                totalPayments,
                averagePayment: totalPayments > 0 ? totalRevenue / totalPayments : 0,
                byPaymentMethod: byMethod,
            });

        } catch (err) {
            console.error('Get revenue report error:', err);
            return error(res, 'Failed to fetch revenue report');
        }
    }
}

module.exports = PaymentController;
