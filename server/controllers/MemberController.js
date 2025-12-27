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

            // Validate member type specific fields
            if (memberType === 'Student' && !universityCode) {
                throw new ValidationError('University Code is required for Student members');
            }

            if (memberType === 'Relative') {
                if (!sponsorEmployeeCode || !relationshipType) {
                    throw new ValidationError('Sponsor Employee Code and Relationship Type are required for Relative members');
                }
            }

            // Check if email already exists
            const existingUser = await pool.query(
                'SELECT id FROM users WHERE email = $1',
                [email]
            );

            if (existingUser.rows.length > 0) {
                throw new ValidationError('Email already registered');
            }

            // Hash password
            const passwordHash = await bcrypt.hash(password, 10);

            // Get home branch from logged-in user (for multi-gym logic)
            const homeBranchId = req.user.home_branch_id;

            // Create member
            const result = await pool.query(
                `INSERT INTO users (
          email, password_hash, first_name, last_name, phone, role, member_type,
          university_code, sponsor_employee_code, relationship_type, home_branch_id,
          dob, gender, address, emergency_contact_name, emergency_contact_phone,
          height_cm, weight_kg, blood_group, medical_history, is_active
        ) VALUES ($1, $2, $3, $4, $5, 'member', $6, $7, $8, $9, $10, $11, $12, $13, $14, $15, $16, $17, $18, $19, true)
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

            // Multi-gym logic: Check permission
            let branchFilter = '';
            const queryParams = [id];

            if (req.user.role !== 'super_admin') {
                branchFilter = 'AND u.home_branch_id = $2';
                queryParams.push(req.user.home_branch_id);
            }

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
        WHERE u.id = $1 AND u.role = 'member' ${branchFilter}`,
                queryParams
            );

            if (result.rows.length === 0) {
                throw new NotFoundError('Member not found');
            }

            const member = result.rows[0];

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
            } = req.body;

            // Check if member exists and user has permission
            let branchFilter = '';
            const checkParams = [id];

            if (req.user.role !== 'super_admin') {
                branchFilter = 'AND home_branch_id = $2';
                checkParams.push(req.user.home_branch_id);
            }

            const checkResult = await pool.query(
                `SELECT id FROM users WHERE id = $1 AND role = 'member' ${branchFilter}`,
                checkParams
            );

            if (checkResult.rows.length === 0) {
                throw new NotFoundError('Member not found or access denied');
            }

            // Update member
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
          updated_at = CURRENT_TIMESTAMP
        WHERE id = $18
        RETURNING id, email, first_name, last_name, phone, member_type, is_active, updated_at`,
                [
                    firstName, lastName, phone, memberType,
                    universityCode || null, sponsorEmployeeCode || null, relationshipType || null,
                    dob, gender, address || null,
                    emergencyContactName || null, emergencyContactPhone || null,
                    heightCm || null, weightKg || null, bloodGroup || null,
                    medicalHistory || null, isActive, id
                ]
            );

            const member = result.rows[0];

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
            return error(res, 'Failed to update member');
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
