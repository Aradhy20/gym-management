const express = require('express');
const router = express.Router();
const EmployeeController = require('../controllers/EmployeeController');
const { protectWithAppToken } = require('../middleware/appAuth');
const { can } = require('../middleware/rbac');
const upload = require('../middleware/upload');

// Apply auth middleware to all routes
router.use(protectWithAppToken);

router.get('/', can('employee.read'), EmployeeController.getAll);
router.post('/', can('employee.create'), upload.single('photo'), EmployeeController.create);

// Add update/delete
router.get('/:id', can('employee.read'), EmployeeController.getById);
router.put('/:id', can('employee.update'), upload.single('photo'), EmployeeController.update);
// router.delete('/:id', checkPermission('employee.delete'), EmployeeController.delete);

// Upload profile picture
router.post('/:id/upload-photo', upload.single('photo'), EmployeeController.uploadProfilePicture);

module.exports = router;
