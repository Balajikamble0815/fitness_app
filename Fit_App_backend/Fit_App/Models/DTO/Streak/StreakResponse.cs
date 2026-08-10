namespace Fit_App.Models.DTO
{
    public class StreakResponse
    {
        public string Title { get; set; } = "";

        public int CurrentStreak { get; set; }

        public int LongestStreak { get; set; }

        public DateTime? LastCompletedDate { get; set; }

        public bool IsCompletedToday { get; set; }

        public string Icon { get; set; } = "";
    }
}