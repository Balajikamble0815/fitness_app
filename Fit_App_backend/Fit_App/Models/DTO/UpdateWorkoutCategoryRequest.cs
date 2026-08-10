using System.ComponentModel.DataAnnotations;

namespace Fit_App.Models.DTO
{
    public class UpdateWorkoutCategoryRequest
    {
        [Required]
        [StringLength(100)]
        public string Name { get; set; } = string.Empty;

        public string? Description { get; set; }

        public string? ImageUrl { get; set; }

        public string Color { get; set; } = "#4CAF50";

        public bool IsActive { get; set; }

        public int DisplayOrder { get; set; }
    }
}