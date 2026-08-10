using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace Fit_App.Models.Entity
{
    public class DailyGoal
    {
        [Key]
        public int Id { get; set; }

        //----------------------------------------------------------
        // User
        //----------------------------------------------------------

        [Required]
        public Guid UserId { get; set; }

        [ForeignKey(nameof(UserId))]
        public Models.Entity.User User { get; set; } = null!;

        //----------------------------------------------------------
        // Daily Goals
        //----------------------------------------------------------

        public int CaloriesGoal { get; set; } = 2000;

        public int StepsGoal { get; set; } = 10000;

        public int WaterGoal { get; set; } = 3000; // ml

        public int WorkoutMinutesGoal { get; set; } = 60;

        public decimal ProteinGoal { get; set; } = 120;

        public decimal CarbsGoal { get; set; } = 250;

        public decimal FatGoal { get; set; } = 60;

        //----------------------------------------------------------
        // Audit
        //----------------------------------------------------------

        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

        public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;
    }
}