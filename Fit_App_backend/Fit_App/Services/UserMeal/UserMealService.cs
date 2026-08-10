using Fit_App.Data;
using Fit_App.Models.Entity;
using Fit_App.Models.Request.UserMeal;
using Fit_App.Models.Response.UserMeal;
using Microsoft.EntityFrameworkCore;

namespace Fit_App.Services
{
    public class UserMealService : IUserMealService
    {
        private readonly ApplicationDbContext _context;

        public UserMealService(ApplicationDbContext context)
        {
            _context = context;
        }

        //----------------------------------------------------------
        // LOG MEAL
        //----------------------------------------------------------

        public async Task<UserMealResponse> LogMealAsync(
            Guid userId,
            CreateUserMealRequest request)
        {
            //------------------------------------------------------
            // Validate User
            //------------------------------------------------------

            var user = await _context.Users
                .FirstOrDefaultAsync(x => x.Id == userId);

            if (user == null)
                throw new Exception("User not found.");

            //------------------------------------------------------
            // Validate Meal
            //------------------------------------------------------

            var meal = await _context.Meals
                .Include(x => x.MealCategory)
                .Include(x => x.GoalCategory)
                .FirstOrDefaultAsync(x => x.Id == request.MealId);

            if (meal == null)
                throw new Exception("Meal not found.");

            //------------------------------------------------------
            // Calculate Nutrition
            //------------------------------------------------------

            int calories =
                (int)Math.Round(meal.Calories * request.Quantity);

            decimal protein =
                meal.Protein * request.Quantity;

            decimal carbs =
                meal.Carbs * request.Quantity;

            decimal fat =
                meal.Fat * request.Quantity;

            decimal fiber =
                meal.Fiber * request.Quantity;

            //------------------------------------------------------
            // Save User Meal
            //------------------------------------------------------

            var userMeal = new UserMeal
            {
                Id = Guid.NewGuid(),

                UserId = userId,

                MealId = meal.Id,

                Quantity = request.Quantity,

                CaloriesConsumed = calories,

                MealTime = request.MealTime,

                Notes = request.Notes,

                CreatedAt = DateTime.UtcNow
            };

            _context.UserMeals.Add(userMeal);

            await _context.SaveChangesAsync();

            //------------------------------------------------------
            // Return Response
            //------------------------------------------------------

            return new UserMealResponse
            {
                Id = userMeal.Id,

                MealId = meal.Id,

                MealName = meal.Name,

                MealCategory = meal.MealCategory.Name,

                GoalCategory = meal.GoalCategory.Name,

                ImageUrl = meal.ImageUrl,

                Quantity = userMeal.Quantity,

                CaloriesConsumed = calories,

                Protein = protein,

                Carbs = carbs,

                Fat = fat,

                Fiber = fiber,

                MealTime = userMeal.MealTime,

                Notes = userMeal.Notes
            };
        }
        //----------------------------------------------------------
        // TODAY'S MEALS
        //----------------------------------------------------------

        public async Task<List<UserMealResponse>> GetTodayMealsAsync(
            Guid userId)
        {
            DateTime today = DateTime.Today;

            return await _context.UserMeals
                .AsNoTracking()
                .Include(x => x.Meal)
                    .ThenInclude(x => x.MealCategory)
                .Include(x => x.Meal)
                    .ThenInclude(x => x.GoalCategory)
                .Where(x =>
                    x.UserId == userId &&
                    x.MealTime.Date == today)
                .OrderBy(x => x.MealTime)
                .Select(x => new UserMealResponse
                {
                    Id = x.Id,

                    MealId = x.MealId,

                    MealName = x.Meal.Name,

                    MealCategory = x.Meal.MealCategory.Name,

                    GoalCategory = x.Meal.GoalCategory.Name,

                    ImageUrl = x.Meal.ImageUrl,

                    Quantity = x.Quantity,

                    CaloriesConsumed = x.CaloriesConsumed,

                    Protein = x.Meal.Protein * x.Quantity,

                    Carbs = x.Meal.Carbs * x.Quantity,

                    Fat = x.Meal.Fat * x.Quantity,

                    Fiber = x.Meal.Fiber * x.Quantity,

                    MealTime = x.MealTime,

                    Notes = x.Notes
                })
                .ToListAsync();
        }

        //----------------------------------------------------------
        // MEAL HISTORY
        //----------------------------------------------------------

        public async Task<List<UserMealResponse>> GetHistoryAsync(
            Guid userId)
        {
            return await _context.UserMeals
                .AsNoTracking()
                .Include(x => x.Meal)
                    .ThenInclude(x => x.MealCategory)
                .Include(x => x.Meal)
                    .ThenInclude(x => x.GoalCategory)
                .Where(x => x.UserId == userId)
                .OrderByDescending(x => x.MealTime)
                .Select(x => new UserMealResponse
                {
                    Id = x.Id,

                    MealId = x.MealId,

                    MealName = x.Meal.Name,

                    MealCategory = x.Meal.MealCategory.Name,

                    GoalCategory = x.Meal.GoalCategory.Name,

                    ImageUrl = x.Meal.ImageUrl,

                    Quantity = x.Quantity,

                    CaloriesConsumed = x.CaloriesConsumed,

                    Protein = x.Meal.Protein * x.Quantity,

                    Carbs = x.Meal.Carbs * x.Quantity,

                    Fat = x.Meal.Fat * x.Quantity,

                    Fiber = x.Meal.Fiber * x.Quantity,

                    MealTime = x.MealTime,

                    Notes = x.Notes
                })
                .ToListAsync();
        }
        //----------------------------------------------------------
        // DAILY NUTRITION SUMMARY
        //----------------------------------------------------------

