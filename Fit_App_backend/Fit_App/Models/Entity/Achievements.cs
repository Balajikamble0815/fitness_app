using System.ComponentModel.DataAnnotations;

namespace Fit_App.Models.Entity
{
    public class Achievements
    {
        //------------------------------------------------------
        // Primary Key
        //------------------------------------------------------

        [Key]
        public Guid Id { get; set; } = Guid.NewGuid();

        //------------------------------------------------------
        // Achievement Title
        //------------------------------------------------------

        [Required]
        [StringLength(100)]
        public string Title { get; set; } = string.Empty;

        //------------------------------------------------------
        // Description
        //------------------------------------------------------

        [Required]
        [StringLength(500)]
        public string Description { get; set; } = string.Empty;

        //------------------------------------------------------
        // Category
        //------------------------------------------------------
        // Workout
        // Water
        // Steps
        // Weight
        // Streak
        // Goals
        // Overall
        //------------------------------------------------------

        [Required]
        [StringLength(30)]
        public string Category { get; set; } = string.Empty;

        //------------------------------------------------------
        // Achievement Type
        //------------------------------------------------------
        // WorkoutCount
        // StepCount
        // WaterDays
        // WeightTarget
        // Streak
        // GoalCompletion
        //------------------------------------------------------

        [Required]
        [StringLength(50)]
        public string AchievementType { get; set; } = string.Empty;

        //------------------------------------------------------
        // Requirement Value
        //------------------------------------------------------

        public int Requirement { get; set; }

        //------------------------------------------------------
        // Reward Points
        //------------------------------------------------------

        public int RewardPoints { get; set; }

        //------------------------------------------------------
        // Badge Icon
        //------------------------------------------------------

        [StringLength(100)]
        public string Icon { get; set; } = "emoji_events";

        //------------------------------------------------------
        // Badge Color
        //------------------------------------------------------

        [StringLength(30)]
        public string BadgeColor { get; set; } = "#FFC107";

        //------------------------------------------------------
        // Display Order
        //------------------------------------------------------

        public int DisplayOrder { get; set; }

        //------------------------------------------------------
        // Active
        //------------------------------------------------------

        public bool IsActive { get; set; } = true;

        //------------------------------------------------------
        // Dates
        //------------------------------------------------------

        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

        public DateTime? UpdatedAt { get; set; }

        //------------------------------------------------------
        // Navigation
        //------------------------------------------------------

        public ICollection<UserAchievements> UserAchievements { get; set; }
            = new List<UserAchievements>();
    }
}