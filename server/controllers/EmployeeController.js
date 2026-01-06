const pool = require('../config/db');
const { success, error, paginated } = require('../utils/response');
const { ValidationError, NotFoundError } = require('../utils/errors');
const bcrypt = require('bcryptjs');

class EmployeeController {
    /**
     * Get all employees (paginated, sorted, filtered)
     * GET /api/employees
     */
    static async getAll(req, res) {
        try {
            const {
                page = 1,
                limit = 10,
                search = '',
                sortBy = 'u.created_at',
                sortOrder = 'desc',
                isActive
            } = req.query;

            // Handle ambiguous columns in sort
            let effectiveSortBy = sortBy;
            if (effectiveSortBy === 'created_at') effectiveSortBy = 'u.created_at';
            if (effectiveSortBy === 'email') effectiveSortBy = 'u.email';
            if (effectiveSortBy === 'first_name') effectiveSortBy = 'u.first_name';
            if (effectiveSortBy === 'last_name') effectiveSortBy = 'u.last_name';

            const offset = (page - 1) * limit;
            const queryParams = [];

            // Filter ONLY for Branch Managers and Trainers as requested
            let whereClause = "WHERE r.name IN ('branch_manager', 'trainer')";

            if (search) {
                queryParams.push(`%${search}%`);
                whereClause += ` AND (u.first_name ILIKE $${queryParams.length} OR u.last_name ILIKE $${queryParams.length} OR u.email ILIKE $${queryParams.length})`;
            }

            // isActive Filter
            if (isActive !== undefined && isActive !== '') {
                queryParams.push(isActive === 'true');
                whereClause += ` AND u.is_active = $${queryParams.length}`;
            }

            // Count Query with Join
            const countQuery = `
                SELECT COUNT(*) 
                FROM users u 
                LEFT JOIN roles r ON u.role_id = r.id
                ${whereClause}
            `;

            const listQuery = `
                SELECT u.id, u.first_name, u.last_name, u.email, u.phone, r.name as role, u.home_branch_id, u.is_active, u.created_at
                FROM users u
                LEFT JOIN roles r ON u.role_id = r.id
                ${whereClause}
                ORDER BY ${effectiveSortBy} ${sortOrder}
                LIMIT $${queryParams.length + 1} OFFSET $${queryParams.length + 2}
            `;

            const listParams = [...queryParams, limit, offset];

            const [totalRes, listRes] = await Promise.all([
                pool.query(countQuery, queryParams),
                pool.query(listQuery, listParams)
            ]);

            const total = parseInt(totalRes.rows[0].count);
            const totalPages = Math.ceil(total / limit);

            return paginated(res, listRes.rows, {
                page: parseInt(page),
                limit: parseInt(limit),
                total
            }, 'Employees retrieved successfully');
        } catch (err) {
            console.error('Get employees error:', err);
            return error(res, 'Failed to fetch employees: ' + err.message);
        }
    }

