const express = require('express');
const router = express.Router();
const PackageController = require('../controllers/PackageController');
const { protectWithAppToken } = require('../middleware/appAuth');
const { can } = require('../middleware/rbac');

// All routes require authentication
router.use(protectWithAppToken);

// Get all packages
router.get('/', can('package.read'), PackageController.getAll);

// Get package by ID
router.get('/:id', can('package.read'), PackageController.getById);

// Create package
router.post('/', can('package.create'), PackageController.create);

// Update package
router.put('/:id', can('package.update'), PackageController.update);

// Delete package
router.delete('/:id', can('package.delete'), PackageController.delete);

module.exports = router;
