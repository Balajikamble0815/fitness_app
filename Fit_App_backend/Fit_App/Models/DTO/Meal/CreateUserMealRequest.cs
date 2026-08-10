using System.ComponentModel.DataAnnotations;

namespace Fit_App.Models.Request.UserMeal
{
    public class CreateUserMealRequest
    {
        //------------------------------------------------------
        // Meal
        //------------------------------------------------------

        [Required]
        public Guid MealId { get; set; }

        //------------------------------------------------------
        // Quantity
        //------------------------------------------------------

        [Range(0.1, 100)]
        public decimal Quantity { get; set; } = 1;

        //------------------------------------------------------
        // Meal Time
        //------------------------------------------------------

        [Required]
        public DateTime MealTime { get; set; }

        //------------------------------------------------------
        // Notes
        //------------------------------------------------------

        [StringLength(300)]
        public string? Notes { get; set; }
    }
}