const prisma = require('../config/prismaClient');
const bcrypt = require('bcryptjs');
const axios = require('axios');

const JwtService = require('../services/JwtService');
const { success, error } = require('../utils/response');
const { ValidationError, UnauthorizedError } = require('../utils/errors');

const APP_API_BASE_URL = process.env.APP_API_BASE_URL; // e.g. https://app.admin.tmu.ac.in

class AuthController {

  // ============================
  // NEW: PROXY AUTH VIA APP API
  // ============================

  static async loginViaApp(req, res) {
    console.log("APP_API_BASE_URL =", APP_API_BASE_URL);

    try {
      if (!APP_API_BASE_URL) {
        return error(res, 'APP_API_BASE_URL not configured in gym .env', 500);
      }

      const { user_id, password, device_token, device_platform } = req.body;

      if (!user_id || !password) {
        throw new ValidationError('user_id and password are required');
      }
      if (!device_platform) {
        throw new ValidationError('device_platform is required');
      }

      const r = await axios.post(
        `${APP_API_BASE_URL}/auth/login`,
        { user_id, password, device_token, device_platform },
        { timeout: 15000 }
      );

      // Return app response as-is (it includes token + user)
      return success(res, r.data, 'Login successful');
    } catch (err) {
      const status = err.response?.status || 500;
      const msg = err.response?.data?.message || 'Login failed';
      return error(res, msg, status);
    }
  }

  static async requestOtpViaApp(req, res) {
    try {
      if (!APP_API_BASE_URL) {
        return error(res, 'APP_API_BASE_URL not configured in gym .env', 500);
      }

      const { contact } = req.body;
      if (!contact) throw new ValidationError('contact is required');

      const r = await axios.post(
        `${APP_API_BASE_URL}/auth/request-otp`,
        { contact },
        { timeout: 15000 }
      );

      return success(res, r.data, 'OTP sent');
    } catch (err) {
      const status = err.response?.status || 500;
      const msg = err.response?.data?.message || 'OTP request failed';
      return error(res, msg, status);
    }
  }

  static async verifyOtpViaApp(req, res) {
    try {
      if (!APP_API_BASE_URL) {
        return error(res, 'APP_API_BASE_URL not configured in gym .env', 500);
      }

      const { contact, otp, device_token, device_platform } = req.body;

      if (!contact || !otp) throw new ValidationError('contact and otp are required');
      if (!device_platform) throw new ValidationError('device_platform is required');

      const r = await axios.post(
        `${APP_API_BASE_URL}/auth/verify-otp`,
        { contact, otp, device_token, device_platform },
        { timeout: 15000 }
      );

      return success(res, r.data, 'Login successful');
    } catch (err) {
      const status = err.response?.status || 500;
      const msg = err.response?.data?.message || 'OTP verify failed';
      return error(res, msg, status);
    }
  }


  // ============================
  // LEGACY GYM LOGIN (OPTIONAL)
  // ============================

  static async login(req, res) {
    try {
      const { email, password } = req.body;

      if (!email || !password) {
        throw new ValidationError('Email and password are required');
      }

      const user = await prisma.users.findUnique({
        where: { email },
        include: {
          roles: {
            include: {
              role_permissions: { include: { permissions: true } }
            }
          },
          gym_branches: true
        }
      });

      if (!user) throw new UnauthorizedError('Invalid email or password');
      if (!user.is_active) throw new UnauthorizedError('Your account has been deactivated');

      const validPassword = await bcrypt.compare(password, user.password_hash);
      if (!validPassword) throw new UnauthorizedError('Invalid email or password');

      const tokens = JwtService.generateTokens(user);

      // ✅ Fix: flatten roles permissions
      const permissions = (user.roles || [])
        .flatMap(r => (r.role_permissions || []).map(rp => rp.permissions?.slug))
        .filter(Boolean);

      const userData = {
        id: user.id,
        email: user.email,
        firstName: user.first_name,
        lastName: user.last_name,
        role: user.role,
        homeBranchId: user.home_branch_id,
        branchName: user.gym_branches?.name || null,
        memberType: user.member_type,
        permissions,
        profilePhotoUrl: user.profile_photo_url,
      };

      return success(res, { user: userData, ...tokens }, 'Login successful');
    } catch (err) {
      if (err instanceof ValidationError || err instanceof UnauthorizedError) {
        return error(res, err.message, err.statusCode);
      }
      console.error('Login error:', err);
      return error(res, 'Login failed');
    }
  }

