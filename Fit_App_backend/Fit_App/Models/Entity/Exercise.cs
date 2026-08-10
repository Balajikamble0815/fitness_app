using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace Fit_App.Models.Entity
{
    public class Exercise
    {
        [Key]
        public int Id { get; set; }

        [Required]
        public int WorkoutCategoryId { get; set; }

        [ForeignKey(nameof(WorkoutCategoryId))]
        public WorkoutCategory WorkoutCategory { get; set; } = null!;

        [Required]
        [StringLength(100)]
        public string Name { get; set; } = string.Empty;

        [StringLength(1000)]
        public string? Description { get; set; }

        public int Sets { get; set; }

        public int Reps { get; set; }

        public int DurationMinutes { get; set; }

        public int CaloriesBurned { get; set; }

        [StringLength(500)]
        public string? ImageUrl { get; set; }

        [StringLength(500)]
        public string? VideoUrl { get; set; }

        [StringLength(20)]
        public string Difficulty { get; set; } = "Beginner";

        public bool IsActive { get; set; } = true;

        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

        // Navigation Property
        public ICollection<UserWorkoutExercise> UserWorkoutExercises { get; set; }
            = new List<UserWorkoutExercise>();
    }
}