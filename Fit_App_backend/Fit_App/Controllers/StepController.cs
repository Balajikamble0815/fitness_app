using Fit_App.Data;
using Fit_App.Services;
using Fit_App.Models;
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
    public class StepController : ControllerBase
    {
        private readonly ApplicationDbContext _context;
        private readonly INotificationService _notificationService;


        public StepController(ApplicationDbContext context, INotificationService notificationService)
        {
            _context = context;
            _notificationService = notificationService;
        }

        //----------------------------------------------------------
        // ADD STEP ENTRY
        //----------------------------------------------------------

        [HttpPost]
        public async Task<IActionResult> AddStep(
            CreateStepRequest request)
        {
            try
            {
                //--------------------------------------------------
                // Logged In User
                //--------------------------------------------------

                var userId = User.FindFirst(
                    ClaimTypes.NameIdentifier)?.Value;

                if (string.IsNullOrEmpty(userId))
                {
                    return Unauthorized(new
                    {
                        success = false,
                        message = "Unauthorized user."
                    });
                }

                var user = await _context.Users
                    .FirstOrDefaultAsync(x =>
                        x.Id.ToString() == userId);

                if (user == null)
                {
                    return NotFound(new
                    {
                        success = false,
                        message = "User not found."
                    });
                }

                //--------------------------------------------------
                // Existing Entry For Same Day
                //--------------------------------------------------

                var existing = await _context.StepEntries
                    .FirstOrDefaultAsync(x =>
                        x.UserId == user.Id &&
                        x.RecordedAt.Date ==
                        request.RecordedAt.Date);

                if (existing != null)
                {
                    return BadRequest(new
                    {
                        success = false,
                        message = "Step entry already exists for this date."
                    });
                }

                //--------------------------------------------------
                // Progress
                //--------------------------------------------------

                double progress = 0;

                if (request.Goal > 0)
                {
                    progress = Math.Round(
                        (double)request.StepCount /
                        request.Goal * 100,
                        2);

                    progress = Math.Min(progress, 100);
                }

                bool goalCompleted =
                    request.StepCount >= request.Goal;
                //--------------------------------------------------
                // Create Step Entry
                //--------------------------------------------------

                var step = new StepEntry
                {
                    Id = Guid.NewGuid(),

                    UserId = user.Id,

                    StepCount = request.StepCount,

                    DistanceKm = request.DistanceKm,

                    CaloriesBurned = request.CaloriesBurned,

                    Goal = request.Goal,

                    RecordedAt = request.RecordedAt,

                    CreatedAt = DateTime.UtcNow
                };

                _context.StepEntries.Add(step);

                await _context.SaveChangesAsync();
                if (goalCompleted)
                {
                    await _notificationService.CreateAsync(
                        user.Id,
                        "Daily Step Goal Achieved",
                        $"Congratulations! You reached {request.StepCount:N0} steps today.",
                        "Steps",
                        "directions_walk");
                }
                //--------------------------------------------------
                // Response
                //--------------------------------------------------

                var response = new StepResponse
                {
                    Id = step.Id,

                    StepCount = step.StepCount,

                    DistanceKm = step.DistanceKm,

                    CaloriesBurned = step.CaloriesBurned,

                    Goal = step.Goal,

                    Progress = progress,

                    GoalCompleted = goalCompleted,

                    RecordedAt = step.RecordedAt,

                    CreatedAt = step.CreatedAt
                };

                //--------------------------------------------------
                // Success
                //--------------------------------------------------

                return Ok(new
                {
                    success = true,
                    message = "Step entry added successfully.",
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
        // GET TODAY'S STEP ENTRY
        //----------------------------------------------------------

        [HttpGet("today")]
        public async Task<IActionResult> GetTodaySteps()
        {
            try
            {
                //--------------------------------------------------
                // Logged In User
                //--------------------------------------------------

                var userId = User.FindFirst(
                    ClaimTypes.NameIdentifier)?.Value;

                if (string.IsNullOrEmpty(userId))
                {
                    return Unauthorized(new
                    {
                        success = false,
                        message = "Unauthorized user."
                    });
                }

                var user = await _context.Users
                    .FirstOrDefaultAsync(x =>
                        x.Id.ToString() == userId);

                if (user == null)
                {
                    return NotFound(new
                    {
                        success = false,
                        message = "User not found."
                    });
                }

                //--------------------------------------------------
                // Today's Date
                //--------------------------------------------------

                var today = DateTime.UtcNow.Date;

                //--------------------------------------------------
                // Get Today's Step Entry
                //--------------------------------------------------

                var step = await _context.StepEntries
                    .FirstOrDefaultAsync(x =>
                        x.UserId == user.Id &&
                        x.RecordedAt.Date == today);

                if (step == null)
                {
                    return Ok(new
                    {
                        success = true,
                        message = "No step entry found.",
                        data = (StepResponse?)null
                    });
                }

                //--------------------------------------------------
                // Progress
                //--------------------------------------------------

                double progress = 0;

                if (step.Goal > 0)
                {
                    progress = Math.Round(
                        (double)step.StepCount /
                        step.Goal * 100,
                        2);

                    progress = Math.Min(progress, 100);
                }

                //--------------------------------------------------
                // Response
                //--------------------------------------------------

                var response = new StepResponse
                {
                    Id = step.Id,

                    StepCount = step.StepCount,

                    DistanceKm = step.DistanceKm,

                    CaloriesBurned = step.CaloriesBurned,

                    Goal = step.Goal,

                    Progress = progress,

                    GoalCompleted =
                        step.StepCount >= step.Goal,

                    RecordedAt = step.RecordedAt,

                    CreatedAt = step.CreatedAt
                };

                return Ok(new
                {
                    success = true,
                    message = "Today's step entry loaded successfully.",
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
        // GET STEP HISTORY
        //----------------------------------------------------------

        [HttpGet("history")]
        public async Task<IActionResult> GetHistory()
        {
            try
            {
                //--------------------------------------------------
                // Logged In User
                //--------------------------------------------------

                var userId = User.FindFirst(
                    ClaimTypes.NameIdentifier)?.Value;

                if (string.IsNullOrEmpty(userId))
                {
                    return Unauthorized(new
                    {
                        success = false,
                        message = "Unauthorized user."
                    });
                }

                var user = await _context.Users
                    .FirstOrDefaultAsync(x =>
                        x.Id.ToString() == userId);

                if (user == null)
                {
                    return NotFound(new
                    {
                        success = false,
                        message = "User not found."
                    });
                }

                //--------------------------------------------------
                // Get History
                //--------------------------------------------------

                var history = await _context.StepEntries
                    .Where(x => x.UserId == user.Id)
                    .OrderByDescending(x => x.RecordedAt)
                    .ToListAsync();

                //--------------------------------------------------
                // Response
                //--------------------------------------------------

                var response = history
                    .Select(item =>
                    {
                        double progress = 0;

                        if (item.Goal > 0)
                        {
                            progress = Math.Round(
                                (double)item.StepCount /
                                item.Goal * 100,
                                2);

                            progress = Math.Min(progress, 100);
                        }

                        return new StepHistoryResponse
                        {
                            Id = item.Id,

                            StepCount = item.StepCount,

                            DistanceKm = item.DistanceKm,

                            CaloriesBurned =
                                item.CaloriesBurned,

                            Goal = item.Goal,

                            Progress = progress,

                            GoalCompleted =
                                item.StepCount >= item.Goal,

                            RecordedAt = item.RecordedAt
                        };
                    })
                    .ToList();

                //--------------------------------------------------
                // Success
                //--------------------------------------------------

                return Ok(new
                {
                    success = true,
                    message = "Step history loaded successfully.",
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
        // SYNC STEPS
        //----------------------------------------------------------

        [HttpPost("sync")]
        public async Task<IActionResult> SyncSteps(
    CreateStepRequest request)
        {
            try
            {
                //--------------------------------------------------
                // Logged In User
                //--------------------------------------------------

                var userId = User.FindFirst(
                    ClaimTypes.NameIdentifier)?.Value;

                if (string.IsNullOrEmpty(userId))
                {
                    return Unauthorized(new
                    {
                        success = false,
                        message = "Unauthorized user."
                    });
                }

                var user = await _context.Users
                    .FirstOrDefaultAsync(x =>
                        x.Id.ToString() == userId);

                if (user == null)
                {
                    return NotFound(new
                    {
                        success = false,
                        message = "User not found."
                    });
                }

                //--------------------------------------------------
                // Today's Entry
                //--------------------------------------------------

                var existing = await _context.StepEntries
                    .FirstOrDefaultAsync(x =>
                        x.UserId == user.Id &&
                        x.RecordedAt.Date ==
                        request.RecordedAt.Date);

                //--------------------------------------------------
                // Progress
                //--------------------------------------------------

                double progress = 0;

                if (request.Goal > 0)
                {
                    progress = Math.Round(
                        (double)request.StepCount /
                        request.Goal * 100,
                        2);

                    progress = Math.Min(progress, 100);
                }

                bool goalCompleted =
                    request.StepCount >= request.Goal;

                //--------------------------------------------------
                // UPDATE
                //--------------------------------------------------

                if (existing != null)
                {
                    existing.StepCount = request.StepCount;

                    existing.DistanceKm = request.DistanceKm;

                    existing.CaloriesBurned =
                        request.CaloriesBurned;

                    existing.Goal = request.Goal;

                    existing.RecordedAt =
                        request.RecordedAt;

                    await _context.SaveChangesAsync();

                    return Ok(new
                    {
                        success = true,
                        message = "Steps synced successfully."
                    });
                }

                //--------------------------------------------------
                // INSERT
                //--------------------------------------------------

                var step = new StepEntry
                {
                    Id = Guid.NewGuid(),

                    UserId = user.Id,

                    StepCount = request.StepCount,

                    DistanceKm = request.DistanceKm,

                    CaloriesBurned =
                        request.CaloriesBurned,

                    Goal = request.Goal,

                    RecordedAt = request.RecordedAt,

                    CreatedAt = DateTime.UtcNow
                };

                _context.StepEntries.Add(step);

                await _context.SaveChangesAsync();
                if (goalCompleted)
                {
                    await _notificationService.CreateAsync(
                        user.Id,
                        "Daily Step Goal Achieved",
                        $"Congratulations! You reached {request.StepCount:N0} steps today.",
                        "Steps",
                        "directions_walk");
                }
                return Ok(new
                {
                    success = true,
                    message = "Steps synced successfully."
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
        // STEP DASHBOARD
        //----------------------------------------------------------

        [HttpGet("dashboard")]
        public async Task<IActionResult> GetDashboard()
        {
            try
            {
                //--------------------------------------------------
                // Logged In User
                //--------------------------------------------------

                var userId = User.FindFirst(
                    ClaimTypes.NameIdentifier)?.Value;

                if (string.IsNullOrEmpty(userId))
                {
                    return Unauthorized(new
                    {
                        success = false,
                        message = "Unauthorized user."
                    });
                }

                var user = await _context.Users
                    .FirstOrDefaultAsync(x =>
                        x.Id.ToString() == userId);

                if (user == null)
                {
                    return NotFound(new
                    {
                        success = false,
                        message = "User not found."
                    });
                }

                //--------------------------------------------------
                // Dates
                //--------------------------------------------------

                var today = DateTime.UtcNow.Date;

                var weekDate = today.AddDays(-6);

                var monthDate = today.AddDays(-29);

                //--------------------------------------------------
                // Get All Steps
                //--------------------------------------------------

                var steps = await _context.StepEntries
                    .Where(x => x.UserId == user.Id)
                    .OrderBy(x => x.RecordedAt)
                    .ToListAsync();

                //--------------------------------------------------
                // Today's Entry
                //--------------------------------------------------

                var todayEntry = steps
                    .FirstOrDefault(x =>
                        x.RecordedAt.Date == today);

                int todaySteps =
                    todayEntry?.StepCount ?? 0;

                int goal =
                    todayEntry?.Goal ?? 10000;

                decimal distance =
                    todayEntry?.DistanceKm ?? 0;

                decimal calories =
                    todayEntry?.CaloriesBurned ?? 0;

                //--------------------------------------------------
                // Progress
                //--------------------------------------------------

                double progress = 0;

                if (goal > 0)
                {
                    progress = Math.Round(
                        (double)todaySteps /
                        goal * 100,
                        2);

                    progress = Math.Min(progress, 100);
                }

                bool goalCompleted =
                    todaySteps >= goal;

                //--------------------------------------------------
                // Weekly Average
                //--------------------------------------------------

                var weeklyAverage = steps
                    .Where(x =>
                        x.RecordedAt.Date >= weekDate)
                    .Select(x => x.StepCount)
                    .DefaultIfEmpty(0)
                    .Average();

                //--------------------------------------------------
                // Monthly Average
                //--------------------------------------------------

                var monthlyAverage = steps
                    .Where(x =>
                        x.RecordedAt.Date >= monthDate)
                    .Select(x => x.StepCount)
                    .DefaultIfEmpty(0)
                    .Average();

                //--------------------------------------------------
                // Highest Steps
                //--------------------------------------------------

                int highestSteps = steps.Any()
                    ? steps.Max(x => x.StepCount)
                    : 0;
                //--------------------------------------------------
                // Current Step Streak
                //--------------------------------------------------

                int currentStreak = 0;

                var completedDates = steps
                    .Where(x => x.StepCount >= x.Goal)
                    .Select(x => x.RecordedAt.Date)
                    .Distinct()
                    .OrderByDescending(x => x)
                    .ToList();

                var checkDate = today;

                if (!completedDates.Contains(today))
                {
                    checkDate = today.AddDays(-1);
                }

                while (completedDates.Contains(checkDate))
                {
                    currentStreak++;
                    checkDate = checkDate.AddDays(-1);
                }

                //--------------------------------------------------
                // Longest Step Streak
                //--------------------------------------------------

                int longestStreak = 0;
                int streak = 0;

                DateTime? previousDate = null;

                foreach (var date in completedDates.OrderBy(x => x))
                {
                    if (previousDate == null)
                    {
                        streak = 1;
                    }
                    else if (date == previousDate.Value.AddDays(1))
                    {
                        streak++;
                    }
                    else
                    {
                        streak = 1;
                    }

                    if (streak > longestStreak)
                    {
                        longestStreak = streak;
                    }

                    previousDate = date;
                }

                //--------------------------------------------------
                // Dashboard Response
                //--------------------------------------------------

                var response = new StepDashboardResponse
                {
                    TodaySteps = todaySteps,

                    Goal = goal,

                    Progress = progress,

                    GoalCompleted = goalCompleted,

                    DistanceKm = distance,

                    CaloriesBurned = calories,

                    WeeklyAverageSteps =
                        Math.Round(weeklyAverage, 2),

                    MonthlyAverageSteps =
                        Math.Round(monthlyAverage, 2),

                    HighestSteps = highestSteps,

                    CurrentStepStreak = currentStreak,

                    LongestStepStreak = longestStreak
                };

                //--------------------------------------------------
                // Success
                //--------------------------------------------------

                return Ok(new
                {
                    success = true,
                    message = "Step dashboard loaded successfully.",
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