using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace Fit_App.Models.Entity
{
    public class UserWorkoutExercise
    {
        [Key]
        public Guid Id { get; set; } = Guid.NewGuid();

        //-----------------------------------

        [Required]
        public Guid UserWorkoutId { get; set; }

        [ForeignKey(nameof(UserWorkoutId))]
        public UserWorkout UserWorkout { get; set; } = null!;

        //-----------------------------------

        [Required]
        public int ExerciseId { get; set; }

        [ForeignKey(nameof(ExerciseId))]
        public Exercise Exercise { get; set; } = null!;

        //-----------------------------------

        public int SetsCompleted { get; set; }

        public int RepsCompleted { get; set; }

        public decimal? WeightUsed { get; set; }

        public int DurationMinutes { get; set; }

        public int CaloriesBurned { get; set; }

        public bool IsCompleted { get; set; } = true;
    }
}