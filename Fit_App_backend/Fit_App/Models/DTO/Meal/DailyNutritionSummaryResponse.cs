namespace Fit_App.Models.Response.UserMeal
{
    public class DailyNutritionSummaryResponse
    {
        //------------------------------------------------------
        // Calories
        //------------------------------------------------------

        public int GoalCalories { get; set; }

        public int ConsumedCalories { get; set; }

        public int RemainingCalories =>
            GoalCalories - ConsumedCalories;

        //------------------------------------------------------
        // Macronutrients
        //------------------------------------------------------

        public decimal Protein { get; set; }

        public decimal Carbs { get; set; }

        public decimal Fat { get; set; }

        public decimal Fiber { get; set; }

        //------------------------------------------------------
        // Meals
        //------------------------------------------------------

        public int BreakfastCount { get; set; }

        public int LunchCount { get; set; }

        public int DinnerCount { get; set; }

        public int SnacksCount { get; set; }

        //------------------------------------------------------
        // Progress
        //------------------------------------------------------

        public double CaloriesProgress =>
            GoalCalories == 0
                ? 0
                : (double)ConsumedCalories / GoalCalories * 100;
    }
}