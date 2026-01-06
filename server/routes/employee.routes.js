const express = require('express');
const router = express.Router();
const EmployeeController = require('../controllers/EmployeeController');
const { protect } = require('../middleware/auth');
const { can } = require('../middleware/rbac');

// Apply auth middleware to all routes
router.use(protect);

router.get('/', can('employee.read'), EmployeeController.getAll);
router.post('/', can('employee.create'), EmployeeController.create);

// Add update/delete
router.get('/:id', can('employee.read'), EmployeeController.getById);
router.put('/:id', can('employee.update'), EmployeeController.update);
// router.delete('/:id', checkPermission('employee.delete'), EmployeeController.delete);

module.exports = router;
