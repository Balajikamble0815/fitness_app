using System.ComponentModel.DataAnnotations;

namespace Fit_App.Models.DTO
{
    public class UpdateWeightRequest
    {
        //--------------------------------------------------
        // Weight
        //--------------------------------------------------

        [Required(ErrorMessage = "Weight is required.")]
        [Range(20, 500, ErrorMessage = "Weight must be between 20 and 500 kg.")]
        public decimal Weight { get; set; }

        //--------------------------------------------------
        // Notes
        //--------------------------------------------------

        [StringLength(250, ErrorMessage = "Notes cannot exceed 250 characters.")]
        public string? Notes { get; set; }

        //--------------------------------------------------
        // Record Date & Time
        //--------------------------------------------------

        [Required(ErrorMessage = "Recorded date is required.")]
        public DateTime RecordedAt { get; set; }
    }
}