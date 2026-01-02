const express = require('express');
const router = express.Router();
const ValidationController = require('../controllers/ValidationController');

router.get('/check-user', ValidationController.checkUserExistence);

module.exports = router;
