namespace Fit_App.Models.DTO
{
    public class WorkoutHistoryResponse
    {
        public Guid Id { get; set; }

        public string WorkoutName { get; set; } = string.Empty;

        public string WorkoutCategory { get; set; } = string.Empty;

        public DateTime WorkoutDate { get; set; }

        public int DurationMinutes { get; set; }

        public int TotalCaloriesBurned { get; set; }

        public int TotalExercises { get; set; }

        public string Status { get; set; } = string.Empty;
    }
}