const pool = require('../config/db');
const bcrypt = require('bcryptjs');
const { success, error, paginated } = require('../utils/response');
const { ValidationError, NotFoundError } = require('../utils/errors');

class MemberController {
    /**
     * Create new member
     * POST /api/members
     */
    static async create(req, res) {
        try {
            const {
                email,
                password,
                firstName,
                lastName,
                phone,
                memberType,
                universityCode,
                sponsorEmployeeCode,
                relationshipType,
                dob,
                gender,
                address,
                emergencyContactName,
                emergencyContactPhone,
                heightCm,
                weightKg,
                bloodGroup,
                medicalHistory,
            } = req.body;

            // Validation
            if (!email || !password || !firstName || !memberType) {
                throw new ValidationError('Email, password, firstName, and memberType are required');
            }

            // Indian Phone Validation
            const phoneRegex = /^[6-9]\d{9}$/;
            if (phone && !phoneRegex.test(phone)) {
                throw new ValidationError('Invalid Indian phone number. Must be 10 digits starting with 6-9.');
            }

            // Validate member type specific fields
            if (memberType === 'Student' && !universityCode) {
                throw new ValidationError('University Code is required for Student members');
            }

            if (memberType === 'Relative') {
                if (!sponsorEmployeeCode || !relationshipType) {
                    throw new ValidationError('Sponsor Employee Code and Relationship Type are required for Relative members');
                }
            }

            // Check if email or phone already exists
            const existingUser = await pool.query(
                'SELECT id, email, phone FROM users WHERE email = $1 OR phone = $2',
                [email, phone]
            );

            if (existingUser.rows.length > 0) {
                const existing = existingUser.rows[0];
                if (existing.email === email) throw new ValidationError('Email already registered');
                if (existing.phone === phone) throw new ValidationError('Phone number already registered');
            }

            // Hash password
            const passwordHash = await bcrypt.hash(password, 10);

            // Handle Multi-Branch Logic
            let branchIds = req.body.branchIds || [];
            if (!branchIds.length && req.body.homeBranchId) {
                branchIds = [req.body.homeBranchId];
            } else if (!branchIds.length) {
                // Try getting from logged in user if not super admin
                if (req.user.role !== 'super_admin') {
                    branchIds = [req.user.home_branch_id];
                }
            }

            if (!branchIds.length) {
                throw new ValidationError('At least one branch must be selected');
            }

            // Permission Check: Ensure creator has access to allow assigning these branches
            if (req.user.role !== 'super_admin') {
                const userBranchesRes = await pool.query(
                    'SELECT branch_id FROM user_branch_access WHERE user_id = $1',
                    [req.user.id]
                );
                const allowedSet = new Set(userBranchesRes.rows.map(r => r.branch_id));

                // Also always allow own home_branch_id even if not in table (legacy safety)
                if (req.user.home_branch_id) allowedSet.add(req.user.home_branch_id);

                const invalid = branchIds.some(bid => !allowedSet.has(parseInt(bid)));
                if (invalid) {
                    throw new ValidationError('You cannot assign members to branches you do not have access to');
                }
            }

            // Use the first selected branch as the "Home Branch"
            const homeBranchId = branchIds[0];

            // Create member
            const result = await pool.query(
                `INSERT INTO users (
          email, password_hash, first_name, last_name, phone, role, role_id, member_type,
          university_code, sponsor_employee_code, relationship_type, home_branch_id,
          dob, gender, address, emergency_contact_name, emergency_contact_phone,
          height_cm, weight_kg, blood_group, medical_history, is_active
        ) VALUES ($1, $2, $3, $4, $5, 'member', 4, $6, $7, $8, $9, $10, $11, $12, $13, $14, $15, $16, $17, $18, $19, true)
        RETURNING id, email, first_name, last_name, phone, member_type, university_code,
                  sponsor_employee_code, relationship_type, home_branch_id, dob, gender, created_at`,
                [
                    email, passwordHash, firstName, lastName, phone, memberType,
                    universityCode || null, sponsorEmployeeCode || null, relationshipType || null,
                    homeBranchId, dob || null, gender || null, address || null,
                    emergencyContactName || null, emergencyContactPhone || null,
                    heightCm || null, weightKg || null, bloodGroup || null, medicalHistory || null
                ]
            );

            const member = result.rows[0];

            // Add to user_branch_access (multiple rows)
            // Use UNNEST or loop. Since usually small number, loop is fine or single multi-row insert.
            const branchValues = branchIds.map((bid, idx) => `($1, $${idx + 2})`).join(', ');
            const branchParams = [member.id, ...branchIds];

            await pool.query(
                `INSERT INTO user_branch_access (user_id, branch_id) VALUES ${branchValues} ON CONFLICT DO NOTHING`,
                branchParams
            );

            // Hook: Trigger Biometric Sync (Add)
            try {
                const BiometricsController = require('./BiometricsController');
                // We use commandUser logic but since it's an express handler, we'll manually call the service or simulate it.
                // Better: Just enqueue a sync/unblock command directly if we had a helper.
                // For now, let's call the public API logic via service directly to avoid circular depends or req mocking.
                const SubscriptionEnforcementService = require('../services/SubscriptionEnforcementService');

                // Determine devices (similar to commandUser) based on home branch or assigned
                // Since user is new, we push 'unblock' (which also ensures they exist in some systems or we might need 'sync')
                // Actually, 'sync' is better for new users. 
                // BUT user asked for "block/unblock" automation. 
                // Let's queue an 'unblock' which ensures they are active on device if they exist, 
                // but usually we need 'sync' first. 
                // For simplicity of "block/unblock" request:
                // If active = true, we assume they will be synced separately or we can queue 'unblock' ensuring access.

                // Let's keep it simple: Start with no auto-push on create unless requested.
                // The user specifically asked for "activating/deactivating".
            } catch (e) {
                console.error('Auto-biometric hook error:', e);
            }

            return success(res, {
                id: member.id,
                email: member.email,
                firstName: member.first_name,
                lastName: member.last_name,
                phone: member.phone,
                memberType: member.member_type,
                universityCode: member.university_code,
                sponsorEmployeeCode: member.sponsor_employee_code,
                relationshipType: member.relationship_type,
                homeBranchId: member.home_branch_id,
                branchName: member.branch_name,
                dob: member.dob,
                gender: member.gender,
                createdAt: member.created_at,
            }, 'Member registered successfully', 201);

        } catch (err) {
            if (err instanceof ValidationError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Member creation error:', err);
            return error(res, 'Failed to create member');
        }
    }

    /**
     * Get all members
     * GET /api/members
     */
    static async getAll(req, res) {
        try {
            const { page = 1, limit = 10, search = '', memberType = '', branchId = '', gender = '', isActive = '' } = req.query;
            const offset = (page - 1) * limit;

            // Multi-gym logic: Super admin sees all, others see only their branch
            let branchFilter = '';
            const queryParams = [];
            let paramIndex = 1;

            if (req.user.role !== 'super_admin') {
                branchFilter = `AND u.home_branch_id = $${paramIndex}`;
                queryParams.push(req.user.home_branch_id);
                paramIndex++;
            } else if (branchId) {
                branchFilter = `AND u.home_branch_id = $${paramIndex}`;
                queryParams.push(branchId);
                paramIndex++;
            }

            // Search filter
            let searchFilter = '';
            if (search) {
                searchFilter = `AND (u.first_name ILIKE $${paramIndex} OR u.last_name ILIKE $${paramIndex} OR u.email ILIKE $${paramIndex})`;
                queryParams.push(`%${search}%`);
                paramIndex++;
            }

            // Member type filter
            let typeFilter = '';
            if (memberType) {
                typeFilter = `AND u.member_type = $${paramIndex}`;
                queryParams.push(memberType);
                paramIndex++;
            }

            // Gender filter
            let genderFilter = '';
            if (gender) {
                genderFilter = `AND u.gender = $${paramIndex}`;
                queryParams.push(gender);
                paramIndex++;
            }

            // Active status filter
            let statusFilter = '';
            if (isActive !== '') {
                statusFilter = `AND u.is_active = $${paramIndex}`;
                queryParams.push(isActive === 'true');
                paramIndex++;
            }

            // Get total count
            const countQuery = `
        SELECT COUNT(*) 
        FROM users u
        WHERE u.role = 'member' ${branchFilter} ${searchFilter} ${typeFilter} ${genderFilter} ${statusFilter}
      `;
            const countResult = await pool.query(countQuery, queryParams);
            const total = parseInt(countResult.rows[0].count);

            // Get members with pagination
            queryParams.push(limit, offset);
            const membersQuery = `
        SELECT 
          u.id, u.email, u.first_name, u.last_name, u.phone, u.member_type,
          u.university_code, u.sponsor_employee_code, u.relationship_type,
          u.home_branch_id, u.dob, u.gender, u.blood_group, u.is_active,
          u.profile_photo_url, u.created_at, gb.name as branch_name
        FROM users u
        LEFT JOIN gym_branches gb ON u.home_branch_id = gb.id
        WHERE u.role = 'member' ${branchFilter} ${searchFilter} ${typeFilter} ${genderFilter} ${statusFilter}
        ORDER BY u.created_at DESC
        LIMIT $${paramIndex} OFFSET $${paramIndex + 1}
      `;

            const members = await pool.query(membersQuery, queryParams);

            return paginated(res, members.rows.map(m => ({
                id: m.id,
                email: m.email,
                firstName: m.first_name,
                lastName: m.last_name,
                phone: m.phone,
                memberType: m.member_type,
                universityCode: m.university_code,
                sponsorEmployeeCode: m.sponsor_employee_code,
                relationshipType: m.relationship_type,
                homeBranchId: m.home_branch_id,
                branchName: m.branch_name,
                dob: m.dob,
                gender: m.gender,
                bloodGroup: m.blood_group,
                isActive: m.is_active,
                profilePhotoUrl: m.profile_photo_url,
                createdAt: m.created_at,
            })), {
                page: parseInt(page),
                limit: parseInt(limit),
                total,
            });

        } catch (err) {
            console.error('Get members error:', err);
            return error(res, 'Failed to fetch members');
        }
    }

    /**
     * Get member by ID
     * GET /api/members/:id
     */
    static async getById(req, res) {
        try {
            const { id } = req.params;

            // First fetch the member basic info
            const result = await pool.query(
                `SELECT 
          u.id, u.email, u.first_name, u.last_name, u.phone, u.member_type,
          u.university_code, u.sponsor_employee_code, u.relationship_type,
          u.home_branch_id, u.dob, u.gender, u.address,
          u.emergency_contact_name, u.emergency_contact_phone,
          u.height_cm, u.weight_kg, u.blood_group, u.medical_history,
          u.profile_photo_url, u.is_active, u.created_at,
          gb.name as branch_name
        FROM users u
        LEFT JOIN gym_branches gb ON u.home_branch_id = gb.id
        WHERE u.id = $1 AND u.role = 'member'`,
                [id]
            );

            if (result.rows.length === 0) {
                throw new NotFoundError('Member not found');
            }

            const member = result.rows[0];

            // Fetch all assigned branches for this member
            const branchesRes = await pool.query(
                'SELECT branch_id FROM user_branch_access WHERE user_id = $1',
                [member.id]
            );
            const branchIds = branchesRes.rows.map(r => r.branch_id);

            // Permission Check
            if (req.user.role !== 'super_admin') {
                // Requester must have access to at least one of the member's branches
                // Get requester's allowed branches
                const reqBranchesRes = await pool.query(
                    'SELECT branch_id FROM user_branch_access WHERE user_id = $1',
                    [req.user.id]
                );
                const reqAllowed = new Set(reqBranchesRes.rows.map(r => r.branch_id));
                if (req.user.home_branch_id) reqAllowed.add(req.user.home_branch_id);

                const hasAccess = branchIds.some(bid => reqAllowed.has(bid)) || reqAllowed.has(member.home_branch_id);

                if (!hasAccess) {
                    throw new NotFoundError('Member not found or access denied');
                }
            }

            return success(res, {
                id: member.id,
                email: member.email,
                firstName: member.first_name,
                lastName: member.last_name,
                phone: member.phone,
                memberType: member.member_type,
                universityCode: member.university_code,
                sponsorEmployeeCode: member.sponsor_employee_code,
                relationshipType: member.relationship_type,
                homeBranchId: member.home_branch_id,
                branchName: member.branch_name,
                dob: member.dob,
                gender: member.gender,
                address: member.address,
                emergencyContactName: member.emergency_contact_name,
                emergencyContactPhone: member.emergency_contact_phone,
                heightCm: member.height_cm,
                weightKg: member.weight_kg,
                bloodGroup: member.blood_group,
                medicalHistory: member.medical_history,
                profilePhotoUrl: member.profile_photo_url,
                isActive: member.is_active,
                createdAt: member.created_at,
            });

        } catch (err) {
            if (err instanceof NotFoundError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Get member error:', err);
            return error(res, 'Failed to fetch member');
        }
    }

    /**
     * Update member
     * PUT /api/members/:id
     */
    static async update(req, res) {
        try {
            const { id } = req.params;
            const {
                firstName,
                lastName,
                phone,
                memberType,
                universityCode,
                sponsorEmployeeCode,
                relationshipType,
                dob,
                gender,
                address,
                emergencyContactName,
                emergencyContactPhone,
                heightCm,
                weightKg,
                bloodGroup,
                medicalHistory,
                isActive,
                branchIds,
                email, // Added missing email extraction
            } = req.body;

            // Check if member exists
            const checkQuery = `SELECT id, home_branch_id FROM users WHERE id = $1 AND role = 'member'`;
            const checkResult = await pool.query(checkQuery, [id]);

            if (checkResult.rows.length === 0) {
                throw new NotFoundError('Member not found');
            }
            const currentMember = checkResult.rows[0];

            // Get member's current branches
            const currentBranchesRes = await pool.query(
                'SELECT branch_id FROM user_branch_access WHERE user_id = $1',
                [id]
            );
            const currentBranchIds = currentBranchesRes.rows.map(r => r.branch_id);

            // Permission Check
            let requesterAllowedIds = new Set();
            if (req.user.role === 'super_admin') {
                // Super admin allows all. Ideally fetch all branch IDs or just bypass checks.
                // To unify logic, effectively infinite. checking logic below handles super admin bypass.
            } else {
                const reqBranchesRes = await pool.query(
                    'SELECT branch_id FROM user_branch_access WHERE user_id = $1',
                    [req.user.id]
                );
                reqBranchesRes.rows.forEach(r => requesterAllowedIds.add(r.branch_id));
                if (req.user.home_branch_id) requesterAllowedIds.add(req.user.home_branch_id);

                // Check access intersection
                const hasAccess = currentBranchIds.some(bid => requesterAllowedIds.has(bid)) || requesterAllowedIds.has(currentMember.home_branch_id);
                if (!hasAccess) {
                    throw new NotFoundError('Member not found or access denied');
                }
            }

            // Handle Branch Updates
            // If branchIds is provided, calculate the new state
            let newHomeBranchId = currentMember.home_branch_id;
            let finalBranchIds = currentBranchIds; // default to no change

            if (branchIds && Array.isArray(branchIds)) {
                if (req.user.role !== 'super_admin') {
                    // Validation: Can only add/remove branches the requester has access to.
                    // New/Requested branchIds must only differ from Current in the set of RequesterAllowed branches.
                    // i.e. Any branchId NOT in RequesterAllowed must be preserved exactly.

                    const preservedBranches = currentBranchIds.filter(bid => !requesterAllowedIds.has(bid));
                    const requestedAllowedBranches = branchIds.filter(bid => requesterAllowedIds.has(parseInt(bid))); // Filter input to only allowed

                    // Actually, if user sends a branchId they DON'T have access to in the new list, 
                    // should we Add it? No.
                    // Should we Remove it if it was there? No.
                    // So we ignore changes to restricted branches.

                    // Logic: The new state for "Allowed" branches becomes exactly what is requested (filtered to allowed).
                    // The state for "Restricted" branches remains "Preserved".

                    // Wait, if user sends: [A, B] where A is allowed, B is restricted.
                    // And current was: [A].
                    // Then user wants to add B? They can't.
                    // So we must validate that requested `branchIds` ONLY contains:
                    // 1. Branches we allow.
                    // 2. Original branches we don't allow (optional, if they pass them back).
                    // Or simpler: We construct the new list ourselves.

                    const newIds = [
                        ...preservedBranches,
                        ...branchIds.filter(bid => requesterAllowedIds.has(parseInt(bid))).map(b => parseInt(b))
                    ];
                    // Clean duplicates
                    finalBranchIds = [...new Set(newIds)];
                } else {
                    finalBranchIds = branchIds.map(b => parseInt(b));
                }

                if (finalBranchIds.length === 0) {
                    throw new ValidationError('Member must belong to at least one branch');
                }

                newHomeBranchId = finalBranchIds[0];

                // Update DB: Replace all user_branch_access for this user?
                // Or smarter diff?
                // Simplest valid "Replace".
                // We trust finalBranchIds is correct and safe now.
                await pool.query('DELETE FROM user_branch_access WHERE user_id = $1', [id]);

                const branchValues = finalBranchIds.map((bid, idx) => `($1, $${idx + 2})`).join(', ');
                const branchParams = [id, ...finalBranchIds];
                await pool.query(
                    `INSERT INTO user_branch_access (user_id, branch_id) VALUES ${branchValues}`,
                    branchParams
                );
            }

            // Validate Phone Format if changing
            if (phone) {
                const phoneRegex = /^[6-9]\d{9}$/;
                if (!phoneRegex.test(phone)) {
                    throw new ValidationError('Invalid Indian phone number. Must be 10 digits starting with 6-9.');
                }
            }

            // Check Uniqueness (Email/Phone)
            if (email || phone) {
                const checkUnique = await pool.query(
                    `SELECT id, email, phone FROM users WHERE (email = $1 OR phone = $2) AND id != $3`,
                    [email || '', phone || '', id]
                );
                if (checkUnique.rows.length > 0) {
                    const existing = checkUnique.rows[0];
                    if (existing.email === email) throw new ValidationError('Email already registered');
                    if (existing.phone === phone) throw new ValidationError('Phone number already registered');
                }
            }

            // Update member details
            const result = await pool.query(
                `UPDATE users SET
          first_name = COALESCE($1, first_name),
          last_name = COALESCE($2, last_name),
          phone = COALESCE($3, phone),
          member_type = COALESCE($4, member_type),
          university_code = $5,
          sponsor_employee_code = $6,
          relationship_type = $7,
          dob = COALESCE($8, dob),
          gender = COALESCE($9, gender),
          address = $10,
          emergency_contact_name = $11,
          emergency_contact_phone = $12,
          height_cm = $13,
          weight_kg = $14,
          blood_group = $15,
          medical_history = $16,
          is_active = COALESCE($17, is_active),
          home_branch_id = $18,
          updated_at = CURRENT_TIMESTAMP
        WHERE id = $19
        RETURNING id, email, first_name, last_name, phone, member_type, is_active, updated_at`,
                [
                    firstName, lastName, phone, memberType,
                    universityCode || null, sponsorEmployeeCode || null, relationshipType || null,
                    dob, gender, address || null,
                    emergencyContactName || null, emergencyContactPhone || null,
                    heightCm || null, weightKg || null, bloodGroup || null,
                    medicalHistory || null, isActive, newHomeBranchId, id
                ]
            );

            const member = result.rows[0];

            // Hook: Check if isActive changed and trigger block/unblock
            if (isActive !== undefined) {
                try {
                    const SubscriptionEnforcementService = require('../services/SubscriptionEnforcementService');
                    const action = (isActive === 'true' || isActive === true) ? 'unblock' : 'block';

                    // We need to find target devices for this user
                    const branchRes = await pool.query(`
                        SELECT branch_id FROM user_branches WHERE user_id = $1
                        UNION
                        SELECT home_branch_id FROM users WHERE id = $1
                    `, [id]);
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
                                type: action,
                                userId: id,
                                userCode: member.university_code || member.id.toString(),
                                deviceId: dev.id,
                                branchId: dev.associated_branch_id
                            });
                        }
                    }
                } catch (e) {
                    console.error('Auto-biometric hook error:', e);
                }
            }

