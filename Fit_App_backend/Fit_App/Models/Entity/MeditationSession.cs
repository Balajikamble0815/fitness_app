using Fit_App.Models.Enum;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace Fit_App.Models.Entity
{
    public class MeditationSession
    {
        [Key]
        public Guid Id { get; set; } = Guid.NewGuid();

        //----------------------------------------------------------
        // User
        //----------------------------------------------------------

        [Required]
        public Guid UserId { get; set; }

        [ForeignKey(nameof(UserId))]
        public User User { get; set; } = null!;

        //----------------------------------------------------------
        // Session
        //----------------------------------------------------------

        [Required]
        public MeditationType SessionType { get; set; }

        [StringLength(100)]
        public string? CustomTitle { get; set; }

        [Required]
        public int DurationMinutes { get; set; }

        public int CaloriesBurned { get; set; }

        //----------------------------------------------------------
        // Time
        //----------------------------------------------------------

        [Required]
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

        [StringLength(500)]
        public string? Notes { get; set; }

        //----------------------------------------------------------
        // Audit
        //----------------------------------------------------------

        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    }
}