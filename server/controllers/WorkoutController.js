const prisma = require('../config/prismaClient');
const { success, error, paginated } = require('../utils/response');
const { ValidationError, NotFoundError } = require('../utils/errors');

class WorkoutController {
    /**
     * Get all exercises
     * GET /api/workout/exercises
     */
    static async getAllExercises(req, res) {
        try {
            const { page = 1, limit = 50, search = '', muscleGroup = '', equipment = '' } = req.query;
            const skip = (page - 1) * limit;

            const where = {};
            if (search) where.name = { contains: search, mode: 'insensitive' };
            if (muscleGroup) where.muscle_group = muscleGroup;
            if (equipment) where.equipment = equipment;

            const [exercises, total] = await Promise.all([
                prisma.exercises.findMany({
                    where,
                    skip: parseInt(skip),
                    take: parseInt(limit),
                    orderBy: { name: 'asc' }
                }),
                prisma.exercises.count({ where })
            ]);

            return paginated(res, exercises.map(ex => ({
                id: ex.id,
                name: ex.name,
                description: ex.description,
                muscleGroup: ex.muscle_group,
                equipment: ex.equipment,
                difficultyLevel: ex.difficulty_level,
            })), {
                page: parseInt(page),
                limit: parseInt(limit),
                total,
            });

        } catch (err) {
            console.error('Get exercises error:', err);
            return error(res, 'Failed to fetch exercises');
        }
    }

