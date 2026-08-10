using Fit_App.Data;
using Fit_App.Models.Entity;
using Fit_App.Models.Request.DailyGoal;
using Fit_App.Models.Response.DailyGoal;
using Microsoft.EntityFrameworkCore;

namespace Fit_App.Services
{
    public class DailyGoalService : IDailyGoalService
    {
        private readonly ApplicationDbContext _context;

        public DailyGoalService(ApplicationDbContext context)
        {
            _context = context;
        }

        //----------------------------------------------------------
        // CREATE DAILY GOAL
        //----------------------------------------------------------

        public async Task<DailyGoalResponse> CreateAsync(
            Guid userId,
            CreateDailyGoalRequest request)
        {
            var existingGoal = await _context.DailyGoals
                .FirstOrDefaultAsync(x => x.UserId == userId);

            if (existingGoal != null)
            {
                throw new Exception(
                    "Daily goal already exists. Please update it instead.");
            }

            var goal = new DailyGoal
            {
                UserId = userId,

                CaloriesGoal = request.CaloriesGoal,
                StepsGoal = request.StepsGoal,
                WaterGoal = request.WaterGoal,
                WorkoutMinutesGoal = request.WorkoutMinutesGoal,

                ProteinGoal = request.ProteinGoal,
                CarbsGoal = request.CarbsGoal,
                FatGoal = request.FatGoal,

                CreatedAt = DateTime.UtcNow,
                UpdatedAt = DateTime.UtcNow
            };

            _context.DailyGoals.Add(goal);

            await _context.SaveChangesAsync();

            return new DailyGoalResponse
            {
                Id = goal.Id,

                CaloriesGoal = goal.CaloriesGoal,
                StepsGoal = goal.StepsGoal,
                WaterGoal = goal.WaterGoal,
                WorkoutMinutesGoal = goal.WorkoutMinutesGoal,

                ProteinGoal = goal.ProteinGoal,
                CarbsGoal = goal.CarbsGoal,
                FatGoal = goal.FatGoal,

                CreatedAt = goal.CreatedAt,
                UpdatedAt = goal.UpdatedAt
            };
        }

        //----------------------------------------------------------
        // GET DAILY GOAL
        //----------------------------------------------------------

        public async Task<DailyGoalResponse?> GetAsync(Guid userId)
        {
            var goal = await _context.DailyGoals
                .AsNoTracking()
                .FirstOrDefaultAsync(x => x.UserId == userId);

            if (goal == null)
                return null;

            return new DailyGoalResponse
            {
                Id = goal.Id,

                CaloriesGoal = goal.CaloriesGoal,
                StepsGoal = goal.StepsGoal,
                WaterGoal = goal.WaterGoal,
                WorkoutMinutesGoal = goal.WorkoutMinutesGoal,

                ProteinGoal = goal.ProteinGoal,
                CarbsGoal = goal.CarbsGoal,
                FatGoal = goal.FatGoal,

                CreatedAt = goal.CreatedAt,
                UpdatedAt = goal.UpdatedAt
            };
        }
        //----------------------------------------------------------
        // UPDATE DAILY GOAL
        //----------------------------------------------------------

        public async Task<bool> UpdateAsync(
            Guid userId,
            UpdateDailyGoalRequest request)
        {
            var goal = await _context.DailyGoals
                .FirstOrDefaultAsync(x => x.UserId == userId);

            if (goal == null)
                return false;

            goal.CaloriesGoal = request.CaloriesGoal;
            goal.StepsGoal = request.StepsGoal;
            goal.WaterGoal = request.WaterGoal;
            goal.WorkoutMinutesGoal = request.WorkoutMinutesGoal;

            goal.ProteinGoal = request.ProteinGoal;
            goal.CarbsGoal = request.CarbsGoal;
            goal.FatGoal = request.FatGoal;

            goal.UpdatedAt = DateTime.UtcNow;

            await _context.SaveChangesAsync();

            return true;
        }

        //----------------------------------------------------------
        // DELETE DAILY GOAL
        //----------------------------------------------------------

        public async Task<bool> DeleteAsync(Guid userId)
        {
            var goal = await _context.DailyGoals
                .FirstOrDefaultAsync(x => x.UserId == userId);

            if (goal == null)
                return false;

            _context.DailyGoals.Remove(goal);

            await _context.SaveChangesAsync();

            return true;
        }
        //----------------------------------------------------------
        // GET DAILY GOAL PROGRESS
        //----------------------------------------------------------

