using Fit_App.Data;
using Fit_App.Services;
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
    public class StreakController : ControllerBase
    {
        private readonly ApplicationDbContext _context;
        private readonly INotificationService _notificationService;


        public StreakController(ApplicationDbContext context, INotificationService notificationService)
        {
            _context = context;
            _notificationService = notificationService;
        }

        //----------------------------------------------------------
        // Get Logged In User
        //----------------------------------------------------------

        private async Task<Models.Entity.User?> GetCurrentUser()
        {
            var userId = User.FindFirst(
                ClaimTypes.NameIdentifier)?.Value;

            if (string.IsNullOrEmpty(userId))
                return null;

            return await _context.Users
                .FirstOrDefaultAsync(x =>
                    x.Id.ToString() == userId);
        }

        //----------------------------------------------------------
        // Current Streak Calculator
        //----------------------------------------------------------

        private int CalculateCurrentStreak(
            List<DateTime> completedDates)
        {
            if (!completedDates.Any())
                return 0;

            completedDates = completedDates
                .Select(x => x.Date)
                .Distinct()
                .OrderByDescending(x => x)
                .ToList();

            int streak = 0;

            var checkDate = DateTime.Now.Date;

            if (!completedDates.Contains(checkDate))
            {
                checkDate = checkDate.AddDays(-1);
            }

            while (completedDates.Contains(checkDate))
            {
                streak++;

                checkDate = checkDate.AddDays(-1);
            }

            return streak;
        }

        //----------------------------------------------------------
        // Longest Streak Calculator
        //----------------------------------------------------------

        private int CalculateLongestStreak(
            List<DateTime> completedDates)
        {
            if (!completedDates.Any())
                return 0;

            completedDates = completedDates
                .Select(x => x.Date)
                .Distinct()
                .OrderBy(x => x)
                .ToList();

            int longest = 1;

            int current = 1;

            for (int i = 1; i < completedDates.Count; i++)
            {
                if (completedDates[i] ==
                    completedDates[i - 1].AddDays(1))
                {
                    current++;
                }
                else
                {
                    current = 1;
                }

                if (current > longest)
                {
                    longest = current;
                }
            }

            return longest;
        }
        //----------------------------------------------------------
        // STREAK DASHBOARD
        //----------------------------------------------------------

        [HttpGet("dashboard")]
        public async Task<IActionResult> GetDashboard()
        {
            try
            {
                //--------------------------------------------------
                // Logged In User
                //--------------------------------------------------

                var user = await GetCurrentUser();

                if (user == null)
                {
                    return Unauthorized(new
                    {
                        success = false,
                        message = "Unauthorized user."
                    });
                }

                var today = DateTime.Now.Date;

                //--------------------------------------------------
                // Workout Dates
                //--------------------------------------------------

                var workoutDates = await _context.UserWorkouts
                    .Where(x =>
                        x.UserId == user.Id &&
                        x.Status == "Completed")
                    .Select(x => x.StartTime.Date)
                    .Distinct()
                    .ToListAsync();

                //--------------------------------------------------
                // Water Dates
                //--------------------------------------------------

                var waterDates = await _context.WaterIntakes
                    .Where(x =>
                        x.UserId == user.Id)
                    .GroupBy(x => x.IntakeTime.Date)
                    .Where(g => g.Sum(x => x.IntakeML) >= 2000)
                    .Select(g => g.Key)
                    .ToListAsync();

                //--------------------------------------------------
                // Weight Dates
                //--------------------------------------------------

                var weightDates = await _context.WeightEntries
                    .Where(x =>
                        x.UserId == user.Id)
                    .Select(x => x.RecordedAt.Date)
                    .Distinct()
                    .ToListAsync();

                //--------------------------------------------------
                // Step Dates
                //--------------------------------------------------

                var stepDates = await _context.StepEntries
                    .Where(x =>
                        x.UserId == user.Id &&
                        x.StepCount >= x.Goal)
                    .Select(x => x.RecordedAt.Date)
                    .Distinct()
                    .ToListAsync();

                //--------------------------------------------------
                // Calculate Streaks
                //--------------------------------------------------

                int workoutCurrent =
                    CalculateCurrentStreak(workoutDates);

                int workoutLongest =
                    CalculateLongestStreak(workoutDates);

                int waterCurrent =
                    CalculateCurrentStreak(waterDates);

                int waterLongest =
                    CalculateLongestStreak(waterDates);

                int weightCurrent =
                    CalculateCurrentStreak(weightDates);

                int weightLongest =
                    CalculateLongestStreak(weightDates);

                int stepCurrent =
                    CalculateCurrentStreak(stepDates);

                int stepLongest =
                    CalculateLongestStreak(stepDates);
                //--------------------------------------------------
                // Dashboard Response
                //--------------------------------------------------

                var response = new StreakDashboardResponse
                {
                    //--------------------------------------------------
                    // Workout
                    //--------------------------------------------------

                    CurrentWorkoutStreak = workoutCurrent,

                    LongestWorkoutStreak = workoutLongest,

                    //--------------------------------------------------
                    // Water
                    //--------------------------------------------------

                    CurrentWaterStreak = waterCurrent,

                    LongestWaterStreak = waterLongest,

                    //--------------------------------------------------
                    // Weight
                    //--------------------------------------------------

                    CurrentWeightStreak = weightCurrent,

                    LongestWeightStreak = weightLongest,

                    //--------------------------------------------------
                    // Steps
                    //--------------------------------------------------

                    CurrentStepStreak = stepCurrent,

                    LongestStepStreak = stepLongest,

                    //--------------------------------------------------
                    // Overall
                    //--------------------------------------------------

                    TotalActiveStreaks =
                        (workoutCurrent > 0 ? 1 : 0) +
                        (waterCurrent > 0 ? 1 : 0) +
                        (weightCurrent > 0 ? 1 : 0) +
                        (stepCurrent > 0 ? 1 : 0),

                    BestStreak = new[]
                    {
                        workoutLongest,
                        waterLongest,
                        weightLongest,
                        stepLongest
                    }.Max(),

                    //--------------------------------------------------
                    // Today's Status
                    //--------------------------------------------------

                    WorkoutCompletedToday =
                        workoutDates.Contains(today),

                    WaterCompletedToday =
                        waterDates.Contains(today),

                    WeightLoggedToday =
                        weightDates.Contains(today),

                    StepGoalCompletedToday =
                        stepDates.Contains(today)
                };

                //--------------------------------------------------
                // Success
                //--------------------------------------------------

                return Ok(new
                {
                    success = true,
                    message = "Streak dashboard loaded successfully.",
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
        // WORKOUT STREAK
        //----------------------------------------------------------

        [HttpGet("workout")]
        public async Task<IActionResult> GetWorkoutStreak()
        {
            try
            {
                //--------------------------------------------------
                // Logged In User
                //--------------------------------------------------

                var user = await GetCurrentUser();

                if (user == null)
                {
                    return Unauthorized(new
                    {
                        success = false,
                        message = "Unauthorized user."
                    });
                }

                //--------------------------------------------------
                // Completed Workout Dates
                //--------------------------------------------------

                var completedDates = await _context.UserWorkouts
                    .Where(x =>
                        x.UserId == user.Id &&
                        x.Status == "Completed")
                    .Select(x => x.StartTime.Date)
                    .Distinct()
                    .OrderBy(x => x)
                    .ToListAsync();

                //--------------------------------------------------
                // Streak Calculation
                //--------------------------------------------------

                int currentStreak =
                    CalculateCurrentStreak(completedDates);

                int longestStreak =
                    CalculateLongestStreak(completedDates);

                //--------------------------------------------------
                // Last Completed Date
                //--------------------------------------------------

                DateTime? lastCompletedDate = completedDates.Any()
                    ? completedDates.Max()
                    : null;

                //--------------------------------------------------
                // Today's Status
                //--------------------------------------------------

                bool completedToday =
                    completedDates.Contains(DateTime.Now.Date);

                //--------------------------------------------------
                // Response
                //--------------------------------------------------

                var response = new StreakResponse
                {
                    Title = "Workout Streak",

                    CurrentStreak = currentStreak,

                    LongestStreak = longestStreak,

                    LastCompletedDate = lastCompletedDate,

                    IsCompletedToday = completedToday,

                    Icon = "fitness_center"
                };

                //--------------------------------------------------
                // Success
                //--------------------------------------------------

                return Ok(new
                {
                    success = true,
                    message = "Workout streak loaded successfully.",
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
        // WATER STREAK
        //----------------------------------------------------------

        [HttpGet("water")]
        public async Task<IActionResult> GetWaterStreak()
        {
            try
            {
                //--------------------------------------------------
                // Logged In User
                //--------------------------------------------------

                var user = await GetCurrentUser();

                if (user == null)
                {
                    return Unauthorized(new
                    {
                        success = false,
                        message = "Unauthorized user."
                    });
                }

                //--------------------------------------------------
                // Water Goal Completed Dates
                //--------------------------------------------------

                var completedDates = await _context.WaterIntakes
                    .Where(x =>
                        x.UserId == user.Id)
                    .GroupBy(x => x.IntakeTime.Date)
                    .Where(g => g.Sum(x => x.IntakeML) >= 2000)
                    .Select(g => g.Key)
                    .OrderBy(x => x)
                    .ToListAsync();

                //--------------------------------------------------
                // Streak Calculation
                //--------------------------------------------------

                int currentStreak =
                    CalculateCurrentStreak(completedDates);

                int longestStreak =
                    CalculateLongestStreak(completedDates);

                //--------------------------------------------------
                // Last Completed Date
                //--------------------------------------------------

                DateTime? lastCompletedDate = completedDates.Any()
                    ? completedDates.Max()
                    : null;

                //--------------------------------------------------
                // Today's Status
                //--------------------------------------------------

                bool completedToday =
                    completedDates.Contains(DateTime.Now.Date);

                //--------------------------------------------------
                // Response
                //--------------------------------------------------

                var response = new StreakResponse
                {
                    Title = "Water Streak",

                    CurrentStreak = currentStreak,

                    LongestStreak = longestStreak,

                    LastCompletedDate = lastCompletedDate,

                    IsCompletedToday = completedToday,

                    Icon = "water_drop"
                };

                //--------------------------------------------------
                // Success
                //--------------------------------------------------

                return Ok(new
                {
                    success = true,
                    message = "Water streak loaded successfully.",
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
        // WEIGHT STREAK
        //----------------------------------------------------------

        [HttpGet("weight")]
        public async Task<IActionResult> GetWeightStreak()
        {
            try
            {
                //--------------------------------------------------
                // Logged In User
                //--------------------------------------------------

                var user = await GetCurrentUser();

                if (user == null)
                {
                    return Unauthorized(new
                    {
                        success = false,
                        message = "Unauthorized user."
                    });
                }

                //--------------------------------------------------
                // Weight Logged Dates
                //--------------------------------------------------

                var completedDates = await _context.WeightEntries
                    .Where(x =>
                        x.UserId == user.Id)
                    .Select(x => x.RecordedAt.Date)
                    .Distinct()
                    .OrderBy(x => x)
                    .ToListAsync();

                //--------------------------------------------------
                // Streak Calculation
                //--------------------------------------------------

                int currentStreak =
                    CalculateCurrentStreak(completedDates);

                int longestStreak =
                    CalculateLongestStreak(completedDates);

                //--------------------------------------------------
                // Last Logged Date
                //--------------------------------------------------

                DateTime? lastCompletedDate = completedDates.Any()
                    ? completedDates.Max()
                    : null;

                //--------------------------------------------------
                // Today's Status
                //--------------------------------------------------

                bool completedToday =
                    completedDates.Contains(DateTime.Now.Date);

                //--------------------------------------------------
                // Response
                //--------------------------------------------------

                var response = new StreakResponse
                {
                    Title = "Weight Logging Streak",

                    CurrentStreak = currentStreak,

                    LongestStreak = longestStreak,

                    LastCompletedDate = lastCompletedDate,

                    IsCompletedToday = completedToday,

                    Icon = "monitor_weight"
                };

                //--------------------------------------------------
                // Success
                //--------------------------------------------------

                return Ok(new
                {
                    success = true,
                    message = "Weight streak loaded successfully.",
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
        // STEP STREAK
        //----------------------------------------------------------

        [HttpGet("steps")]
        public async Task<IActionResult> GetStepStreak()
        {
            try
            {
                //--------------------------------------------------
                // Logged In User
                //--------------------------------------------------

                var user = await GetCurrentUser();

                if (user == null)
                {
                    return Unauthorized(new
                    {
                        success = false,
                        message = "Unauthorized user."
                    });
                }

                //--------------------------------------------------
                // Goal Completed Dates
                //--------------------------------------------------

                var completedDates = await _context.StepEntries
                    .Where(x =>
                        x.UserId == user.Id &&
                        x.StepCount >= x.Goal)
                    .Select(x => x.RecordedAt.Date)
                    .Distinct()
                    .OrderBy(x => x)
                    .ToListAsync();

                //--------------------------------------------------
                // Streak Calculation
                //--------------------------------------------------

                int currentStreak =
                    CalculateCurrentStreak(completedDates);

                int longestStreak =
                    CalculateLongestStreak(completedDates);

                //--------------------------------------------------
                // Last Goal Completed Date
                //--------------------------------------------------

                DateTime? lastCompletedDate = completedDates.Any()
                    ? completedDates.Max()
                    : null;

                //--------------------------------------------------
                // Today's Status
                //--------------------------------------------------

                bool completedToday =
                    completedDates.Contains(DateTime.Now.Date);

                //--------------------------------------------------
                // Today's Step Entry
                //--------------------------------------------------

                var todayEntry = await _context.StepEntries
                    .Where(x =>
                        x.UserId == user.Id &&
                        x.RecordedAt.Date == DateTime.Now.Date)
                    .FirstOrDefaultAsync();

                //--------------------------------------------------
                // Response
                //--------------------------------------------------

                var response = new StreakResponse
                {
                    Title = "Step Streak",

                    CurrentStreak = currentStreak,

                    LongestStreak = longestStreak,

                    LastCompletedDate = lastCompletedDate,

                    IsCompletedToday = completedToday,

                    Icon = "directions_walk"
                };

                //--------------------------------------------------
                // Success
                //--------------------------------------------------

                return Ok(new
                {
                    success = true,
                    message = "Step streak loaded successfully.",
                    data = response,
                    today = new
                    {
                        steps = todayEntry?.StepCount ?? 0,
                        goal = todayEntry?.Goal ?? 10000,
                        distanceKm = todayEntry?.DistanceKm ?? 0,
                        caloriesBurned = todayEntry?.CaloriesBurned ?? 0,
                        goalCompleted = completedToday
                    }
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
        // STREAK HISTORY
        //----------------------------------------------------------

        [HttpGet("history")]
        public async Task<IActionResult> GetHistory()
        {
            try
            {
                //--------------------------------------------------
                // Logged In User
                //--------------------------------------------------

                var user = await GetCurrentUser();

                if (user == null)
                {
                    return Unauthorized(new
                    {
                        success = false,
                        message = "Unauthorized user."
                    });
                }

                //--------------------------------------------------
                // Last 30 Days
                //--------------------------------------------------

                var startDate = DateTime.Now.Date.AddDays(-29);

                var history = new List<StreakHistoryResponse>();

                //--------------------------------------------------
                // Loop Through Dates
                //--------------------------------------------------

                for (var date = startDate;
                     date <= DateTime.Now.Date;
                     date = date.AddDays(1))
                {
                    //----------------------------------------------
                    // Workout
                    //----------------------------------------------

                    bool workoutCompleted =
                        await _context.UserWorkouts.AnyAsync(x =>
                            x.UserId == user.Id &&
                            x.Status == "Completed" &&
                            x.StartTime.Date == date);

                    //----------------------------------------------
                    // Water Goal (2L)
                    //----------------------------------------------

                    var water =
                        await _context.WaterIntakes
                        .Where(x =>
                            x.UserId == user.Id &&
                            x.IntakeTime.Date == date)
                        .SumAsync(x => (int?)x.IntakeML) ?? 0;

                    bool waterCompleted = water >= 2000;

                    //----------------------------------------------
                    // Weight
                    //----------------------------------------------

                    bool weightLogged =
                        await _context.WeightEntries.AnyAsync(x =>
                            x.UserId == user.Id &&
                            x.RecordedAt.Date == date);

                    //----------------------------------------------
                    // Steps
                    //----------------------------------------------

                    bool stepCompleted =
                        await _context.StepEntries.AnyAsync(x =>
                            x.UserId == user.Id &&
                            x.RecordedAt.Date == date &&
                            x.StepCount >= x.Goal);

                    //----------------------------------------------
                    // Healthy Day
                    //----------------------------------------------

                    bool healthyDay =
                        workoutCompleted &&
                        waterCompleted &&
                        weightLogged &&
                        stepCompleted;

                    //----------------------------------------------
                    // Response
                    //----------------------------------------------

                    history.Add(new StreakHistoryResponse
                    {
                        Date = date,

                        WorkoutCompleted = workoutCompleted,

                        WaterGoalCompleted = waterCompleted,

                        WeightLogged = weightLogged,

                        StepGoalCompleted = stepCompleted,

                        HealthyDayCompleted = healthyDay,

                        StreakCount = 0
                    });
                }

                //--------------------------------------------------
                // Calculate Healthy Day Streak
                //--------------------------------------------------

                int streak = 0;

                foreach (var item in history.OrderBy(x => x.Date))
                {
                    if (item.HealthyDayCompleted)
                    {
                        streak++;
                    }
                    else
                    {
                        streak = 0;
                    }

                    item.StreakCount = streak;
                }

                //--------------------------------------------------
                // Success
                //--------------------------------------------------

                return Ok(new
                {
                    success = true,
                    message = "Streak history loaded successfully.",
                    data = history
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