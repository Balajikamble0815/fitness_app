using Fit_App.Models.Request.MealIngredient;
using Fit_App.Models.Response.MealIngredient;

namespace Fit_App.Services
{
    public interface IMealIngredientService
    {
        //----------------------------------------------------------
        // Get Ingredients By Meal
        //----------------------------------------------------------

        Task<List<MealIngredientResponse>> GetByMealAsync(Guid mealId);

        //----------------------------------------------------------
        // Get Ingredient By Id
        //----------------------------------------------------------

        Task<MealIngredientResponse?> GetByIdAsync(Guid id);

        //----------------------------------------------------------
        // Create Ingredient
        //----------------------------------------------------------

        Task<MealIngredientResponse> CreateAsync(
            CreateMealIngredientRequest request);

        //----------------------------------------------------------
        // Update Ingredient
        //----------------------------------------------------------

        Task<bool> UpdateAsync(
            Guid id,
            UpdateMealIngredientRequest request);

        //----------------------------------------------------------
        // Delete Ingredient
        //----------------------------------------------------------

        Task<bool> DeleteAsync(Guid id);
    }
}