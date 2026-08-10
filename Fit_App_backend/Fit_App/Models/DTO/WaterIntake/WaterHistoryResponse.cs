namespace Fit_App.DTOs.WaterIntake
{
    public class WaterHistoryResponse
    {
        public DateTime Date { get; set; }

        // User's daily goal
        public int GoalML { get; set; }

        // Total water consumed on this day
        public int ConsumedML { get; set; }

        // Remaining water
        public int RemainingML { get; set; }

        // Percentage of goal achieved
        public double Percentage { get; set; }

        // Number of water intake entries
        public int TotalEntries { get; set; }

        // All intakes for this date
        public List<WaterIntakeResponse> Intakes { get; set; } = new();
    }
}