    /**
     * Create new employee
     * POST /api/employees
     */
    static async create(req, res) {
        try {
            const {
                firstName,
                lastName,
                email,
                phone,
                password,
                role, // 'branch_manager', 'trainer', 'super_admin'
                homeBranchId,
                isActive = true
            } = req.body;

            // 1. Validation
            if (!firstName || !email || !password || !role) {
                throw new ValidationError('First Name, Email, Password and Role are required');
            }

            if (role === 'member') {
                throw new ValidationError('Cannot create a regular member here. Use Members module.');
            }

            // Indian Phone Validation
            const phoneRegex = /^[6-9]\d{9}$/;
            if (phone && !phoneRegex.test(phone)) {
                throw new ValidationError('Invalid Indian phone number. Must be 10 digits starting with 6-9.');
            }

            // Uniqueness Check
            const existingUser = await pool.query(
                'SELECT id, email, phone FROM users WHERE email = $1 OR phone = $2',
                [email, phone || '']
            );

            if (existingUser.rows.length > 0) {
                const existing = existingUser.rows[0];
                if (existing.email === email) throw new ValidationError('Email already registered');
                if (existing.phone === phone) throw new ValidationError('Phone number already registered');
            }

            // Resolve Role ID
            const roleRes = await pool.query('SELECT id FROM roles WHERE name = $1', [role]);
            if (roleRes.rows.length === 0) {
                throw new ValidationError(`Invalid role: ${role}`);
            }
            const roleId = roleRes.rows[0].id;

            const passwordHash = await bcrypt.hash(password, 10);

            // 2. Create User
            // Note: We insert both role (string) and role_id to maintain compatibility
            const newUser = await pool.query(`
                INSERT INTO users (
                    first_name, last_name, email, phone, password_hash, 
                    role, role_id, home_branch_id, is_active, member_type
                )
                VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, 'Employee')
                RETURNING id, first_name, last_name, email, role
            `, [firstName, lastName, email, phone, passwordHash, role, roleId, homeBranchId, isActive]);

            const user = newUser.rows[0];

            // 3. Assign Branch Access (Default to Home Branch if provided)
            if (homeBranchId) {
                await pool.query(
                    `INSERT INTO user_branch_access (user_id, branch_id) VALUES ($1, $2)`,
                    [user.id, homeBranchId]
                );
            }

            // Hook: Trigger Biometric Sync (Add)
            try {
                const SubscriptionEnforcementService = require('../services/SubscriptionEnforcementService');
                const branchRes = await pool.query(`
                    SELECT branch_id FROM user_branches WHERE user_id = $1
                    UNION
                    SELECT home_branch_id FROM users WHERE id = $1
                `, [user.id]);
                const bIds = branchRes.rows.filter(r => r.branch_id).map(r => r.branch_id);

                if (bIds.length > 0) {
                    const devices = await pool.query(`
                        SELECT bd.*, brd.branch_id as associated_branch_id 
                        FROM biometric_devices bd
                        JOIN branch_devices brd ON bd.id = brd.device_id
                        WHERE brd.branch_id = ANY($1::int[]) AND bd.is_active = true
                    `, [bIds]);

                    for (const dev of devices.rows) {
                        SubscriptionEnforcementService.enqueue({
                            type: isActive ? 'sync' : 'block',
                            userId: user.id,
                            userCode: user.university_code || user.id.toString(),
                            deviceId: dev.id,
                            branchId: dev.associated_branch_id
                        });

                        if (!isActive) {
                            SubscriptionEnforcementService.enqueue({
                                type: 'block',
                                userId: user.id,
                                userCode: user.university_code || user.id.toString(),
                                deviceId: dev.id,
                                branchId: dev.associated_branch_id
                            });
                        }
                    }
                }
            } catch (e) {
                console.error('Auto-biometric hook error (create):', e);
            }

            return success(res, user, 'Employee created successfully', 201);

        } catch (err) {
            console.error('Create employee error:', err);
            if (err instanceof ValidationError) return error(res, err.message, err.statusCode);
            if (err.code === '23505') return error(res, 'Email or Phone already exists');
            return error(res, 'Failed to create employee: ' + err.message);
        }
    }

    /**
     * Get employee by ID
     * GET /api/employees/:id
     */
    static async getById(req, res) {
        try {
            const { id } = req.params;

            const query = `
                SELECT u.id, u.first_name, u.last_name, u.email, u.phone, u.role, u.role_id, u.home_branch_id, u.is_active, u.created_at,
                       r.name as role_name, b.name as branch_name,
                       (SELECT COALESCE(json_agg(branch_id), '[]') FROM user_branch_access WHERE user_id = u.id) as branch_ids
                FROM users u
                LEFT JOIN roles r ON u.role_id = r.id
                LEFT JOIN gym_branches b ON u.home_branch_id = b.id
                WHERE u.id = $1 AND r.name IN ('branch_manager', 'trainer', 'super_admin')
            `;

            const { rows } = await pool.query(query, [id]);

            if (rows.length === 0) {
                throw new NotFoundError('Employee not found');
            }

            // Ensure branch_ids is an array (pg sometimes returns JSON as string if not using json_agg, but json_agg returns array/object directly with pg usually)
            // If home_branch_id is not in branch_ids (legacy), maybe add it?
            // But let's rely on what's in DB.
            const employee = rows[0];

            return success(res, employee, 'Employee details retrieved successfully');
        } catch (err) {
            console.error('Get employee error:', err);
            if (err instanceof NotFoundError) return error(res, err.message, err.statusCode);
            return error(res, 'Failed to fetch employee details');
        }
    }

