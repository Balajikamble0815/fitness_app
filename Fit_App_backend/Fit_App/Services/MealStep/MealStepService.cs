using Fit_App.Data;
using Fit_App.Models.Entity;
using Fit_App.Models.Request.MealStep;
using Fit_App.Models.Response.MealStep;
using Microsoft.EntityFrameworkCore;

namespace Fit_App.Services
{
    public class MealStepService : IMealStepService
    {
        private readonly ApplicationDbContext _context;

        public MealStepService(ApplicationDbContext context)
        {
            _context = context;
        }

        //----------------------------------------------------------
        // GET STEPS BY MEAL
        //----------------------------------------------------------

        public async Task<List<MealStepResponse>> GetByMealAsync(Guid mealId)
        {
            return await _context.MealSteps
                .AsNoTracking()
                .Where(x => x.MealId == mealId)
                .OrderBy(x => x.StepNumber)
                .Select(x => new MealStepResponse
                {
                    Id = x.Id,
                    MealId = x.MealId,
                    StepNumber = x.StepNumber,
                    Instruction = x.Instruction,
                    ImageUrl = x.ImageUrl
                })
                .ToListAsync();
        }

        //----------------------------------------------------------
        // GET STEP BY ID
        //----------------------------------------------------------

        public async Task<MealStepResponse?> GetByIdAsync(Guid id)
        {
            return await _context.MealSteps
                .AsNoTracking()
                .Where(x => x.Id == id)
                .Select(x => new MealStepResponse
                {
                    Id = x.Id,
                    MealId = x.MealId,
                    StepNumber = x.StepNumber,
                    Instruction = x.Instruction,
                    ImageUrl = x.ImageUrl
                })
                .FirstOrDefaultAsync();
        }

        //----------------------------------------------------------
        // CREATE STEP
        //----------------------------------------------------------

        public async Task<MealStepResponse> CreateAsync(
            CreateMealStepRequest request)
        {
            //------------------------------------------------------
            // Validate Meal
            //------------------------------------------------------

            bool mealExists = await _context.Meals
                .AnyAsync(x => x.Id == request.MealId);

            if (!mealExists)
                throw new Exception("Meal not found.");

            //------------------------------------------------------
            // Duplicate Step Number
            //------------------------------------------------------

            bool stepExists = await _context.MealSteps
                .AnyAsync(x =>
                    x.MealId == request.MealId &&
                    x.StepNumber == request.StepNumber);

            if (stepExists)
                throw new Exception(
                    $"Step {request.StepNumber} already exists.");

            //------------------------------------------------------
            // Create Step
            //------------------------------------------------------

            var step = new MealStep
            {
                Id = Guid.NewGuid(),

                MealId = request.MealId,

                StepNumber = request.StepNumber,

                Instruction = request.Instruction,

                ImageUrl = request.ImageUrl,

                CreatedAt = DateTime.UtcNow
            };

            _context.MealSteps.Add(step);

            await _context.SaveChangesAsync();

            //------------------------------------------------------
            // Return Response
            //------------------------------------------------------

            return new MealStepResponse
            {
                Id = step.Id,

                MealId = step.MealId,

                StepNumber = step.StepNumber,

                Instruction = step.Instruction,

                ImageUrl = step.ImageUrl
            };
        }

        //----------------------------------------------------------
        // UPDATE STEP
        //----------------------------------------------------------

        public async Task<bool> UpdateAsync(
            Guid id,
            UpdateMealStepRequest request)
        {
            var step = await _context.MealSteps
                .FirstOrDefaultAsync(x => x.Id == id);

            if (step == null)
                return false;

            //------------------------------------------------------
            // Duplicate Step Number Validation
            //------------------------------------------------------

            bool duplicate = await _context.MealSteps
                .AnyAsync(x =>
                    x.Id != id &&
                    x.MealId == step.MealId &&
                    x.StepNumber == request.StepNumber);

            if (duplicate)
                throw new Exception(
                    $"Step {request.StepNumber} already exists.");

            //------------------------------------------------------
            // Update Step
            //------------------------------------------------------

            step.StepNumber = request.StepNumber;
            step.Instruction = request.Instruction;
            step.ImageUrl = request.ImageUrl;

            await _context.SaveChangesAsync();

            return true;
        }

        //----------------------------------------------------------
        // DELETE STEP
        //----------------------------------------------------------

        public async Task<bool> DeleteAsync(Guid id)
        {
            var step = await _context.MealSteps
                .FirstOrDefaultAsync(x => x.Id == id);

            if (step == null)
                return false;

            _context.MealSteps.Remove(step);

            await _context.SaveChangesAsync();

            return true;
        }
    }
}