using Fit_App.Data;
using Fit_App.Models.DTO;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using System.Security.Claims;

namespace Fit_App.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    [Authorize]
    public class ProgressController : ControllerBase
    {
        private readonly ApplicationDbContext _context;

        public ProgressController(ApplicationDbContext context)
        {
            _context = context;
        }

        //------------------------------------------------------
        // GET PROGRESS
        //------------------------------------------------------

        [HttpGet]
        public async Task<IActionResult> GetProgress()
        {
            try
            {
                //------------------------------------------------------
                // Logged In User
                //------------------------------------------------------

                var userIdString = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;

                if (string.IsNullOrEmpty(userIdString))
                {
                    return Unauthorized(new
                    {
                        success = false,
                        message = "Unauthorized user."
                    });
                }

                var userId = Guid.Parse(userIdString);

                //------------------------------------------------------
                // User Details
                //------------------------------------------------------

                var user = await _context.Users
                    .FirstOrDefaultAsync(x => x.Id == userId);

                if (user == null)
                {
                    return NotFound(new
                    {
                        success = false,
                        message = "User not found."
                    });
                }

                //------------------------------------------------------
                // BMI
                //------------------------------------------------------

                double bmi = 0;

                if (user.Height > 0)
                {
                    bmi = Convert.ToDouble(user.Weight) /
                          Math.Pow(Convert.ToDouble(user.Height) / 100.0, 2);
                }

                //------------------------------------------------------
                // Today's Date
                //------------------------------------------------------

                var today = DateTime.UtcNow.Date;

                //------------------------------------------------------
                // Workout Statistics
                //------------------------------------------------------

                var completedWorkouts = await _context.UserWorkouts
                    .Where(x =>
                        x.UserId == userId &&
                        x.Status == "Completed")
                    .ToListAsync();

                var totalWorkouts = completedWorkouts.Count;

                var totalWorkoutDays = completedWorkouts
                    .Select(x => x.StartTime.Date)
                    .Distinct()
                    .Count();

                var totalCaloriesBurned = completedWorkouts
                    .Sum(x => x.TotalCaloriesBurned);

                var averageWorkoutDuration = completedWorkouts.Any()
                    ? (int)completedWorkouts.Average(x => x.DurationMinutes)
                    : 0;

                //------------------------------------------------------
                // Water Statistics
                //------------------------------------------------------

                var totalWaterIntake = await _context.WaterIntakes
                    .Where(x => x.UserId == userId)
                    .SumAsync(x => (int?)x.IntakeML) ?? 0;

                var todayWaterIntake = await _context.WaterIntakes
                    .Where(x =>
                        x.UserId == userId &&
                        x.IntakeTime.Date == today)
                    .SumAsync(x => (int?)x.IntakeML) ?? 0;

                //------------------------------------------------------
                // Part 2 starts here...
                //------------------------------------------------------
                //------------------------------------------------------
                // Weekly Workout Statistics (Last 7 Days)
                //------------------------------------------------------

                var weeklyWorkouts = new List<WeeklyWorkoutResponse>();

                for (int i = 6; i >= 0; i--)
                {
                    var date = today.AddDays(-i);

                    var workouts = completedWorkouts
                        .Where(x => x.StartTime.Date == date)
                        .ToList();

                    weeklyWorkouts.Add(new WeeklyWorkoutResponse
                    {
                        Day = date.ToString("ddd"),
                        Count = workouts.Count,
                        CaloriesBurned = workouts.Sum(x => x.TotalCaloriesBurned),
                        DurationMinutes = workouts.Sum(x => x.DurationMinutes)
                    });
                }

                //------------------------------------------------------
                // Recent Workouts
                //------------------------------------------------------

                var recentWorkouts = await _context.UserWorkouts
                    .Include(x => x.WorkoutCategory)
                    .Where(x =>
                        x.UserId == userId &&
                        x.Status == "Completed")
                    .OrderByDescending(x => x.StartTime)
                    .Take(5)
                    .Select(x => new RecentWorkoutResponse
                    {
                        WorkoutId = x.Id,
                        WorkoutName = x.WorkoutName,
                        CategoryName = x.WorkoutCategory.Name,

                        DurationMinutes = x.DurationMinutes,
                        CaloriesBurned = x.TotalCaloriesBurned,
                        TotalExercises = x.TotalExercises,

                        Status = x.Status,

                        WorkoutDate = x.WorkoutDate,
                        StartTime = x.StartTime,
                        EndTime = x.EndTime
                    })
                    .ToListAsync();

                //------------------------------------------------------
                // Build Response
                //------------------------------------------------------

                var response = new ProgressResponse
                {
                    CurrentWeight = Convert.ToDouble(user.Weight),
                    Height = Convert.ToDouble(user.Height),
                    BMI = Math.Round(bmi, 2),

                    TotalWorkoutDays = totalWorkoutDays,
                    TotalWorkouts = totalWorkouts,
                    TotalCaloriesBurned = totalCaloriesBurned,
                    AverageWorkoutDuration = averageWorkoutDuration,

                    TotalWaterIntake = totalWaterIntake,
                    TodayWaterIntake = todayWaterIntake,

                    WeeklyWorkouts = weeklyWorkouts,
                    RecentWorkouts = recentWorkouts
                };

                //------------------------------------------------------
                // Part 3 starts here...
                //------------------------------------------------------
                //------------------------------------------------------
                // Success Response
                //------------------------------------------------------

                return Ok(new
                {
                    success = true,
                    message = "Progress loaded successfully.",
                    data = response
                });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new
                {
                    success = false,
                    message = ex.Message
                });
            }
        }
    }
}