  static async refresh(req, res) {
    try {
      const { refreshToken } = req.body;
      if (!refreshToken) throw new ValidationError('Refresh token is required');

      const decoded = JwtService.verifyRefreshToken(refreshToken);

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


  // ============================
  // PROTECTED ROUTES (APP JWT)
  // ============================

  static async me(req, res) {
    try {
      const userId = req.user.gymUserId;

      const user = await prisma.users.findUnique({
        where: { id: userId },
        include: { gym_branches: true }
      });

      if (!user) throw new UnauthorizedError('User not found');

      return success(res, {
        id: user.id,
        authUserId: req.user.authUserId,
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

  static async register(req, res) {
    try {
      const {
        authUserId,
        email,
        firstName,
        lastName,
        phone,
        role,
        homeBranchId,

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
        profilePhotoUrl,
      } = req.body;

      if (!authUserId || !homeBranchId) {
        throw new ValidationError('authUserId and homeBranchId are required');
      }

      const phoneRegex = /^[6-9]\d{9}$/;
      if (phone && !phoneRegex.test(phone)) {
        throw new ValidationError('Invalid Indian phone number. Must be 10 digits starting with 6-9.');
      }

      const alreadyLinked = await prisma.users.findFirst({
        where: { auth_user_id: authUserId }
      });
      if (alreadyLinked) throw new ValidationError('This user is already registered in gym');

      if (email || phone) {
        const existingByContact = await prisma.users.findFirst({
          where: {
            OR: [
              email ? { email } : undefined,
              phone ? { phone } : undefined
            ].filter(Boolean)
          }
        });

        if (existingByContact && !existingByContact.auth_user_id) {
          const updated = await prisma.users.update({
            where: { id: existingByContact.id },
            data: {
              auth_user_id: authUserId,
              home_branch_id: homeBranchId,
              first_name: firstName ?? existingByContact.first_name,
              last_name: lastName ?? existingByContact.last_name,
              phone: phone ?? existingByContact.phone,
              email: email ?? existingByContact.email,
              role: role ?? existingByContact.role,
              member_type: memberType ?? existingByContact.member_type,
              university_code: universityCode ?? existingByContact.university_code,
              sponsor_employee_code: sponsorEmployeeCode ?? existingByContact.sponsor_employee_code,
              relationship_type: relationshipType ?? existingByContact.relationship_type,
              dob: dob ?? existingByContact.dob,
              gender: gender ?? existingByContact.gender,
              address: address ?? existingByContact.address,
              emergency_contact_name: emergencyContactName ?? existingByContact.emergency_contact_name,
              emergency_contact_phone: emergencyContactPhone ?? existingByContact.emergency_contact_phone,
              height_cm: heightCm ?? existingByContact.height_cm,
              weight_kg: weightKg ?? existingByContact.weight_kg,
              blood_group: bloodGroup ?? existingByContact.blood_group,
              profile_photo_url: profilePhotoUrl ?? existingByContact.profile_photo_url,
            }
          });

          return success(res, {
            id: updated.id,
            authUserId: updated.auth_user_id,
            email: updated.email,
            firstName: updated.first_name,
            lastName: updated.last_name,
            homeBranchId: updated.home_branch_id
          }, 'Member linked to existing gym profile successfully', 201);
        }

        if (existingByContact && existingByContact.auth_user_id) {
          throw new ValidationError('Email/phone already registered with another gym account');
        }
      }

      const newUser = await prisma.users.create({
        data: {
          auth_user_id: authUserId,
          email: email || null,
          first_name: firstName || null,
          last_name: lastName || null,
          phone: phone || null,
          role: role || 'member',
          home_branch_id: homeBranchId,

          member_type: memberType || null,
          university_code: universityCode || null,
          sponsor_employee_code: sponsorEmployeeCode || null,
          relationship_type: relationshipType || null,
          dob: dob || null,
          gender: gender || null,
          address: address || null,
          emergency_contact_name: emergencyContactName || null,
          emergency_contact_phone: emergencyContactPhone || null,
          height_cm: heightCm || null,
          weight_kg: weightKg || null,
          blood_group: bloodGroup || null,
          profile_photo_url: profilePhotoUrl || null,
        }
      });

      return success(res, {
        id: newUser.id,
        authUserId: newUser.auth_user_id,
        email: newUser.email,
        firstName: newUser.first_name,
        lastName: newUser.last_name,
        role: newUser.role,
        homeBranchId: newUser.home_branch_id,
      }, 'Member registered successfully', 201);

    } catch (err) {
      if (err instanceof ValidationError) {
        return error(res, err.message, err.statusCode);
      }
      console.error('Registration error:', err);
      return error(res, 'Registration failed');
    }
  }

  static async exchange(req, res) {
    return AuthController.me(req, res);
  }
}

module.exports = AuthController;
