using Fit_App.Models.Enum;
using System.ComponentModel.DataAnnotations;

namespace Fit_App.Models.Request.Meditation
{
    public class StartMeditationRequest
    {
        //----------------------------------------------------------
        // Session Type
        //----------------------------------------------------------

        [Required]
        public MeditationType SessionType { get; set; }

        //----------------------------------------------------------
        // Custom Title (Optional)
        //----------------------------------------------------------

        [StringLength(100)]
        public string? CustomTitle { get; set; }

        //----------------------------------------------------------
        // Duration
        //----------------------------------------------------------

        [Required]
        [Range(1, 180)]
        public int DurationMinutes { get; set; }

        //----------------------------------------------------------
        // Breathing Exercise
        //----------------------------------------------------------

        public bool IsBreathingExercise { get; set; }

        //----------------------------------------------------------
        // Notes
        //----------------------------------------------------------

        [StringLength(500)]
        public string? Notes { get; set; }
    }
}