const express = require('express');
const router = express.Router();
const DashboardController = require('../controllers/DashboardController');
const authenticate = require('../middleware/auth');

/**
 * Dashboard Routes
 * All routes require authentication
 */

// Get dashboard statistics
router.get(
    '/stats',
    authenticate,
    DashboardController.getStats
);

module.exports = router;
