using System.ComponentModel.DataAnnotations;

namespace Fit_App.Models.Request.MealIngredient
{
    public class CreateMealIngredientRequest
    {
        //------------------------------------------------------
        // Meal
        //------------------------------------------------------

        [Required]
        public Guid MealId { get; set; }

        //------------------------------------------------------
        // Ingredient
        //------------------------------------------------------

        [Required]
        [StringLength(100)]
        public string IngredientName { get; set; } = string.Empty;

        [Required]
        public decimal Quantity { get; set; }

        [Required]
        [StringLength(20)]
        public string Unit { get; set; } = string.Empty;

        public int DisplayOrder { get; set; }
    }
}