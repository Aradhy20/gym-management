const pool = require('../config/db');
const { success, error, paginated } = require('../utils/response');
const { ValidationError, NotFoundError } = require('../utils/errors');

class DietController {
    /**
     * Get all foods from library
     * GET /api/diet/foods
     */
    static async getAllFoods(req, res) {
        try {
            const { page = 1, limit = 50, search = '', category = '' } = req.query;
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

            // Category filter
            if (category) {
                const filter = whereClause ? `AND category = $${paramIndex}` : `WHERE category = $${paramIndex}`;
                whereClause += filter;
                queryParams.push(category);
                paramIndex++;
            }

            // Get total count
            const countQuery = `SELECT COUNT(*) FROM food_library ${whereClause}`;
            const countResult = await pool.query(countQuery, queryParams);
            const total = parseInt(countResult.rows[0].count);

            // Get foods
            queryParams.push(limit, offset);
            const foodsQuery = `
        SELECT id, name, category, serving_size, calories_per_serving,
               protein_per_serving, carbs_per_serving, fats_per_serving, fiber_per_serving
        FROM food_library
        ${whereClause}
        ORDER BY name
        LIMIT $${paramIndex} OFFSET $${paramIndex + 1}
      `;

            const foods = await pool.query(foodsQuery, queryParams);

            return paginated(res, foods.rows.map(food => ({
                id: food.id,
                name: food.name,
                category: food.category,
                servingSize: food.serving_size,
                caloriesPerServing: parseFloat(food.calories_per_serving),
                proteinPerServing: parseFloat(food.protein_per_serving),
                carbsPerServing: parseFloat(food.carbs_per_serving),
                fatsPerServing: parseFloat(food.fats_per_serving),
                fiberPerServing: parseFloat(food.fiber_per_serving),
            })), {
                page: parseInt(page),
                limit: parseInt(limit),
                total,
            });

        } catch (err) {
            console.error('Get foods error:', err);
            return error(res, 'Failed to fetch foods');
        }
    }

