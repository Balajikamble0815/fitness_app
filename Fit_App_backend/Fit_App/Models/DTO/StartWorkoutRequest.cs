using System.ComponentModel.DataAnnotations;

namespace Fit_App.Models.DTO
{
    public class StartWorkoutRequest
    {
        [Required]
        public int WorkoutCategoryId { get; set; }

        [Required]
        [StringLength(100)]
        public string WorkoutName { get; set; } = string.Empty;

        public string? Notes { get; set; }
    }
}