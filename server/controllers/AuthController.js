const prisma = require('../config/prismaClient');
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
            const user = await prisma.users.findUnique({
                where: { email },
                include: {
                    roles: {
                        include: {
                            role_permissions: {
                                include: {
                                    permissions: true
                                }
                            }
                        }
                    },
                    gym_branches: true
                }
            });

            if (!user) {
                throw new UnauthorizedError('Invalid email or password');
            }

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

            // Extract permissions slug array
            const permissions = user.roles?.role_permissions?.map(rp => rp.permissions?.slug).filter(Boolean) || [];

            // Return user data (without password)
            const userData = {
                id: user.id,
                email: user.email,
                firstName: user.first_name,
                lastName: user.last_name,
                role: user.role,
                homeBranchId: user.home_branch_id,
                branchName: user.gym_branches?.name || null,
                memberType: user.member_type,
                permissions: permissions,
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

            const user = await prisma.users.findUnique({
                where: { id: userId },
                include: {
                    gym_branches: true
                }
            });

            if (!user) {
                throw new UnauthorizedError('User not found');
            }

            return success(res, {
                id: user.id,
                email: user.email,
                firstName: user.first_name,
                lastName: user.last_name,
                phone: user.phone,
                role: user.role,
                homeBranchId: user.home_branch_id,
                branchName: user.gym_branches?.name || null,
                memberType: user.member_type,
                universityCode: user.university_code,
                sponsorEmployeeCode: user.sponsor_employee_code,
                relationshipType: user.relationship_type,
                dob: user.dob,
                gender: user.gender,
                address: user.address,
                emergencyContactName: user.emergency_contact_name,
                emergencyContactPhone: user.emergency_contact_phone,
                heightCm: user.height_cm ? parseFloat(user.height_cm) : null,
                weightKg: user.weight_kg ? parseFloat(user.weight_kg) : null,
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
            const existingUser = await prisma.users.findFirst({
                where: {
                    OR: [
                        { email: email },
                        { phone: phone }
                    ]
                }
            });

            if (existingUser) {
                if (existingUser.email === email) throw new ValidationError('Email already registered');
                if (existingUser.phone === phone) throw new ValidationError('Phone number already registered');
            }

            // Hash password
            const passwordHash = await bcrypt.hash(password, 10);

            // Create user
            const newUser = await prisma.users.create({
                data: {
                    email,
                    password_hash: passwordHash,
                    first_name: firstName,
                    last_name: lastName,
                    phone,
                    role,
                    home_branch_id: homeBranchId
                }
            });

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