        public async Task<DailyNutritionSummaryResponse> GetDailySummaryAsync(
            Guid userId)
        {
            DateTime today = DateTime.Today;

            //------------------------------------------------------
            // User
            //------------------------------------------------------

            var user = await _context.Users
                .AsNoTracking()
                .FirstOrDefaultAsync(x => x.Id == userId);

            if (user == null)
                throw new Exception("User not found.");

            //------------------------------------------------------
            // Today's Meals
            //------------------------------------------------------

            var meals = await _context.UserMeals
                .AsNoTracking()
                .Include(x => x.Meal)
                    .ThenInclude(x => x.MealCategory)
                .Where(x =>
                    x.UserId == userId &&
                    x.MealTime.Date == today)
                .ToListAsync();

            //------------------------------------------------------
            // Nutrition Calculation
            //------------------------------------------------------

            int consumedCalories =
                meals.Sum(x => x.CaloriesConsumed);

            decimal protein =
                meals.Sum(x => x.Meal.Protein * x.Quantity);

            decimal carbs =
                meals.Sum(x => x.Meal.Carbs * x.Quantity);

            decimal fat =
                meals.Sum(x => x.Meal.Fat * x.Quantity);

            decimal fiber =
                meals.Sum(x => x.Meal.Fiber * x.Quantity);

            //------------------------------------------------------
            // Meal Counts
            //------------------------------------------------------

            int breakfastCount = meals.Count(x =>
                x.Meal.MealCategory.Name.Equals(
                    "Breakfast",
                    StringComparison.OrdinalIgnoreCase));

            int lunchCount = meals.Count(x =>
                x.Meal.MealCategory.Name.Equals(
                    "Lunch",
                    StringComparison.OrdinalIgnoreCase));

            int dinnerCount = meals.Count(x =>
                x.Meal.MealCategory.Name.Equals(
                    "Dinner",
                    StringComparison.OrdinalIgnoreCase));

            int snacksCount = meals.Count(x =>
                x.Meal.MealCategory.Name.Equals(
                    "Snacks",
                    StringComparison.OrdinalIgnoreCase));

            //------------------------------------------------------
            // Return Summary
            //------------------------------------------------------

            return new DailyNutritionSummaryResponse
            {
                GoalCalories = user.DailyCalorieGoal,

                ConsumedCalories = consumedCalories,

                Protein = protein,

                Carbs = carbs,

                Fat = fat,

                Fiber = fiber,

                BreakfastCount = breakfastCount,

                LunchCount = lunchCount,

                DinnerCount = dinnerCount,

                SnacksCount = snacksCount
            };
        }
        //----------------------------------------------------------
        // UPDATE LOGGED MEAL
        //----------------------------------------------------------

        public async Task<bool> UpdateAsync(
            Guid userMealId,
            Guid userId,
            UpdateUserMealRequest request)
        {
            var userMeal = await _context.UserMeals
                .Include(x => x.Meal)
                .FirstOrDefaultAsync(x =>
                    x.Id == userMealId &&
                    x.UserId == userId);

            if (userMeal == null)
                return false;

            //------------------------------------------------------
            // Recalculate Nutrition
            //------------------------------------------------------

            userMeal.Quantity = request.Quantity;

            userMeal.MealTime = request.MealTime;

            userMeal.Notes = request.Notes;

            userMeal.CaloriesConsumed =
                (int)Math.Round(
                    userMeal.Meal.Calories * request.Quantity);

            await _context.SaveChangesAsync();

            return true;
        }

        //----------------------------------------------------------
        // DELETE LOGGED MEAL
        //----------------------------------------------------------

        public async Task<bool> DeleteAsync(
            Guid userMealId,
            Guid userId)
        {
            var userMeal = await _context.UserMeals
                .FirstOrDefaultAsync(x =>
                    x.Id == userMealId &&
                    x.UserId == userId);

            if (userMeal == null)
                return false;

            _context.UserMeals.Remove(userMeal);

            await _context.SaveChangesAsync();

            return true;
        }

        //----------------------------------------------------------
        // GET LOGGED MEAL BY ID
        //----------------------------------------------------------

        public async Task<UserMealResponse?> GetByIdAsync(
            Guid userMealId,
            Guid userId)
        {
            return await _context.UserMeals
                .AsNoTracking()
                .Include(x => x.Meal)
                    .ThenInclude(x => x.MealCategory)
                .Include(x => x.Meal)
                    .ThenInclude(x => x.GoalCategory)
                .Where(x =>
                    x.Id == userMealId &&
                    x.UserId == userId)
                .Select(x => new UserMealResponse
                {
                    Id = x.Id,

                    MealId = x.MealId,

                    MealName = x.Meal.Name,

                    MealCategory = x.Meal.MealCategory.Name,

                    GoalCategory = x.Meal.GoalCategory.Name,

                    ImageUrl = x.Meal.ImageUrl,

                    Quantity = x.Quantity,

                    CaloriesConsumed = x.CaloriesConsumed,

                    Protein = x.Meal.Protein * x.Quantity,

                    Carbs = x.Meal.Carbs * x.Quantity,

                    Fat = x.Meal.Fat * x.Quantity,

                    Fiber = x.Meal.Fiber * x.Quantity,

                    MealTime = x.MealTime,

                    Notes = x.Notes
                })
                .FirstOrDefaultAsync();
        }
    }
}