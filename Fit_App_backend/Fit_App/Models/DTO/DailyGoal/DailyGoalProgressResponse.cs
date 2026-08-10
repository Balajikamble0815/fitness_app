namespace Fit_App.Models.Response.DailyGoal
{
    public class DailyGoalProgressResponse
    {
        //----------------------------------------------------------
        // Calories
        //----------------------------------------------------------

        public int CaloriesGoal { get; set; }

        public int CaloriesConsumed { get; set; }

        public int RemainingCalories { get; set; }

        public double CaloriesProgress { get; set; }

        //----------------------------------------------------------
        // Water
        //----------------------------------------------------------

        public int WaterGoal { get; set; }

        public int WaterConsumed { get; set; }

        public double WaterProgress { get; set; }

        //----------------------------------------------------------
        // Steps
        //----------------------------------------------------------

        public int StepsGoal { get; set; }

        public int StepsCompleted { get; set; }

        public double StepsProgress { get; set; }

        //----------------------------------------------------------
        // Workout
        //----------------------------------------------------------

        public int WorkoutMinutesGoal { get; set; }

        public int WorkoutMinutesCompleted { get; set; }

        public double WorkoutProgress { get; set; }

        //----------------------------------------------------------
        // Nutrition
        //----------------------------------------------------------

        public decimal ProteinGoal { get; set; }

        public decimal ProteinConsumed { get; set; }

        public double ProteinProgress { get; set; }

        public decimal CarbsGoal { get; set; }

        public decimal CarbsConsumed { get; set; }

        public double CarbsProgress { get; set; }

        public decimal FatGoal { get; set; }

        public decimal FatConsumed { get; set; }

        public double FatProgress { get; set; }
    }
}