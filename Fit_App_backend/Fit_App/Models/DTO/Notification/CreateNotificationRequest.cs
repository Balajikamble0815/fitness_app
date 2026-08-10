using System.ComponentModel.DataAnnotations;

namespace Fit_App.Models.DTO
{
    public class CreateNotificationRequest
    {
        //------------------------------------------------------
        // Title
        //------------------------------------------------------

        [Required]
        [StringLength(100)]
        public string Title { get; set; } = string.Empty;

        //------------------------------------------------------
        // Message
        //------------------------------------------------------

        [Required]
        [StringLength(500)]
        public string Message { get; set; } = string.Empty;

        //------------------------------------------------------
        // Notification Type
        //------------------------------------------------------
        // Workout
        // Water
        // Steps
        // Weight
        // Goal
        // Streak
        // Achievement
        // General
        //------------------------------------------------------

        [Required]
        [StringLength(30)]
        public string Type { get; set; } = "General";

        //------------------------------------------------------
        // Icon
        //------------------------------------------------------

        [StringLength(100)]
        public string Icon { get; set; } = "notifications";
    }
}