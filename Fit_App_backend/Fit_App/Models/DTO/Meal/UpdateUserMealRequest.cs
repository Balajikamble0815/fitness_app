using System.ComponentModel.DataAnnotations;

namespace Fit_App.Models.Request.UserMeal
{
    public class UpdateUserMealRequest
    {
        [Range(0.1, 100)]
        public decimal Quantity { get; set; }

        [Required]
        public DateTime MealTime { get; set; }

        [StringLength(300)]
        public string? Notes { get; set; }
    }
}