    /**
     * Update employee
     * PUT /api/employees/:id
     */
    static async update(req, res) {
        try {
            const { id } = req.params;
            const {
                firstName,
                lastName,
                email,
                phone,
                role,
                homeBranchId,
                isActive,
                branchIds, // Array of branch IDs
                password // Optional
            } = req.body;

            // 1. Validation
            const phoneRegex = /^[6-9]\d{9}$/;
            if (phone && !phoneRegex.test(phone)) {
                throw new ValidationError('Invalid Indian phone number');
            }

            // 2. Check existence
            const checkUser = await pool.query('SELECT id FROM users WHERE id = $1', [id]);
            if (checkUser.rows.length === 0) {
                throw new NotFoundError('Employee not found');
            }

            // 3. Resolve Role ID if role is changing
            let roleId = null;
            if (role) {
                if (role === 'member') throw new ValidationError('Cannot degrade employee to member via this API');
                const roleRes = await pool.query('SELECT id FROM roles WHERE name = $1', [role]);
                if (roleRes.rows.length === 0) throw new ValidationError(`Invalid role: ${role}`);
                roleId = roleRes.rows[0].id;
            }

            // 4. Update Query Construction
            const updates = [];
            const values = [];
            let paramIndex = 1;

            if (firstName) { updates.push(`first_name = $${paramIndex++}`); values.push(firstName); }
            if (lastName) { updates.push(`last_name = $${paramIndex++}`); values.push(lastName); }
            if (email) { updates.push(`email = $${paramIndex++}`); values.push(email); }
            if (phone) { updates.push(`phone = $${paramIndex++}`); values.push(phone); }
            if (role) {
                updates.push(`role = $${paramIndex++}`); values.push(role);
                updates.push(`role_id = $${paramIndex++}`); values.push(roleId);
            }
            if (homeBranchId) { updates.push(`home_branch_id = $${paramIndex++}`); values.push(homeBranchId); }
            if (isActive !== undefined) { updates.push(`is_active = $${paramIndex++}`); values.push(isActive); }

            if (password) {
                const passwordHash = await bcrypt.hash(password, 10);
                updates.push(`password_hash = $${paramIndex++}`);
                values.push(passwordHash);
            }

            let updatedUser = null;

            if (updates.length > 0) {
                values.push(id);
                const query = `
                    UPDATE users 
                    SET ${updates.join(', ')}, updated_at = CURRENT_TIMESTAMP
                    WHERE id = $${paramIndex}
                    RETURNING id, first_name, last_name, email, role, is_active
                `;
                const { rows } = await pool.query(query, values);
                updatedUser = rows[0];
            }

            // 5. Update Branch Access
            // If branchIds provided, replace all access
            if (Array.isArray(branchIds)) {
                const client = await pool.connect();
                try {
                    await client.query('BEGIN');
                    // Delete existing
                    await client.query('DELETE FROM user_branch_access WHERE user_id = $1', [id]);

                    // Insert new
                    if (branchIds.length > 0) {
                        const values = branchIds.map((bid, idx) => `($1, $${idx + 2})`).join(', ');
                        const params = [id, ...branchIds];
                        await client.query(`INSERT INTO user_branch_access (user_id, branch_id) VALUES ${values}`, params);
                    }
                    await client.query('COMMIT');
                } catch (e) {
                    await client.query('ROLLBACK');
                    throw e;
                } finally {
                    client.release();
                }
            } else if (homeBranchId) {
                // Fallback: If only homeBranchId provided and NOT branchIds array, ensure home branch access exists
                await pool.query(
                    `INSERT INTO user_branch_access (user_id, branch_id) VALUES ($1, $2) ON CONFLICT DO NOTHING`,
                    [id, homeBranchId]
                );
            }

            // Hook: Biometric Sync on Update
            try {
                const shouldSync = (firstName || lastName || homeBranchId || roleId || (Array.isArray(branchIds) && branchIds.length > 0));
                const SubscriptionEnforcementService = require('../services/SubscriptionEnforcementService');

                const branchRes = await pool.query(`
                    SELECT branch_id FROM user_branches WHERE user_id = $1
                    UNION
                    SELECT home_branch_id FROM users WHERE id = $1
                `, [id]);
                const bIds = branchRes.rows.filter(r => r.branch_id).map(r => r.branch_id);

                const userCodeRes = await pool.query('SELECT university_code FROM users WHERE id = $1', [id]);
                const userCode = userCodeRes.rows[0]?.university_code || id.toString();

                if (bIds.length > 0) {
                    const devices = await pool.query(`
                        SELECT bd.*, brd.branch_id as associated_branch_id 
                        FROM biometric_devices bd
                        JOIN branch_devices brd ON bd.id = brd.device_id
                        WHERE brd.branch_id = ANY($1::int[]) AND bd.is_active = true
                    `, [bIds]);

                    for (const dev of devices.rows) {
                        if (shouldSync && isActive !== false) {
                            SubscriptionEnforcementService.enqueue({
                                type: 'sync',
                                userId: id,
                                userCode: userCode,
                                deviceId: dev.id,
                                branchId: dev.associated_branch_id
                            });
                        }

                        if (isActive !== undefined) {
                            const action = (isActive === 'true' || isActive === true) ? 'unblock' : 'block';
                            SubscriptionEnforcementService.enqueue({
                                type: action,
                                userId: id,
                                userCode: userCode,
                                deviceId: dev.id,
                                branchId: dev.associated_branch_id
                            });
                        }
                    }
                }
            } catch (e) {
                console.error('Auto-biometric hook error (update):', e);
            }

            if (updates.length === 0 && (!Array.isArray(branchIds) || branchIds.length === 0)) {
                return success(res, null, 'No changes provided');
            }

            return success(res, updatedUser || { id }, 'Employee updated successfully');

        } catch (err) {
            console.error('Update employee error:', err);
            if (err instanceof ValidationError || err instanceof NotFoundError) {
                return error(res, err.message, err.statusCode);
            }
            if (err.code === '23505') return error(res, 'Email or Phone already exists');
            return error(res, 'Failed to update employee');
        }
    }
}

module.exports = EmployeeController;
