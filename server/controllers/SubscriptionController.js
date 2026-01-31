const prisma = require('../config/prismaClient');
const { success, error, paginated } = require('../utils/response');
const { ValidationError, NotFoundError, ForbiddenError } = require('../utils/errors');
const fs = require('fs');
const path = require('path');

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

            const skip = (page - 1) * limit;

            console.log('DEBUG SubscriptionController: user:', req.user.id, 'roles:', req.user.roles, 'branches:', req.user.branch_ids);

            // Build where clause
            const where = {};

            // Multi-gym/Member filtering
            if (req.user.roles.includes('member')) {
                where.user_id = req.user.id;
            } else {
                if (!req.user.roles.includes('super_admin')) {
                    where.packages = { branch_id: { in: req.user.branch_ids || [] } };
                } else if (branchId) {
                    where.packages = { branch_id: parseInt(branchId) };
                }

                // Only allow filtering by memberId if NOT a member themselves (or if logic above allows)
                if (memberId) where.user_id = parseInt(memberId);
            }

            if (status) where.status = status;
            if (packageId) where.package_id = parseInt(packageId);

            // Determine sort order
            const orderBy = sortBy === 'oldest' ? { created_at: 'asc' } : { created_at: 'desc' };

            const [subscriptions, total] = await Promise.all([
                prisma.subscriptions.findMany({
                    where,
                    skip: parseInt(skip),
                    take: parseInt(limit),
                    orderBy,
                    include: {
                        users: {
                            select: {
                                first_name: true,
                                last_name: true,
                                email: true
                            }
                        },
                        packages: {
                            select: {
                                name: true,
                                base_price: true,
                                duration_days: true,
                                branch_id: true
                            }
                        },
                        invoices: {
                            select: {
                                id: true,
                                invoice_number: true
                            },
                            take: 1 // Assuming 1 invoice per sub usually, or match existing logic
                        }
                    }
                }),
                prisma.subscriptions.count({ where })
            ]);

            const totalPages = Math.ceil(total / limit);
            const currentPage = parseInt(page);

            return paginated(res, subscriptions.map(sub => ({
                id: sub.id,
                memberId: sub.user_id,
                memberName: `${sub.users?.first_name} ${sub.users?.last_name}`,
                memberEmail: sub.users?.email,
                packageId: sub.package_id,
                packageName: sub.packages?.name,
                price: parseFloat(sub.packages?.base_price || 0),
                durationDays: sub.packages?.duration_days,
                branchId: sub.packages?.branch_id,
                startDate: sub.start_date,
                endDate: sub.end_date,
                status: sub.status,
                createdAt: sub.created_at,
                invoiceId: sub.invoices[0]?.id,
                invoiceNumber: sub.invoices[0]?.invoice_number,
            })), {
                page: currentPage,
                limit: parseInt(limit),
                total,
                totalPages,
                hasNextPage: currentPage < totalPages,
                hasPreviousPage: currentPage > 1,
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

            const sub = await prisma.subscriptions.findUnique({
                where: { id: parseInt(id) },
                include: {
                    users: {
                        select: {
                            id: true,
                            first_name: true,
                            last_name: true,
                            email: true,
                            phone: true
                        }
                    },
                    packages: true,
                    subscription_freezes: {
                        orderBy: { freeze_date: 'desc' }
                    }
                }
            });

            if (!sub) {
                throw new NotFoundError('Subscription not found');
            }

            // Check permission
            const isOwner = req.user.id === sub.user_id;
            const isBranchManager = !req.user.roles.includes('super_admin') && req.user.branch_ids.includes(sub.packages.branch_id);

            if (!req.user.roles.includes('super_admin') && !isBranchManager && !isOwner) {
                throw new ForbiddenError('Access denied');
            }

            return success(res, {
                id: sub.id,
                member: {
                    id: sub.users.id,
                    name: `${sub.users.first_name} ${sub.users.last_name}`,
                    email: sub.users.email,
                    phone: sub.users.phone,
                },
                package: {
                    id: sub.package_id,
                    name: sub.packages.name,
                    price: parseFloat(sub.packages.base_price),
                    durationDays: sub.packages.duration_days,
                    description: sub.packages.description,
                },
                startDate: sub.start_date,
                endDate: sub.end_date,
                status: sub.status,
                createdAt: sub.created_at,
                freezeHistory: sub.subscription_freezes.map(f => ({
                    freeze_date: f.freeze_date,
                    unfreeze_date: f.unfreeze_date,
                    days_frozen: f.days_frozen,
                    reason: f.reason
                })),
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
        try {
            const {
                memberId,
                packageId,
                startDate,
                paymentMethod = 'cash',
                discountAmount = 0,
                transactionRef = '',
                taxes = []
            } = req.body;

            // Validation
            if (!memberId || !packageId) {
                throw new ValidationError('Member ID and Package ID are required');
            }

            if (!['cash', 'card', 'upi', 'bank_transfer'].includes(paymentMethod)) {
                throw new ValidationError('Invalid payment method');
            }

            // Get package details
            const pkg = await prisma.packages.findFirst({
                where: { id: parseInt(packageId), status: true }
            });

            if (!pkg) {
                throw new ValidationError('Package not found or inactive');
            }

            // Check permission for branch
            if (!req.user.roles.includes('super_admin')) {
                const hasAccess = (
                    req.user.branch_ids.includes(pkg.branch_id) ||
                    (req.user.user_branch_access && req.user.user_branch_access.some(a => a.branch_id === pkg.branch_id))
                );

                if (!hasAccess) {
                    throw new ForbiddenError('You can only create subscriptions for branches you have access to');
                }
            }

            // Check member
            const member = await prisma.users.findFirst({
                where: { id: parseInt(memberId), user_roles: { some: { roles: { name: 'member' } } } },
                include: { user_branches: true }
            });

            if (!member) {
                throw new ValidationError('Member not found');
            }

            // Check if member has Biometric ID - REMOVED per user request
            // if (!member.biometric_id) {
            //     throw new ValidationError('Member does not have a Biometric ID set. Please update their profile before assigning a subscription.');
            // }

            // Check if member belongs to the package's branch (Home Branch check)
            // member.user_branches should contain the home branch assignment
            const memberHomeBranch = member.user_branches[0]?.branch_id;

            if (!memberHomeBranch || memberHomeBranch !== pkg.branch_id) {
                throw new ValidationError('Member and package must be from the same branch');
            }

            // Validation: Ensure member has a shift assigned or one is provided
            if (!req.body.shiftId && !member.shift_id) {
                throw new ValidationError('A shift must be assigned to the member before creating a subscription.');
            }

            // Calculate amounts
            const subtotal = parseFloat(pkg.base_price);
            const discount = parseFloat(discountAmount) || 0;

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

            // Transaction
            const result = await prisma.$transaction(async (tx) => {
                // Dates
                const start = startDate ? new Date(startDate) : new Date();
                const end = new Date(start);
                end.setDate(end.getDate() + pkg.duration_days);

                // Determine status based on start date
                const todayDate = new Date();
                todayDate.setHours(0, 0, 0, 0);
                const startDateObj = new Date(start);
                startDateObj.setHours(0, 0, 0, 0);

                const newStatus = startDateObj > todayDate ? 'upcoming' : 'active';

                // Validation: User can have max 1 active and 1 upcoming subscription
                // Check if user already has a subscription with the same status
                // IMPORTANT: This check is inside the transaction to prevent race conditions
                const existingSameStatusSubscription = await tx.subscriptions.findFirst({
                    where: {
                        user_id: parseInt(memberId),
                        status: newStatus
                    }
                });

                if (existingSameStatusSubscription) {
                    if (newStatus === 'active') {
                        throw new ValidationError('User already has an active subscription. Please wait for it to expire or cancel it before assigning a new one.');
                    } else {
                        throw new ValidationError('User already has an upcoming subscription. Please cancel it first before creating a new one.');
                    }
                }

                // Update User's Shift if provided
                if (req.body.shiftId) {
                    await tx.users.update({
                        where: { id: parseInt(memberId) },
                        data: { shift_id: parseInt(req.body.shiftId) }
                    });
                }

                // Create Subscription
                const subscription = await tx.subscriptions.create({
                    data: {
                        user_id: parseInt(memberId),
                        package_id: parseInt(packageId),
                        start_date: start,
                        end_date: end,
                        status: newStatus
                    }
                });

                // Invoice Number
                const today = new Date().toISOString().split('T')[0].replace(/-/g, '');
                const prefix = `INV-${today}`;
                const lastInvoice = await tx.invoices.findFirst({
                    where: { invoice_number: { startsWith: prefix } },
                    orderBy: { id: 'desc' }
                });

                let sequence = 1;
                if (lastInvoice) {
                    const parts = lastInvoice.invoice_number.split('-');
                    if (parts.length >= 3) {
                        sequence = parseInt(parts[2]) + 1;
                    }
                }
                const invoiceNumber = `${prefix}-${String(sequence).padStart(4, '0')}`;

                // Create Invoice
                const invoice = await tx.invoices.create({
                    data: {
                        invoice_number: invoiceNumber,
                        user_id: parseInt(memberId),
                        subscription_id: subscription.id,
                        subtotal,
                        tax_amount: totalTaxAmount,
                        discount_amount: discount,
                        total_amount: totalAmount,
                        paid_amount: totalAmount,
                        status: 'Paid',
                        generated_at: new Date(),
                        taxes: processedTaxes // Prisma handles Json structure
                    }
                });

                // Create Payment
                await tx.payments.create({
                    data: {
                        invoice_id: invoice.id,
                        amount: totalAmount,
                        method: paymentMethod,
                        transaction_ref: transactionRef || null,
                        paid_at: new Date()
                    }
                });

                return { subscription, invoice };
            });

            // Auto-biometric hook
            try {
                const SubscriptionEnforcementService = require('../services/SubscriptionEnforcementService');
                const userCode = member.university_code || member.id.toString();

                const devices = await prisma.biometric_devices.findMany({
                    where: {
                        is_active: true,
                        branch_devices: {
                            some: { branch_id: pkg.branch_id }
                        }
                    },
                    include: {
                        branch_devices: { where: { branch_id: pkg.branch_id } }
                    }
                });

                for (const dev of devices) {
                    const associatedBranchId = dev.branch_devices[0]?.branch_id;
                    // SubscriptionEnforcementService.enqueue({
                    //     type: 'sync',
                    //     userId: member.id,
                    //     userCode: userCode,
                    //     deviceId: dev.id,
                    //     branchId: associatedBranchId
                    // });
                    SubscriptionEnforcementService.enqueue({
                        type: 'unblock',
                        userId: member.id,
                        userCode: userCode,
                        deviceId: dev.id,
                        branchId: associatedBranchId
                    });
                }
            } catch (e) {
                console.error('Auto-biometric hook error (sub create):', e);
            }

            return success(res, {
                subscription: {
                    id: result.subscription.id,
                    memberId: result.subscription.user_id,
                    memberName: `${member.first_name} ${member.last_name}`,
                    packageId: result.subscription.package_id,
                    packageName: pkg.name,
                    startDate: result.subscription.start_date,
                    endDate: result.subscription.end_date,
                    status: result.subscription.status,
                    createdAt: result.subscription.created_at,
                },
                invoice: {
                    id: result.invoice.id,
                    invoiceNumber: result.invoice.invoice_number,
                    subtotal: subtotal,
                    discount: discount,
                    totalAmount: parseFloat(result.invoice.total_amount),
                    paidAmount: parseFloat(result.invoice.paid_amount),
                    status: result.invoice.status,
                    paymentMethod: paymentMethod,
                    transactionRef: transactionRef
                }
            }, 'Subscription created and payment recorded successfully', 201);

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

            const sub = await prisma.subscriptions.findUnique({
                where: { id: parseInt(id) },
                include: { packages: true }
            });

            if (!sub) {
                throw new NotFoundError('Subscription not found');
            }

            if (!req.user.roles.includes('super_admin') && !req.user.branch_ids.includes(sub.packages.branch_id)) {
                throw new ForbiddenError('Access denied');
            }

            if (sub.status !== 'active') {
                throw new ValidationError('Can only freeze active subscriptions');
            }

            await prisma.$transaction([
                prisma.subscriptions.update({
                    where: { id: sub.id },
                    data: {
                        status: 'frozen',
                        frozen_start_date: new Date(),
                        freeze_reason: reason || 'No reason provided',
                        updated_at: new Date()
                    }
                }),
                prisma.subscription_freezes.create({
                    data: {
                        subscription_id: sub.id,
                        freeze_date: new Date(),
                        reason: reason || 'No reason provided'
                    }
                })
            ]);

            // Biometric Blocking Hook
            try {
                const SubscriptionEnforcementService = require('../services/SubscriptionEnforcementService');
                const user = await prisma.users.findUnique({ where: { id: sub.user_id } });
                const userCode = user?.university_code || sub.user_id.toString();

                const devices = await prisma.biometric_devices.findMany({
                    where: {
                        is_active: true,
                        branch_devices: { some: { branch_id: sub.packages.branch_id } }
                    },
                    include: {
                        branch_devices: { where: { branch_id: sub.packages.branch_id } }
                    }
                });

                for (const dev of devices) {
                    const associatedBranchId = dev.branch_devices[0]?.branch_id;
                    SubscriptionEnforcementService.enqueue({
                        type: 'block',
                        userId: sub.user_id,
                        userCode: userCode,
                        deviceId: dev.id,
                        branchId: associatedBranchId
                    });
                }
            } catch (e) {
                console.error('Auto-biometric hook error (freeze):', e);
            }

            return success(res, { id: sub.id, status: 'frozen' }, 'Subscription frozen successfully');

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

            const sub = await prisma.subscriptions.findUnique({
                where: { id: parseInt(id) },
                include: { packages: true }
            });

            if (!sub) {
                throw new NotFoundError('Subscription not found');
            }

            if (!req.user.roles.includes('super_admin') && !req.user.branch_ids.includes(sub.packages.branch_id)) {
                throw new ForbiddenError('Access denied');
            }

            if (sub.status !== 'frozen') {
                throw new ValidationError('Subscription is not frozen');
            }

            const freeze = await prisma.subscription_freezes.findFirst({
                where: { subscription_id: sub.id, unfreeze_date: null },
                orderBy: { freeze_date: 'desc' }
            });

            if (!freeze) {
                throw new ValidationError('No active freeze found');
            }

            const now = new Date();
            const freezeDate = new Date(freeze.freeze_date);

            // Normalize dates
            const freezeDateOnly = new Date(freezeDate.getFullYear(), freezeDate.getMonth(), freezeDate.getDate());
            const nowDateOnly = new Date(now.getFullYear(), now.getMonth(), now.getDate());

            const daysFrozen = Math.max(0, Math.ceil((nowDateOnly - freezeDateOnly) / (1000 * 60 * 60 * 24)));

            const newEndDate = new Date(sub.end_date);
            newEndDate.setDate(newEndDate.getDate() + daysFrozen);

            await prisma.$transaction([
                prisma.subscription_freezes.update({
                    where: { id: freeze.id },
                    data: {
                        unfreeze_date: new Date(),
                        days_frozen: daysFrozen
                    }
                }),
                prisma.subscriptions.update({
                    where: { id: sub.id },
                    data: {
                        status: 'active',
                        end_date: newEndDate,
                        frozen_end_date: new Date(),
                        updated_at: new Date()
                    }
                })
            ]);

            // Hook for Biometric Sync
            try {
                const SubscriptionEnforcementService = require('../services/SubscriptionEnforcementService');
                const user = await prisma.users.findUnique({ where: { id: sub.user_id } });
                const userCode = user?.university_code || sub.user_id.toString();

                const devices = await prisma.biometric_devices.findMany({
                    where: {
                        is_active: true,
                        branch_devices: { some: { branch_id: sub.packages.branch_id } }
                    },
                    include: {
                        branch_devices: { where: { branch_id: sub.packages.branch_id } }
                    }
                });

                for (const dev of devices) {
                    const associatedBranchId = dev.branch_devices[0]?.branch_id;
                    SubscriptionEnforcementService.enqueue({
                        type: 'sync',
                        userId: sub.user_id,
                        userCode: userCode,
                        deviceId: dev.id,
                        branchId: associatedBranchId
                    });
                    SubscriptionEnforcementService.enqueue({
                        type: 'unblock',
                        userId: sub.user_id,
                        userCode: userCode,
                        deviceId: dev.id,
                        branchId: associatedBranchId
                    });
                }
            } catch (e) { console.error('Auto-biometric hook error (unfreeze):', e); }

            return success(res, {
                id: sub.id,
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

            const sub = await prisma.subscriptions.findFirst({
                where: {
                    user_id: parseInt(memberId),
                    status: 'active'
                },
                orderBy: { created_at: 'desc' },
                include: { packages: true }
            });

            if (!sub) {
                return success(res, null, 'No active subscription found');
            }

            return success(res, {
                id: sub.id,
                package: {
                    id: sub.package_id,
                    name: sub.packages.name,
                    price: parseFloat(sub.packages.base_price),
                    durationDays: sub.packages.duration_days,
                    description: sub.packages.description,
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
            const { packageId, paymentMethod = 'cash', discountAmount = 0, taxes = [] } = req.body;

            const sub = await prisma.subscriptions.findUnique({
                where: { id: parseInt(id) },
                include: { packages: true }
            });

            if (!sub) {
                throw new NotFoundError('Subscription not found');
            }

            if (!req.user.roles.includes('super_admin') && !req.user.branch_ids.includes(sub.packages.branch_id)) {
                throw new ForbiddenError('Access denied');
            }

            // Determine which package to use
            let targetPackage = sub.packages;
            if (packageId && parseInt(packageId) !== sub.package_id) {
                // User wants to change package
                const newPkg = await prisma.packages.findFirst({
                    where: { id: parseInt(packageId), status: true }
                });

                if (!newPkg) {
                    throw new ValidationError('Selected package not found or inactive');
                }

                // Verify package is from same branch
                if (newPkg.branch_id !== sub.packages.branch_id) {
                    throw new ValidationError('New package must be from the same branch');
                }

                targetPackage = newPkg;
            }

            // Determine start date
            // If current subscription is active/future (end_date >= today), start the new one the next day
            // If current subscription is expired, start from today
            const today = new Date();
            today.setHours(0, 0, 0, 0);

            const currentSubEnd = new Date(sub.end_date);
            currentSubEnd.setHours(0, 0, 0, 0);

            let newStartDate;

            if (currentSubEnd >= today) {
                // Starts the day after the current one ends
                newStartDate = new Date(currentSubEnd);
                newStartDate.setDate(newStartDate.getDate() + 1);
            } else {
                // Expired, start today
                newStartDate = today;
            }

            const newEndDate = new Date(newStartDate);
            newEndDate.setDate(newEndDate.getDate() + targetPackage.duration_days);

            // Determine status for the new subscription
            const todayDate = new Date();
            todayDate.setHours(0, 0, 0, 0);
            const startDateObj = new Date(newStartDate);
            startDateObj.setHours(0, 0, 0, 0);

            const newStatus = startDateObj > todayDate ? 'upcoming' : 'active';

            const result = await prisma.$transaction(async (tx) => {
                // Validation: User can have max 1 active and 1 upcoming subscription
                // Check if user already has a subscription with the same status
                // IMPORTANT: This check is inside the transaction to prevent race conditions
                const existingSameStatusSubscription = await tx.subscriptions.findFirst({
                    where: {
                        user_id: sub.user_id,
                        status: newStatus,
                        id: { not: sub.id } // Exclude the current subscription being renewed
                    }
                });

                if (existingSameStatusSubscription) {
                    if (newStatus === 'active') {
                        throw new ValidationError('User already has an active subscription. Please wait for it to expire or cancel it before renewing.');
                    } else {
                        throw new ValidationError('User already has an upcoming subscription. Please cancel it first before creating a new one.');
                    }
                }
                const newSubscription = await tx.subscriptions.create({
                    data: {
                        user_id: sub.user_id,
                        package_id: targetPackage.id,
                        start_date: newStartDate,
                        end_date: newEndDate,
                        status: newStatus
                    }
                });

                // Do not forcefully expire the old subscription. 
                // It will expire naturally via nightly cron job based on its end_date.

                // Invoice Number
                const today = new Date().toISOString().split('T')[0].replace(/-/g, '');
                const prefix = `INV-${today}`;
                const lastInvoice = await tx.invoices.findFirst({
                    where: { invoice_number: { startsWith: prefix } },
                    orderBy: { id: 'desc' }
                });

                let sequence = 1;
                if (lastInvoice) {
                    const parts = lastInvoice.invoice_number.split('-');
                    if (parts.length >= 3) {
                        sequence = parseInt(parts[2]) + 1;
                    }
                }
                const invoiceNumber = `${prefix}-${String(sequence).padStart(4, '0')}`;

                // Calculate Amount - Use targetPackage price
                const subtotal = Number(targetPackage.base_price);
                const discount = Number(discountAmount) || 0;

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

                // Create Invoice
                const invoice = await tx.invoices.create({
                    data: {
                        invoice_number: invoiceNumber,
                        user_id: sub.user_id,
                        subscription_id: newSubscription.id,
                        subtotal: subtotal,
                        tax_amount: totalTaxAmount,
                        discount_amount: discount,
                        total_amount: totalAmount,
                        paid_amount: totalAmount,
                        status: 'Paid',
                        generated_at: new Date(),
                        taxes: processedTaxes // Save processed taxes
                    }
                });

                // Create Payment
                await tx.payments.create({
                    data: {
                        invoice_id: invoice.id,
                        amount: totalAmount,
                        method: paymentMethod,
                        transaction_ref: '', // Add transactionRef if passed in body
                        paid_at: new Date()
                    }
                });

                return { newSubscription, invoice, totalAmount };
            });

            const { newSubscription, invoice, totalAmount } = result;

            // Auto-biometric hook (Renew)
            try {
                const SubscriptionEnforcementService = require('../services/SubscriptionEnforcementService');
                const user = await prisma.users.findUnique({ where: { id: sub.user_id } });

                if (user) {
                    const userCode = user.university_code || user.id.toString();
                    const devices = await prisma.biometric_devices.findMany({
                        where: {
                            is_active: true,
                            branch_devices: { some: { branch_id: sub.packages.branch_id } }
                        },
                        include: { branch_devices: { where: { branch_id: sub.packages.branch_id } } }
                    });

                    for (const dev of devices) {
                        const associatedBranchId = dev.branch_devices[0]?.branch_id;
                        SubscriptionEnforcementService.enqueue({
                            type: 'sync',
                            userId: user.id,
                            userCode: userCode,
                            deviceId: dev.id,
                            branchId: associatedBranchId
                        });
                        SubscriptionEnforcementService.enqueue({
                            type: 'unblock',
                            userId: user.id,
                            userCode: userCode,
                            deviceId: dev.id,
                            branchId: associatedBranchId
                        });
                    }
                }
            } catch (e) {
                console.error('Auto-biometric hook error (renew):', e);
            }

            return success(res, {
                id: newSubscription.id,
                memberId: newSubscription.user_id,
                packageId: newSubscription.package_id,
                startDate: newSubscription.start_date,
                endDate: newSubscription.end_date,
                status: newSubscription.status,
                amount: totalAmount,
                createdAt: newSubscription.created_at,
                invoice: {
                    id: invoice.id,
                    invoiceNumber: invoice.invoice_number,
                    totalAmount: parseFloat(invoice.total_amount),
                    status: invoice.status
                }
            }, 'Subscription renewed successfully', 201);


            // Auto-biometric hook (Renew)
            try {
                const SubscriptionEnforcementService = require('../services/SubscriptionEnforcementService');
                const user = await prisma.users.findUnique({ where: { id: sub.user_id } });

                if (user) {
                    const userCode = user.university_code || user.id.toString();
                    const devices = await prisma.biometric_devices.findMany({
                        where: {
                            is_active: true,
                            branch_devices: { some: { branch_id: sub.packages.branch_id } }
                        },
                        include: { branch_devices: { where: { branch_id: sub.packages.branch_id } } }
                    });

                    for (const dev of devices) {
                        const associatedBranchId = dev.branch_devices[0]?.branch_id;
                        SubscriptionEnforcementService.enqueue({
                            type: 'sync',
                            userId: user.id,
                            userCode: userCode,
                            deviceId: dev.id,
                            branchId: associatedBranchId
                        });
                        SubscriptionEnforcementService.enqueue({
                            type: 'unblock',
                            userId: user.id,
                            userCode: userCode,
                            deviceId: dev.id,
                            branchId: associatedBranchId
                        });
                    }
                }
            } catch (e) {
                console.error('Auto-biometric hook error (renew):', e);
            }




        } catch (err) {
            if (err instanceof NotFoundError || err instanceof ForbiddenError) {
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

            const sub = await prisma.subscriptions.findUnique({
                where: { id: parseInt(id) },
                include: { packages: true }
            });

            if (!sub) {
                throw new NotFoundError('Subscription not found');
            }

            if (!req.user.roles.includes('super_admin') && !req.user.branch_ids.includes(sub.packages.branch_id)) {
                throw new ForbiddenError('Access denied');
            }

            await prisma.subscriptions.update({
                where: { id: sub.id },
                data: {
                    status: 'cancelled',
                    updated_at: new Date()
                }
            });

            // Biometric hook: Block user (cancel access)
            try {
                const SubscriptionEnforcementService = require('../services/SubscriptionEnforcementService');
                const user = await prisma.users.findUnique({ where: { id: sub.user_id } });
                const userCode = user?.university_code || sub.user_id.toString();

                const devices = await prisma.biometric_devices.findMany({
                    where: {
                        is_active: true,
                        branch_devices: { some: { branch_id: sub.packages.branch_id } }
                    },
                    include: {
                        branch_devices: { where: { branch_id: sub.packages.branch_id } }
                    }
                });

                for (const dev of devices) {
                    const associatedBranchId = dev.branch_devices[0]?.branch_id;
                    SubscriptionEnforcementService.enqueue({
                        type: 'delete_user', // or block
                        userId: sub.user_id,
                        userCode: userCode,
                        deviceId: dev.id,
                        branchId: associatedBranchId
                    });
                }
            } catch (e) {
                console.error('Auto-biometric hook error (cancel):', e);
            }

            return success(res, { id: sub.id, status: 'cancelled' }, 'Subscription cancelled successfully');

        } catch (err) {
            if (err instanceof NotFoundError || err instanceof ForbiddenError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Cancel subscription error:', err);
            return error(res, 'Failed to cancel subscription');
        }
    }

    /**
     * Request cancellation
     * POST /api/subscriptions/:id/cancel-request
     */
    static async requestCancellation(req, res) {
        try {
            const { id } = req.params;
            const { reason } = req.body;
            const proofFile = req.file; // Uploaded file

            const sub = await prisma.subscriptions.findUnique({
                where: { id: parseInt(id) },
                include: { packages: true }
            });

            if (!sub) {
                // Determine if we need to clean up uploaded file if subscription not found
                if (proofFile) fs.unlinkSync(proofFile.path);
                throw new NotFoundError('Subscription not found');
            }

            // Check if requester has access to the branch
            if (!req.user.roles.includes('super_admin') && !req.user.branch_ids.includes(sub.packages.branch_id)) {
                if (proofFile) fs.unlinkSync(proofFile.path);
                throw new ForbiddenError('Access denied');
            }

            // Check if already cancelled or pending
            if (sub.status === 'cancelled') {
                if (proofFile) fs.unlinkSync(proofFile.path);
                throw new ValidationError('Subscription is already cancelled');
            }

            const existingRequest = await prisma.cancellation_requests.findFirst({
                where: {
                    subscription_id: sub.id,
                    status: 'pending'
                }
            });

            if (existingRequest) {
                if (proofFile) fs.unlinkSync(proofFile.path);
                throw new ValidationError('A cancellation request is already pending for this subscription');
            }

            // Construct file URL if file exists
            let requestProofUrl = null;
            if (proofFile) {
                // Assuming static server serves 'uploads' at /api/uploads or similar. 
                // We'll just store detailed path relative to server root or full filename.
                // Let's store relative path 'uploads/cancellation-proofs/filename'
                // Or better: '/uploads/cancellation-proofs/' + filename. 
                // We need to verify where static files are served. 
                // Standard convention in this app seems to be missing, but 'upload.js' suggests 'uploads/profile-pictures'.
                // I will use relative path. 
                requestProofUrl = `/uploads/cancellation-proofs/${proofFile.filename}`;
            }

            const request = await prisma.cancellation_requests.create({
                data: {
                    subscription_id: sub.id,
                    reason: reason,
                    requested_by: req.user.id,
                    status: 'pending',
                    request_proof_url: requestProofUrl
                }
            });

            return success(res, request, 'Cancellation requested successfully');
        } catch (err) {
            if (req.file) fs.unlinkSync(req.file.path); // Cleanup on error
            if (err instanceof NotFoundError || err instanceof ForbiddenError || err instanceof ValidationError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Request cancellation error:', err);
            return error(res, 'Failed to request cancellation');
        }
    }

    /**
     * Get cancellation requests
     * GET /api/subscriptions/cancel-requests
     */
    static async getCancellationRequests(req, res) {
        try {
            const { status = 'pending', branchId } = req.query;

            const where = {};
            if (status) where.status = status;

            // If not super admin, filter by branch access
            // We need to join subscriptions -> packages -> branch_id
            if (!req.user.roles.includes('super_admin')) {
                where.subscriptions = {
                    packages: {
                        branch_id: { in: req.user.branch_ids }
                    }
                };
            } else if (branchId) {
                where.subscriptions = {
                    packages: {
                        branch_id: parseInt(branchId)
                    }
                };
            }

            const requests = await prisma.cancellation_requests.findMany({
                where,
                include: {
                    subscriptions: {
                        include: {
                            users: {
                                select: {
                                    first_name: true,
                                    last_name: true,
                                    email: true
                                }
                            },
                            packages: {
                                select: {
                                    name: true,
                                    branch_id: true
                                }
                            }
                        }
                    },
                    requester: {
                        select: {
                            first_name: true,
                            last_name: true
                        }
                    },
                    approver: {
                        select: {
                            first_name: true,
                            last_name: true
                        }
                    }
                },
                orderBy: { created_at: 'desc' }
            });

            return success(res, requests);
        } catch (err) {
            console.error('Get cancellation requests error:', err);
            return error(res, 'Failed to fetch cancellation requests');
        }
    }

    /**
     * Approve cancellation
     * POST /api/subscriptions/cancel-requests/:requestId/approve
     */
    static async approveCancellation(req, res) {
        try {
            const { requestId } = req.params;
            const proofFile = req.file;

            const request = await prisma.cancellation_requests.findUnique({
                where: { id: parseInt(requestId) },
                include: { subscriptions: true }
            });

            if (!request) {
                if (proofFile) fs.unlinkSync(proofFile.path);
                throw new NotFoundError('Request not found');
            }

            if (request.status !== 'pending') {
                if (proofFile) fs.unlinkSync(proofFile.path);
                throw new ValidationError('Request is not pending');
            }

            // Check permission: Must be super_admin or have special permission
            const isAuthorized = req.user.roles.includes('super_admin') || req.user.roles.includes('head_manager') || req.user.permissions.includes('subscription.cancel');

            if (!isAuthorized) {
                if (proofFile) fs.unlinkSync(proofFile.path);
                throw new ForbiddenError('You do not have permission to approve cancellations');
            }

            let approvalProofUrl = null;
            if (proofFile) {
                approvalProofUrl = `/uploads/cancellation-proofs/${proofFile.filename}`;
            }

            await prisma.$transaction(async (tx) => {
                // Update request
                await tx.cancellation_requests.update({
                    where: { id: request.id },
                    data: {
                        status: 'approved',
                        approved_by: req.user.id,
                        approval_proof_url: approvalProofUrl,
                        updated_at: new Date()
                    }
                });

                // Cancel subscription
                await tx.subscriptions.update({
                    where: { id: request.subscription_id },
                    data: {
                        status: 'cancelled',
                        updated_at: new Date()
                    }
                });

                // Cancel Invoice
                await tx.invoices.updateMany({
                    where: {
                        subscription_id: request.subscription_id,
                        status: { not: 'Paid' }
                    },
                    data: {
                        status: 'Cancelled'
                    }
                });
            });

            // Biometric hook
            try {
                const SubscriptionEnforcementService = require('../services/SubscriptionEnforcementService');
                const sub = request.subscriptions;

                const fullSub = await prisma.subscriptions.findUnique({
                    where: { id: sub.id },
                    include: { packages: true }
                });

                const user = await prisma.users.findUnique({ where: { id: sub.user_id } });
                const userCode = user?.university_code || sub.user_id.toString();

                const devices = await prisma.biometric_devices.findMany({
                    where: {
                        is_active: true,
                        branch_devices: { some: { branch_id: fullSub.packages.branch_id } }
                    },
                    include: {
                        branch_devices: { where: { branch_id: fullSub.packages.branch_id } }
                    }
                });

                for (const dev of devices) {
                    const associatedBranchId = dev.branch_devices[0]?.branch_id;
                    SubscriptionEnforcementService.enqueue({
                        type: 'delete_user',
                        userId: sub.user_id,
                        userCode: userCode,
                        deviceId: dev.id,
                        branchId: associatedBranchId
                    });
                }
            } catch (e) {
                console.error('Auto-biometric hook error (approve cancel):', e);
            }

            return success(res, null, 'Cancellation approved and processed');

        } catch (err) {
            if (req.file) fs.unlinkSync(req.file.path);
            if (err instanceof NotFoundError || err instanceof ForbiddenError || err instanceof ValidationError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Approve cancellation error:', err);
            return error(res, 'Failed to approve cancellation');
        }
    }

    /**
     * Reject cancellation
     * POST /api/subscriptions/cancel-requests/:requestId/reject
     */
    static async rejectCancellation(req, res) {
        try {
            const { requestId } = req.params;

            const request = await prisma.cancellation_requests.findUnique({
                where: { id: parseInt(requestId) }
            });

            if (!request) {
                throw new NotFoundError('Request not found');
            }

            if (request.status !== 'pending') {
                throw new ValidationError('Request is not pending');
            }

            const isAuthorized = req.user.roles.includes('super_admin') || req.user.roles.includes('head_manager');

            if (!isAuthorized) {
                throw new ForbiddenError('You do not have permission to reject cancellations');
            }

            await prisma.cancellation_requests.update({
                where: { id: request.id },
                data: {
                    status: 'rejected',
                    approved_by: req.user.id, // technically rejected_by but using same field or add new one? Schema has approved_by. It's fine to use it as "Decided by".
                    updated_at: new Date()
                }
            });

            return success(res, null, 'Cancellation request rejected');

        } catch (err) {
            if (err instanceof NotFoundError || err instanceof ForbiddenError || err instanceof ValidationError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Reject cancellation error:', err);
            return error(res, 'Failed to reject cancellation');
        }
    }
}

module.exports = SubscriptionController;
