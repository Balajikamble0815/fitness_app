using System.ComponentModel.DataAnnotations;

namespace Fit_App.Models.DTO
{
    public class CreateWorkoutCategoryRequest
    {
        [Required]
        [StringLength(100)]
        public string Name { get; set; } = string.Empty;

        public string? Description { get; set; }

        public string? ImageUrl { get; set; }

        public string Color { get; set; } = "#4CAF50";

        public int DisplayOrder { get; set; }
    }
}