using Fit_App.Data;
using Fit_App.Models.DTO;
using Fit_App.Models.Entity;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace Fit_App.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    [Authorize]
    public class WorkoutCategoryController : ControllerBase
    {
        private readonly ApplicationDbContext _context;

        public WorkoutCategoryController(ApplicationDbContext context)
        {
            _context = context;
        }

        //==========================================================
        // GET ALL WORKOUT CATEGORIES
        //==========================================================

        [HttpGet]
        public async Task<IActionResult> GetAll()
        {
            try
            {
                var categories = await _context.WorkoutCategories
                    .OrderBy(x => x.DisplayOrder)
                    .Select(x => new WorkoutCategoryResponse
                    {
                        Id = x.Id,
                        Name = x.Name,
                        Description = x.Description,
                        ImageUrl = x.ImageUrl,
                        Color = x.Color,
                        IsActive = x.IsActive,
                        DisplayOrder = x.DisplayOrder
                    })
                    .ToListAsync();

                return Ok(new ApiResponse
                {
                    Success = true,
                    Message = "Workout Categories fetched successfully.",
                    Data = categories
                });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new ApiResponse
                {
                    Success = false,
                    Message = ex.Message
                });
            }
        }

        //==========================================================
        // GET CATEGORY BY ID
        //==========================================================

        [HttpGet("{id}")]
        public async Task<IActionResult> GetById(int id)
        {
            try
            {
                var category = await _context.WorkoutCategories
                    .FirstOrDefaultAsync(x => x.Id == id);

                if (category == null)
                {
                    return NotFound(new ApiResponse
                    {
                        Success = false,
                        Message = "Workout Category not found."
                    });
                }

                var response = new WorkoutCategoryResponse
                {
                    Id = category.Id,
                    Name = category.Name,
                    Description = category.Description,
                    ImageUrl = category.ImageUrl,
                    Color = category.Color,
                    IsActive = category.IsActive,
                    DisplayOrder = category.DisplayOrder
                };

                return Ok(new ApiResponse
                {
                    Success = true,
                    Message = "Workout Category fetched successfully.",
                    Data = response
                });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new ApiResponse
                {
                    Success = false,
                    Message = ex.Message
                });
            }
        }

        //==========================================================
        // CREATE CATEGORY
        //==========================================================

        [HttpPost]
        public async Task<IActionResult> Create(CreateWorkoutCategoryRequest request)
        {
            try
            {
                if (!ModelState.IsValid)
                {
                    return BadRequest(new ApiResponse
                    {
                        Success = false,
                        Message = "Invalid request."
                    });
                }

                bool exists = await _context.WorkoutCategories
                    .AnyAsync(x => x.Name == request.Name);

                if (exists)
                {
                    return BadRequest(new ApiResponse
                    {
                        Success = false,
                        Message = "Workout Category already exists."
                    });
                }

                var category = new WorkoutCategory
                {
                    Name = request.Name,
                    Description = request.Description,
                    ImageUrl = request.ImageUrl,
                    Color = request.Color,
                    DisplayOrder = request.DisplayOrder,
                    IsActive = true,
                    CreatedAt = DateTime.UtcNow
                };

                _context.WorkoutCategories.Add(category);

                await _context.SaveChangesAsync();

                return Ok(new ApiResponse
                {
                    Success = true,
                    Message = "Workout Category created successfully."
                });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new ApiResponse
                {
                    Success = false,
                    Message = ex.Message
                });
            }
        }

        //==========================================================
        // UPDATE CATEGORY
        //==========================================================

        [HttpPut("{id}")]
        public async Task<IActionResult> Update(int id, UpdateWorkoutCategoryRequest request)
        {
            try
            {
                if (!ModelState.IsValid)
                {
                    return BadRequest(new ApiResponse
                    {
                        Success = false,
                        Message = "Invalid request."
                    });
                }

                var category = await _context.WorkoutCategories
                    .FirstOrDefaultAsync(x => x.Id == id);

                if (category == null)
                {
                    return NotFound(new ApiResponse
                    {
                        Success = false,
                        Message = "Workout Category not found."
                    });
                }

                bool duplicate = await _context.WorkoutCategories
                    .AnyAsync(x => x.Id != id && x.Name == request.Name);

                if (duplicate)
                {
                    return BadRequest(new ApiResponse
                    {
                        Success = false,
                        Message = "Workout Category already exists."
                    });
                }

                category.Name = request.Name;
                category.Description = request.Description;
                category.ImageUrl = request.ImageUrl;
                category.Color = request.Color;
                category.DisplayOrder = request.DisplayOrder;
                category.IsActive = request.IsActive;

                _context.WorkoutCategories.Update(category);

                await _context.SaveChangesAsync();

                return Ok(new ApiResponse
                {
                    Success = true,
                    Message = "Workout Category updated successfully."
                });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new ApiResponse
                {
                    Success = false,
                    Message = ex.Message
                });
            }
        }

        //==========================================================
        // DELETE CATEGORY
        //==========================================================

        [HttpDelete("{id}")]
        public async Task<IActionResult> Delete(int id)
        {
            try
            {
                var category = await _context.WorkoutCategories
                    .FirstOrDefaultAsync(x => x.Id == id);

                if (category == null)
                {
                    return NotFound(new ApiResponse
                    {
                        Success = false,
                        Message = "Workout Category not found."
                    });
                }

                _context.WorkoutCategories.Remove(category);

                await _context.SaveChangesAsync();

                return Ok(new ApiResponse
                {
                    Success = true,
                    Message = "Workout Category deleted successfully."
                });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new ApiResponse
                {
                    Success = false,
                    Message = ex.Message
                });
            }
        }
    }
}