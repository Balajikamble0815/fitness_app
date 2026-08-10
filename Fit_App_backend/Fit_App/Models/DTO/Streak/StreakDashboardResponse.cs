namespace Fit_App.Models.DTO
{
    public class StreakDashboardResponse
    {
        //------------------------------------------------------
        // Workout
        //------------------------------------------------------

        public int CurrentWorkoutStreak { get; set; }

        public int LongestWorkoutStreak { get; set; }

        //------------------------------------------------------
        // Water
        //------------------------------------------------------

        public int CurrentWaterStreak { get; set; }

        public int LongestWaterStreak { get; set; }

        //------------------------------------------------------
        // Weight
        //------------------------------------------------------

        public int CurrentWeightStreak { get; set; }

        public int LongestWeightStreak { get; set; }

        //------------------------------------------------------
        // Steps
        //------------------------------------------------------

        public int CurrentStepStreak { get; set; }

        public int LongestStepStreak { get; set; }

        //------------------------------------------------------
        // Overall
        //------------------------------------------------------

        public int TotalActiveStreaks { get; set; }

        public int BestStreak { get; set; }

        //------------------------------------------------------
        // Completion Status
        //------------------------------------------------------

        public bool WorkoutCompletedToday { get; set; }

        public bool WaterCompletedToday { get; set; }

        public bool WeightLoggedToday { get; set; }

        public bool StepGoalCompletedToday { get; set; }
    }
}