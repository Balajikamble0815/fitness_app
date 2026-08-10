using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace Fit_App.Models.Entity
{
    public class WaterIntake
    {
        [Key]
        public Guid Id { get; set; } = Guid.NewGuid();

        [Required]
        public Guid UserId { get; set; }

        [Required]
        public int IntakeML { get; set; }

        public DateTime IntakeTime { get; set; } = DateTime.UtcNow;

        [StringLength(250)]
        public string? Notes { get; set; }

        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

        // Navigation Property
        [ForeignKey(nameof(UserId))]
        public User User { get; set; } = null!;
    }
}