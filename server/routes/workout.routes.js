const express = require('express');
const router = express.Router();
const WorkoutController = require('../controllers/WorkoutController');
const { protectWithAppToken } = require('../middleware/appAuth');
const { can } = require('../middleware/rbac');

// All routes require authentication
router.use(protectWithAppToken);

// Exercise library
router.get('/exercises', can('workout.read'), WorkoutController.getAllExercises);
router.get('/exercises/:id', can('workout.read'), WorkoutController.getExerciseById);
router.post('/exercises', can('workout.create'), WorkoutController.createExercise);

// Workout plans
router.get('/plans', can('workout.read'), WorkoutController.getAllPlans);
router.post('/plans', can('workout.create'), WorkoutController.createPlan);
router.get('/plans/:id', can('workout.read'), WorkoutController.getPlanById);
router.post('/plans/:planId/assign/:memberId', can('workout.update'), WorkoutController.assignPlan);

module.exports = router;
