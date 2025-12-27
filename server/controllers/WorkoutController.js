const pool = require('../config/db');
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
            const offset = (page - 1) * limit;

            let whereClause = '';
            const queryParams = [];
            let paramIndex = 1;

            // Search filter
            if (search) {
                whereClause = `WHERE name ILIKE $${paramIndex}`;
                queryParams.push(`%${search}%`);
                paramIndex++;
            }

            // Muscle group filter
            if (muscleGroup) {
                const filter = whereClause ? `AND muscle_group = $${paramIndex}` : `WHERE muscle_group = $${paramIndex}`;
                whereClause += filter;
                queryParams.push(muscleGroup);
                paramIndex++;
            }

            // Equipment filter
            if (equipment) {
                const filter = whereClause ? `AND equipment = $${paramIndex}` : `WHERE equipment = $${paramIndex}`;
                whereClause += filter;
                queryParams.push(equipment);
                paramIndex++;
            }

            // Get total count
            const countQuery = `SELECT COUNT(*) FROM exercises ${whereClause}`;
            const countResult = await pool.query(countQuery, queryParams);
            const total = parseInt(countResult.rows[0].count);

            // Get exercises
            queryParams.push(limit, offset);
            const exercisesQuery = `
        SELECT id, name, description, muscle_group, equipment, difficulty_level
        FROM exercises
        ${whereClause}
        ORDER BY name
        LIMIT $${paramIndex} OFFSET $${paramIndex + 1}
      `;

            const exercises = await pool.query(exercisesQuery, queryParams);

            return paginated(res, exercises.rows.map(ex => ({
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

            const result = await pool.query(
                `SELECT id, name, description, muscle_group, equipment, difficulty_level
         FROM exercises WHERE id = $1`,
                [id]
            );

            if (result.rows.length === 0) {
                throw new NotFoundError('Exercise not found');
            }

            const exercise = result.rows[0];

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

            const result = await pool.query(
                `INSERT INTO exercises (name, description, muscle_group, equipment, difficulty_level)
         VALUES ($1, $2, $3, $4, $5)
         RETURNING id, name, description, muscle_group, equipment, difficulty_level`,
                [name, description || null, muscleGroup, equipment || 'bodyweight', difficultyLevel || 'intermediate']
            );

            const exercise = result.rows[0];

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
            const offset = (page - 1) * limit;

            let whereClause = '';
            const queryParams = [];
            let paramIndex = 1;

            if (memberId) {
                whereClause = 'WHERE member_id = $1';
                queryParams.push(memberId);
                paramIndex++;
            }

            // Get total count
            const countQuery = `SELECT COUNT(*) FROM workout_plans ${whereClause}`;
            const countResult = await pool.query(countQuery, queryParams);
            const total = parseInt(countResult.rows[0].count);

            // Get plans
            queryParams.push(limit, offset);
            const plansQuery = `
        SELECT wp.id, wp.name, wp.description, wp.difficulty_level,
               wp.member_id, wp.created_by, wp.is_active, wp.created_at,
               u.first_name, u.last_name
        FROM workout_plans wp
        LEFT JOIN users u ON wp.member_id = u.id
        ${whereClause}
        ORDER BY wp.created_at DESC
        LIMIT $${paramIndex} OFFSET $${paramIndex + 1}
      `;

            const plans = await pool.query(plansQuery, queryParams);

            return paginated(res, plans.rows.map(plan => ({
                id: plan.id,
                name: plan.name,
                description: plan.description,
                difficultyLevel: plan.difficulty_level,
                memberId: plan.member_id,
                memberName: plan.first_name ? `${plan.first_name} ${plan.last_name}` : null,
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

            // Create plan
            const planResult = await pool.query(
                `INSERT INTO workout_plans (name, description, difficulty_level, member_id, created_by, is_active)
         VALUES ($1, $2, $3, $4, $5, true)
         RETURNING id, name, description, difficulty_level, member_id, created_by, is_active, created_at`,
                [name, description || null, difficultyLevel || 'intermediate', memberId || null, req.user.id]
            );

            const plan = planResult.rows[0];

            // Add days if provided
            if (days && Array.isArray(days)) {
                for (const day of days) {
                    const { dayName, dayNumber, exercises } = day;

                    const dayResult = await pool.query(
                        `INSERT INTO workout_plan_days (plan_id, day_name, day_number)
             VALUES ($1, $2, $3)
             RETURNING id`,
                        [plan.id, dayName, dayNumber || 1]
                    );

                    const dayId = dayResult.rows[0].id;

                    // Add exercises to day
                    if (exercises && Array.isArray(exercises)) {
                        for (const exercise of exercises) {
                            await pool.query(
                                `INSERT INTO workout_plan_exercises (day_id, exercise_id, sets, reps, rest_seconds)
                 VALUES ($1, $2, $3, $4, $5)`,
                                [dayId, exercise.exerciseId, exercise.sets || 3, exercise.reps || 10, exercise.restSeconds || 60]
                            );
                        }
                    }
                }
            }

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

            // Get plan
            const planResult = await pool.query(
                `SELECT wp.id, wp.name, wp.description, wp.difficulty_level,
                wp.member_id, wp.created_by, wp.is_active, wp.created_at,
                u.first_name, u.last_name
         FROM workout_plans wp
         LEFT JOIN users u ON wp.member_id = u.id
         WHERE wp.id = $1`,
                [id]
            );

            if (planResult.rows.length === 0) {
                throw new NotFoundError('Workout plan not found');
            }

            const plan = planResult.rows[0];

            // Get days
            const daysResult = await pool.query(
                `SELECT id, day_name, day_number
         FROM workout_plan_days
         WHERE plan_id = $1
         ORDER BY day_number`,
                [id]
            );

            const days = [];

            for (const day of daysResult.rows) {
                // Get exercises for this day
                const exercisesResult = await pool.query(
                    `SELECT wpe.exercise_id, wpe.sets, wpe.reps, wpe.rest_seconds,
                  e.name, e.muscle_group, e.equipment
           FROM workout_plan_exercises wpe
           JOIN exercises e ON wpe.exercise_id = e.id
           WHERE wpe.day_id = $1`,
                    [day.id]
                );

                days.push({
                    id: day.id,
                    dayName: day.day_name,
                    dayNumber: day.day_number,
                    exercises: exercisesResult.rows.map(ex => ({
                        exerciseId: ex.exercise_id,
                        name: ex.name,
                        muscleGroup: ex.muscle_group,
                        equipment: ex.equipment,
                        sets: ex.sets,
                        reps: ex.reps,
                        restSeconds: ex.rest_seconds,
                    })),
                });
            }

            return success(res, {
                id: plan.id,
                name: plan.name,
                description: plan.description,
                difficultyLevel: plan.difficulty_level,
                memberId: plan.member_id,
                memberName: plan.first_name ? `${plan.first_name} ${plan.last_name}` : null,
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

            // Check if plan exists
            const planCheck = await pool.query('SELECT id FROM workout_plans WHERE id = $1', [planId]);
            if (planCheck.rows.length === 0) {
                throw new NotFoundError('Workout plan not found');
            }

            // Update plan with member
            await pool.query(
                'UPDATE workout_plans SET member_id = $1, updated_at = CURRENT_TIMESTAMP WHERE id = $2',
                [memberId, planId]
            );

            return success(res, { planId, memberId }, 'Workout plan assigned successfully');

        } catch (err) {
            if (err instanceof NotFoundError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Assign workout plan error:', err);
            return error(res, 'Failed to assign workout plan');
        }
    }
}

module.exports = WorkoutController;
