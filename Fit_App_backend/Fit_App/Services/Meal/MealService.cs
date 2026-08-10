using Fit_App.Data;
using Fit_App.Models.Entity;
using Fit_App.Models.Request.Meal;
using Fit_App.Models.Response.Meal;
using Fit_App.Models.Response.MealIngredient;
using Fit_App.Models.Response.MealStep;
using Microsoft.EntityFrameworkCore;

namespace Fit_App.Services
{
    public class MealService : IMealService
    {
        private readonly ApplicationDbContext _context;

        public MealService(ApplicationDbContext context)
        {
            _context = context;
        }

        //----------------------------------------------------------
        // GET ALL MEALS
        //----------------------------------------------------------

        public async Task<List<MealResponse>> GetAllAsync()
        {
            return await _context.Meals
                .AsNoTracking()
                .Include(x => x.MealCategory)
                .Include(x => x.GoalCategory)
                .OrderBy(x => x.MealCategory.DisplayOrder)
                .ThenBy(x => x.Name)
                .Select(x => new MealResponse
                {
                    Id = x.Id,

                    MealCategoryId = x.MealCategoryId,
                    MealCategory = x.MealCategory.Name,

                    GoalCategoryId = x.GoalCategoryId,
                    GoalCategory = x.GoalCategory.Name,

                    Name = x.Name,
                    Description = x.Description,

                    Calories = x.Calories,
                    Protein = x.Protein,
                    Carbs = x.Carbs,
                    Fat = x.Fat,
                    Fiber = x.Fiber,

                    ServingSize = x.ServingSize,
                    PreparationTime = x.PreparationTime,

                    ImageUrl = x.ImageUrl,
                    VideoUrl = x.VideoUrl,

                    IsVegetarian = x.IsVegetarian,
                    IsVegan = x.IsVegan,
                    IsActive = x.IsActive
                })
                .ToListAsync();
        }

        //----------------------------------------------------------
        // GET MEAL BY ID
        //----------------------------------------------------------

        public async Task<MealDetailResponse?> GetByIdAsync(Guid id)
        {
            var meal = await _context.Meals
                .AsNoTracking()
                .Include(x => x.MealCategory)
                .Include(x => x.GoalCategory)
                .Include(x => x.Ingredients)
                .Include(x => x.Steps)
                .FirstOrDefaultAsync(x => x.Id == id);

            if (meal == null)
                return null;

            return new MealDetailResponse
            {
                Id = meal.Id,

                MealCategoryId = meal.MealCategoryId,
                MealCategory = meal.MealCategory.Name,

                GoalCategoryId = meal.GoalCategoryId,
                GoalCategory = meal.GoalCategory.Name,

                Name = meal.Name,
                Description = meal.Description,

                Calories = meal.Calories,
                Protein = meal.Protein,
                Carbs = meal.Carbs,
                Fat = meal.Fat,
                Fiber = meal.Fiber,

                ServingSize = meal.ServingSize,
                PreparationTime = meal.PreparationTime,

                ImageUrl = meal.ImageUrl,
                VideoUrl = meal.VideoUrl,

                IsVegetarian = meal.IsVegetarian,
                IsVegan = meal.IsVegan,
                IsActive = meal.IsActive,

                Ingredients = meal.Ingredients
                    .OrderBy(x => x.DisplayOrder)
                    .Select(x => new MealIngredientResponse
                    {
                        Id = x.Id,
                        IngredientName = x.IngredientName,
                        Quantity = x.Quantity,
                        Unit = x.Unit,
                        DisplayOrder = x.DisplayOrder
                    }).ToList(),

                Steps = meal.Steps
                    .OrderBy(x => x.StepNumber)
                    .Select(x => new MealStepResponse
                    {
                        Id = x.Id,
                        StepNumber = x.StepNumber,
                        Instruction = x.Instruction,
                        ImageUrl = x.ImageUrl
                    }).ToList()
            };
        }

