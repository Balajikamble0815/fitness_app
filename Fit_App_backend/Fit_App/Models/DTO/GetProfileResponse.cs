namespace Fit_App.Models.DTO
{
    public class GetProfileResponse
    {
        public Guid Id { get; set; }

        public string FullName { get; set; } = string.Empty;

        public string Email { get; set; } = string.Empty;

        public string? Gender { get; set; }

        public DateTime? DateOfBirth { get; set; }

        public decimal? Height { get; set; }

        public decimal? Weight { get; set; }

        public decimal? TargetWeight { get; set; }

        public int DailyStepGoal { get; set; }

        public int DailyWaterGoal { get; set; }
        public int WeeklyWorkoutGoal { get; set; }

        public int DailyCalorieGoal { get; set; }

        public string ActivityLevel { get; set; } = string.Empty;

        public string? ProfileImage { get; set; }
    }
}