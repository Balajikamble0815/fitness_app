using Fit_App.Models.Request.Meal;
using Fit_App.Models.Response.Meal;

namespace Fit_App.Services
{
    public interface IMealService
    {
        //----------------------------------------------------------
        // Get All Meals
        //----------------------------------------------------------

        Task<List<MealResponse>> GetAllAsync();

        //----------------------------------------------------------
        // Get Meal By Id
        //----------------------------------------------------------

        Task<MealDetailResponse?> GetByIdAsync(Guid id);

        //----------------------------------------------------------
        // Get Meals By Category
        //----------------------------------------------------------

        Task<List<MealResponse>> GetByCategoryAsync(int categoryId);

        //----------------------------------------------------------
        // Get Meals By Goal
        //----------------------------------------------------------

        Task<List<MealResponse>> GetByGoalAsync(int goalCategoryId);

        //----------------------------------------------------------
        // Create Meal
        //----------------------------------------------------------

        Task<MealResponse> CreateAsync(CreateMealRequest request);

        //----------------------------------------------------------
        // Update Meal
        //----------------------------------------------------------

        Task<bool> UpdateAsync(
            Guid id,
            UpdateMealRequest request);

        //----------------------------------------------------------
        // Delete Meal
        //----------------------------------------------------------

        Task<bool> DeleteAsync(Guid id);
    }
}