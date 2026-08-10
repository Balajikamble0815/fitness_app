using Fit_App.Data;
using Fit_App.Models.DTO;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace Fit_App.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    [Authorize]
    public class ExerciseController : ControllerBase
    {
        private readonly ApplicationDbContext _context;

        public ExerciseController(ApplicationDbContext context)
        {
            _context = context;
        }

        //==========================================================
        // GET ALL EXERCISES
        //==========================================================

        [HttpGet]
        public async Task<IActionResult> GetAll()
        {
            try
            {
                var exercises = await _context.Exercises
                    .Include(x => x.WorkoutCategory)
                    .OrderBy(x => x.Name)
                    .Select(x => new ExerciseResponse
                    {
                        Id = x.Id,
                        WorkoutCategoryId = x.WorkoutCategoryId,
                        WorkoutCategory = x.WorkoutCategory.Name,
                        Name = x.Name,
                        Description = x.Description,
                        Sets = x.Sets,
                        Reps = x.Reps,
                        DurationMinutes = x.DurationMinutes,
                        CaloriesBurned = x.CaloriesBurned,
                        Difficulty = x.Difficulty,
                        ImageUrl = x.ImageUrl,
                        VideoUrl = x.VideoUrl,
                        IsActive = x.IsActive
                    })
                    .ToListAsync();

                return Ok(new ApiResponse
                {
                    Success = true,
                    Message = "Exercises fetched successfully.",
                    Data = exercises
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
        // GET EXERCISE BY ID
        //==========================================================

        [HttpGet("{id}")]
        public async Task<IActionResult> GetById(int id)
        {
            try
            {
                var exercise = await _context.Exercises
                    .Include(x => x.WorkoutCategory)
                    .FirstOrDefaultAsync(x => x.Id == id);

                if (exercise == null)
                {
                    return NotFound(new ApiResponse
                    {
                        Success = false,
                        Message = "Exercise not found."
                    });
                }

                var response = new ExerciseResponse
                {
                    Id = exercise.Id,
                    WorkoutCategoryId = exercise.WorkoutCategoryId,
                    WorkoutCategory = exercise.WorkoutCategory.Name,
                    Name = exercise.Name,
                    Description = exercise.Description,
                    Sets = exercise.Sets,
                    Reps = exercise.Reps,
                    DurationMinutes = exercise.DurationMinutes,
                    CaloriesBurned = exercise.CaloriesBurned,
                    Difficulty = exercise.Difficulty,
                    ImageUrl = exercise.ImageUrl,
                    VideoUrl = exercise.VideoUrl,
                    IsActive = exercise.IsActive
                };

                return Ok(new ApiResponse
                {
                    Success = true,
                    Message = "Exercise fetched successfully.",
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
        // PART 2 STARTS HERE...
        //==========================================================
        //==========================================================
        // GET EXERCISES BY CATEGORY
        //==========================================================

        [HttpGet("category/{categoryId}")]
        public async Task<IActionResult> GetByCategory(int categoryId)
        {
            try
            {
                bool categoryExists = await _context.WorkoutCategories
                    .AnyAsync(x => x.Id == categoryId);

                if (!categoryExists)
                {
                    return NotFound(new ApiResponse
                    {
                        Success = false,
                        Message = "Workout Category not found."
                    });
                }

                var exercises = await _context.Exercises
                    .Include(x => x.WorkoutCategory)
                    .Where(x => x.WorkoutCategoryId == categoryId)
                    .OrderBy(x => x.Name)
                    .Select(x => new ExerciseResponse
                    {
                        Id = x.Id,
                        WorkoutCategoryId = x.WorkoutCategoryId,
                        WorkoutCategory = x.WorkoutCategory.Name,
                        Name = x.Name,
                        Description = x.Description,
                        Sets = x.Sets,
                        Reps = x.Reps,
                        DurationMinutes = x.DurationMinutes,
                        CaloriesBurned = x.CaloriesBurned,
                        Difficulty = x.Difficulty,
                        ImageUrl = x.ImageUrl,
                        VideoUrl = x.VideoUrl,
                        IsActive = x.IsActive
                    })
                    .ToListAsync();

                return Ok(new ApiResponse
                {
                    Success = true,
                    Message = "Exercises fetched successfully.",
                    Data = exercises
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
        // CREATE EXERCISE
        //==========================================================

        [HttpPost]
        public async Task<IActionResult> Create(CreateExerciseRequest request)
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

                bool categoryExists = await _context.WorkoutCategories
                    .AnyAsync(x => x.Id == request.WorkoutCategoryId);

                if (!categoryExists)
                {
                    return BadRequest(new ApiResponse
                    {
                        Success = false,
                        Message = "Workout Category not found."
                    });
                }

                bool exerciseExists = await _context.Exercises
                    .AnyAsync(x =>
                        x.WorkoutCategoryId == request.WorkoutCategoryId &&
                        x.Name == request.Name);

                if (exerciseExists)
                {
                    return BadRequest(new ApiResponse
                    {
                        Success = false,
                        Message = "Exercise already exists in this category."
                    });
                }

                var exercise = new Models.Entity.Exercise
                {
                    WorkoutCategoryId = request.WorkoutCategoryId,
                    Name = request.Name,
                    Description = request.Description,
                    Sets = request.Sets,
                    Reps = request.Reps,
                    DurationMinutes = request.DurationMinutes,
                    CaloriesBurned = request.CaloriesBurned,
                    Difficulty = request.Difficulty,
                    ImageUrl = request.ImageUrl,
                    VideoUrl = request.VideoUrl,
                    IsActive = true,
                    CreatedAt = DateTime.UtcNow
                };

                _context.Exercises.Add(exercise);

                await _context.SaveChangesAsync();

                return Ok(new ApiResponse
                {
                    Success = true,
                    Message = "Exercise created successfully."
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
        // PART 3 STARTS HERE...
        //==========================================================
        //==========================================================
        // UPDATE EXERCISE
        //==========================================================

        [HttpPut("{id}")]
        public async Task<IActionResult> Update(int id, UpdateExerciseRequest request)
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

                var exercise = await _context.Exercises
                    .FirstOrDefaultAsync(x => x.Id == id);

                if (exercise == null)
                {
                    return NotFound(new ApiResponse
                    {
                        Success = false,
                        Message = "Exercise not found."
                    });
                }

                bool categoryExists = await _context.WorkoutCategories
                    .AnyAsync(x => x.Id == request.WorkoutCategoryId);

                if (!categoryExists)
                {
                    return BadRequest(new ApiResponse
                    {
                        Success = false,
                        Message = "Workout Category not found."
                    });
                }

                bool duplicate = await _context.Exercises
                    .AnyAsync(x =>
                        x.Id != id &&
                        x.WorkoutCategoryId == request.WorkoutCategoryId &&
                        x.Name == request.Name);

                if (duplicate)
                {
                    return BadRequest(new ApiResponse
                    {
                        Success = false,
                        Message = "Exercise already exists in this category."
                    });
                }

                exercise.WorkoutCategoryId = request.WorkoutCategoryId;
                exercise.Name = request.Name;
                exercise.Description = request.Description;
                exercise.Sets = request.Sets;
                exercise.Reps = request.Reps;
                exercise.DurationMinutes = request.DurationMinutes;
                exercise.CaloriesBurned = request.CaloriesBurned;
                exercise.Difficulty = request.Difficulty;
                exercise.ImageUrl = request.ImageUrl;
                exercise.VideoUrl = request.VideoUrl;
                exercise.IsActive = request.IsActive;

                _context.Exercises.Update(exercise);

                await _context.SaveChangesAsync();

                return Ok(new ApiResponse
                {
                    Success = true,
                    Message = "Exercise updated successfully."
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
        // DELETE EXERCISE
        //==========================================================

        [HttpDelete("{id}")]
        public async Task<IActionResult> Delete(int id)
        {
            try
            {
                var exercise = await _context.Exercises
                    .FirstOrDefaultAsync(x => x.Id == id);

                if (exercise == null)
                {
                    return NotFound(new ApiResponse
                    {
                        Success = false,
                        Message = "Exercise not found."
                    });
                }

                _context.Exercises.Remove(exercise);

                await _context.SaveChangesAsync();

                return Ok(new ApiResponse
                {
                    Success = true,
                    Message = "Exercise deleted successfully."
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