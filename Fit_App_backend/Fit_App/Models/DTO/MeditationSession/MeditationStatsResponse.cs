namespace Fit_App.Models.Response.Meditation
{
    public class MeditationStatsResponse
    {
        //----------------------------------------------------------
        // Today
        //----------------------------------------------------------

        public int TodayMinutes { get; set; }

        public int TodaySessions { get; set; }

        //----------------------------------------------------------
        // Overall
        //----------------------------------------------------------

        public int TotalMinutes { get; set; }

        public int TotalSessions { get; set; }

        //----------------------------------------------------------
        // Streak
        //----------------------------------------------------------

        public int CurrentStreak { get; set; }

        public int LongestStreak { get; set; }

        //----------------------------------------------------------
        // Calories
        //----------------------------------------------------------

        public int TotalCaloriesBurned { get; set; }

        //----------------------------------------------------------
        // Completion
        //----------------------------------------------------------

        public double CompletionRate { get; set; }
    }
}