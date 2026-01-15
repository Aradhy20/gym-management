const express = require('express');
const router = express.Router();
const IntegrationController = require('../controllers/IntegrationController');
const { protectWithAppToken } = require('../middleware/appAuth');

// Lookup user in Main App (Accessible by staff+ who register users)
// GET /api/integrations/search-user?code=...&type=student|employee
router.get('/search-user', protectWithAppToken, IntegrationController.searchUser);

module.exports = router;