    /**
     * Get exercise by ID
     * GET /api/workout/exercises/:id
     */
    static async getExerciseById(req, res) {
        try {
            const { id } = req.params;
            const exercisesId = parseInt(id);

            const exercise = await prisma.exercises.findUnique({
                where: { id: exercisesId }
            });

            if (!exercise) {
                throw new NotFoundError('Exercise not found');
            }

            return success(res, {
                id: exercise.id,
                name: exercise.name,
                description: exercise.description,
                muscleGroup: exercise.muscle_group,
                equipment: exercise.equipment,
                difficultyLevel: exercise.difficulty_level,
            });

        } catch (err) {
            if (err instanceof NotFoundError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Get exercise error:', err);
            return error(res, 'Failed to fetch exercise');
        }
    }

    /**
     * Add new exercise
     * POST /api/workout/exercises
     */
    static async createExercise(req, res) {
        try {
            const { name, description, muscleGroup, equipment, difficultyLevel } = req.body;

            // Validation
            if (!name || !muscleGroup) {
                throw new ValidationError('Name and muscle group are required');
            }

            const exercise = await prisma.exercises.create({
                data: {
                    name,
                    description,
                    muscle_group: muscleGroup,
                    equipment: equipment || 'bodyweight',
                    difficulty_level: difficultyLevel || 'intermediate'
                }
            });

            return success(res, {
                id: exercise.id,
                name: exercise.name,
                description: exercise.description,
                muscleGroup: exercise.muscle_group,
                equipment: exercise.equipment,
                difficultyLevel: exercise.difficulty_level,
            }, 'Exercise added successfully', 201);

        } catch (err) {
            if (err instanceof ValidationError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Create exercise error:', err);
            return error(res, 'Failed to add exercise');
        }
    }

    /**
     * Get all workout plans
     * GET /api/workout/plans
     */
    static async getAllPlans(req, res) {
        try {
            const { page = 1, limit = 10, memberId = '' } = req.query;
            const skip = (page - 1) * limit;

            const where = {};
            if (memberId) where.member_id = parseInt(memberId);

            const [plans, total] = await Promise.all([
                prisma.workout_plans.findMany({
                    where,
                    skip: parseInt(skip),
                    take: parseInt(limit),
                    orderBy: { created_at: 'desc' },
                    include: { users: true }
                }),
                prisma.workout_plans.count({ where })
            ]);

            return paginated(res, plans.map(plan => ({
                id: plan.id,
                name: plan.name,
                description: plan.description,
                difficultyLevel: plan.difficulty_level,
                memberId: plan.member_id,
                memberName: plan.users ? `${plan.users.first_name} ${plan.users.last_name}` : null,
                createdBy: plan.created_by,
                isActive: plan.is_active,
                createdAt: plan.created_at,
            })), {
                page: parseInt(page),
                limit: parseInt(limit),
                total,
            });

        } catch (err) {
            console.error('Get workout plans error:', err);
            return error(res, 'Failed to fetch workout plans');
        }
    }

    /**
     * Create workout plan
     * POST /api/workout/plans
     */
    static async createPlan(req, res) {
        try {
            const { name, description, difficultyLevel, memberId, days } = req.body;

            if (!name) {
                throw new ValidationError('Plan name is required');
            }

            // Transaction for complex creation
            const plan = await prisma.$transaction(async (tx) => {
                // 1. Create Plan
                const newPlan = await tx.workout_plans.create({
                    data: {
                        name,
                        description,
                        difficulty_level: difficultyLevel || 'intermediate',
                        member_id: memberId ? parseInt(memberId) : null,
                        created_by: req.user.id,
                        is_active: true
                    }
                });

                // 2. Add Days
                if (days && Array.isArray(days)) {
                    for (const day of days) {
                        const { dayName, dayNumber, exercises } = day;
                        const newDay = await tx.workout_plan_days.create({
                            data: {
                                plan_id: newPlan.id,
                                day_name: dayName,
                                day_number: dayNumber || 1
                            }
                        });

                        // 3. Add Exercises to Day
                        if (exercises && Array.isArray(exercises)) {
                            // Prepare data for createMany
                            const exercisesData = exercises.map(ex => ({
                                day_id: newDay.id,
                                exercise_id: parseInt(ex.exerciseId),
                                sets: ex.sets || 3,
                                reps: ex.reps || 10,
                                rest_seconds: ex.restSeconds || 60
                            }));

                            if (exercisesData.length > 0) {
                                await tx.workout_plan_exercises.createMany({
                                    data: exercisesData
                                });
                            }
                        }
                    }
                }

                return newPlan;
            });

            return success(res, {
                id: plan.id,
                name: plan.name,
                description: plan.description,
                difficultyLevel: plan.difficulty_level,
                memberId: plan.member_id,
                createdBy: plan.created_by,
                isActive: plan.is_active,
                createdAt: plan.created_at,
            }, 'Workout plan created successfully', 201);

        } catch (err) {
            if (err instanceof ValidationError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Create workout plan error:', err);
            return error(res, 'Failed to create workout plan');
        }
    }

    /**
     * Get workout plan by ID with days and exercises
     * GET /api/workout/plans/:id
     */
    static async getPlanById(req, res) {
        try {
            const { id } = req.params;
            const planId = parseInt(id);

            const plan = await prisma.workout_plans.findUnique({
                where: { id: planId },
                include: {
                    users: true,
                    workout_plan_days: {
                        orderBy: { day_number: 'asc' },
                        include: {
                            workout_plan_exercises: {
                                include: {
                                    exercises: true
                                }
                            }
                        }
                    }
                }
            });

            if (!plan) {
                throw new NotFoundError('Workout plan not found');
            }

            const days = plan.workout_plan_days.map(day => ({
                id: day.id,
                dayName: day.day_name,
                dayNumber: day.day_number,
                exercises: day.workout_plan_exercises.map(wpe => ({
                    exerciseId: wpe.exercise_id,
                    name: wpe.exercises.name,
                    muscleGroup: wpe.exercises.muscle_group,
                    equipment: wpe.exercises.equipment,
                    sets: wpe.sets,
                    reps: wpe.reps,
                    restSeconds: wpe.rest_seconds,
                }))
            }));

            return success(res, {
                id: plan.id,
                name: plan.name,
                description: plan.description,
                difficultyLevel: plan.difficulty_level,
                memberId: plan.member_id,
                memberName: plan.users ? `${plan.users.first_name} ${plan.users.last_name}` : null,
                createdBy: plan.created_by,
                isActive: plan.is_active,
                createdAt: plan.created_at,
                days,
            });

        } catch (err) {
            if (err instanceof NotFoundError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Get workout plan error:', err);
            return error(res, 'Failed to fetch workout plan');
        }
    }

    /**
     * Assign workout plan to member
     * POST /api/workout/plans/:planId/assign/:memberId
     */
    static async assignPlan(req, res) {
        try {
            const { planId, memberId } = req.params;
            const pId = parseInt(planId);
            const mId = parseInt(memberId);

            // Check if plan exists
            const plan = await prisma.workout_plans.findUnique({ where: { id: pId } });
            if (!plan) throw new NotFoundError('Workout plan not found');

            // Update plan with member
            await prisma.workout_plans.update({
                where: { id: pId },
                data: { member_id: mId }
            });

            return success(res, { planId: pId, memberId: mId }, 'Workout plan assigned successfully');

        } catch (err) {
            if (err instanceof NotFoundError) {
                return error(res, err.message, err.statusCode);
            }
            if (err.code === 'P2003') return error(res, 'Member not found', 404); // Foreign key fails
            console.error('Assign workout plan error:', err);
            return error(res, 'Failed to assign workout plan');
        }
    }
}

module.exports = WorkoutController;
