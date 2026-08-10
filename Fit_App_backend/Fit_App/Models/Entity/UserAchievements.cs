using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace Fit_App.Models.Entity
{
    public class UserAchievements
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
        // Achievement
        //------------------------------------------------------

        [Required]
        public Guid AchievementId { get; set; }

        [ForeignKey(nameof(AchievementId))]
        public Achievements Achievement { get; set; } = null!;

        //------------------------------------------------------
        // Current Progress
        //------------------------------------------------------

        public int Progress { get; set; } = 0;

        //------------------------------------------------------
        // Is Completed
        //------------------------------------------------------

        public bool IsCompleted { get; set; } = false;

        //------------------------------------------------------
        // Completion Percentage
        //------------------------------------------------------

        [Column(TypeName = "decimal(5,2)")]
        public decimal CompletionPercentage { get; set; } = 0;

        //------------------------------------------------------
        // Reward Claimed
        //------------------------------------------------------

        public bool RewardClaimed { get; set; } = false;

        //------------------------------------------------------
        // Unlocked Date
        //------------------------------------------------------

        public DateTime? UnlockedAt { get; set; }

        //------------------------------------------------------
        // Created Date
        //------------------------------------------------------

        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

        //------------------------------------------------------
        // Updated Date
        //------------------------------------------------------

        public DateTime? UpdatedAt { get; set; }
    }
}