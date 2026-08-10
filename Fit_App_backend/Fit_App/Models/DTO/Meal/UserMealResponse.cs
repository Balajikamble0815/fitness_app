namespace Fit_App.Models.Response.UserMeal
{
    public class UserMealResponse
    {
        public Guid Id { get; set; }

        public Guid MealId { get; set; }

        public string MealName { get; set; } = string.Empty;

        public string MealCategory { get; set; } = string.Empty;

        public string GoalCategory { get; set; } = string.Empty;

        public string? ImageUrl { get; set; }

        public decimal Quantity { get; set; }

        public int CaloriesConsumed { get; set; }

        public decimal Protein { get; set; }

        public decimal Carbs { get; set; }

        public decimal Fat { get; set; }

        public decimal Fiber { get; set; }

        public DateTime MealTime { get; set; }

        public string? Notes { get; set; }
    }
}