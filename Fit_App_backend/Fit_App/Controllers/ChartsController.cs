using Fit_App.Data;
using Fit_App.Models.DTO.Charts;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using System.Security.Claims;

namespace Fit_App.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    [Authorize]
    public class ChartsController : ControllerBase
    {
        private readonly ApplicationDbContext _context;

        public ChartsController(ApplicationDbContext context)
        {
            _context = context;
        }

        //----------------------------------------------------------
        // GET CHART DASHBOARD
        //----------------------------------------------------------

        [HttpGet("dashboard")]
        public async Task<IActionResult> GetDashboard()
        {
            try
            {
                //--------------------------------------------------
                // Logged In User
                //--------------------------------------------------

                var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;

                if (string.IsNullOrEmpty(userId))
                {
                    return Unauthorized(new
                    {
                        success = false,
                        message = "Unauthorized user."
                    });
                }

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

                //--------------------------------------------------
                // BMI
                //--------------------------------------------------

                double bmi = 0;

                if (user.Height > 0)
                {
                    bmi = Convert.ToDouble(user.Weight) /
                          Math.Pow(Convert.ToDouble(user.Height) / 100.0, 2);
                }

                //--------------------------------------------------
                // Workout Days
                //--------------------------------------------------

                var workoutDays = await _context.UserWorkouts
                    .Where(x =>
                        x.UserId == user.Id &&
                        x.Status == "Completed")
                    .Select(x => x.StartTime.Date)
                    .Distinct()
                    .CountAsync();

                //--------------------------------------------------
                // Total Workouts
                //--------------------------------------------------

                var totalWorkouts = await _context.UserWorkouts
                    .Where(x =>
                        x.UserId == user.Id &&
                        x.Status == "Completed")
                    .CountAsync();

                //--------------------------------------------------
                // Total Calories
                //--------------------------------------------------

                var totalCalories = await _context.UserWorkouts
                    .Where(x =>
                        x.UserId == user.Id &&
                        x.Status == "Completed")
                    .SumAsync(x => (int?)x.TotalCaloriesBurned) ?? 0;

                //--------------------------------------------------
                // Total Water
                //--------------------------------------------------

                var totalWater = await _context.WaterIntakes
                    .Where(x => x.UserId == user.Id)
                    .SumAsync(x => (int?)x.IntakeML) ?? 0;

                //--------------------------------------------------
                // Response
                //--------------------------------------------------

                var response = new ChartsDashboardResponse
                {
                    CurrentWeight = Convert.ToDouble(user.Weight),
                    CurrentBMI = Math.Round(bmi, 2),

                    WorkoutDays = workoutDays,
                    TotalWorkouts = totalWorkouts,

                    TotalCalories = totalCalories,
                    TotalWater = totalWater
                };

                return Ok(new
                {
                    success = true,
                    message = "Charts dashboard loaded successfully.",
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
        //----------------------------------------------------------
        // GET WEIGHT CHART
        //----------------------------------------------------------

        [HttpGet("weight")]
        public async Task<IActionResult> GetWeightChart()
        {
            try
            {
                //--------------------------------------------------
                // Logged In User
                //--------------------------------------------------

                var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;

                if (string.IsNullOrEmpty(userId))
                {
                    return Unauthorized(new
                    {
                        success = false,
                        message = "Unauthorized user."
                    });
                }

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

                //--------------------------------------------------
                // Last 30 Weight Records
                //--------------------------------------------------

                var weights = await _context.WeightEntries
                    .Where(x => x.UserId == user.Id)
                    .OrderBy(x => x.RecordedAt)
                    .Take(30)
                    .ToListAsync();

                //--------------------------------------------------
                // Chart Data
                //--------------------------------------------------

                var chart = weights.Select(x => new ChartPointResponse
                {
                    Label = x.RecordedAt.ToString("dd MMM"),
                    Value = Convert.ToDouble(x.Weight)
                }).ToList();

                //--------------------------------------------------
                // Response
                //--------------------------------------------------

                var response = new WeightChartResponse
                {
                    Data = chart
                };

                return Ok(new
                {
                    success = true,
                    message = "Weight chart loaded successfully.",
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
        //----------------------------------------------------------
        // GET WATER CHART
        //----------------------------------------------------------

        [HttpGet("water")]
        public async Task<IActionResult> GetWaterChart()
        {
            try
            {
                //--------------------------------------------------
                // Logged In User
                //--------------------------------------------------

                var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;

                if (string.IsNullOrEmpty(userId))
                {
                    return Unauthorized(new
                    {
                        success = false,
                        message = "Unauthorized user."
                    });
                }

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

                //--------------------------------------------------
                // Last 30 Days
                //--------------------------------------------------

                var startDate = DateTime.UtcNow.Date.AddDays(-29);

                //--------------------------------------------------
                // Water Data
                //--------------------------------------------------

                var waterData = await _context.WaterIntakes
                    .Where(x =>
                        x.UserId == user.Id &&
                        x.IntakeTime.Date >= startDate)
                    .GroupBy(x => x.IntakeTime.Date)
                    .Select(x => new
                    {
                        Date = x.Key,
                        Total = x.Sum(y => y.IntakeML)
                    })
                    .OrderBy(x => x.Date)
                    .ToListAsync();

                //--------------------------------------------------
                // Chart Data
                //--------------------------------------------------

                var chart = new List<ChartPointResponse>();

                for (int i = 0; i < 30; i++)
                {
                    var date = startDate.AddDays(i);

                    var item = waterData
                        .FirstOrDefault(x => x.Date == date);

                    chart.Add(new ChartPointResponse
                    {
                        Label = date.ToString("dd MMM"),
                        Value = item?.Total ?? 0
                    });
                }

                //--------------------------------------------------
                // Response
                //--------------------------------------------------

                var response = new WaterChartResponse
                {
                    Data = chart
                };

                return Ok(new
                {
                    success = true,
                    message = "Water chart loaded successfully.",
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
        //----------------------------------------------------------
        // GET WORKOUT CHART
        //----------------------------------------------------------

        [HttpGet("workout")]
        public async Task<IActionResult> GetWorkoutChart()
        {
            try
            {
                //--------------------------------------------------
                // Logged In User
                //--------------------------------------------------

                var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;

                if (string.IsNullOrEmpty(userId))
                {
                    return Unauthorized(new
                    {
                        success = false,
                        message = "Unauthorized user."
                    });
                }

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

                //--------------------------------------------------
                // Last 30 Days
                //--------------------------------------------------

                var startDate = DateTime.UtcNow.Date.AddDays(-29);

                //--------------------------------------------------
                // Workout Data
                //--------------------------------------------------

                var workoutData = await _context.UserWorkouts
                    .Where(x =>
                        x.UserId == user.Id &&
                        x.Status == "Completed" &&
                        x.StartTime.Date >= startDate)
                    .GroupBy(x => x.StartTime.Date)
                    .Select(x => new
                    {
                        Date = x.Key,
                        Count = x.Count()
                    })
                    .OrderBy(x => x.Date)
                    .ToListAsync();

                //--------------------------------------------------
                // Chart Data
                //--------------------------------------------------

                var chart = new List<ChartPointResponse>();

                for (int i = 0; i < 30; i++)
                {
                    var date = startDate.AddDays(i);

                    var item = workoutData
                        .FirstOrDefault(x => x.Date == date);

                    chart.Add(new ChartPointResponse
                    {
                        Label = date.ToString("dd MMM"),
                        Value = item?.Count ?? 0
                    });
                }

                //--------------------------------------------------
                // Response
                //--------------------------------------------------

                var response = new WorkoutChartResponse
                {
                    Data = chart
                };

                return Ok(new
                {
                    success = true,
                    message = "Workout chart loaded successfully.",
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
        //----------------------------------------------------------
        // GET CALORIES CHART
        //----------------------------------------------------------

        [HttpGet("calories")]
        public async Task<IActionResult> GetCaloriesChart()
        {
            try
            {
                //--------------------------------------------------
                // Logged In User
                //--------------------------------------------------

                var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;

                if (string.IsNullOrEmpty(userId))
                {
                    return Unauthorized(new
                    {
                        success = false,
                        message = "Unauthorized user."
                    });
                }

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

                //--------------------------------------------------
                // Last 30 Days
                //--------------------------------------------------

                var startDate = DateTime.UtcNow.Date.AddDays(-29);

                //--------------------------------------------------
                // Calories Data
                //--------------------------------------------------

                var caloriesData = await _context.UserWorkouts
                    .Where(x =>
                        x.UserId == user.Id &&
                        x.Status == "Completed" &&
                        x.StartTime.Date >= startDate)
                    .GroupBy(x => x.StartTime.Date)
                    .Select(x => new
                    {
                        Date = x.Key,
                        Calories = x.Sum(y => y.TotalCaloriesBurned)
                    })
                    .OrderBy(x => x.Date)
                    .ToListAsync();

                //--------------------------------------------------
                // Chart Data
                //--------------------------------------------------

                var chart = new List<ChartPointResponse>();

                for (int i = 0; i < 30; i++)
                {
                    var date = startDate.AddDays(i);

                    var item = caloriesData
                        .FirstOrDefault(x => x.Date == date);

                    chart.Add(new ChartPointResponse
                    {
                        Label = date.ToString("dd MMM"),
                        Value = item?.Calories ?? 0
                    });
                }

                //--------------------------------------------------
                // Response
                //--------------------------------------------------

                var response = new CaloriesChartResponse
                {
                    Data = chart
                };

                return Ok(new
                {
                    success = true,
                    message = "Calories chart loaded successfully.",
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