namespace Fit_App.DTOs.WaterIntake
{
    public class TodayWaterResponse
    {
        // User's daily water goal (from User table)
        public int GoalML { get; set; }

        // Total water consumed today
        public int ConsumedML { get; set; }

        // Remaining water to reach goal
        public int RemainingML { get; set; }

        // Progress percentage (0-100)
        public double Percentage { get; set; }

        // Number of glasses consumed today
        public int TotalEntries { get; set; }

        // Today's water intake records
        public List<WaterIntakeResponse> Intakes { get; set; } = new();
    }
}