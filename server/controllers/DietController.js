const prisma = require('../config/prismaClient');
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
            const skip = (page - 1) * limit;

            const where = {};
            if (search) where.name = { contains: search, mode: 'insensitive' };
            if (category) where.category = category;

            const [foods, total] = await Promise.all([
                prisma.food_library.findMany({
                    where,
                    skip: parseInt(skip),
                    take: parseInt(limit),
                    orderBy: { name: 'asc' }
                }),
                prisma.food_library.count({ where })
            ]);

            return paginated(res, foods.map(food => ({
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
            const foodId = parseInt(id);

            const food = await prisma.food_library.findUnique({
                where: { id: foodId }
            });

            if (!food) {
                throw new NotFoundError('Food not found');
            }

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

            const food = await prisma.food_library.create({
                data: {
                    name,
                    category,
                    serving_size: servingSize,
                    calories_per_serving: caloriesPerServing || 0,
                    protein_per_serving: proteinPerServing || 0,
                    carbs_per_serving: carbsPerServing || 0,
                    fats_per_serving: fatsPerServing || 0,
                    fiber_per_serving: fiberPerServing || 0
                }
            });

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

            // Fetch all foods at once for efficiency? Or keep loop if list is small.
            // Loop is simpler for logic matching. Let's optimize slightly by fetching needed IDs.
            const foodIds = items.filter(i => i.foodId).map(i => parseInt(i.foodId));
            const foods = await prisma.food_library.findMany({
                where: { id: { in: foodIds } }
            });

            const foodMap = new Map();
            foods.forEach(f => foodMap.set(f.id, f));

            for (const item of items) {
                const { foodId, servings = 1 } = item;
                if (!foodId) continue;

                const food = foodMap.get(parseInt(foodId));

                if (food) {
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
            const skip = (page - 1) * limit;

            const where = {};
            if (memberId) where.member_id = parseInt(memberId);

            const [plans, total] = await Promise.all([
                prisma.diet_plans.findMany({
                    where,
                    skip: parseInt(skip),
                    take: parseInt(limit),
                    orderBy: { created_at: 'desc' },
                    include: { users: true }
                }),
                prisma.diet_plans.count({ where })
            ]);

            return paginated(res, plans.map(plan => ({
                id: plan.id,
                name: plan.name,
                description: plan.description,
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

            // Transaction for complex creation
            const plan = await prisma.$transaction(async (tx) => {
                // 1. Create Plan
                const newPlan = await tx.diet_plans.create({
                    data: {
                        name,
                        description: description || null,
                        member_id: memberId ? parseInt(memberId) : null,
                        created_by: req.user.id,
                        is_active: true
                    }
                });

                // 2. Add Meals
                if (meals && Array.isArray(meals)) {
                    for (const meal of meals) {
                        const { mealName, mealType, foods } = meal;
                        const newMeal = await tx.diet_plan_meals.create({
                            data: {
                                plan_id: newPlan.id,
                                meal_name: mealName,
                                meal_type: mealType || 'snack'
                            }
                        });


                        // 3. Add Foods to Meal
                        if (foods && Array.isArray(foods)) {
                            const foodsData = foods.map(f => ({
                                meal_id: newMeal.id,
                                food_id: parseInt(f.foodId),
                                servings: f.servings || 1
                            }));

                            if (foodsData.length > 0) {
                                await tx.diet_plan_foods.createMany({
                                    data: foodsData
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
            const planId = parseInt(id);

            const plan = await prisma.diet_plans.findUnique({
                where: { id: planId },
                include: {
                    users: true,
                    diet_plan_meals: {
                        orderBy: { id: 'asc' },
                        include: {
                            diet_plan_foods: {
                                include: {
                                    food_library: true
                                }
                            }
                        }
                    }
                }
            });

            if (!plan) {
                throw new NotFoundError('Diet plan not found');
            }

            const meals = plan.diet_plan_meals.map(meal => ({
                id: meal.id,
                mealName: meal.meal_name,
                mealType: meal.meal_type,
                foods: meal.diet_plan_foods.map(f => ({
                    foodId: f.food_id,
                    name: f.food_library.name,
                    category: f.food_library.category,
                    servings: parseFloat(f.servings),
                    calories: parseFloat(f.food_library.calories_per_serving) * parseFloat(f.servings),
                    protein: parseFloat(f.food_library.protein_per_serving) * parseFloat(f.servings),
                }))
            }));


            return success(res, {
                id: plan.id,
                name: plan.name,
                description: plan.description,
                memberId: plan.member_id,
                memberName: plan.users ? `${plan.users.first_name} ${plan.users.last_name}` : null,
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
