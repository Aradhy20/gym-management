const express = require('express');
const router = express.Router();
const SubscriptionController = require('../controllers/SubscriptionController');
const { protectWithAppToken } = require('../middleware/appAuth');
const { can } = require('../middleware/rbac');
const uploadProof = require('../middleware/uploadProof');

// All routes require authentication
router.use(protectWithAppToken);

// Get all subscriptions
router.get('/', can('subscription.read'), SubscriptionController.getAll);

// Get cancellation requests (Must be before /:id)
router.get('/cancel-requests', can('subscription.read'), SubscriptionController.getCancellationRequests);

// Approve cancellation
// Using subscription.delete as it results in cancellation, or subscription.update
router.post('/cancel-requests/:requestId/approve', can('subscription.cancel'), uploadProof.single('proof'), SubscriptionController.approveCancellation);

// Reject cancellation
router.post('/cancel-requests/:requestId/reject', can('subscription.update'), SubscriptionController.rejectCancellation);

// Request cancellation
router.post('/:id/cancel-request', can('subscription.cancel_request'), uploadProof.single('proof'), SubscriptionController.requestCancellation);

// Get subscription by ID
router.get('/:id', can('subscription.read'), SubscriptionController.getById);

// Create subscription
router.post('/', can('subscription.create'), SubscriptionController.create);

// Freeze subscription
router.post('/:id/freeze', can('subscription.update'), SubscriptionController.freeze);

// Unfreeze subscription
router.post('/:id/unfreeze', can('subscription.update'), SubscriptionController.unfreeze);

// Renew subscription
router.post('/:id/renew', can('subscription.create'), SubscriptionController.renew);

// Cancel subscription (soft delete)
router.delete('/:id', can('subscription.cancel'), SubscriptionController.cancel);

// Get member's active subscription
router.get('/member/:memberId', can('subscription.read'), SubscriptionController.getMemberSubscription);

module.exports = router;