        public async Task<DailyGoalProgressResponse> GetProgressAsync(
            Guid userId)
        {
            //----------------------------------------------------------
            // Get User Goal
            //----------------------------------------------------------

            var goal = await _context.DailyGoals
                .AsNoTracking()
                .FirstOrDefaultAsync(x => x.UserId == userId);

            if (goal == null)
            {
                throw new Exception("Daily goal not found.");
            }

            //----------------------------------------------------------
            // Today
            //----------------------------------------------------------

            var today = DateTime.UtcNow.Date;

            //----------------------------------------------------------
            // Today's Logged Meals
            //----------------------------------------------------------

            var meals = await _context.UserMeals
                .Include(x => x.Meal)
                .Where(x =>
                    x.UserId == userId &&
                    x.MealTime.Date == today)
                .ToListAsync();

            //----------------------------------------------------------
            // Nutrition Calculation
            //----------------------------------------------------------

            decimal proteinConsumed = 0;
            decimal carbsConsumed = 0;
            decimal fatConsumed = 0;

            int caloriesConsumed = 0;

            foreach (var item in meals)
            {
                var multiplier = (decimal)item.Quantity;

                caloriesConsumed +=
                    (int)(item.Meal.Calories * multiplier);

                proteinConsumed +=
                    item.Meal.Protein * multiplier;

                carbsConsumed +=
                    item.Meal.Carbs * multiplier;

                fatConsumed +=
                    item.Meal.Fat * multiplier;
            }

            //----------------------------------------------------------
            // Remaining Calories
            //----------------------------------------------------------

            int remainingCalories =
                goal.CaloriesGoal - caloriesConsumed;

            //----------------------------------------------------------
            // Calories Progress
            //----------------------------------------------------------

            double caloriesProgress = goal.CaloriesGoal == 0
                ? 0
                : Math.Min(
                    100,
                    (double)caloriesConsumed /
                    goal.CaloriesGoal * 100);

            //----------------------------------------------------------
            // Protein Progress
            //----------------------------------------------------------

            double proteinProgress = goal.ProteinGoal == 0
                ? 0
                : Math.Min(
                    100,
                    (double)(proteinConsumed /
                    goal.ProteinGoal * 100));

            //----------------------------------------------------------
            // Carbs Progress
            //----------------------------------------------------------

            double carbsProgress = goal.CarbsGoal == 0
                ? 0
                : Math.Min(
                    100,
                    (double)(carbsConsumed /
                    goal.CarbsGoal * 100));

            //----------------------------------------------------------
            // Fat Progress
            //----------------------------------------------------------

            double fatProgress = goal.FatGoal == 0
                ? 0
                : Math.Min(
                    100,
                    (double)(fatConsumed /
                    goal.FatGoal * 100));
            //----------------------------------------------------------
            // Today's Water Intake
            //----------------------------------------------------------

            var waterConsumed = await _context.WaterIntakes
       .Where(x =>
           x.UserId == userId &&
           x.IntakeTime.Date == today)
       .SumAsync(x => (int?)x.IntakeML) ?? 0;

            double waterProgress = goal.WaterGoal == 0
                ? 0
                : Math.Min(
                    100,
                    (double)waterConsumed /
                    goal.WaterGoal * 100);

            //----------------------------------------------------------
            // Today's Steps
            //----------------------------------------------------------

            var stepsCompleted = await _context.StepEntries
    .Where(x =>
        x.UserId == userId &&
        x.RecordedAt.Date == today)
    .SumAsync(x => (int?)x.StepCount) ?? 0;

            double stepsProgress = goal.StepsGoal == 0
                ? 0
                : Math.Min(
                    100,
                    (double)stepsCompleted /
                    goal.StepsGoal * 100);

            //----------------------------------------------------------
            // Today's Workout Minutes
            //----------------------------------------------------------

            var workoutMinutes = await _context.UserWorkouts
    .Where(x =>
        x.UserId == userId &&
        x.WorkoutDate.Date == today &&
        x.Status == "Completed")
    .SumAsync(x => (int?)x.DurationMinutes) ?? 0;

            double workoutProgress = goal.WorkoutMinutesGoal == 0
                ? 0
                : Math.Min(
                    100,
                    (double)workoutMinutes /
                    goal.WorkoutMinutesGoal * 100);

            //----------------------------------------------------------
            // Response
            //----------------------------------------------------------

            return new DailyGoalProgressResponse
            {
                //------------------------------------------------------
                // Calories
                //------------------------------------------------------

                CaloriesGoal = goal.CaloriesGoal,
                CaloriesConsumed = caloriesConsumed,
                RemainingCalories = remainingCalories,
                CaloriesProgress = caloriesProgress,

                //------------------------------------------------------
                // Water
                //------------------------------------------------------

                WaterGoal = goal.WaterGoal,
                WaterConsumed = waterConsumed,
                WaterProgress = waterProgress,

                //------------------------------------------------------
                // Steps
                //------------------------------------------------------

                StepsGoal = goal.StepsGoal,
                StepsCompleted = stepsCompleted,
                StepsProgress = stepsProgress,

                //------------------------------------------------------
                // Workout
                //------------------------------------------------------

                WorkoutMinutesGoal = goal.WorkoutMinutesGoal,
                WorkoutMinutesCompleted = workoutMinutes,
                WorkoutProgress = workoutProgress,

                //------------------------------------------------------
                // Nutrition
                //------------------------------------------------------

                ProteinGoal = goal.ProteinGoal,
                ProteinConsumed = proteinConsumed,
                ProteinProgress = proteinProgress,

                CarbsGoal = goal.CarbsGoal,
                CarbsConsumed = carbsConsumed,
                CarbsProgress = carbsProgress,

                FatGoal = goal.FatGoal,
                FatConsumed = fatConsumed,
                FatProgress = fatProgress
            };
        }
    }
}