const express = require('express');
const router = express.Router();
const MemberController = require('../controllers/MemberController');
const { protectWithAppToken } = require('../middleware/appAuth');
const { can } = require('../middleware/rbac');
const upload = require('../middleware/upload');

// All member routes require authentication
router.use(protectWithAppToken);

// Create member
// Use 'photo' field for profile picture upload
router.post('/', can('member.create'), upload.single('photo'), MemberController.create);

// Get all members
router.get('/', can('member.read'), MemberController.getAll);

// Get member by ID
router.get('/:id', can('member.read'), MemberController.getById);

// Update member
router.put('/:id', can('member.update'), MemberController.update);

// Delete (deactivate) member
router.delete('/:id', can('member.delete'), MemberController.delete);

// Upload profile picture
// Upload profile picture
router.post('/:id/upload-photo', upload.single('photo'), MemberController.uploadProfilePicture);

module.exports = router;
