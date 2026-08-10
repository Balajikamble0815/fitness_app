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
    public class DashboardController : ControllerBase
    {
        private readonly ApplicationDbContext _context;

        public DashboardController(ApplicationDbContext context)
        {
            _context = context;
        }

        [HttpGet]
        public async Task<IActionResult> GetDashboard()
        {
            try
            {
                //------------------------------------------------------
                // Get Logged In User Id From JWT
                //------------------------------------------------------

                var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;

                if (string.IsNullOrEmpty(userId))
                {
                    return Unauthorized(new
                    {
                        success = false,
                        message = "Unauthorized user."
                    });
                }

                //------------------------------------------------------
                // Get User Details
                //------------------------------------------------------

                var user = await _context.Users
                    .FirstOrDefaultAsync(x => x.Id.ToString() == userId);

                if (user == null)
                {
                    return NotFound(new
                    {
                        success = false,
                        message = "User not found."
                    });
                }

                //------------------------------------------------------
                // BMI Calculation
                //------------------------------------------------------

                double bmi = 0;

                if (user.Height > 0)
                {
                    double height = Convert.ToDouble(user.Height);
                    double weight = Convert.ToDouble(user.Weight);

                    bmi = weight / Math.Pow(height / 100.0, 2);
                }

               

                //------------------------------------------------------
                // Today's Date
                //------------------------------------------------------

                var today = DateTime.UtcNow.Date;

                //------------------------------------------------------
                // Today's Water Intake
                //------------------------------------------------------

                var waterToday = await _context.WaterIntakes
                    .Where(x =>
                        x.UserId == user.Id &&
                        x.IntakeTime.Date == today)
                    .SumAsync(x => (int?)x.IntakeML) ?? 0;

                //------------------------------------------------------
                // Workout Days
                //------------------------------------------------------

                var workoutDays = await _context.UserWorkouts
     .Where(x =>
         x.UserId == user.Id &&
         x.Status == "Completed")
     .Select(x => x.StartTime.Date)
     .Distinct()
     .CountAsync();
                //------------------------------------------------------
                // Today's Calories Burned
                //------------------------------------------------------

                var caloriesBurned = await _context.UserWorkouts
                    .Where(x =>
                        x.UserId == user.Id &&
                        x.StartTime.Date == today &&
                        x.Status == "Completed")
                    .SumAsync(x => (int?)x.TotalCaloriesBurned) ?? 0;

                //------------------------------------------------------
                // Today's Steps
                //------------------------------------------------------

                var todaySteps = await _context.StepEntries
                    .Where(x =>
                        x.UserId == user.Id &&
                        x.RecordedAt.Date == today)
                    .Select(x => (int?)x.StepCount)
                    .FirstOrDefaultAsync() ?? 0;
                //------------------------------------------------------
                // Dashboard Response
                //------------------------------------------------------

                var dashboard = new DashboardResponse
                {
                    FullName = user.FullName,

                    Height = Convert.ToDouble(user.Height),

                    Weight = Convert.ToDouble(user.Weight),

                    WorkoutDays = workoutDays,

                    WaterToday = waterToday,

                    CaloriesBurned = caloriesBurned,

                    TodaySteps = todaySteps,

                    BMI = Math.Round(bmi, 2)
                };

                //------------------------------------------------------
                // Success Response
                //------------------------------------------------------

                return Ok(new
                {
                    success = true,
                    message = "Dashboard loaded successfully.",
                    data = dashboard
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