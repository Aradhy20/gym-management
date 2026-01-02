const pool = require('../config/db');
const bcrypt = require('bcryptjs');
const JwtService = require('../services/JwtService');
const { success, error } = require('../utils/response');
const { ValidationError, UnauthorizedError } = require('../utils/errors');

class AuthController {
    /**
     * Login user
     * POST /api/auth/login
     */
    static async login(req, res) {
        try {
            const { email, password } = req.body;

            // Validation
            if (!email || !password) {
                throw new ValidationError('Email and password are required');
            }

            // Find user with permissions
            const userQuery = `
                SELECT u.id, u.email, u.password_hash, u.first_name, u.last_name, u.role, u.home_branch_id, u.is_active, u.member_type, u.profile_photo_url,
                gb.name as branch_name,
                array_agg(p.slug) as permissions
                FROM users u
                LEFT JOIN roles r ON u.role_id = r.id
                LEFT JOIN role_permissions rp ON r.id = rp.role_id
                LEFT JOIN permissions p ON rp.permission_id = p.id
                LEFT JOIN gym_branches gb ON u.home_branch_id = gb.id
                WHERE u.email = $1
                GROUP BY u.id, u.profile_photo_url, gb.name
                `;

            const result = await pool.query(userQuery, [email]);

            if (result.rows.length === 0) {
                throw new UnauthorizedError('Invalid email or password');
            }

            const user = result.rows[0];

            // Check if user is active
            if (!user.is_active) {
                throw new UnauthorizedError('Your account has been deactivated');
            }

            // Verify password
            const validPassword = await bcrypt.compare(password, user.password_hash);
            if (!validPassword) {
                throw new UnauthorizedError('Invalid email or password');
            }

            // Generate tokens
            const tokens = JwtService.generateTokens(user);

            // Return user data (without password)
            const userData = {
                id: user.id,
                email: user.email,
                firstName: user.first_name,
                lastName: user.last_name,
                role: user.role,
                homeBranchId: user.home_branch_id,
                branchName: user.branch_name,
                memberType: user.member_type,
                permissions: user.permissions || [],
                profilePhotoUrl: user.profile_photo_url,
            };

            return success(res, {
                user: userData,
                ...tokens,
            }, 'Login successful');

        } catch (err) {
            if (err instanceof ValidationError || err instanceof UnauthorizedError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Login error:', err);
            return error(res, 'Login failed');
        }
    }

    /**
     * Get current user profile
     * GET /api/auth/me
     */
    static async me(req, res) {
        try {
            const userId = req.user.id;

            const result = await pool.query(
                `SELECT u.id, u.email, u.first_name, u.last_name, u.phone, u.role, u.home_branch_id,
                u.member_type, u.university_code, u.sponsor_employee_code, u.relationship_type,
                u.dob, u.gender, u.address, u.emergency_contact_name, u.emergency_contact_phone,
                u.height_cm, u.weight_kg, u.blood_group, u.profile_photo_url, u.created_at,
                gb.name as branch_name
         FROM users u
         LEFT JOIN gym_branches gb ON u.home_branch_id = gb.id
         WHERE u.id = $1`,
                [userId]
            );

            if (result.rows.length === 0) {
                throw new UnauthorizedError('User not found');
            }

            const user = result.rows[0];

            return success(res, {
                id: user.id,
                email: user.email,
                firstName: user.first_name,
                lastName: user.last_name,
                phone: user.phone,
                role: user.role,
                homeBranchId: user.home_branch_id,
                branchName: user.branch_name,
                memberType: user.member_type,
                universityCode: user.university_code,
                sponsorEmployeeCode: user.sponsor_employee_code,
                relationshipType: user.relationship_type,
                dob: user.dob,
                gender: user.gender,
                address: user.address,
                emergencyContactName: user.emergency_contact_name,
                emergencyContactPhone: user.emergency_contact_phone,
                heightCm: user.height_cm,
                weightKg: user.weight_kg,
                bloodGroup: user.blood_group,
                profilePhotoUrl: user.profile_photo_url,
                createdAt: user.created_at,
                permissions: req.user.permissions || [],
            }, 'Profile retrieved successfully');

        } catch (err) {
            console.error('Get profile error:', err);
            return error(res, 'Failed to fetch profile');
        }
    }

    /**
     * Refresh access token
     * POST /api/auth/refresh
     */
    static async refresh(req, res) {
        try {
            const { refreshToken } = req.body;

            if (!refreshToken) {
                throw new ValidationError('Refresh token is required');
            }

            // Verify refresh token
            const decoded = JwtService.verifyRefreshToken(refreshToken);

            // Generate new access token
            const accessToken = JwtService.generateAccessToken({
                id: decoded.id,
                email: decoded.email,
                role: decoded.role,
                home_branch_id: decoded.home_branch_id,
            });

            return success(res, { accessToken }, 'Token refreshed successfully');

        } catch (err) {
            if (err instanceof ValidationError) {
                return error(res, err.message, err.statusCode);
            }
            return error(res, 'Invalid or expired refresh token', 401);
        }
    }

    /**
     * Register new staff member (admin only)
     * POST /api/auth/register
     */
    static async register(req, res) {
        try {
            const {
                email,
                password,
                firstName,
                lastName,
                phone,
                role,
                homeBranchId,
            } = req.body;

            // Validation
            if (!email || !password || !firstName || !role || !homeBranchId) {
                throw new ValidationError('All required fields must be provided');
            }

            // Indian Phone Validation
            const phoneRegex = /^[6-9]\d{9}$/;
            if (phone && !phoneRegex.test(phone)) {
                throw new ValidationError('Invalid Indian phone number. Must be 10 digits starting with 6-9.');
            }

            // Check if email or phone already exists
            const existingUser = await pool.query(
                'SELECT id, email, phone FROM users WHERE email = $1 OR phone = $2',
                [email, phone || '']
            );

            if (existingUser.rows.length > 0) {
                const existing = existingUser.rows[0];
                if (existing.email === email) throw new ValidationError('Email already registered');
                if (existing.phone === phone) throw new ValidationError('Phone number already registered');
            }

            // Hash password
            const passwordHash = await bcrypt.hash(password, 10);

            // Create user
            const result = await pool.query(
                `INSERT INTO users(email, password_hash, first_name, last_name, phone, role, home_branch_id)
            VALUES($1, $2, $3, $4, $5, $6, $7)
         RETURNING id, email, first_name, last_name, role, home_branch_id`,
                [email, passwordHash, firstName, lastName, phone, role, homeBranchId]
            );

            const newUser = result.rows[0];

            return success(res, {
                id: newUser.id,
                email: newUser.email,
                firstName: newUser.first_name,
                lastName: newUser.last_name,
                role: newUser.role,
                homeBranchId: newUser.home_branch_id,
            }, 'Staff member registered successfully', 201);

        } catch (err) {
            if (err instanceof ValidationError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Registration error:', err);
            return error(res, 'Registration failed');
        }
    }
}

module.exports = AuthController;
