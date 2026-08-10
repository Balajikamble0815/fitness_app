using System.ComponentModel.DataAnnotations;

namespace Fit_App.Models.Request.Meal
{
    public class UpdateMealRequest
    {
        //------------------------------------------------------
        // Categories
        //------------------------------------------------------

        [Required]
        public int MealCategoryId { get; set; }

        [Required]
        public int GoalCategoryId { get; set; }

        //------------------------------------------------------
        // Basic Information
        //------------------------------------------------------

        [Required]
        [StringLength(100)]
        public string Name { get; set; } = string.Empty;

        [StringLength(500)]
        public string? Description { get; set; }

        //------------------------------------------------------
        // Nutrition
        //------------------------------------------------------

        public int Calories { get; set; }

        public decimal Protein { get; set; }

        public decimal Carbs { get; set; }

        public decimal Fat { get; set; }

        public decimal Fiber { get; set; }

        //------------------------------------------------------
        // Meal Details
        //------------------------------------------------------

        public string? ServingSize { get; set; }

        public int PreparationTime { get; set; }

        public string? ImageUrl { get; set; }

        public string? VideoUrl { get; set; }

        //------------------------------------------------------
        // Flags
        //------------------------------------------------------

        public bool IsVegetarian { get; set; }

        public bool IsVegan { get; set; }

        public bool IsActive { get; set; }
    }
}