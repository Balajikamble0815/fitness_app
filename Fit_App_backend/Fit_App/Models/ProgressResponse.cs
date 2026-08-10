namespace Fit_App.Models.DTO
{
    public class ProgressResponse
    {
        //------------------------------------------------------
        // User Info
        //------------------------------------------------------

        public double CurrentWeight { get; set; }

        public double Height { get; set; }

        public double BMI { get; set; }

        //------------------------------------------------------
        // Workout Statistics
        //------------------------------------------------------

        public int TotalWorkoutDays { get; set; }

        public int TotalWorkouts { get; set; }

        public int TotalCaloriesBurned { get; set; }

        public int AverageWorkoutDuration { get; set; }

        //------------------------------------------------------
        // Water Statistics
        //------------------------------------------------------

        public int TotalWaterIntake { get; set; }

        public int TodayWaterIntake { get; set; }

        //------------------------------------------------------
        // Weekly Statistics
        //------------------------------------------------------

        public List<WeeklyWorkoutResponse> WeeklyWorkouts { get; set; }
            = new();

        //------------------------------------------------------
        // Recent Workouts
        //------------------------------------------------------

        public List<RecentWorkoutResponse> RecentWorkouts { get; set; }
            = new();
    }
}