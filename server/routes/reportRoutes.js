const express = require('express');
const router = express.Router();
const ReportController = require('../controllers/ReportController');
const { protectWithAppToken } = require('../middleware/appAuth');
const { roleIs } = require('../middleware/rbac');

// All reports require authentication. 

// MIR
router.get('/mir', protectWithAppToken, roleIs(['super_admin', 'branch_manager']), ReportController.getMIRReport);

// Collection
router.get('/collection', protectWithAppToken, roleIs(['super_admin', 'branch_manager']), ReportController.getCollectionReport);

// Inactive / Cancelled
router.get('/inactive', protectWithAppToken, roleIs(['super_admin', 'branch_manager']), ReportController.getInactiveReport);

// Expiring
router.get('/expiring', protectWithAppToken, roleIs(['super_admin', 'branch_manager']), ReportController.getExpiringReport);

// Attendance
router.get('/attendance', protectWithAppToken, roleIs(['super_admin', 'branch_manager']), ReportController.getAttendanceReport);

module.exports = router;
