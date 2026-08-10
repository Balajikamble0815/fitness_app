using Fit_App.Data;
using Fit_App.Models.Entity;
using Fit_App.Models.Request.GoalCategory;
using Fit_App.Models.Response.GoalCategory;
using Microsoft.EntityFrameworkCore;

namespace Fit_App.Services
{
    public class GoalCategoryService : IGoalCategoryService
    {
        private readonly ApplicationDbContext _context;

        public GoalCategoryService(ApplicationDbContext context)
        {
            _context = context;
        }

        //----------------------------------------------------------
        // GET ALL
        //----------------------------------------------------------

        public async Task<List<GoalCategoryResponse>> GetAllAsync()
        {
            return await _context.GoalCategories
                .OrderBy(x => x.Id)
                .Select(x => new GoalCategoryResponse
                {
                    Id = x.Id,
                    Name = x.Name,
                    Description = x.Description,
                    IsActive = x.IsActive
                })
                .ToListAsync();
        }

        //----------------------------------------------------------
        // GET BY ID
        //----------------------------------------------------------

        public async Task<GoalCategoryResponse?> GetByIdAsync(int id)
        {
            return await _context.GoalCategories
                .Where(x => x.Id == id)
                .Select(x => new GoalCategoryResponse
                {
                    Id = x.Id,
                    Name = x.Name,
                    Description = x.Description,
                    IsActive = x.IsActive
                })
                .FirstOrDefaultAsync();
        }

        //----------------------------------------------------------
        // CREATE
        //----------------------------------------------------------

        public async Task<GoalCategoryResponse> CreateAsync(
            CreateGoalCategoryRequest request)
        {
            bool exists = await _context.GoalCategories
                .AnyAsync(x => x.Name.ToLower() == request.Name.ToLower());

            if (exists)
                throw new Exception("Goal category already exists.");

            var category = new GoalCategory
            {
                Name = request.Name,
                Description = request.Description,
                IsActive = true,
                CreatedAt = DateTime.UtcNow
            };

            _context.GoalCategories.Add(category);

            await _context.SaveChangesAsync();

            return new GoalCategoryResponse
            {
                Id = category.Id,
                Name = category.Name,
                Description = category.Description,
                IsActive = category.IsActive
            };
        }

        //----------------------------------------------------------
        // UPDATE
        //----------------------------------------------------------

        public async Task<bool> UpdateAsync(
            int id,
            UpdateGoalCategoryRequest request)
        {
            var category = await _context.GoalCategories
                .FirstOrDefaultAsync(x => x.Id == id);

            if (category == null)
                return false;

            bool duplicate = await _context.GoalCategories
                .AnyAsync(x =>
                    x.Id != id &&
                    x.Name.ToLower() == request.Name.ToLower());

            if (duplicate)
                throw new Exception("Goal category already exists.");

            category.Name = request.Name;
            category.Description = request.Description;
            category.IsActive = request.IsActive;
            category.UpdatedAt = DateTime.UtcNow;

            await _context.SaveChangesAsync();

            return true;
        }

        //----------------------------------------------------------
        // DELETE
        //----------------------------------------------------------

        public async Task<bool> DeleteAsync(int id)
        {
            var category = await _context.GoalCategories
                .Include(x => x.Meals)
                .FirstOrDefaultAsync(x => x.Id == id);

            if (category == null)
                return false;

            if (category.Meals.Any())
                throw new Exception(
                    "Cannot delete. Goal category is assigned to meals.");

            _context.GoalCategories.Remove(category);

            await _context.SaveChangesAsync();

            return true;
        }
    }
}