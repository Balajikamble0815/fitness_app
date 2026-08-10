using Fit_App.Models.Response.MealIngredient;
using Fit_App.Models.Response.MealStep;

namespace Fit_App.Models.Response.Meal
{
    public class MealDetailResponse
    {
        public Guid Id { get; set; }

        public int MealCategoryId { get; set; }

        public string MealCategory { get; set; } = string.Empty;

        public int GoalCategoryId { get; set; }

        public string GoalCategory { get; set; } = string.Empty;

        public string Name { get; set; } = string.Empty;

        public string? Description { get; set; }

        public int Calories { get; set; }

        public decimal Protein { get; set; }

        public decimal Carbs { get; set; }

        public decimal Fat { get; set; }

        public decimal Fiber { get; set; }

        public string? ServingSize { get; set; }

        public int PreparationTime { get; set; }

        public string? ImageUrl { get; set; }

        public string? VideoUrl { get; set; }

        public bool IsVegetarian { get; set; }

        public bool IsVegan { get; set; }

        public bool IsActive { get; set; }

        //------------------------------------------------------
        // Recipe
        //------------------------------------------------------

        public List<MealIngredientResponse> Ingredients { get; set; }
            = new();

        public List<MealStepResponse> Steps { get; set; }
            = new();
    }
}