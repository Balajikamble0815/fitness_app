using System.ComponentModel.DataAnnotations;

namespace Fit_App.Models.Request.MealCategory
{
    public class UpdateMealCategoryRequest
    {
        [Required]
        [StringLength(50)]
        public string Name { get; set; } = string.Empty;

        [StringLength(100)]
        public string? Icon { get; set; }

        public int DisplayOrder { get; set; }

        public bool IsActive { get; set; }
    }
}