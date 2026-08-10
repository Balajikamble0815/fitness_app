using System.ComponentModel.DataAnnotations;

namespace Fit_App.Models.DTO
{
    public class UpdateExerciseRequest
    {
        [Required]
        public int WorkoutCategoryId { get; set; }

        [Required]
        [StringLength(100)]
        public string Name { get; set; } = string.Empty;

        public string? Description { get; set; }

        public int Sets { get; set; }

        public int Reps { get; set; }

        public int DurationMinutes { get; set; }

        public int CaloriesBurned { get; set; }

        public string Difficulty { get; set; } = "Beginner";

        public string? ImageUrl { get; set; }

        public string? VideoUrl { get; set; }

        public bool IsActive { get; set; }
    }
}