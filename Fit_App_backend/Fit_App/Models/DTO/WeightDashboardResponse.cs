namespace Fit_App.Models.DTO
{
    public class WeightDashboardResponse
    {
        //--------------------------------------------------
        // Current Status
        //--------------------------------------------------

        public decimal CurrentWeight { get; set; }

        public decimal GoalWeight { get; set; }

        public double Height { get; set; }

        public double BMI { get; set; }

        //--------------------------------------------------
        // Progress
        //--------------------------------------------------

        public decimal WeightRemaining { get; set; }

        public decimal TotalWeightChange { get; set; }

        public decimal WeeklyWeightChange { get; set; }

        public decimal MonthlyWeightChange { get; set; }

        //--------------------------------------------------
        // Statistics
        //--------------------------------------------------

        public decimal HighestWeight { get; set; }

        public decimal LowestWeight { get; set; }

        public int TotalEntries { get; set; }

        //--------------------------------------------------
        // Trend
        //--------------------------------------------------

        public string Trend { get; set; } = "Maintained";

        public DateTime? LastUpdated { get; set; }
    }
}