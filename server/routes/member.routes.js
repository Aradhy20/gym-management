const express = require('express');
const router = express.Router();
const MemberController = require('../controllers/MemberController');
const { protectWithAppToken } = require('../middleware/appAuth');
const { can } = require('../middleware/rbac');
const upload = require('../middleware/upload');
const bulkUploadMiddleware = require('../middleware/bulkUpload');

// All member routes require authentication
router.use(protectWithAppToken);

// Create member
// Use 'photo' field for profile picture upload
router.post('/', can('member.create'), upload.single('photo'), MemberController.create);

// Bulk Operations
router.get('/bulk-template', MemberController.downloadBulkTemplate);
router.post('/bulk-upload', can('member.create'), bulkUploadMiddleware.single('file'), MemberController.bulkUpload);

// Get all members
router.get('/', can('member.read'), MemberController.getAll);

// Get member by ID
router.get('/:id', can('member.read'), MemberController.getById);

// Sync with Main App
router.post('/:id/sync', can('member.sync'), MemberController.syncWithMainApp);

// Update member
router.put('/:id', can('member.update'), MemberController.update);

// Delete (deactivate) member
router.delete('/:id', can('member.delete'), MemberController.delete);


router.post('/:id/upload-photo', can('member.update'), upload.single('photo'), MemberController.uploadPhoto);

module.exports = router;