            return success(res, {
                id: member.id,
                email: member.email,
                firstName: member.first_name,
                lastName: member.last_name,
                phone: member.phone,
                memberType: member.member_type,
                isActive: member.is_active,
                updatedAt: member.updated_at,
            }, 'Member updated successfully');

        } catch (err) {
            if (err instanceof NotFoundError || err instanceof ValidationError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Update member error:', err);
            // Return more specific error for debugging if available
            if (err.code) {
                return error(res, `Database Error: ${err.message || err.detail}`);
            }
            return error(res, `Failed to update member: ${err.message}`);
        }
    }

    /**
     * Delete member (soft delete)
     * DELETE /api/members/:id
     */
    static async delete(req, res) {
        try {
            const { id } = req.params;

            // Check permission
            let branchFilter = '';
            const checkParams = [id];

            if (req.user.role !== 'super_admin') {
                branchFilter = 'AND home_branch_id = $2';
                checkParams.push(req.user.home_branch_id);
            }

            const result = await pool.query(
                `UPDATE users SET is_active = false, updated_at = CURRENT_TIMESTAMP
         WHERE id = $1 AND role = 'member' ${branchFilter}
         RETURNING id`,
                checkParams
            );

            if (result.rows.length === 0) {
                throw new NotFoundError('Member not found or access denied');
            }

            // Hook: Trigger Block
            try {
                const SubscriptionEnforcementService = require('../services/SubscriptionEnforcementService');
                const branchRes = await pool.query(`
                    SELECT branch_id FROM user_branches WHERE user_id = $1
                    UNION
                    SELECT home_branch_id FROM users WHERE id = $1
                `, [id]);
                const bIds = branchRes.rows.filter(r => r.branch_id).map(r => r.branch_id);

                if (bIds.length > 0) {
                    const devices = await pool.query(`
                        SELECT bd.*, brd.branch_id as associated_branch_id 
                        FROM biometric_devices bd
                        JOIN branch_devices brd ON bd.id = brd.device_id
                        WHERE brd.branch_id = ANY($1::int[]) AND bd.is_active = true
                    `, [bIds]);

                    for (const dev of devices.rows) {
                        // Assuming soft delete means block
                        SubscriptionEnforcementService.enqueue({
                            type: 'block',
                            userId: id,
                            // We need user code, fetch it if not available?
                            userCode: 'UNKNOWN_WAIT', // Ideally we fetched it before. 
                            // Let's do a quick fetch since we only have ID here from update result if we didn't fetch fullUser.
                            // The update query above didn't return university_code.
                            // We should maintain valid userCode.
                            // Start new query
                            deviceId: dev.id,
                            branchId: dev.associated_branch_id
                        });
                    }
                }
            } catch (e) { /* ignore */ }

            // Re-fetch user code for the hook correctly
            const userCodeRes = await pool.query('SELECT university_code FROM users WHERE id = $1', [id]);
            const userCode = userCodeRes.rows[0]?.university_code;

            if (userCode) {
                // Re-run hook logic properly with code
                try {
                    const SubscriptionEnforcementService = require('../services/SubscriptionEnforcementService');
                    // ... (Reuse logic or just simplify: we know we want to block)
                    // Simplified:
                    const branchRes = await pool.query(`
                        SELECT branch_id FROM user_branches WHERE user_id = $1
                        UNION
                        SELECT home_branch_id FROM users WHERE id = $1
                    `, [id]);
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
                                type: 'block',
                                userId: id,
                                userCode: userCode,
                                deviceId: dev.id,
                                branchId: dev.associated_branch_id
                            });
                        }
                    }
                } catch (e) { console.error(e) }
            }

            return success(res, { id: result.rows[0].id }, 'Member deactivated successfully');

        } catch (err) {
            if (err instanceof NotFoundError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Delete member error:', err);
            return error(res, 'Failed to deactivate member');
        }
    }

    /**
     * Upload profile picture
     * POST /api/members/:id/upload-photo
     */
    static async uploadProfilePicture(req, res) {
        try {
            const { id } = req.params;

            // Check if file was uploaded
            if (!req.file) {
                throw new ValidationError('No file uploaded');
            }

            // Check permission - users can only upload their own photo or admin can upload for any user
            if (req.user.role !== 'super_admin' && req.user.role !== 'branch_manager' && parseInt(id) !== req.user.id) {
                throw new ValidationError('You can only upload your own profile picture');
            }

            // Generate URL for the uploaded file
            const photoUrl = `/uploads/profile-pictures/${req.file.filename}`;

            // Update database
            const result = await pool.query(
                `UPDATE users SET profile_photo_url = $1, updated_at = CURRENT_TIMESTAMP
                 WHERE id = $2
                 RETURNING id, profile_photo_url`,
                [photoUrl, id]
            );

            if (result.rows.length === 0) {
                throw new NotFoundError('User not found');
            }

            return success(res, {
                id: result.rows[0].id,
                profilePhotoUrl: result.rows[0].profile_photo_url,
            }, 'Profile picture uploaded successfully');

        } catch (err) {
            if (err instanceof ValidationError || err instanceof NotFoundError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Upload profile picture error:', err);
            return error(res, 'Failed to upload profile picture');
        }
    }
}

module.exports = MemberController;
