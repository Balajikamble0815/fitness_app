namespace Fit_App.Models.DTO
{
    public class WorkoutDetailsResponse
    {
        public Guid Id { get; set; }

        public string WorkoutName { get; set; } = string.Empty;

        public string WorkoutCategory { get; set; } = string.Empty;

        public DateTime WorkoutDate { get; set; }

        public DateTime StartTime { get; set; }

        public DateTime? EndTime { get; set; }

        public int DurationMinutes { get; set; }

        public int TotalCaloriesBurned { get; set; }

        public int TotalExercises { get; set; }

        public string Status { get; set; } = string.Empty;

        public string? Notes { get; set; }

        public List<WorkoutExerciseResponse> Exercises { get; set; } = new();
    }
}