using System.ComponentModel.DataAnnotations;

namespace Fit_App.DTOs.WaterIntake
{
    public class CreateWaterIntakeRequest
    {
        [Required]
        [Range(1, 10000, ErrorMessage = "Water amount must be between 1 and 10000 ml.")]
        public int AmountML { get; set; }

        [StringLength(250, ErrorMessage = "Notes cannot exceed 250 characters.")]
        public string? Notes { get; set; }

        // Optional: If not provided, current UTC time will be used.
        public DateTime? IntakeTime { get; set; }
    }
}