const express = require('express');
const router = express.Router();
const AttendanceController = require('../controllers/AttendanceController');
const { protect, authorize } = require('../middleware/auth');

// Get logs (All employees if admin/manager, own if member)
router.get('/logs', protect, AttendanceController.getLogs);

// Trigger manual sync (Admin/Manager only)
router.post('/sync', protect, authorize('super_admin', 'branch_manager'), AttendanceController.sync);

module.exports = router;
