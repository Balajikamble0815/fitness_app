namespace Fit_App.Models.Response.DailyGoal
{
    public class DailyGoalResponse
    {
        public int Id { get; set; }

        public int CaloriesGoal { get; set; }

        public int StepsGoal { get; set; }

        public int WaterGoal { get; set; }

        public int WorkoutMinutesGoal { get; set; }

        public decimal ProteinGoal { get; set; }

        public decimal CarbsGoal { get; set; }

        public decimal FatGoal { get; set; }

        public DateTime CreatedAt { get; set; }

        public DateTime UpdatedAt { get; set; }
    }
}