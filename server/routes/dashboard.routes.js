const express = require('express');
const router = express.Router();
const DashboardController = require('../controllers/DashboardController');
const { protectWithAppToken } = require('../middleware/appAuth');
router.get('/stats', protectWithAppToken, DashboardController.getStats);
router.get('/analytics', protectWithAppToken, DashboardController.getAnalyticsDetail);

module.exports = router;
