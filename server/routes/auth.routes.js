const express = require('express');
const router = express.Router();
const AuthController = require('../controllers/AuthController');
const { protect } = require('../middleware/auth');
const { can } = require('../middleware/rbac');

// Public routes
router.post('/login', AuthController.login);
router.post('/refresh', AuthController.refresh);

// Protected routes
router.get('/me', protect, AuthController.me);
router.post('/register', protect, can('member.create'), AuthController.register);

module.exports = router;
