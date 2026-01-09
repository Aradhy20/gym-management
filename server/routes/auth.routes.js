const express = require('express');
const router = express.Router();

const AuthController = require('../controllers/AuthController');
const { protectWithAppToken } = require('../middleware/appAuth');
const { can } = require('../middleware/rbac');

/**
 * NEW: Login handled by app backend (proxy)
 * Frontend calls gym -> gym calls app -> returns APP_JWT
 */
router.post('/login', AuthController.loginViaApp);
router.post('/request-otp', AuthController.requestOtpViaApp);
router.post('/verify-otp', AuthController.verifyOtpViaApp);

/**
 * OPTIONAL: keep legacy endpoints only if old clients exist
 * If you keep them, put them under /legacy to avoid conflicts.
 */
router.post('/legacy/login', AuthController.login);
router.post('/legacy/refresh', AuthController.refresh);

/**
 * Protected routes using App JWT
 */
router.get('/me', protectWithAppToken, AuthController.me);
router.post('/exchange', protectWithAppToken, AuthController.exchange);

/**
 * Branch manager registers/links a member in gym
 */
router.post('/register', protectWithAppToken, can('member.create'), AuthController.register);

module.exports = router;
