const express = require('express');
const router = express.Router();
const BiometricsController = require('../controllers/BiometricsController');
const authMiddleware = require('../middleware/auth');
const { can } = require('../middleware/rbac');

// All routes require authentication
router.use(authMiddleware);

// Device sync (mock ESSL)
router.post('/sync', can('biometric.sync'), BiometricsController.syncDevice);

// Device management
router.get('/devices', can('biometric.read'), BiometricsController.getDevices);
router.post('/devices', can('biometric.create'), BiometricsController.registerDevice);

// Block/Unblock users
router.post('/users/:userId/block', can('biometric.block'), BiometricsController.blockUser);
router.post('/users/:userId/unblock', can('biometric.block'), BiometricsController.unblockUser);
router.get('/users/:userId/status', can('biometric.read'), BiometricsController.getUserStatus);

// Logs
router.get('/logs', can('biometric.read'), BiometricsController.getLogs);
router.get('/logs/member/:memberId', can('biometric.read'), BiometricsController.getMemberLogs);

// Reports
router.get('/reports/daily', can('report.read'), BiometricsController.getDailyReport);

module.exports = router;