        //----------------------------------------------------------
        // GET MEALS BY CATEGORY
        //----------------------------------------------------------

        public async Task<List<MealResponse>> GetByCategoryAsync(int categoryId)
        {
            return await _context.Meals
                .AsNoTracking()
                .Include(x => x.MealCategory)
                .Include(x => x.GoalCategory)
                .Where(x => x.MealCategoryId == categoryId && x.IsActive)
                .OrderBy(x => x.Name)
                .Select(x => new MealResponse
                {
                    Id = x.Id,

                    MealCategoryId = x.MealCategoryId,
                    MealCategory = x.MealCategory.Name,

                    GoalCategoryId = x.GoalCategoryId,
                    GoalCategory = x.GoalCategory.Name,

                    Name = x.Name,
                    Description = x.Description,

                    Calories = x.Calories,
                    Protein = x.Protein,
                    Carbs = x.Carbs,
                    Fat = x.Fat,
                    Fiber = x.Fiber,

                    ServingSize = x.ServingSize,
                    PreparationTime = x.PreparationTime,

                    ImageUrl = x.ImageUrl,
                    VideoUrl = x.VideoUrl,

                    IsVegetarian = x.IsVegetarian,
                    IsVegan = x.IsVegan,
                    IsActive = x.IsActive
                })
                .ToListAsync();
        }

        //----------------------------------------------------------
        // GET MEALS BY GOAL
        //----------------------------------------------------------

        public async Task<List<MealResponse>> GetByGoalAsync(int goalCategoryId)
        {
            return await _context.Meals
                .AsNoTracking()
                .Include(x => x.MealCategory)
                .Include(x => x.GoalCategory)
                .Where(x => x.GoalCategoryId == goalCategoryId && x.IsActive)
                .OrderBy(x => x.Name)
                .Select(x => new MealResponse
                {
                    Id = x.Id,

                    MealCategoryId = x.MealCategoryId,
                    MealCategory = x.MealCategory.Name,

                    GoalCategoryId = x.GoalCategoryId,
                    GoalCategory = x.GoalCategory.Name,

                    Name = x.Name,
                    Description = x.Description,

                    Calories = x.Calories,
                    Protein = x.Protein,
                    Carbs = x.Carbs,
                    Fat = x.Fat,
                    Fiber = x.Fiber,

                    ServingSize = x.ServingSize,
                    PreparationTime = x.PreparationTime,

                    ImageUrl = x.ImageUrl,
                    VideoUrl = x.VideoUrl,

                    IsVegetarian = x.IsVegetarian,
                    IsVegan = x.IsVegan,
                    IsActive = x.IsActive
                })
                .ToListAsync();
        }

        //----------------------------------------------------------
        // CREATE MEAL
        //----------------------------------------------------------

        public async Task<MealResponse> CreateAsync(CreateMealRequest request)
        {
            bool mealCategoryExists = await _context.MealCategories
                .AnyAsync(x => x.Id == request.MealCategoryId && x.IsActive);

            if (!mealCategoryExists)
                throw new Exception("Meal category not found.");

            bool goalCategoryExists = await _context.GoalCategories
                .AnyAsync(x => x.Id == request.GoalCategoryId && x.IsActive);

            if (!goalCategoryExists)
                throw new Exception("Goal category not found.");

            bool duplicate = await _context.Meals.AnyAsync(x =>
                x.Name.ToLower() == request.Name.ToLower() &&
                x.MealCategoryId == request.MealCategoryId &&
                x.GoalCategoryId == request.GoalCategoryId);

            if (duplicate)
                throw new Exception("Meal already exists.");

            var meal = new Meal
            {
                Id = Guid.NewGuid(),

                MealCategoryId = request.MealCategoryId,
                GoalCategoryId = request.GoalCategoryId,

                Name = request.Name,
                Description = request.Description,

                Calories = request.Calories,
                Protein = request.Protein,
                Carbs = request.Carbs,
                Fat = request.Fat,
                Fiber = request.Fiber,

                ServingSize = request.ServingSize,
                PreparationTime = request.PreparationTime,

                ImageUrl = request.ImageUrl,
                VideoUrl = request.VideoUrl,

                IsVegetarian = request.IsVegetarian,
                IsVegan = request.IsVegan,

                IsActive = true,
                CreatedAt = DateTime.UtcNow
            };

            _context.Meals.Add(meal);

            await _context.SaveChangesAsync();

            return await GetMealResponseAsync(meal.Id);
        }

