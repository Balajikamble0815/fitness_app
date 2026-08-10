using System.Security.Claims;
using Fit_App.Services;
using Fit_App.Data;
using Fit_App.DTOs.WaterIntake;
using Fit_App.Models.Entity;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace Fit_App.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    [Authorize]
    public class WaterIntakeController : ControllerBase
    {
        private readonly ApplicationDbContext _context;
        private readonly INotificationService _notificationService;


        public WaterIntakeController(
      ApplicationDbContext context,
      INotificationService notificationService)
        {
            _context = context;
            _notificationService = notificationService;
        }

        //-------------------------------------------------------
        // Get Logged-in User Id
        //-------------------------------------------------------

        private Guid GetUserId()
        {
            var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);

            if (string.IsNullOrEmpty(userId))
                throw new UnauthorizedAccessException("User not found.");

            return Guid.Parse(userId);
        }

        //-------------------------------------------------------
        // POST : api/WaterIntake
        //-------------------------------------------------------

        [HttpPost]
        public async Task<IActionResult> AddWaterIntake(
            CreateWaterIntakeRequest request)
        {
            try
            {
                var userId = GetUserId();

                var water = new WaterIntake
                {
                    UserId = userId,
                    IntakeML = request.AmountML,
                    Notes = request.Notes,
                    IntakeTime = request.IntakeTime ?? DateTime.UtcNow,
                    CreatedAt = DateTime.UtcNow
                };

                _context.WaterIntakes.Add(water);

                await _context.SaveChangesAsync();
                await _notificationService.CreateAsync(
    userId,
    "Water Intake Logged",
    $"You logged {request.AmountML} ml of water.",
    "Water",
    "water_drop");
                var response = new WaterIntakeResponse
                {
                    Id = water.Id,
                    AmountML = water.IntakeML,
                    Notes = water.Notes,
                    IntakeTime = water.IntakeTime,
                    CreatedAt = water.CreatedAt
                };

                return Ok(new
                {
                    success = true,
                    message = "Water intake added successfully.",
                    data = response
                });
            }
            catch (Exception ex)
            {
                return BadRequest(new
                {
                    success = false,
                    message = ex.Message
                });
            }
        }

        //-------------------------------------------------------
        // GET : api/WaterIntake/today
        //-------------------------------------------------------

        [HttpGet("today")]
        public async Task<IActionResult> GetTodayWater()
        {
            try
            {
                var userId = GetUserId();

                var today = DateTime.UtcNow.Date;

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

                var intakes = await _context.WaterIntakes
                    .Where(x =>
                        x.UserId == userId &&
                        x.IntakeTime.Date == today)
                    .OrderBy(x => x.IntakeTime)
                    .ToListAsync();

                var consumed = intakes.Sum(x => x.IntakeML);

                var goal = user.DailyWaterGoal;

                var response = new TodayWaterResponse
                {
                    GoalML = goal,
                    ConsumedML = consumed,
                    RemainingML = Math.Max(goal - consumed, 0),
                    Percentage = goal == 0
                        ? 0
                        : Math.Round((double)consumed / goal * 100, 2),

                    TotalEntries = intakes.Count,

                    Intakes = intakes.Select(x => new WaterIntakeResponse
                    {
                        Id = x.Id,
                        AmountML = x.IntakeML,
                        Notes = x.Notes,
                        IntakeTime = x.IntakeTime,
                        CreatedAt = x.CreatedAt
                    }).ToList()
                };

                return Ok(new
                {
                    success = true,
                    message = "Today's water fetched successfully.",
                    data = response
                });
            }
            catch (Exception ex)
            {
                return BadRequest(new
                {
                    success = false,
                    message = ex.Message
                });
            }
        }
        //-------------------------------------------------------
        // GET : api/WaterIntake/history
        //-------------------------------------------------------

        [HttpGet("history")]
        public async Task<IActionResult> GetHistory()
        {
            try
            {
                var userId = GetUserId();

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

                var waterHistory = await _context.WaterIntakes
                    .Where(x => x.UserId == userId)
                    .OrderByDescending(x => x.IntakeTime)
                    .ToListAsync();

                var history = waterHistory
                    .GroupBy(x => x.IntakeTime.Date)
                    .Select(group =>
                    {
                        var consumed = group.Sum(x => x.IntakeML);

                        return new WaterHistoryResponse
                        {
                            Date = group.Key,
                            GoalML = user.DailyWaterGoal,
                            ConsumedML = consumed,
                            RemainingML = Math.Max(user.DailyWaterGoal - consumed, 0),
                            Percentage = user.DailyWaterGoal == 0
                                ? 0
                                : Math.Round(
                                    (double)consumed /
                                    user.DailyWaterGoal * 100,
                                    2),

                            TotalEntries = group.Count(),

                            Intakes = group
                                .OrderBy(x => x.IntakeTime)
                                .Select(x => new WaterIntakeResponse
                                {
                                    Id = x.Id,
                                    AmountML = x.IntakeML,
                                    Notes = x.Notes,
                                    IntakeTime = x.IntakeTime,
                                    CreatedAt = x.CreatedAt
                                })
                                .ToList()
                        };
                    })
                    .OrderByDescending(x => x.Date)
                    .ToList();

                return Ok(new
                {
                    success = true,
                    message = "Water history fetched successfully.",
                    data = history
                });
            }
            catch (Exception ex)
            {
                return BadRequest(new
                {
                    success = false,
                    message = ex.Message
                });
            }
        }

        //-------------------------------------------------------
        // DELETE : api/WaterIntake/{id}
        //-------------------------------------------------------

        [HttpDelete("{id}")]
        public async Task<IActionResult> DeleteWaterIntake(Guid id)
        {
            try
            {
                var userId = GetUserId();

                var water = await _context.WaterIntakes
                    .FirstOrDefaultAsync(x =>
                        x.Id == id &&
                        x.UserId == userId);

                if (water == null)
                {
                    return NotFound(new
                    {
                        success = false,
                        message = "Water intake not found."
                    });
                }

                _context.WaterIntakes.Remove(water);

                await _context.SaveChangesAsync();

                return Ok(new
                {
                    success = true,
                    message = "Water intake deleted successfully."
                });
            }
            catch (Exception ex)
            {
                return BadRequest(new
                {
                    success = false,
                    message = ex.Message
                });
            }
        }
        //-------------------------------------------------------
        // GET : api/WaterIntake/dashboard
        //-------------------------------------------------------

        [HttpGet("dashboard")]
        public async Task<IActionResult> GetDashboardWater()
        {
            try
            {
                var userId = GetUserId();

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

                var today = DateTime.UtcNow.Date;

                var todayIntakes = await _context.WaterIntakes
                    .Where(x =>
                        x.UserId == userId &&
                        x.IntakeTime.Date == today)
                    .ToListAsync();

                var consumed = todayIntakes.Sum(x => x.IntakeML);

                var goal = user.DailyWaterGoal;

                var response = new TodayWaterResponse
                {
                    GoalML = goal,
                    ConsumedML = consumed,
                    RemainingML = Math.Max(goal - consumed, 0),

                    Percentage = goal == 0
                        ? 0
                        : Math.Round((double)consumed / goal * 100, 2),

                    TotalEntries = todayIntakes.Count,

                    Intakes = todayIntakes
                        .OrderBy(x => x.IntakeTime)
                        .Select(x => new WaterIntakeResponse
                        {
                            Id = x.Id,
                            AmountML = x.IntakeML,
                            Notes = x.Notes,
                            IntakeTime = x.IntakeTime,
                            CreatedAt = x.CreatedAt
                        })
                        .ToList()
                };

                return Ok(new
                {
                    success = true,
                    message = "Dashboard water data fetched successfully.",
                    data = response
                });
            }
            catch (Exception ex)
            {
                return BadRequest(new
                {
                    success = false,
                    message = ex.Message
                });
            }
        }
    }
}