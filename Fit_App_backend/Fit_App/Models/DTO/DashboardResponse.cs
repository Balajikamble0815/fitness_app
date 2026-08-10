namespace Fit_App.Models.DTO
{
    public class DashboardResponse
    {
        public string FullName { get; set; } = "";

        public double Weight { get; set; }

        public double Height { get; set; }

        public int WorkoutDays { get; set; }

        public int WaterToday { get; set; }

        public int CaloriesBurned { get; set; }

        public double BMI { get; set; }
        public int TodaySteps { get; set; }
    }
}
