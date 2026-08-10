using System.ComponentModel.DataAnnotations;

namespace Fit_App.Models.Request.MealStep
{
    public class CreateMealStepRequest
    {
        //------------------------------------------------------
        // Meal
        //------------------------------------------------------

        [Required]
        public Guid MealId { get; set; }

        //------------------------------------------------------
        // Step
        //------------------------------------------------------

        [Required]
        public int StepNumber { get; set; }

        [Required]
        [StringLength(2000)]
        public string Instruction { get; set; } = string.Empty;

        [StringLength(500)]
        public string? ImageUrl { get; set; }
    }
}