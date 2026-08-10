using Fit_App.Models.Entity;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace Fit_App.Models
{
    public class StepEntry
    {
        [Key]
        public Guid Id { get; set; }

        //------------------------------------------------------
        // User
        //------------------------------------------------------

        [Required]
        public Guid UserId { get; set; }

        [ForeignKey(nameof(UserId))]
        public User User { get; set; } = null!;

        //------------------------------------------------------
        // Step Information
        //------------------------------------------------------

        [Required]
        public int StepCount { get; set; }

        [Column(TypeName = "decimal(10,2)")]
        public decimal DistanceKm { get; set; }

        [Column(TypeName = "decimal(10,2)")]
        public decimal CaloriesBurned { get; set; }

        //------------------------------------------------------
        // Daily Goal
        //------------------------------------------------------

        public int Goal { get; set; } = 10000;

        //------------------------------------------------------
        // Date
        //------------------------------------------------------

        [Required]
        public DateTime RecordedAt { get; set; }

        //------------------------------------------------------
        // Audit Fields
        //------------------------------------------------------

        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

        public DateTime? UpdatedAt { get; set; }
    }
}