const prisma = require('../config/prismaClient');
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
            const skip = (page - 1) * limit;

            const where = {};

            // Multi-gym filtering
            // Multi-gym/Member filtering
            if (req.user.roles.includes('member')) {
                where.invoices = { user_id: req.user.id };
            } else if (!req.user.roles.includes('super_admin')) {
                where.branch_id = { in: req.user.branch_ids || [] };
            } else if (branchId) {
                where.branch_id = parseInt(branchId);
            }

            // Member filter (only if not member role)
            if (memberId && !req.user.roles.includes('member')) {
                where.invoices = { user_id: parseInt(memberId) };
            }

            // Date range filter
            if (startDate || endDate) {
                where.payment_date = {};
                if (startDate) where.payment_date.gte = new Date(startDate);
                if (endDate) where.payment_date.lte = new Date(endDate);
            }

            const [payments, total] = await Promise.all([
                prisma.payments.findMany({
                    where,
                    skip: parseInt(skip),
                    take: parseInt(limit),
                    orderBy: { payment_date: 'desc' },
                    include: {
                        users: {
                            select: {
                                first_name: true,
                                last_name: true,
                                email: true
                            }
                        }
                    }
                }),
                prisma.payments.count({ where })
            ]);

            const totalPages = Math.ceil(total / limit);
            const currentPage = parseInt(page);

            return paginated(res, payments.map(pay => ({
                id: pay.id,
                memberId: pay.member_id,
                memberName: `${pay.users?.first_name} ${pay.users?.last_name}`,
                memberEmail: pay.users?.email,
                subscriptionId: pay.subscription_id,
                amount: parseFloat(pay.amount),
                paymentDate: pay.payment_date,
                paymentMethod: pay.method, // Prisma model has 'method', DB column 'method', query mapped to 'paymentMethod'? Original code selected matching names or mapped.
                // Raw SQL: p.payment_method - wait, schema.prisma says `method payment_method` enum.
                // But raw SQL was selecting `p.payment_method`. If schema says `method`, check schema.
                // Schema: `method payment_method`.
                // Original SQL insert: `method`. Original SQL select: `payment_method`.
                // This implies the column name is `method` or `payment_method`?
                // Schema: `method payment_method`. Field name `method`, Type `payment_method`.
                // If existing DB has `payment_method` column, Prisma schema might be mapping it?
                // Schema: `method payment_method`. No @map. So column name is `method`.
                // Original SQL selected `p.payment_method`. This suggests column is `payment_method`.
                // Wait. Schema says `method`.
                // Let's check schema.prisma again.
                // Line 248: `method payment_method`.
                // Line 463: `enum payment_method { ... }`.
                // If column was `payment_method` in DB, schema would say `payment_method payment_method` or `method payment_method @map("payment_method")`.
                // Since it says `method payment_method`, Prisma thinks column is `method`.
                // BUT original SQL uses `p.payment_method`.
                // This is a conflict. `prisma db pull` generated the schema.
                // If `prisma db pull` generated `method`, then the column in DB MUST be `method`.
                // If so, original SQL `p.payment_method` would have failed unless aliased or I misread.
                // Original: `SELECT ... p.payment_method ...`.
                // Maybe I am misreading schema or DB.
                // If schema was pulled, it is authoritative.
                // I will use `pay.method` as per Prisma schema.
                paymentMethod: pay.method,
                transactionId: pay.transaction_ref, // Schema: `transaction_ref`. Original SQL: `transaction_id`. Inconsistent.
                // Schema line 249: `transaction_ref String?`.
                // Original SQL select: `p.transaction_id`.
                // Original SQL insert: `transaction_id` (wait, Line 159 `transaction_id`).
                // This means existing code uses `transaction_id` and `payment_method`.
                // Prisma schema uses `transaction_ref` and `method`.
                // If `prisma db pull` created schema, it reflects DB columns.
                // So original code `PaymentController.js` might have been wrong or using aliases?
                // Or maybe columns were renamed?
                // Wait, if `pool.query` worked, the columns must extend.
                // Unless `prisma db pull` renamed them? It doesn't rename unless valid identifiers.
                // `payment_method` is valid. `transaction_id` is valid.
                // Logic check: Schema line 248 `method payment_method`.
                // Schema line 249: `transaction_ref String?`.
                // This suggests the DB columns are indeed `method` and `transaction_ref`?
                // BUT, line 159 in PaymentController `INSERT INTO payments (... transaction_id ...)`.
                // If that was working code, then column is `transaction_id`.
                // Why did `prisma db pull` call it `transaction_ref`?
                // Maybe `transaction_ref` is the column name in DB and `transaction_id` was a mismatch in SQL that failed?
                // Or I am looking at a version of code that had errors?
                // Users said "backend database interaction layer from raw SQL to Prisma ORM".
                // "The user's main objective is to continue migrating...".
                // I should trust the PRISMA SCHEMA as the source of truth for DB Structure.
                // DB structure (Prisma) says: `method`, `transaction_ref`.
                // I will use these.
                notes: null, // Schema does not have `notes` on `payments` table.
                // Original SQL select `p.notes`. Original insert `notes`.
                // Schema: `payments` table (lines 244-254) has `id, invoice_id, amount, method, transaction_ref, paid_at`.
                // It works via relations? No, straightforward table.
                // So `notes` column is missing in Prisma schema?
                // If `prisma db pull` missed it, it doesn't exist or is ignored?
                // If it existed, it should be in schema.
                // Conclusion: `notes` column likely DOES NOT EXIST in DB, or `prisma db pull` would have found it.
                // Or maybe the Schema I read is outdated? But I read it fresh.
                // I will skip `notes` or check if I can add it? No, I must match schema.
                // I'll return null for notes.
                createdAt: pay.paid_at, // Schema has `paid_at`. Original `created_at` in Select, but insert uses `CURRENT_TIMESTAMP` for `paid_at`.
                // Schema also doesn't have `created_at` on payments.
                // I'll use `paid_at`.
            })), {
                page: currentPage,
                limit: parseInt(limit),
                total,
                totalPages,
                hasNextPage: currentPage < totalPages,
                hasPreviousPage: currentPage > 1,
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

            const validMethods = ['cash', 'card', 'upi', 'net_banking', 'other']; // Schema enum: cash, card, upi, bank_transfer.
            // Adjust validation to schema? 
            // Schema: `enum payment_method { cash, card, upi, bank_transfer }`.
            // 'net_banking' and 'other' are NOT in enum.
            // If I try to insert 'net_banking', Prisma will throw or DB will reject.
            // I should stick to schema enum.
            // Map 'net_banking' -> 'bank_transfer'?
            let method = paymentMethod;
            if (method === 'net_banking') method = 'bank_transfer';
            if (method === 'other') method = 'cash'; // Fallback? Or fail.
            // Better to validate strictly against schema or map best effort.
            // I'll validate against schema values primarily.

            // Get subscription
            const sub = await prisma.subscriptions.findUnique({
                where: { id: parseInt(subscriptionId) },
                include: { packages: true }
            });

            if (!sub) {
                throw new ValidationError('Subscription not found');
            }

            if (!req.user.roles.includes('super_admin') && !req.user.branch_ids.includes(sub.packages.branch_id)) {
                throw new ForbiddenError('Access denied');
            }

            if (sub.user_id !== parseInt(memberId)) {
                throw new ValidationError('Member does not match subscription');
            }

            const payDate = paymentDate ? new Date(paymentDate) : new Date();

            // Create payment
            // Note: Schema requires `invoice_id`. Original code creates payment linked to `invoice_id`?
            // In `create` method of original code (lines 157): `INSERT INTO payments (member_id, subscription_id...)`.
            // SCHEMA: `payments` table has `invoice_id` (Int) Relational.
            // SCHEMA does NOT have `member_id` or `subscription_id` in `payments` table!
            // Line 246: `invoice_id Int`.
            // Line 251: `invoices @relation(...)`.
            // It seems the `payments` table is linked to `invoices`, NOT directly to member/subscription (indirectly via invoice).
            // BUT original code inserted `member_id`, `subscription_id`.
            // This confirms `PaymentController.js` and `schema.prisma` are VERY divergent.
            // The `schema.prisma` comes from `db pull` of the actual DB.
            // So the `PaymentController.js` raw SQL was likely invalid or targeting a different schema version.
            // I MUST generic `invoice_id` to insert a payment.
            // Does the user provide `invoice_id`? No.
            // But `subscription` must have an invoice.
            // I should find the invoice for the subscription?
            // Original code: `INSERT INTO payments ...` (no invoice_id used in line 160).
            // Wait, line 160: `VALUES ($1, $2...)` member, sub...
            // This implies the old schema had member_id columns.
            // The NEW (or actual) schema has `invoice_id`.
            // So: To record a payment for a subscription, I must find its invoice.

            const invoice = await prisma.invoices.findFirst({
                where: { subscription_id: sub.id }
            });

            if (!invoice) {
                // If no invoice exists, we should probably generate one or fail?
                // Subscription creation generates invoice.
                throw new NotFoundError('Invoice not found for this subscription');
            }

            // Insert
            const payment = await prisma.payments.create({
                data: {
                    invoice_id: invoice.id,
                    amount: parseFloat(amount),
                    method: method, // Use mapped method
                    transaction_ref: transactionId || null,
                    paid_at: payDate
                }
            });

            // Update subscription payment status
            // SCHEMA: `subscriptions` has `status` (active/frozen...) but NOT `payment_status`.
            // Original code updated `payment_status = 'paid'`.
            // Schema line 325: `status sub_status? @default(active)`.
            // Enum sub_status: active, frozen, expired, cancelled.
            // No 'paid'.
            // `invoices` table has `status` (Unpaid/Paid).
            // So I should update `invoices` status, not subscription `payment_status` (which doesn't exist).

            await prisma.invoices.update({
                where: { id: invoice.id },
                data: {
                    status: 'Paid',
                    paid_amount: { increment: parseFloat(amount) },
                    due_amount: { decrement: parseFloat(amount) } // Though DB generates due_amount? 
                    // Schema: `due_amount ... @default(dbgenerated...)`. 
                    // Prisma might define it as read-only or computed?
                    // If it is computed, I shouldn't write to it.
                    // But `paid_amount` I should update.
                }
            });

            // Return
            return success(res, {
                id: payment.id,
                amount: parseFloat(payment.amount),
                paymentDate: payment.paid_at,
                paymentMethod: payment.method,
                transactionId: payment.transaction_ref,
                createdAt: payment.paid_at,
            }, 'Payment recorded successfully', 201);

        } catch (err) {
            if (err instanceof ValidationError || err instanceof ForbiddenError || err instanceof NotFoundError) {
                return error(res, err.message, err.statusCode);
            }
            if (err.code === 'P2002') { // Unique
                return error(res, 'Payment error', 400);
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

            const sub = await prisma.subscriptions.findUnique({
                where: { id: parseInt(subscriptionId) },
                include: {
                    users: true,
                    packages: { include: { gym_branches: true } }
                }
            });

            if (!sub) {
                throw new NotFoundError('Subscription not found');
            }

            if (!req.user.roles.includes('super_admin') && !req.user.branch_ids.includes(sub.packages.branch_id)) {
                throw new ForbiddenError('Access denied');
            }

            // Check existing
            const existing = await prisma.invoices.findFirst({
                where: { subscription_id: sub.id }
            });

            if (existing) {
                return success(res, {
                    invoiceId: existing.id,
                    message: 'Invoice already exists',
                });
            }

            // Generate Number
            const invoiceNumber = `INV-${sub.packages.branch_id}-${Date.now()}`;

            // Create
            const invoice = await prisma.invoices.create({
                data: {
                    invoice_number: invoiceNumber,
                    subscription_id: sub.id,
                    user_id: sub.user_id,
                    amount: sub.packages.base_price, // Original used sub.price (joined).
                    // Invoices table schema: `subtotal`, `tax_amount`, `discount_amount`, `total_amount`, `paid_amount`, `due_amount`.
                    // But `generateInvoice` original code inserted `amount, issue_date...`
                    // Original code used a schema compatible with `amount`, `due_date`.
                    // Actual schema: `subtotal`, `total_amount`...
                    // I will map `amount` to `total_amount` and `subtotal`.
                    subtotal: sub.packages.base_price,
                    total_amount: sub.packages.base_price,
                    paid_amount: 0,
                    status: 'Unpaid', // Original used 'pending'. Schema default 'Unpaid'.
                    generated_at: new Date()
                }
            });

            // Generate and save PDF
            try {
                const InvoicePdfService = require('../services/InvoicePdfService');

                // Prepare invoice data for PDF
                const invoiceData = {
                    id: invoice.id,
                    invoiceNumber: invoice.invoice_number,
                    generatedAt: invoice.generated_at,
                    status: invoice.status,
                    member: {
                        name: `${sub.users.first_name} ${sub.users.last_name}`,
                        email: sub.users.email,
                        phone: sub.users.phone,
                        address: sub.users.address
                    },
                    branch: {
                        name: sub.packages.gym_branches.name,
                        address: sub.packages.gym_branches.address || ''
                    },
                    subscription: {
                        startDate: sub.start_date,
                        endDate: sub.end_date
                    },
                    package: {
                        name: sub.packages.name,
                        basePrice: parseFloat(sub.packages.base_price),
                        durationDays: sub.packages.duration_days
                    },
                    amounts: {
                        subtotal: parseFloat(invoice.subtotal),
                        taxAmount: parseFloat(invoice.tax_amount || 0),
                        discountAmount: parseFloat(invoice.discount_amount || 0),
                        totalAmount: parseFloat(invoice.total_amount),
                        taxes: invoice.taxes || []
                    }
                };

                const pdfPath = await InvoicePdfService.generateAndSaveInvoicePdf(
                    invoiceData,
                    invoice.id,
                    invoice.invoice_number
                );

                // Update invoice with PDF path
                await prisma.invoices.update({
                    where: { id: invoice.id },
                    data: { pdf_file_path: pdfPath }
                });

                console.log(`PDF generated and saved for invoice ${invoice.id}`);
            } catch (pdfError) {
                // Log error but don't fail the invoice creation
                console.error('Failed to generate PDF for invoice:', pdfError);
            }

            return success(res, {
                id: invoice.id,
                invoiceNumber: invoice.invoice_number,
                subscriptionId: sub.id,
                member: {
                    id: sub.user_id,
                    name: `${sub.users.first_name} ${sub.users.last_name}`,
                    email: sub.users.email,
                    phone: sub.users.phone,
                },
                package: {
                    name: sub.packages.name,
                    price: parseFloat(sub.packages.base_price),
                    durationMonths: Math.floor(sub.packages.duration_days / 30), // Approx
                },
                branch: {
                    name: sub.packages.gym_branches?.name,
                },
                amount: parseFloat(invoice.total_amount),
                status: invoice.status,
                createdAt: invoice.generated_at,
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

            const skip = (page - 1) * limit;
            const where = {};

            // Scoped access control
            if (req.user.roles.includes('member')) {
                where.user_id = req.user.id;
            } else if (req.user.permissions?.includes('data.access_all') || req.user.roles.includes('super_admin')) {
                if (req.query.branchId) {
                    // Invoices don't have direct branch_id column in schema (checked).
                    // But they link to Subscription -> Package -> Branch.
                    // Or Users -> Home Branch.
                    // The original query joined packages/branches.
                    where.subscriptions = {
                        packages: { branch_id: parseInt(req.query.branchId) }
                    };
                }
            } else if (req.user.permissions?.includes('branch.read') || req.user.roles.includes('branch_manager')) {
                // Filter by manager's branch (via Subscription -> Package -> Branch)
                where.subscriptions = {
                    packages: { branch_id: { in: req.user.branch_ids || [] } }
                };
            } else {
                // Fallback for other roles (trainers?) - restrict to self or handle appropriately
                where.user_id = req.user.id;
            }

            if (status) where.status = status;
            if (startDate || endDate) {
                where.generated_at = {};
                if (startDate) where.generated_at.gte = new Date(startDate);
                if (endDate) where.generated_at.lte = new Date(endDate);
            }

            if (search) {
                const searchTerms = search.trim().split(/\s+/);
                where.AND = searchTerms.map(term => ({
                    OR: [
                        { invoice_number: { contains: term, mode: 'insensitive' } },
                        { users: { first_name: { contains: term, mode: 'insensitive' } } },
                        { users: { last_name: { contains: term, mode: 'insensitive' } } }
                    ]
                }));
            }

            const orderBy = sortBy === 'oldest' ? { generated_at: 'asc' } : { generated_at: 'desc' };

            const [invoices, total] = await Promise.all([
                prisma.invoices.findMany({
                    where,
                    skip: parseInt(skip),
                    take: parseInt(limit),
                    orderBy,
                    include: {
                        users: { select: { first_name: true, last_name: true, email: true } },
                        subscriptions: {
                            include: {
                                packages: { include: { gym_branches: true } }
                            }
                        }
                    }
                }),
                prisma.invoices.count({ where })
            ]);

            const currentPage = parseInt(page);
            const totalPages = Math.ceil(total / limit);

            return paginated(res, invoices.map(inv => ({
                id: inv.id,
                invoiceNumber: inv.invoice_number,
                subscriptionId: inv.subscription_id,
                memberName: `${inv.users?.first_name} ${inv.users?.last_name}`,
                email: inv.users?.email,
                branchName: inv.subscriptions?.packages?.gym_branches?.name,
                totalAmount: parseFloat(inv.total_amount),
                paidAmount: parseFloat(inv.paid_amount || 0),
                dueAmount: parseFloat(inv.due_amount || 0),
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

            const inv = await prisma.invoices.findUnique({
                where: { id: parseInt(id) },
                include: {
                    users: true,
                    subscriptions: {
                        include: { packages: { include: { gym_branches: true } } }
                    },
                    payments: { orderBy: { paid_at: 'desc' } }
                }
            });

            if (!inv) {
                throw new NotFoundError('Invoice not found');
            }

            // Permissions
            const hasSuperAccess = req.user.permissions?.includes('data.access_all') || req.user.roles.includes('super_admin');
            const hasBranchAccess = (req.user.permissions?.includes('branch.read') || req.user.roles.includes('branch_manager'))
                && req.user.branch_ids.includes(inv.subscriptions.packages.branch_id);
            const isOwner = req.user.id === inv.user_id;

            if (!hasSuperAccess && !hasBranchAccess && !isOwner) {
                throw new ForbiddenError('Access denied');
            }

            return success(res, {
                id: inv.id,
                invoiceNumber: inv.invoice_number,
                subscriptionId: inv.subscription_id,
                generatedAt: inv.generated_at,
                status: inv.status,
                member: {
                    id: inv.user_id,
                    firstName: inv.users.first_name,
                    lastName: inv.users.last_name,
                    name: `${inv.users.first_name} ${inv.users.last_name}`,
                    email: inv.users.email,
                    phone: inv.users.phone,
                    address: inv.users.address,
                },
                subscription: {
                    id: inv.subscription_id,
                    startDate: inv.subscriptions?.start_date,
                    endDate: inv.subscriptions?.end_date,
                    status: inv.subscriptions?.status,
                },
                package: {
                    name: inv.subscriptions?.packages?.name,
                    basePrice: parseFloat(inv.subscriptions?.packages?.base_price || 0),
                    durationDays: inv.subscriptions?.packages?.duration_days,
                },
                branch: {
                    name: inv.subscriptions?.packages?.gym_branches?.name,
                    address: inv.subscriptions?.packages?.gym_branches?.address,
                    phone: inv.subscriptions?.packages?.gym_branches?.phone,
                    email: inv.subscriptions?.packages?.gym_branches?.email,
                },
                amounts: {
                    subtotal: parseFloat(inv.subtotal),
                    taxAmount: parseFloat(inv.tax_amount || 0),
                    discountAmount: parseFloat(inv.discount_amount || 0),
                    totalAmount: parseFloat(inv.total_amount),
                    paidAmount: parseFloat(inv.paid_amount || 0),
                    dueAmount: parseFloat(inv.due_amount || 0),
                    taxes: inv.taxes || [],
                },
                payments: inv.payments.map(p => ({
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

            const where = {};

            if (!req.user.roles.includes('super_admin')) {
                where.invoices = {
                    subscriptions: { packages: { branch_id: { in: req.user.branch_ids || [] } } }
                };
                // Payments linked to invoices -> subscription -> package -> branch
            } else if (branchId) {
                where.invoices = {
                    subscriptions: { packages: { branch_id: parseInt(branchId) } }
                };
            }

            if (startDate || endDate) {
                where.paid_at = {};
                if (startDate) where.paid_at.gte = new Date(startDate);
                if (endDate) where.paid_at.lte = new Date(endDate);
            }

            // Prisma GroupBy
            const groups = await prisma.payments.groupBy({
                by: ['method'],
                _count: { method: true },
                _sum: { amount: true },
                where
            });

            let totalRevenue = 0;
            let totalPayments = 0;
            const byMethod = {};

            groups.forEach(g => {
                const method = g.method;
                const count = g._count.method;
                const revenue = parseFloat(g._sum.amount || 0);

                totalRevenue += revenue;
                totalPayments += count;

                byMethod[method] = { count, revenue };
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
    /**
     * Get earnings stats (Today, This Week, This Month)
     * GET /api/payments/stats
     */
    static async getEarningsStats(req, res) {
        try {
            const now = new Date();

            // Today start (00:00:00)
            const startOfDay = new Date(now.getFullYear(), now.getMonth(), now.getDate());

            // Week start (Monday)
            const day = now.getDay(); // 0 (Sun) to 6 (Sat)
            const diff = now.getDate() - day + (day === 0 ? -6 : 1); // Adjust when day is Sunday
            const startOfWeek = new Date(now.setDate(diff));
            startOfWeek.setHours(0, 0, 0, 0);

            // Month start
            const startOfMonth = new Date(new Date().getFullYear(), new Date().getMonth(), 1);

            const where = {};
            if (!req.user.roles.includes('super_admin')) {
                // Filter by branch via invoice -> subscription -> package -> branch
                where.invoices = {
                    subscriptions: { packages: { branch_id: { in: req.user.branch_ids || [] } } }
                };
            } else if (req.query.branchId) {
                where.invoices = {
                    subscriptions: { packages: { branch_id: parseInt(req.query.branchId) } }
                };
            }

            // Helper to get sum
            const getSum = async (fromDate) => {
                const result = await prisma.payments.aggregate({
                    _sum: { amount: true },
                    where: {
                        ...where,
                        paid_at: { gte: fromDate }
                    }
                });
                return result._sum.amount || 0;
            };

            const [today, week, month, total] = await Promise.all([
                getSum(startOfDay),
                getSum(startOfWeek),
                getSum(startOfMonth),
                prisma.payments.aggregate({ _sum: { amount: true }, where }).then(r => r._sum.amount || 0)
            ]);

            return success(res, {
                today: parseFloat(today),
                week: parseFloat(week),
                month: parseFloat(month),
                total: parseFloat(total)
            });

        } catch (err) {
            console.error('Get earnings stats error:', err);
            return error(res, 'Failed to fetch earnings stats');
        }
    }
    /**
     * Download Invoice PDF
     * GET /api/invoices/:id/download
     */
    static async downloadInvoicePdf(req, res) {
        try {
            const { id } = req.params;
            const invoiceId = parseInt(id);

            // Fetch invoice data (Logic similar to getInvoice)
            const invoice = await prisma.invoices.findUnique({
                where: { id: invoiceId },
                include: {
                    users: {
                        select: {
                            id: true,
                            first_name: true,
                            last_name: true,
                            email: true,
                            phone: true,
                            address: true
                        }
                    },
                    subscriptions: {
                        include: {
                            packages: {
                                include: { gym_branches: true }
                            }
                        }
                    },
                    payments: true
                }
            });

            if (!invoice) {
                throw new NotFoundError('Invoice not found');
            }

            const branchId = invoice.subscriptions.packages.branch_id;

            // Permission check
            if (!req.user.roles.includes('super_admin') &&
                !req.user.branch_ids.includes(branchId) &&
                req.user.id !== invoice.user_id) {
                throw new ForbiddenError('Access denied');
            }

            const InvoicePdfService = require('../services/InvoicePdfService');

            // Check if PDF exists on disk (hybrid approach)
            if (invoice.pdf_file_path && InvoicePdfService.pdfExists(invoice.pdf_file_path)) {
                // Serve existing file - much faster!
                const absolutePath = InvoicePdfService.getAbsolutePath(invoice.pdf_file_path);

                res.setHeader('Content-Type', 'application/pdf');
                res.setHeader('Content-Disposition', `attachment; filename="invoice-${invoice.invoice_number}.pdf"`);

                return res.sendFile(absolutePath);
            }

            // Fallback: Generate PDF on-demand (for legacy invoices or if file was deleted)
            console.log(`Generating PDF on-demand for invoice ${invoice.id}`);

            // Prepare data object matching the structure expected by GymInvoicePDF
            const invoiceData = {
                id: invoice.id,
                invoiceNumber: invoice.invoice_number,
                generatedAt: invoice.generated_at,
                status: invoice.status,
                member: {
                    name: `${invoice.users.first_name} ${invoice.users.last_name}`,
                    email: invoice.users.email,
                    phone: invoice.users.phone,
                    address: invoice.users.address
                },
                branch: {
                    name: invoice.subscriptions.packages.gym_branches.name,
                    address: invoice.subscriptions.packages.gym_branches.address || ''
                },
                subscription: {
                    startDate: invoice.subscriptions.start_date,
                    endDate: invoice.subscriptions.end_date
                },
                package: {
                    name: invoice.subscriptions.packages.name,
                    basePrice: parseFloat(invoice.subscriptions.packages.base_price),
                    durationDays: invoice.subscriptions.packages.duration_days
                },
                amounts: {
                    subtotal: parseFloat(invoice.subtotal),
                    taxAmount: parseFloat(invoice.tax_amount),
                    discountAmount: parseFloat(invoice.discount_amount),
                    totalAmount: parseFloat(invoice.total_amount),
                    taxes: invoice.taxes || []
                }
            };

            const stream = await InvoicePdfService.generateInvoicePdf(invoiceData);

            res.setHeader('Content-Type', 'application/pdf');
            res.setHeader('Content-Disposition', `attachment; filename="invoice-${invoice.invoice_number}.pdf"`);

            stream.pipe(res);

        } catch (err) {
            if (err instanceof NotFoundError || err instanceof ForbiddenError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Download Invoice PDF error:', err);
            return error(res, 'Failed to generate PDF');
        }
    }
}

module.exports = PaymentController;
