using System.ComponentModel.DataAnnotations;

namespace Fit_App.Models.Request.Meditation
{
    public class FinishMeditationRequest
    {
        //----------------------------------------------------------
        // Session Id
        //----------------------------------------------------------

        [Required]
        public Guid SessionId { get; set; }

        //----------------------------------------------------------
        // Completed Minutes
        //----------------------------------------------------------

        [Range(1, 180)]
        public int DurationMinutes { get; set; }

        //----------------------------------------------------------
        // Calories Burned
        //----------------------------------------------------------

        public int CaloriesBurned { get; set; }

        //----------------------------------------------------------
        // Completed Successfully
        //----------------------------------------------------------

        public bool IsCompleted { get; set; } = true;
    }
}