using Fit_App.Models.Request.UserMeal;
using Fit_App.Models.Response.UserMeal;

namespace Fit_App.Services
{
    public interface IUserMealService
    {
        //----------------------------------------------------------
        // LOG MEAL
        //----------------------------------------------------------

        Task<UserMealResponse> LogMealAsync(
            Guid userId,
            CreateUserMealRequest request);

        //----------------------------------------------------------
        // TODAY'S MEALS
        //----------------------------------------------------------

        Task<List<UserMealResponse>> GetTodayMealsAsync(
            Guid userId);

        //----------------------------------------------------------
        // MEAL HISTORY
        //----------------------------------------------------------

        Task<List<UserMealResponse>> GetHistoryAsync(
            Guid userId);

        //----------------------------------------------------------
        // DAILY NUTRITION SUMMARY
        //----------------------------------------------------------

        Task<DailyNutritionSummaryResponse> GetDailySummaryAsync(
            Guid userId);

        //----------------------------------------------------------
        // UPDATE LOGGED MEAL
        //----------------------------------------------------------

        Task<bool> UpdateAsync(
            Guid userMealId,
            Guid userId,
            UpdateUserMealRequest request);

        //----------------------------------------------------------
        // DELETE LOGGED MEAL
        //----------------------------------------------------------

        Task<bool> DeleteAsync(
            Guid userMealId,
            Guid userId);

        //----------------------------------------------------------
        // GET LOGGED MEAL BY ID
        //----------------------------------------------------------

        Task<UserMealResponse?> GetByIdAsync(
            Guid userMealId,
            Guid userId);
    }
}