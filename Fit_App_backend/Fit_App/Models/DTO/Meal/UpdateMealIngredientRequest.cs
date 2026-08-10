using System.ComponentModel.DataAnnotations;

namespace Fit_App.Models.Request.MealIngredient
{
    public class UpdateMealIngredientRequest
    {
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