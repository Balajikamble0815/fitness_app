using Fit_App.Models.Request.MealCategory;
using Fit_App.Models.Response.MealCategory;

namespace Fit_App.Services
{
    public interface IMealCategoryService
    {
        Task<List<MealCategoryResponse>> GetAllAsync();

        Task<MealCategoryResponse?> GetByIdAsync(int id);

        Task<MealCategoryResponse> CreateAsync(CreateMealCategoryRequest request);

        Task<bool> UpdateAsync(int id, UpdateMealCategoryRequest request);

        Task<bool> DeleteAsync(int id);
    }
}