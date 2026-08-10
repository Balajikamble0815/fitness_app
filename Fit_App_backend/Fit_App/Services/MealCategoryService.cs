using Fit_App.Data;
using Fit_App.Models.Entity;
using Fit_App.Models.Request.MealCategory;
using Fit_App.Models.Response.MealCategory;
using Microsoft.EntityFrameworkCore;

namespace Fit_App.Services
{
    public class MealCategoryService : IMealCategoryService
    {
        private readonly ApplicationDbContext _context;

        public MealCategoryService(ApplicationDbContext context)
        {
            _context = context;
        }

        //----------------------------------------------------------
        // GET ALL
        //----------------------------------------------------------

        public async Task<List<MealCategoryResponse>> GetAllAsync()
        {
            return await _context.MealCategories
                .AsNoTracking()
                .OrderBy(x => x.DisplayOrder)
                .Select(x => new MealCategoryResponse
                {
                    Id = x.Id,
                    Name = x.Name,
                    Icon = x.Icon,
                    DisplayOrder = x.DisplayOrder,
                    IsActive = x.IsActive
                })
                .ToListAsync();
        }

        //----------------------------------------------------------
        // GET BY ID
        //----------------------------------------------------------

        public async Task<MealCategoryResponse?> GetByIdAsync(int id)
        {
            return await _context.MealCategories
                .AsNoTracking()
                .Where(x => x.Id == id)
                .Select(x => new MealCategoryResponse
                {
                    Id = x.Id,
                    Name = x.Name,
                    Icon = x.Icon,
                    DisplayOrder = x.DisplayOrder,
                    IsActive = x.IsActive
                })
                .FirstOrDefaultAsync();
        }

        //----------------------------------------------------------
        // CREATE
        //----------------------------------------------------------

        public async Task<MealCategoryResponse> CreateAsync(
            CreateMealCategoryRequest request)
        {
            bool exists = await _context.MealCategories
                .AnyAsync(x => x.Name.ToLower() == request.Name.ToLower());

            if (exists)
                throw new Exception("Meal category already exists.");

            var category = new MealCategory
            {
                Name = request.Name,
                Icon = request.Icon,
                DisplayOrder = request.DisplayOrder,
                IsActive = true,
                CreatedAt = DateTime.UtcNow
            };

            _context.MealCategories.Add(category);

            await _context.SaveChangesAsync();

            return new MealCategoryResponse
            {
                Id = category.Id,
                Name = category.Name,
                Icon = category.Icon,
                DisplayOrder = category.DisplayOrder,
                IsActive = category.IsActive
            };
        }

        //----------------------------------------------------------
        // UPDATE
        //----------------------------------------------------------

        public async Task<bool> UpdateAsync(
            int id,
            UpdateMealCategoryRequest request)
        {
            var category = await _context.MealCategories
                .FirstOrDefaultAsync(x => x.Id == id);

            if (category == null)
                return false;

            bool duplicate = await _context.MealCategories
                .AnyAsync(x =>
                    x.Id != id &&
                    x.Name.ToLower() == request.Name.ToLower());

            if (duplicate)
                throw new Exception("Meal category already exists.");

            category.Name = request.Name;
            category.Icon = request.Icon;
            category.DisplayOrder = request.DisplayOrder;
            category.IsActive = request.IsActive;

            await _context.SaveChangesAsync();

            return true;
        }

        //----------------------------------------------------------
        // DELETE
        //----------------------------------------------------------

        public async Task<bool> DeleteAsync(int id)
        {
            var category = await _context.MealCategories
                .FirstOrDefaultAsync(x => x.Id == id);

            if (category == null)
                return false;

            bool used = await _context.Meals
                .AnyAsync(x => x.MealCategoryId == id);

            if (used)
                throw new Exception(
                    "Cannot delete category because meals exist under it.");

            _context.MealCategories.Remove(category);

            await _context.SaveChangesAsync();

            return true;
        }
    }
}