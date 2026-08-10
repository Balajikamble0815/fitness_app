namespace Fit_App.Models.DTO
{
    public class RecentWorkoutResponse
    {
        //------------------------------------------------------
        // Workout
        //------------------------------------------------------

        public Guid WorkoutId { get; set; }

        public string WorkoutName { get; set; } = string.Empty;

        public string CategoryName { get; set; } = string.Empty;

        //------------------------------------------------------
        // Statistics
        //------------------------------------------------------

        public int DurationMinutes { get; set; }

        public int CaloriesBurned { get; set; }

        public int TotalExercises { get; set; }

        //------------------------------------------------------
        // Status
        //------------------------------------------------------

        public string Status { get; set; } = string.Empty;

        //------------------------------------------------------
        // Date & Time
        //------------------------------------------------------

        public DateTime WorkoutDate { get; set; }

        public DateTime StartTime { get; set; }

        public DateTime? EndTime { get; set; }
    }
}