const express = require('express');
const router = express.Router();
const BiometricsController = require('../controllers/BiometricsController');
const { protectWithAppToken } = require('../middleware/appAuth');
const { can } = require('../middleware/rbac');

// All routes require authentication
router.use(protectWithAppToken);

// Device sync (mock ESSL)
router.post('/sync', can('biometric.sync'), BiometricsController.syncDevice);

// Device management
router.get('/devices', can('biometric.read'), BiometricsController.getDevices);
router.post('/devices', can('biometric.create'), BiometricsController.registerDevice);
router.put('/devices/:id', can('biometric.create'), BiometricsController.updateDevice); // Re-using create permission or add biometric.update
router.post('/device-groups', can('biometric.create'), BiometricsController.configureDeviceGroup);

// Block/Unblock users
router.post('/users/:userId/block', can('biometric.block'), BiometricsController.blockUser);
router.post('/users/:userId/unblock', can('biometric.block'), BiometricsController.unblockUser);
router.post('/users/:userId/command', can('biometric.block'), BiometricsController.commandUser);
router.post('/sync-user/:userId', can('biometric.sync'), BiometricsController.syncUser);
router.get('/users/:userId/status', can('biometric.read'), BiometricsController.getUserStatus);

// Logs
router.get('/logs', can('biometric.read'), BiometricsController.getLogs);
router.get('/logs/member/:memberId', can('biometric.read'), BiometricsController.getMemberLogs);

// Reports
router.get('/reports/daily', can('report.read'), BiometricsController.getDailyReport);

module.exports = router;
