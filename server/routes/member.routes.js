const express = require('express');
const router = express.Router();
const MemberController = require('../controllers/MemberController');
const { protectWithAppToken } = require('../middleware/appAuth');
const { can } = require('../middleware/rbac');

// All member routes require authentication
router.use(protectWithAppToken);

// Create member
router.post('/', can('member.create'), MemberController.create);

// Get all members
router.get('/', can('member.read'), MemberController.getAll);

// Get member by ID
router.get('/:id', can('member.read'), MemberController.getById);

// Update member
router.put('/:id', can('member.update'), MemberController.update);

// Delete (deactivate) member
router.delete('/:id', can('member.delete'), MemberController.delete);

// Upload profile picture
const upload = require('../middleware/upload');
router.post('/:id/upload-photo', upload.single('photo'), MemberController.uploadProfilePicture);

module.exports = router;
