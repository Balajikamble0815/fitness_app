using Fit_App.Data;
using Fit_App.Models.Entity;
using Fit_App.Models.Request.MealIngredient;
using Fit_App.Models.Response.MealIngredient;
using Microsoft.EntityFrameworkCore;

namespace Fit_App.Services
{
    public class MealIngredientService : IMealIngredientService
    {
        private readonly ApplicationDbContext _context;

        public MealIngredientService(ApplicationDbContext context)
        {
            _context = context;
        }

        //----------------------------------------------------------
        // GET INGREDIENTS BY MEAL
        //----------------------------------------------------------

        public async Task<List<MealIngredientResponse>> GetByMealAsync(Guid mealId)
        {
            return await _context.MealIngredients
                .AsNoTracking()
                .Where(x => x.MealId == mealId)
                .OrderBy(x => x.DisplayOrder)
                .Select(x => new MealIngredientResponse
                {
                    Id = x.Id,
                    IngredientName = x.IngredientName,
                    Quantity = x.Quantity,
                    Unit = x.Unit,
                    DisplayOrder = x.DisplayOrder
                })
                .ToListAsync();
        }

        //----------------------------------------------------------
        // GET INGREDIENT BY ID
        //----------------------------------------------------------

        public async Task<MealIngredientResponse?> GetByIdAsync(Guid id)
        {
            return await _context.MealIngredients
                .AsNoTracking()
                .Where(x => x.Id == id)
                .Select(x => new MealIngredientResponse
                {
                    Id = x.Id,
                    IngredientName = x.IngredientName,
                    Quantity = x.Quantity,
                    Unit = x.Unit,
                    DisplayOrder = x.DisplayOrder
                })
                .FirstOrDefaultAsync();
        }

        //----------------------------------------------------------
        // CREATE INGREDIENT
        //----------------------------------------------------------

        public async Task<MealIngredientResponse> CreateAsync(
            CreateMealIngredientRequest request)
        {
            //------------------------------------------------------
            // Validate Meal
            //------------------------------------------------------

            bool mealExists = await _context.Meals
                .AnyAsync(x => x.Id == request.MealId);

            if (!mealExists)
                throw new Exception("Meal not found.");

            //------------------------------------------------------
            // Duplicate Validation
            //------------------------------------------------------

            bool duplicate = await _context.MealIngredients
                .AnyAsync(x =>
                    x.MealId == request.MealId &&
                    x.IngredientName.ToLower() ==
                    request.IngredientName.ToLower());

            if (duplicate)
                throw new Exception("Ingredient already exists.");

            //------------------------------------------------------
            // Create Ingredient
            //------------------------------------------------------

            var ingredient = new MealIngredient
            {
                Id = Guid.NewGuid(),

                MealId = request.MealId,

                IngredientName = request.IngredientName,

                Quantity = request.Quantity,

                Unit = request.Unit,

                DisplayOrder = request.DisplayOrder,

                CreatedAt = DateTime.UtcNow
            };

            _context.MealIngredients.Add(ingredient);

            await _context.SaveChangesAsync();

            //------------------------------------------------------
            // Return Response
            //------------------------------------------------------

            return new MealIngredientResponse
            {
                Id = ingredient.Id,

                IngredientName = ingredient.IngredientName,

                Quantity = ingredient.Quantity,

                Unit = ingredient.Unit,

                DisplayOrder = ingredient.DisplayOrder
            };
        }

        //----------------------------------------------------------
        // UPDATE INGREDIENT
        //----------------------------------------------------------

        public async Task<bool> UpdateAsync(
            Guid id,
            UpdateMealIngredientRequest request)
        {
            var ingredient = await _context.MealIngredients
                .FirstOrDefaultAsync(x => x.Id == id);

            if (ingredient == null)
                return false;

            //------------------------------------------------------
            // Duplicate Validation
            //------------------------------------------------------

            bool duplicate = await _context.MealIngredients
                .AnyAsync(x =>
                    x.Id != id &&
                    x.MealId == ingredient.MealId &&
                    x.IngredientName.ToLower() ==
                    request.IngredientName.ToLower());

            if (duplicate)
                throw new Exception("Ingredient already exists.");

            //------------------------------------------------------
            // Update
            //------------------------------------------------------

            ingredient.IngredientName = request.IngredientName;
            ingredient.Quantity = request.Quantity;
            ingredient.Unit = request.Unit;
            ingredient.DisplayOrder = request.DisplayOrder;
            ingredient.UpdatedAt = DateTime.UtcNow;

            await _context.SaveChangesAsync();

            return true;
        }

        //----------------------------------------------------------
        // DELETE INGREDIENT
        //----------------------------------------------------------

        public async Task<bool> DeleteAsync(Guid id)
        {
            var ingredient = await _context.MealIngredients
                .FirstOrDefaultAsync(x => x.Id == id);

            if (ingredient == null)
                return false;

            _context.MealIngredients.Remove(ingredient);

            await _context.SaveChangesAsync();

            return true;
        }
    }
}