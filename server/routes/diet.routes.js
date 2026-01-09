const express = require('express');
const router = express.Router();
const DietController = require('../controllers/DietController');
const { protectWithAppToken } = require('../middleware/appAuth');
const { can } = require('../middleware/rbac');

// All routes require authentication
router.use(protectWithAppToken);

// Food library
router.get('/foods', can('diet.read'), DietController.getAllFoods);
router.get('/foods/:id', can('diet.read'), DietController.getFoodById);
router.post('/foods', can('diet.create'), DietController.createFood);

// Nutrition calculator
router.post('/calculate', can('diet.read'), DietController.calculateNutrition);

// Diet plans
router.get('/plans', can('diet.read'), DietController.getAllPlans);
router.post('/plans', can('diet.create'), DietController.createPlan);
router.get('/plans/:id', can('diet.read'), DietController.getPlanById);

module.exports = router;
