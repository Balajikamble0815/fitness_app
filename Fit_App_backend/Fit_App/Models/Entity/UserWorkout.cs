using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace Fit_App.Models.Entity
{
    public class UserWorkout
    {
        [Key]
        public Guid Id { get; set; } = Guid.NewGuid();

        //--------------------------------------------------
        // User
        //--------------------------------------------------

        [Required]
        public Guid UserId { get; set; }

        [ForeignKey(nameof(UserId))]
        public User User { get; set; } = null!;

        //--------------------------------------------------
        // Workout Category
        //--------------------------------------------------

        [Required]
        public int WorkoutCategoryId { get; set; }

        [ForeignKey(nameof(WorkoutCategoryId))]
        public WorkoutCategory WorkoutCategory { get; set; } = null!;

        //--------------------------------------------------
        // Workout Info
        //--------------------------------------------------

        [Required]
        [StringLength(100)]
        public string WorkoutName { get; set; } = string.Empty;

        //--------------------------------------------------
        // Time
        //--------------------------------------------------

        public DateTime StartTime { get; set; }

        public DateTime? EndTime { get; set; }

        public int DurationMinutes { get; set; }

        //--------------------------------------------------
        // Summary
        //--------------------------------------------------

        public int TotalCaloriesBurned { get; set; }

        public int TotalExercises { get; set; }

        //--------------------------------------------------
        // Status
        //--------------------------------------------------

        [StringLength(20)]
        public string Status { get; set; } = "Started";

        //--------------------------------------------------
        // Extra
        //--------------------------------------------------

        public DateTime WorkoutDate { get; set; } = DateTime.UtcNow;

        [StringLength(500)]
        public string? Notes { get; set; }

        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

        //--------------------------------------------------
        // Navigation
        //--------------------------------------------------

        public ICollection<UserWorkoutExercise> Exercises { get; set; }
            = new List<UserWorkoutExercise>();
    }
}