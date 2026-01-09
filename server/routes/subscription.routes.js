const express = require('express');
const router = express.Router();
const SubscriptionController = require('../controllers/SubscriptionController');
const { protectWithAppToken } = require('../middleware/appAuth');
const { can } = require('../middleware/rbac');

// All routes require authentication
router.use(protectWithAppToken);

// Get all subscriptions
router.get('/', can('subscription.read'), SubscriptionController.getAll);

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
router.delete('/:id', can('subscription.delete'), SubscriptionController.cancel);

// Get member's active subscription
router.get('/member/:memberId', can('subscription.read'), SubscriptionController.getMemberSubscription);

module.exports = router;
