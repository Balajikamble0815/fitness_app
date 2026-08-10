using Fit_App.Models.Request.MealStep;
using Fit_App.Models.Response.MealStep;

namespace Fit_App.Services
{
    public interface IMealStepService
    {
        //----------------------------------------------------------
        // GET ALL STEPS OF A MEAL
        //----------------------------------------------------------

        Task<List<MealStepResponse>> GetByMealAsync(Guid mealId);

        //----------------------------------------------------------
        // GET STEP BY ID
        //----------------------------------------------------------

        Task<MealStepResponse?> GetByIdAsync(Guid id);

        //----------------------------------------------------------
        // CREATE STEP
        //----------------------------------------------------------

        Task<MealStepResponse> CreateAsync(
            CreateMealStepRequest request);

        //----------------------------------------------------------
        // UPDATE STEP
        //----------------------------------------------------------

        Task<bool> UpdateAsync(
            Guid id,
            UpdateMealStepRequest request);

        //----------------------------------------------------------
        // DELETE STEP
        //----------------------------------------------------------

        Task<bool> DeleteAsync(Guid id);
    }
}