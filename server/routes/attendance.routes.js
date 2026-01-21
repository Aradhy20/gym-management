const express = require('express');
const router = express.Router();
const AttendanceController = require('../controllers/AttendanceController');
const { protectWithAppToken } = require('../middleware/appAuth');

const { roleIs } = require('../middleware/rbac');

// Get logs (All employees if admin/manager, own if member)
router.get('/logs', protectWithAppToken, AttendanceController.getLogs);

// Get Member Attendance (Grouped & Filtered)
router.get('/member/:memberId', protectWithAppToken, AttendanceController.getMemberAttendance);

// Get Analytics
router.get('/analytics', protectWithAppToken, roleIs(['super_admin', 'branch_manager']), AttendanceController.getAnalytics);

// Trigger manual sync (Admin/Manager only)
router.post('/sync', protectWithAppToken, roleIs(['super_admin', 'branch_manager']), AttendanceController.sync);

module.exports = router;
