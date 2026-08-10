namespace Fit_App.Models.DTO.Charts
{
    public class ChartsDashboardResponse
    {
        public double CurrentWeight { get; set; }

        public double CurrentBMI { get; set; }

        public int TotalWorkouts { get; set; }

        public int TotalCalories { get; set; }

        public int TotalWater { get; set; }

        public int WorkoutDays { get; set; }
    }
}