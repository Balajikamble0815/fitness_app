using System.ComponentModel.DataAnnotations;

namespace Fit_App.Models.DTO
{
    public class UpdateStepRequest
    {
        //------------------------------------------------------
        // Step Count
        //------------------------------------------------------

        [Required]
        [Range(0, 100000)]
        public int StepCount { get; set; }

        //------------------------------------------------------
        // Distance (KM)
        //------------------------------------------------------

        [Range(0, 1000)]
        public decimal DistanceKm { get; set; }

        //------------------------------------------------------
        // Calories Burned
        //------------------------------------------------------

        [Range(0, 100000)]
        public decimal CaloriesBurned { get; set; }

        //------------------------------------------------------
        // Daily Goal
        //------------------------------------------------------

        [Range(1000, 100000)]
        public int Goal { get; set; } = 10000;

        //------------------------------------------------------
        // Recorded Date & Time
        //------------------------------------------------------

        [Required]
        public DateTime RecordedAt { get; set; }
    }
}