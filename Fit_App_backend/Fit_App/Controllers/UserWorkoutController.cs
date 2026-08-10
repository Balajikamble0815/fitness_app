using Fit_App.Data;
using Fit_App.Services;
using Fit_App.Models.DTO;
using Fit_App.Models.Entity;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using System.Security.Claims;
namespace Fit_App.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    [Authorize]
    public class UserWorkoutController : ControllerBase
    {
        private readonly ApplicationDbContext _context;
        private readonly INotificationService _notificationService;


        public UserWorkoutController(
     ApplicationDbContext context,
     INotificationService notificationService)
        {
            _context = context;
            _notificationService = notificationService;
        }

        //========================================================
        // START WORKOUT
        // POST : api/UserWorkout/start
        //========================================================

        [HttpPost("start")]
        public async Task<IActionResult> StartWorkout(StartWorkoutRequest request)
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

                //--------------------------------------------------
                // Logged-in User
                //--------------------------------------------------

                var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);

                if (string.IsNullOrEmpty(userId))
                {
                    return Unauthorized(new ApiResponse
                    {
                        Success = false,
                        Message = "User not found."
                    });
                }

                //--------------------------------------------------
                // Validate Workout Category
                //--------------------------------------------------

                var category = await _context.WorkoutCategories
                    .FirstOrDefaultAsync(x => x.Id == request.WorkoutCategoryId);

                if (category == null)
                {
                    return NotFound(new ApiResponse
                    {
                        Success = false,
                        Message = "Workout category not found."
                    });
                }

                //--------------------------------------------------
                // Create Workout Session
                //--------------------------------------------------

                var workout = new UserWorkout
                {
                    UserId = Guid.Parse(userId),

                    WorkoutCategoryId = request.WorkoutCategoryId,

                    WorkoutName = request.WorkoutName,

                    StartTime = DateTime.UtcNow,

                    WorkoutDate = DateTime.UtcNow,

                    Status = "Started",

                    DurationMinutes = 0,

                    TotalCaloriesBurned = 0,

                    TotalExercises = 0,

                    Notes = request.Notes,

                    CreatedAt = DateTime.UtcNow
                };

                _context.UserWorkouts.Add(workout);

                await _context.SaveChangesAsync();
               

                //--------------------------------------------------
                // Response
                //--------------------------------------------------

                return Ok(new ApiResponse
                {
                    Success = true,
                    Message = "Workout started successfully.",
                    Data = new
                    {
                        workout.Id,
                        workout.StartTime,
                        workout.Status
                    }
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

        //========================================================
        // PART 2 STARTS HERE...
        //========================================================
        //========================================================
        // ADD EXERCISE TO WORKOUT
        // POST : api/UserWorkout/add-exercise
        //========================================================

        [HttpPost("add-exercise")]
        public async Task<IActionResult> AddExercise(AddWorkoutExerciseRequest request)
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

                var workout = await _context.UserWorkouts
                    .FirstOrDefaultAsync(x => x.Id == request.UserWorkoutId);

                if (workout == null)
                {
                    return NotFound(new ApiResponse
                    {
                        Success = false,
                        Message = "Workout not found."
                    });
                }

                var exercise = await _context.Exercises
                    .FirstOrDefaultAsync(x => x.Id == request.ExerciseId);

                if (exercise == null)
                {
                    return NotFound(new ApiResponse
                    {
                        Success = false,
                        Message = "Exercise not found."
                    });
                }

                var workoutExercise = new UserWorkoutExercise
                {
                    UserWorkoutId = workout.Id,
                    ExerciseId = exercise.Id,
                    SetsCompleted = request.SetsCompleted,
                    RepsCompleted = request.RepsCompleted,
                    WeightUsed = request.WeightUsed,
                    DurationMinutes = request.DurationMinutes,
                    CaloriesBurned = request.CaloriesBurned,
                    IsCompleted = true
                };

                _context.UserWorkoutExercises.Add(workoutExercise);

                await _context.SaveChangesAsync();

                return Ok(new ApiResponse
                {
                    Success = true,
                    Message = "Exercise added successfully."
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

        //========================================================
        // FINISH WORKOUT
        // PUT : api/UserWorkout/finish/{id}
        //========================================================

        [HttpPut("finish/{id}")]
        public async Task<IActionResult> FinishWorkout(
            Guid id,
            FinishWorkoutRequest request)
        {
            try
            {
                var workout = await _context.UserWorkouts
                    .Include(x => x.Exercises)
                    .FirstOrDefaultAsync(x => x.Id == id);

                if (workout == null)
                {
                    return NotFound(new ApiResponse
                    {
                        Success = false,
                        Message = "Workout not found."
                    });
                }

                workout.EndTime = DateTime.UtcNow;

                workout.DurationMinutes =
                    (int)(workout.EndTime.Value - workout.StartTime).TotalMinutes;

                workout.TotalCaloriesBurned =
                    workout.Exercises.Sum(x => x.CaloriesBurned);

                workout.TotalExercises =
                    workout.Exercises.Count;

                workout.Status = "Completed";

                workout.Notes = request.Notes;

                await _context.SaveChangesAsync();
                await _notificationService.CreateAsync(
    workout.UserId,
    "Workout Completed",
    $"Great job! You completed '{workout.WorkoutName}'.",
    "Workout",
    "fitness_center");
                return Ok(new ApiResponse
                {
                    Success = true,
                    Message = "Workout completed successfully.",
                    Data = new
                    {
                        workout.Id,
                        workout.DurationMinutes,
                        workout.TotalCaloriesBurned,
                        workout.TotalExercises
                    }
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

        //========================================================
        // PART 3 STARTS HERE...
        //========================================================
        //========================================================
        // WORKOUT HISTORY
        // GET : api/UserWorkout/history
        //========================================================

        [HttpGet("history")]
        public async Task<IActionResult> GetHistory()
        {
            try
            {
                var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);

                if (string.IsNullOrEmpty(userId))
                {
                    return Unauthorized();
                }

                var history = await _context.UserWorkouts
                    .Include(x => x.WorkoutCategory)
                    .Where(x => x.UserId == Guid.Parse(userId))
                    .OrderByDescending(x => x.WorkoutDate)
                    .Select(x => new WorkoutHistoryResponse
                    {
                        Id = x.Id,
                        WorkoutName = x.WorkoutName,
                        WorkoutCategory = x.WorkoutCategory.Name,
                        WorkoutDate = x.WorkoutDate,
                        DurationMinutes = x.DurationMinutes,
                        TotalCaloriesBurned = x.TotalCaloriesBurned,
                        TotalExercises = x.TotalExercises,
                        Status = x.Status
                    })
                    .ToListAsync();

                return Ok(new ApiResponse
                {
                    Success = true,
                    Message = "Workout history fetched successfully.",
                    Data = history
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

        //========================================================
        // WORKOUT DETAILS
        // GET : api/UserWorkout/{id}
        //========================================================

        [HttpGet("{id}")]
        public async Task<IActionResult> GetWorkout(Guid id)
        {
            try
            {
                var workout = await _context.UserWorkouts
                    .Include(x => x.WorkoutCategory)
                    .Include(x => x.Exercises)
                        .ThenInclude(x => x.Exercise)
                    .FirstOrDefaultAsync(x => x.Id == id);

                if (workout == null)
                {
                    return NotFound(new ApiResponse
                    {
                        Success = false,
                        Message = "Workout not found."
                    });
                }

                var response = new WorkoutDetailsResponse
                {
                    Id = workout.Id,
                    WorkoutName = workout.WorkoutName,
                    WorkoutCategory = workout.WorkoutCategory.Name,
                    WorkoutDate = workout.WorkoutDate,
                    StartTime = workout.StartTime,
                    EndTime = workout.EndTime,
                    DurationMinutes = workout.DurationMinutes,
                    TotalCaloriesBurned = workout.TotalCaloriesBurned,
                    TotalExercises = workout.TotalExercises,
                    Status = workout.Status,
                    Notes = workout.Notes,

                    Exercises = workout.Exercises
                        .Select(e => new WorkoutExerciseResponse
                        {
                            Id = e.Id,
                            ExerciseId = e.ExerciseId,
                            ExerciseName = e.Exercise.Name,
                            SetsCompleted = e.SetsCompleted,
                            RepsCompleted = e.RepsCompleted,
                            WeightUsed = e.WeightUsed,
                            DurationMinutes = e.DurationMinutes,
                            CaloriesBurned = e.CaloriesBurned
                        })
                        .ToList()
                };

                return Ok(new ApiResponse
                {
                    Success = true,
                    Message = "Workout details fetched successfully.",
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

        //========================================================
        // DELETE WORKOUT
        // DELETE : api/UserWorkout/{id}
        //========================================================

        [HttpDelete("{id}")]
        public async Task<IActionResult> DeleteWorkout(Guid id)
        {
            try
            {
                var workout = await _context.UserWorkouts
                    .Include(x => x.Exercises)
                    .FirstOrDefaultAsync(x => x.Id == id);

                if (workout == null)
                {
                    return NotFound(new ApiResponse
                    {
                        Success = false,
                        Message = "Workout not found."
                    });
                }

                _context.UserWorkoutExercises.RemoveRange(workout.Exercises);

                _context.UserWorkouts.Remove(workout);

                await _context.SaveChangesAsync();

                return Ok(new ApiResponse
                {
                    Success = true,
                    Message = "Workout deleted successfully."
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