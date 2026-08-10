using System.ComponentModel.DataAnnotations;

namespace Fit_App.Models.Request.MealStep
{
    public class UpdateMealStepRequest
    {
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