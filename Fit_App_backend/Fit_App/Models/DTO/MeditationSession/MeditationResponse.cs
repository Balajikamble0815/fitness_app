using Fit_App.Models.Enum;

namespace Fit_App.Models.Response.Meditation
{
    public class MeditationResponse
    {
        //----------------------------------------------------------
        // Session
        //----------------------------------------------------------

        public Guid Id { get; set; }

        public MeditationType SessionType { get; set; }

        public string? CustomTitle { get; set; }

        //----------------------------------------------------------
        // Duration
        //----------------------------------------------------------

        public int DurationMinutes { get; set; }

        public int CaloriesBurned { get; set; }

        //----------------------------------------------------------
        // Time
        //----------------------------------------------------------

        public DateTime StartedAt { get; set; }

        public DateTime? CompletedAt { get; set; }

        //----------------------------------------------------------
        // Status
        //----------------------------------------------------------

        public bool IsCompleted { get; set; }

        public bool IsBreathingExercise { get; set; }

        //----------------------------------------------------------
        // Notes
        //----------------------------------------------------------

        public string? Notes { get; set; }
    }
}