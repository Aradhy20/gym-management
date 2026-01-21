const express = require('express');
const router = express.Router();
const RbacController = require('../controllers/RbacController');
const { protectWithAppToken } = require('../middleware/appAuth');
const { can } = require('../middleware/rbac'); // Using new RBAC middleware

// All routes require authentication
router.use(protectWithAppToken);

// Roles Management
// Assuming 'rbac.manage' permission controls all, or break down if needed.
// For now, let's assume 'super_admin' role check or a specific permission is needed.
// 'data.access_all' is a super admin perm, let's use that or create 'rbac.manage'.
// Let's create 'rbac.manage' in the seed or just use 'data.access_all' for now for simplicity,
// OR assume the user doing this is super_admin. The 'can' middleware handles permissions.
// The user didn't ask to create 'rbac.manage', so I'll trust 'data.access_all' implies high privilege, 
// OR I should add 'rbac.manage' to the list if I want to be strict.
// For this step I will assume "data.access_all" covers it or just role 'super_admin' logic if I was using old ways,
// but since we moved to permissions, I'll stick to 'data.access_all' as a proxy for "Super Admin" power for now.

const adminOnly = can('data.access_all');

router.get('/roles', adminOnly, RbacController.getRoles);
router.post('/roles', adminOnly, RbacController.createRole);
router.put('/roles/:id', adminOnly, RbacController.updateRole);
router.delete('/roles/:id', adminOnly, RbacController.deleteRole);

// Permissions Management
router.get('/permissions', adminOnly, RbacController.getPermissions);
router.post('/permissions', adminOnly, RbacController.createPermission);
router.put('/permissions/:id', adminOnly, RbacController.updatePermission);

// Role-Permissions Assignment
router.get('/roles/:id/permissions', adminOnly, RbacController.getRolePermissions);
router.post('/roles/:id/permissions', adminOnly, RbacController.assignPermissions);

module.exports = router;
