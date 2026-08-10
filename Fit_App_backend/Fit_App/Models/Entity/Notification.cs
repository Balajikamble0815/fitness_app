using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace Fit_App.Models.Entity
{
    public class Notification
    {
        //------------------------------------------------------
        // Primary Key
        //------------------------------------------------------

        [Key]
        public Guid Id { get; set; } = Guid.NewGuid();

        //------------------------------------------------------
        // User
        //------------------------------------------------------

        [Required]
        public Guid UserId { get; set; }

        [ForeignKey(nameof(UserId))]
        public User User { get; set; } = null!;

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
        // Optional Icon
        //------------------------------------------------------

        [StringLength(100)]
        public string Icon { get; set; } = "notifications";

        //------------------------------------------------------
        // Read Status
        //------------------------------------------------------

        public bool IsRead { get; set; } = false;

        //------------------------------------------------------
        // Created Date
        //------------------------------------------------------

        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

        //------------------------------------------------------
        // Read Date
        //------------------------------------------------------

        public DateTime? ReadAt { get; set; }

        //------------------------------------------------------
        // Navigation
        //------------------------------------------------------

        // No additional navigation properties required
        // User navigation is defined above.
    }
}