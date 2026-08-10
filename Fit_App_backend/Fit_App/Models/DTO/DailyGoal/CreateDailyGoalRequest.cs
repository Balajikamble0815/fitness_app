using System.ComponentModel.DataAnnotations;

namespace Fit_App.Models.Request.DailyGoal
{
    public class CreateDailyGoalRequest
    {
        [Range(500, 10000)]
        public int CaloriesGoal { get; set; }

        [Range(1000, 100000)]
        public int StepsGoal { get; set; }

        [Range(500, 10000)]
        public int WaterGoal { get; set; }

        [Range(10, 300)]
        public int WorkoutMinutesGoal { get; set; }

        [Range(0, 1000)]
        public decimal ProteinGoal { get; set; }

        [Range(0, 1000)]
        public decimal CarbsGoal { get; set; }

        [Range(0, 500)]
        public decimal FatGoal { get; set; }
    }
}