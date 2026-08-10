using System.ComponentModel.DataAnnotations;

namespace Fit_App.Models.DTO
{
    public class UpdateProfileRequest
    {
        [Required]
        [StringLength(100)]
        public string FullName { get; set; } = string.Empty;

        [Required]
        [StringLength(10)]
        public string Gender { get; set; } = string.Empty;

        [Required]
        public DateTime DateOfBirth { get; set; }

        [Range(50, 300)]
        public decimal Height { get; set; }

        [Range(20, 500)]
        public decimal Weight { get; set; }

        [Range(20, 500)]
        public decimal TargetWeight { get; set; }

        [Range(1000, 50000)]
        public int DailyStepGoal { get; set; }

        [Range(500, 10000)]
        public int DailyWaterGoal { get; set; }
        [Range(1, 7)]
        public int WeeklyWorkoutGoal { get; set; }

        [Range(500, 10000)]
        public int DailyCalorieGoal { get; set; }

        [Required]
        public string ActivityLevel { get; set; } = "Moderate";

        public string? ProfileImage { get; set; }
    }
}