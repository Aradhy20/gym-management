const express = require('express');
const router = express.Router();
const AuthController = require('../controllers/AuthController');
const authMiddleware = require('../middleware/auth');
const { can } = require('../middleware/rbac');

// Public routes
router.post('/login', AuthController.login);
router.post('/refresh', AuthController.refresh);

// Protected routes
router.get('/me', authMiddleware, AuthController.me);
router.post('/register', authMiddleware, can('member.create'), AuthController.register);

module.exports = router;
