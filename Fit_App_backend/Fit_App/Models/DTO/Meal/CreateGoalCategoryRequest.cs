using System.ComponentModel.DataAnnotations;

namespace Fit_App.Models.Request.GoalCategory
{
    public class CreateGoalCategoryRequest
    {
        [Required]
        [StringLength(50)]
        public string Name { get; set; } = string.Empty;

        [StringLength(300)]
        public string? Description { get; set; }
    }
}