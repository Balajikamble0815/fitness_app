namespace Fit_App.Models.DTO
{
    public class UserAchievementResponse
    {
        //------------------------------------------------------
        // Achievement
        //------------------------------------------------------

        public Guid AchievementId { get; set; }

        public string Title { get; set; } = string.Empty;

        public string Description { get; set; } = string.Empty;

        public string Category { get; set; } = string.Empty;

        //------------------------------------------------------
        // Badge
        //------------------------------------------------------

        public string Icon { get; set; } = string.Empty;

        public string BadgeColor { get; set; } = string.Empty;

        //------------------------------------------------------
        // Progress
        //------------------------------------------------------

        public int Progress { get; set; }

        public int Requirement { get; set; }

        public decimal CompletionPercentage { get; set; }

        //------------------------------------------------------
        // Reward
        //------------------------------------------------------

        public int RewardPoints { get; set; }

        public bool RewardClaimed { get; set; }

        //------------------------------------------------------
        // Status
        //------------------------------------------------------

        public bool IsCompleted { get; set; }

        public DateTime? UnlockedAt { get; set; }
    }
}