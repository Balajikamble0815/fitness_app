namespace Fit_App.Models.DTO
{
    public class WorkoutExerciseResponse
    {
        public Guid Id { get; set; }

        public int ExerciseId { get; set; }

        public string ExerciseName { get; set; } = string.Empty;

        public int SetsCompleted { get; set; }

        public int RepsCompleted { get; set; }

        public decimal? WeightUsed { get; set; }

        public int DurationMinutes { get; set; }

        public int CaloriesBurned { get; set; }
    }
}