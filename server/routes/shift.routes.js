const express = require('express');
const router = express.Router();
const ShiftController = require('../controllers/ShiftController');

// Middleware to check auth
const { protect } = require('../middleware/auth');
const { can } = require('../middleware/rbac');

router.use(protect);

// List shifts
router.get('/', ShiftController.getShifts);

// Create shift (Manager+)
router.post('/', can('settings.manage'), ShiftController.createShift);

// Update shift
router.put('/:id', can('settings.manage'), ShiftController.updateShift);

// Delete shift
router.delete('/:id', can('settings.manage'), ShiftController.deleteShift);

module.exports = router;
