using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace Fit_App.Models.Entity
{
    public class WeightEntry
    {
        [Key]
        public Guid Id { get; set; } = Guid.NewGuid();

        //--------------------------------------------------
        // User
        //--------------------------------------------------

        [Required]
        public Guid UserId { get; set; }

        [ForeignKey(nameof(UserId))]
        public User User { get; set; } = null!;

        //--------------------------------------------------
        // Weight Details
        //--------------------------------------------------

        [Required]
        public decimal Weight { get; set; }

        [StringLength(250)]
        public string? Notes { get; set; }

        //--------------------------------------------------
        // Date & Time
        //--------------------------------------------------

        [Required]
        public DateTime RecordedAt { get; set; } = DateTime.UtcNow;

        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    }
}