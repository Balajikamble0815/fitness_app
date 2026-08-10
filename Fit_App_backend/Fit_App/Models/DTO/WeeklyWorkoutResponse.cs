namespace Fit_App.Models.DTO
{
    public class WeeklyWorkoutResponse
    {
        /// <summary>
        /// Day of week (Mon, Tue, Wed...)
        /// </summary>
        public string Day { get; set; } = string.Empty;

        /// <summary>
        /// Number of completed workouts on that day
        /// </summary>
        public int Count { get; set; }

        /// <summary>
        /// Total calories burned on that day
        /// </summary>
        public int CaloriesBurned { get; set; }

        /// <summary>
        /// Total workout duration in minutes
        /// </summary>
        public int DurationMinutes { get; set; }
    }
}