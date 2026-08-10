using System.ComponentModel.DataAnnotations;

namespace Fit_App.Models.DTO
{
    public class AddWorkoutExerciseRequest
    {
        [Required]
        public Guid UserWorkoutId { get; set; }

        [Required]
        public int ExerciseId { get; set; }

        public int SetsCompleted { get; set; }

        public int RepsCompleted { get; set; }

        public decimal? WeightUsed { get; set; }

        public int DurationMinutes { get; set; }

        public int CaloriesBurned { get; set; }
    }
}