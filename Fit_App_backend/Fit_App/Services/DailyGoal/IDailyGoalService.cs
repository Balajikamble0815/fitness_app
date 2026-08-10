
using Fit_App.Models.Request.DailyGoal;
using Fit_App.Models.Response.DailyGoal;

namespace Fit_App.Services
{
    public interface IDailyGoalService
    {
        //----------------------------------------------------------
        // Create Daily Goal
        //----------------------------------------------------------

        Task<DailyGoalResponse> CreateAsync(
            Guid userId,
            CreateDailyGoalRequest request);

        //----------------------------------------------------------
        // Get User Daily Goal
        //----------------------------------------------------------

        Task<DailyGoalResponse?> GetAsync(
            Guid userId);

        //----------------------------------------------------------
        // Update Daily Goal
        //----------------------------------------------------------

        Task<bool> UpdateAsync(
            Guid userId,
            UpdateDailyGoalRequest request);

        //----------------------------------------------------------
        // Get Today's Progress
        //----------------------------------------------------------

        Task<DailyGoalProgressResponse> GetProgressAsync(
            Guid userId);

        //----------------------------------------------------------
        // Delete Daily Goal
        //----------------------------------------------------------

        Task<bool> DeleteAsync(
            Guid userId);
    }
}