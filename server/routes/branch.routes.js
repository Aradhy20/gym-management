const express = require('express');
const router = express.Router();
const BranchController = require('../controllers/BranchController');
const authMiddleware = require('../middleware/auth');
const { can, roleIs } = require('../middleware/rbac');

// All routes require authentication
router.use(authMiddleware);

// Get all branches (all authenticated users can view)
router.get('/', BranchController.getAll);

// Get branch by ID (all authenticated users can view)
router.get('/:id', BranchController.getById);

// Create branch (Super Admin only)
router.post('/', roleIs('super_admin'), BranchController.create);

// Update branch (Super Admin only)
router.put('/:id', roleIs('super_admin'), BranchController.update);

// Delete branch (Super Admin only)
router.delete('/:id', roleIs('super_admin'), BranchController.delete);

module.exports = router;
