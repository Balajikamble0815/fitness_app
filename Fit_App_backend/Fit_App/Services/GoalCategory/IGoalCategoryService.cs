using Fit_App.Models.Request.GoalCategory;
using Fit_App.Models.Response.GoalCategory;

namespace Fit_App.Services
{
    public interface IGoalCategoryService
    {
        Task<List<GoalCategoryResponse>> GetAllAsync();

        Task<GoalCategoryResponse?> GetByIdAsync(int id);

        Task<GoalCategoryResponse> CreateAsync(
            CreateGoalCategoryRequest request);

        Task<bool> UpdateAsync(
            int id,
            UpdateGoalCategoryRequest request);

        Task<bool> DeleteAsync(int id);
    }
}