        //----------------------------------------------------------
        // UPDATE MEAL
        //----------------------------------------------------------

        public async Task<bool> UpdateAsync(Guid id, UpdateMealRequest request)
        {
            var meal = await _context.Meals
                .FirstOrDefaultAsync(x => x.Id == id);

            if (meal == null)
                return false;

            bool duplicate = await _context.Meals.AnyAsync(x =>
                x.Id != id &&
                x.Name.ToLower() == request.Name.ToLower() &&
                x.MealCategoryId == request.MealCategoryId &&
                x.GoalCategoryId == request.GoalCategoryId);

            if (duplicate)
                throw new Exception("Meal already exists.");

            meal.MealCategoryId = request.MealCategoryId;
            meal.GoalCategoryId = request.GoalCategoryId;

            meal.Name = request.Name;
            meal.Description = request.Description;

            meal.Calories = request.Calories;
            meal.Protein = request.Protein;
            meal.Carbs = request.Carbs;
            meal.Fat = request.Fat;
            meal.Fiber = request.Fiber;

            meal.ServingSize = request.ServingSize;
            meal.PreparationTime = request.PreparationTime;

            meal.ImageUrl = request.ImageUrl;
            meal.VideoUrl = request.VideoUrl;

            meal.IsVegetarian = request.IsVegetarian;
            meal.IsVegan = request.IsVegan;

            meal.IsActive = request.IsActive;

            await _context.SaveChangesAsync();

            return true;
        }

        //----------------------------------------------------------
        // DELETE MEAL
        //----------------------------------------------------------

        public async Task<bool> DeleteAsync(Guid id)
        {
            var meal = await _context.Meals
                .Include(x => x.Ingredients)
                .Include(x => x.Steps)
                .FirstOrDefaultAsync(x => x.Id == id);

            if (meal == null)
                return false;

            _context.MealIngredients.RemoveRange(meal.Ingredients);

            _context.MealSteps.RemoveRange(meal.Steps);

            _context.Meals.Remove(meal);

            await _context.SaveChangesAsync();

            return true;
        }

        //----------------------------------------------------------
        // PRIVATE HELPER
        //----------------------------------------------------------

        private async Task<MealResponse> GetMealResponseAsync(Guid id)
        {
            return await _context.Meals
                .AsNoTracking()
                .Include(x => x.MealCategory)
                .Include(x => x.GoalCategory)
                .Where(x => x.Id == id)
                .Select(x => new MealResponse
                {
                    Id = x.Id,

                    MealCategoryId = x.MealCategoryId,
                    MealCategory = x.MealCategory.Name,

                    GoalCategoryId = x.GoalCategoryId,
                    GoalCategory = x.GoalCategory.Name,

                    Name = x.Name,
                    Description = x.Description,

                    Calories = x.Calories,
                    Protein = x.Protein,
                    Carbs = x.Carbs,
                    Fat = x.Fat,
                    Fiber = x.Fiber,

                    ServingSize = x.ServingSize,
                    PreparationTime = x.PreparationTime,

                    ImageUrl = x.ImageUrl,
                    VideoUrl = x.VideoUrl,

                    IsVegetarian = x.IsVegetarian,
                    IsVegan = x.IsVegan,

                    IsActive = x.IsActive
                })
                .FirstAsync();
        }
    }
}