    /**
     * Get food by ID
     * GET /api/diet/foods/:id
     */
    static async getFoodById(req, res) {
        try {
            const { id } = req.params;

            const result = await pool.query(
                `SELECT id, name, category, serving_size, calories_per_serving,
                protein_per_serving, carbs_per_serving, fats_per_serving, fiber_per_serving
         FROM food_library WHERE id = $1`,
                [id]
            );

            if (result.rows.length === 0) {
                throw new NotFoundError('Food not found');
            }

            const food = result.rows[0];

            return success(res, {
                id: food.id,
                name: food.name,
                category: food.category,
                servingSize: food.serving_size,
                caloriesPerServing: parseFloat(food.calories_per_serving),
                proteinPerServing: parseFloat(food.protein_per_serving),
                carbsPerServing: parseFloat(food.carbs_per_serving),
                fatsPerServing: parseFloat(food.fats_per_serving),
                fiberPerServing: parseFloat(food.fiber_per_serving),
            });

        } catch (err) {
            if (err instanceof NotFoundError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Get food error:', err);
            return error(res, 'Failed to fetch food');
        }
    }

    /**
     * Add new food to library
     * POST /api/diet/foods
     */
    static async createFood(req, res) {
        try {
            const {
                name,
                category,
                servingSize,
                caloriesPerServing,
                proteinPerServing,
                carbsPerServing,
                fatsPerServing,
                fiberPerServing,
            } = req.body;

            // Validation
            if (!name || !category || !servingSize) {
                throw new ValidationError('Name, category, and serving size are required');
            }

            const result = await pool.query(
                `INSERT INTO food_library (
          name, category, serving_size, calories_per_serving,
          protein_per_serving, carbs_per_serving, fats_per_serving, fiber_per_serving
        ) VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
        RETURNING id, name, category, serving_size, calories_per_serving,
                  protein_per_serving, carbs_per_serving, fats_per_serving, fiber_per_serving`,
                [name, category, servingSize, caloriesPerServing || 0,
                    proteinPerServing || 0, carbsPerServing || 0, fatsPerServing || 0, fiberPerServing || 0]
            );

            const food = result.rows[0];

            return success(res, {
                id: food.id,
                name: food.name,
                category: food.category,
                servingSize: food.serving_size,
                caloriesPerServing: parseFloat(food.calories_per_serving),
                proteinPerServing: parseFloat(food.protein_per_serving),
                carbsPerServing: parseFloat(food.carbs_per_serving),
                fatsPerServing: parseFloat(food.fats_per_serving),
                fiberPerServing: parseFloat(food.fiber_per_serving),
            }, 'Food added successfully', 201);

        } catch (err) {
            if (err instanceof ValidationError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Create food error:', err);
            return error(res, 'Failed to add food');
        }
    }

    /**
     * Calculate nutrition for given food items
     * POST /api/diet/calculate
     */
    static async calculateNutrition(req, res) {
        try {
            const { items } = req.body;

            if (!items || !Array.isArray(items) || items.length === 0) {
                throw new ValidationError('Items array is required');
            }

            let totalCalories = 0;
            let totalProtein = 0;
            let totalCarbs = 0;
            let totalFats = 0;
            let totalFiber = 0;

            const itemDetails = [];

            for (const item of items) {
                const { foodId, servings = 1 } = item;

                if (!foodId) continue;

                const foodResult = await pool.query(
                    `SELECT name, calories_per_serving, protein_per_serving,
                  carbs_per_serving, fats_per_serving, fiber_per_serving
           FROM food_library WHERE id = $1`,
                    [foodId]
                );

                if (foodResult.rows.length > 0) {
                    const food = foodResult.rows[0];
                    const multiplier = parseFloat(servings);

                    totalCalories += parseFloat(food.calories_per_serving) * multiplier;
                    totalProtein += parseFloat(food.protein_per_serving) * multiplier;
                    totalCarbs += parseFloat(food.carbs_per_serving) * multiplier;
                    totalFats += parseFloat(food.fats_per_serving) * multiplier;
                    totalFiber += parseFloat(food.fiber_per_serving) * multiplier;

                    itemDetails.push({
                        foodId,
                        name: food.name,
                        servings: multiplier,
                        calories: parseFloat(food.calories_per_serving) * multiplier,
                        protein: parseFloat(food.protein_per_serving) * multiplier,
                        carbs: parseFloat(food.carbs_per_serving) * multiplier,
                        fats: parseFloat(food.fats_per_serving) * multiplier,
                        fiber: parseFloat(food.fiber_per_serving) * multiplier,
                    });
                }
            }

            return success(res, {
                totalCalories: Math.round(totalCalories * 100) / 100,
                totalProtein: Math.round(totalProtein * 100) / 100,
                totalCarbs: Math.round(totalCarbs * 100) / 100,
                totalFats: Math.round(totalFats * 100) / 100,
                totalFiber: Math.round(totalFiber * 100) / 100,
                items: itemDetails,
            });

        } catch (err) {
            if (err instanceof ValidationError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Calculate nutrition error:', err);
            return error(res, 'Failed to calculate nutrition');
        }
    }

    /**
     * Get all diet plans
     * GET /api/diet/plans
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
            const countQuery = `SELECT COUNT(*) FROM diet_plans ${whereClause}`;
            const countResult = await pool.query(countQuery, queryParams);
            const total = parseInt(countResult.rows[0].count);

            // Get plans
            queryParams.push(limit, offset);
            const plansQuery = `
        SELECT dp.id, dp.name, dp.description, dp.member_id, dp.created_by,
               dp.is_active, dp.created_at,
               u.first_name, u.last_name
        FROM diet_plans dp
        LEFT JOIN users u ON dp.member_id = u.id
        ${whereClause}
        ORDER BY dp.created_at DESC
        LIMIT $${paramIndex} OFFSET $${paramIndex + 1}
      `;

            const plans = await pool.query(plansQuery, queryParams);

            return paginated(res, plans.rows.map(plan => ({
                id: plan.id,
                name: plan.name,
                description: plan.description,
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
            console.error('Get diet plans error:', err);
            return error(res, 'Failed to fetch diet plans');
        }
    }

    /**
     * Create diet plan
     * POST /api/diet/plans
     */
    static async createPlan(req, res) {
        try {
            const { name, description, memberId, meals } = req.body;

            if (!name) {
                throw new ValidationError('Plan name is required');
            }

            // Create plan
            const planResult = await pool.query(
                `INSERT INTO diet_plans (name, description, member_id, created_by, is_active)
         VALUES ($1, $2, $3, $4, true)
         RETURNING id, name, description, member_id, created_by, is_active, created_at`,
                [name, description || null, memberId || null, req.user.id]
            );

            const plan = planResult.rows[0];

            // Add meals if provided
            if (meals && Array.isArray(meals)) {
                for (const meal of meals) {
                    const { mealName, mealType, foods } = meal;

                    const mealResult = await pool.query(
                        `INSERT INTO diet_plan_meals (plan_id, meal_name, meal_type)
             VALUES ($1, $2, $3)
             RETURNING id`,
                        [plan.id, mealName, mealType || 'snack']
                    );

                    const mealId = mealResult.rows[0].id;

                    // Add foods to meal
                    if (foods && Array.isArray(foods)) {
                        for (const food of foods) {
                            await pool.query(
                                `INSERT INTO diet_plan_foods (meal_id, food_id, servings)
                 VALUES ($1, $2, $3)`,
                                [mealId, food.foodId, food.servings || 1]
                            );
                        }
                    }
                }
            }

            return success(res, {
                id: plan.id,
                name: plan.name,
                description: plan.description,
                memberId: plan.member_id,
                createdBy: plan.created_by,
                isActive: plan.is_active,
                createdAt: plan.created_at,
            }, 'Diet plan created successfully', 201);

        } catch (err) {
            if (err instanceof ValidationError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Create diet plan error:', err);
            return error(res, 'Failed to create diet plan');
        }
    }

    /**
     * Get diet plan by ID with meals
     * GET /api/diet/plans/:id
     */
    static async getPlanById(req, res) {
        try {
            const { id } = req.params;

            // Get plan
            const planResult = await pool.query(
                `SELECT dp.id, dp.name, dp.description, dp.member_id, dp.created_by,
                dp.is_active, dp.created_at,
                u.first_name, u.last_name
         FROM diet_plans dp
         LEFT JOIN users u ON dp.member_id = u.id
         WHERE dp.id = $1`,
                [id]
            );

            if (planResult.rows.length === 0) {
                throw new NotFoundError('Diet plan not found');
            }

            const plan = planResult.rows[0];

            // Get meals
            const mealsResult = await pool.query(
                `SELECT id, meal_name, meal_type
         FROM diet_plan_meals
         WHERE plan_id = $1
         ORDER BY id`,
                [id]
            );

            const meals = [];

            for (const meal of mealsResult.rows) {
                // Get foods for this meal
                const foodsResult = await pool.query(
                    `SELECT dpf.food_id, dpf.servings, fl.name, fl.category,
                  fl.calories_per_serving, fl.protein_per_serving
           FROM diet_plan_foods dpf
           JOIN food_library fl ON dpf.food_id = fl.id
           WHERE dpf.meal_id = $1`,
                    [meal.id]
                );

                meals.push({
                    id: meal.id,
                    mealName: meal.meal_name,
                    mealType: meal.meal_type,
                    foods: foodsResult.rows.map(f => ({
                        foodId: f.food_id,
                        name: f.name,
                        category: f.category,
                        servings: parseFloat(f.servings),
                        calories: parseFloat(f.calories_per_serving) * parseFloat(f.servings),
                        protein: parseFloat(f.protein_per_serving) * parseFloat(f.servings),
                    })),
                });
            }

            return success(res, {
                id: plan.id,
                name: plan.name,
                description: plan.description,
                memberId: plan.member_id,
                memberName: plan.first_name ? `${plan.first_name} ${plan.last_name}` : null,
                createdBy: plan.created_by,
                isActive: plan.is_active,
                createdAt: plan.created_at,
                meals,
            });

        } catch (err) {
            if (err instanceof NotFoundError) {
                return error(res, err.message, err.statusCode);
            }
            console.error('Get diet plan error:', err);
            return error(res, 'Failed to fetch diet plan');
        }
    }
}

module.exports = DietController;
