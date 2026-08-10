using Fit_App.Models.DTO;

namespace Fit_App.Services
{
    public interface IAchievementService
    {
        //----------------------------------------------------------
        // Check All Achievements
        //
        // Call this after:
        // - Workout completed
        // - Water intake added
        // - Steps synced
        // - Weight updated
        // - Streak updated
        //
        // Returns newly unlocked achievements so the app can
        // display a popup, toast or reward animation.
        //----------------------------------------------------------

        Task<List<UserAchievementResponse>> CheckAchievementsAsync(Guid userId);
    }
}