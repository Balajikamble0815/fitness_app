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
    public partial class WeightController : ControllerBase
    {
        private readonly ApplicationDbContext _context;
        private readonly INotificationService _notificationService;


        public WeightController(ApplicationDbContext context, INotificationService notificationService)
        {
            _context = context;
            _notificationService = notificationService;
        }

        //------------------------------------------------------
        // POST : Add Weight
        //------------------------------------------------------

        [HttpPost]
        public async Task<IActionResult> AddWeight(CreateWeightRequest request)
        {
            try
            {
                //--------------------------------------------------
                // Get Logged In User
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
                // Save Weight Entry
                //--------------------------------------------------

                var weightEntry = new WeightEntry
                {
                    UserId = user.Id,
                    Weight = request.Weight,
                    Notes = request.Notes,
                    RecordedAt = request.RecordedAt ?? DateTime.UtcNow,
                    CreatedAt = DateTime.UtcNow
                };

                _context.WeightEntries.Add(weightEntry);

                //--------------------------------------------------
                // Update Current User Weight
                //--------------------------------------------------

                user.Weight = request.Weight;

                await _context.SaveChangesAsync();
                await _notificationService.CreateAsync(
    user.Id,
    "Weight Logged",
    $"Your weight has been updated to {request.Weight} kg.",
    "Weight",
    "monitor_weight");
                //--------------------------------------------------
                // BMI
                //--------------------------------------------------

                double bmi = 0;

                if (user.Height > 0)
                {
                    bmi = Convert.ToDouble(request.Weight) /
                          Math.Pow(Convert.ToDouble(user.Height) / 100.0, 2);
                }

                //--------------------------------------------------
                // Previous Weight
                //--------------------------------------------------

                var previousWeight = await _context.WeightEntries
                    .Where(x =>
                        x.UserId == user.Id &&
                        x.Id != weightEntry.Id)
                    .OrderByDescending(x => x.RecordedAt)
                    .FirstOrDefaultAsync();

                decimal change = 0;

                bool isGain = false;

                bool isLoss = false;

                if (previousWeight != null)
                {
                    change = Math.Round(
                        request.Weight - previousWeight.Weight,
                        2);

                    isGain = change > 0;

                    isLoss = change < 0;
                }
                if (user.TargetWeight.HasValue &&
    request.Weight <= user.TargetWeight.Value)
                {
                    var alreadyNotified = await _context.Notifications.AnyAsync(x =>
                        x.UserId == user.Id &&
                        x.Type == "Weight" &&
                        x.Title == "Target Weight Achieved");

                    if (!alreadyNotified)
                    {
                        await _notificationService.CreateAsync(
                            user.Id,
                            "Target Weight Achieved",
                            $"Congratulations! You reached your target weight of {user.TargetWeight} kg.",
                            "Weight",
                            "emoji_events");
                    }
                }

                //--------------------------------------------------
                // Response
                //--------------------------------------------------

                var response = new WeightResponse
                {
                    Id = weightEntry.Id,
                    Weight = weightEntry.Weight,
                    Notes = weightEntry.Notes,
                    RecordedAt = weightEntry.RecordedAt,
                    CreatedAt = weightEntry.CreatedAt,

                    BMI = Math.Round(bmi, 2),

                    WeightChange = change,

                    IsGain = isGain,

                    IsLoss = isLoss
                };

                return Ok(new
                {
                    success = true,
                    message = "Weight added successfully.",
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

        //------------------------------------------------------
        // GET : Today's Weight
        //------------------------------------------------------

        [HttpGet("today")]
        public async Task<IActionResult> GetTodayWeight()
        {
            try
            {
                //--------------------------------------------------
                // Get Logged In User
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

                var today = DateTime.UtcNow.Date;

                var weight = await _context.WeightEntries
                    .Where(x =>
                        x.UserId == user.Id &&
                        x.RecordedAt.Date == today)
                    .OrderByDescending(x => x.RecordedAt)
                    .FirstOrDefaultAsync();

                if (weight == null)
                {
                    return Ok(new
                    {
                        success = true,
                        message = "No weight recorded today.",
                        data = (object?)null
                    });
                }

                double bmi = 0;

                if (user.Height > 0)
                {
                    double height = Convert.ToDouble(user.Height);
                    double currentWeight = Convert.ToDouble(weight.Weight);

                    bmi = currentWeight / Math.Pow(height / 100.0, 2);
                }

                var response = new WeightResponse
                {
                    Id = weight.Id,
                    Weight = weight.Weight,
                    Notes = weight.Notes,
                    RecordedAt = weight.RecordedAt,
                    CreatedAt = weight.CreatedAt,
                    BMI = Math.Round(bmi, 2)
                };

                return Ok(new
                {
                    success = true,
                    message = "Today's weight fetched successfully.",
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
        //------------------------------------------------------
        // GET : Weight History
        //------------------------------------------------------

        [HttpGet("history")]
        public async Task<IActionResult> GetWeightHistory()
        {
            try
            {
                //--------------------------------------------------
                // Get Logged In User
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
                // Get Weight History
                //--------------------------------------------------

                var weights = await _context.WeightEntries
                    .Where(x => x.UserId == user.Id)
                    .OrderByDescending(x => x.RecordedAt)
                    .ToListAsync();

                if (!weights.Any())
                {
                    return Ok(new
                    {
                        success = true,
                        message = "No weight history found.",
                        data = new WeightHistoryResponse()
                    });
                }

                //--------------------------------------------------
                // BMI Helper
                //--------------------------------------------------

                double height = Convert.ToDouble(user.Height);

                //--------------------------------------------------
                // History List
                //--------------------------------------------------

                var history = new List<WeightResponse>();

                WeightEntry? previous = null;

                foreach (var item in weights)
                {
                    double bmi = 0;

                    if (height > 0)
                    {
                        bmi = Convert.ToDouble(item.Weight) /
                              Math.Pow(height / 100.0, 2);
                    }

                    decimal change = 0;

                    bool isGain = false;
                    bool isLoss = false;

                    if (previous != null)
                    {
                        change = Math.Round(item.Weight - previous.Weight, 2);

                        isGain = change > 0;
                        isLoss = change < 0;
                    }

                    history.Add(new WeightResponse
                    {
                        Id = item.Id,
                        Weight = item.Weight,
                        Notes = item.Notes,
                        RecordedAt = item.RecordedAt,
                        CreatedAt = item.CreatedAt,
                        BMI = Math.Round(bmi, 2),
                        WeightChange = change,
                        IsGain = isGain,
                        IsLoss = isLoss
                    });

                    previous = item;
                }

                //--------------------------------------------------
                // Summary
                //--------------------------------------------------

                var oldest = weights.Last();
                var latest = weights.First();

                var response = new WeightHistoryResponse
                {
                    CurrentWeight = latest.Weight,
                    StartingWeight = oldest.Weight,
                    HighestWeight = weights.Max(x => x.Weight),
                    LowestWeight = weights.Min(x => x.Weight),
                    TotalWeightChange = Math.Round(
                        latest.Weight - oldest.Weight,
                        2),
                    TotalEntries = weights.Count,
                    History = history
                };

                return Ok(new
                {
                    success = true,
                    message = "Weight history fetched successfully.",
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

        //------------------------------------------------------
        // GET : Weight Dashboard
        //------------------------------------------------------

        [HttpGet("dashboard")]
        public async Task<IActionResult> GetWeightDashboard()
        {
            try
            {
                //--------------------------------------------------
                // Get Logged In User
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
                // Get All Weights
                //--------------------------------------------------

                var weights = await _context.WeightEntries
                    .Where(x => x.UserId == user.Id)
                    .OrderBy(x => x.RecordedAt)
                    .ToListAsync();

                if (!weights.Any())
                {
                    return Ok(new
                    {
                        success = true,
                        message = "No weight data found.",
                        data = new WeightDashboardResponse()
                    });
                }

                var latest = weights.Last();

                decimal currentWeight = latest.Weight;
                decimal goalWeight = currentWeight;

                double bmi = 0;

                if (user.Height > 0)
                {
                    bmi = Convert.ToDouble(currentWeight) /
                          Math.Pow(Convert.ToDouble(user.Height) / 100.0, 2);
                }

                //--------------------------------------------------
                // Weekly Change
                //--------------------------------------------------

                var weekDate = DateTime.UtcNow.AddDays(-7);

                var weekWeight = weights
                    .Where(x => x.RecordedAt >= weekDate)
                    .OrderBy(x => x.RecordedAt)
                    .FirstOrDefault();

                decimal weeklyChange = weekWeight == null
      ? 0
      : Math.Round(currentWeight - weekWeight.Weight, 2);

                //--------------------------------------------------
                // Monthly Change
                //--------------------------------------------------

                var monthDate = DateTime.UtcNow.AddDays(-30);

                var monthWeight = weights
                    .Where(x => x.RecordedAt >= monthDate)
                    .OrderBy(x => x.RecordedAt)
                    .FirstOrDefault();

                decimal monthlyChange = monthWeight == null
        ? 0m
        : Math.Round(currentWeight - monthWeight.Weight, 2);

                //--------------------------------------------------
                // Trend
                //--------------------------------------------------

                string trend = "Maintained";

                if (weeklyChange > 0)
                    trend = "Gain";
                else if (weeklyChange < 0)
                    trend = "Loss";

                //--------------------------------------------------
                // Dashboard Response
                //--------------------------------------------------

                var response = new WeightDashboardResponse
                {
                    CurrentWeight = currentWeight,
                    GoalWeight = goalWeight,
                    Height = Convert.ToDouble(user.Height),
                    BMI = Math.Round(bmi, 2),

                    WeightRemaining = Math.Max(goalWeight - currentWeight, 0),

                    TotalWeightChange = Math.Round(
                        currentWeight - weights.First().Weight,
                        2),

                    WeeklyWeightChange = weeklyChange,
                    MonthlyWeightChange = monthlyChange,

                    HighestWeight = weights.Max(x => x.Weight),
                    LowestWeight = weights.Min(x => x.Weight),

                    TotalEntries = weights.Count,

                    Trend = trend,

                    LastUpdated = latest.RecordedAt
                };

                return Ok(new
                {
                    success = true,
                    message = "Weight dashboard loaded successfully.",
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
        //------------------------------------------------------
        // PUT : Update Weight
        //------------------------------------------------------

        [HttpPut("{id:guid}")]
        public async Task<IActionResult> UpdateWeight(
            Guid id,
            UpdateWeightRequest request)
        {
            try
            {
                //--------------------------------------------------
                // Get Logged In User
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
                // Find Weight Entry
                //--------------------------------------------------

                var weight = await _context.WeightEntries
                    .FirstOrDefaultAsync(x =>
                        x.Id == id &&
                        x.UserId == user.Id);

                if (weight == null)
                {
                    return NotFound(new
                    {
                        success = false,
                        message = "Weight entry not found."
                    });
                }

                //--------------------------------------------------
                // Update
                //--------------------------------------------------

                weight.Weight = request.Weight;
                weight.Notes = request.Notes;
                weight.RecordedAt = request.RecordedAt;

                //--------------------------------------------------
                // Update User Current Weight
                //--------------------------------------------------

                var latestWeight = await _context.WeightEntries
                    .Where(x => x.UserId == user.Id)
                    .OrderByDescending(x => x.RecordedAt)
                    .FirstOrDefaultAsync();

                if (latestWeight != null)
                {
                    user.Weight = latestWeight.Weight;
                }

                await _context.SaveChangesAsync();
                await _notificationService.CreateAsync(
    user.Id,
    "Weight Updated",
    $"Your weight has been updated to {request.Weight} kg.",
    "Weight",
    "monitor_weight");
                //--------------------------------------------------
                // BMI
                //--------------------------------------------------

                double bmi = 0;

                if (user.Height > 0)
                {
                    double currentWeight = Convert.ToDouble(weight.Weight);
                    double height = Convert.ToDouble(user.Height);

                    bmi = currentWeight / Math.Pow(height / 100.0, 2);
                }

                //--------------------------------------------------
                // Response
                //--------------------------------------------------

                var response = new WeightResponse
                {
                    Id = weight.Id,
                    Weight = weight.Weight,
                    Notes = weight.Notes,
                    RecordedAt = weight.RecordedAt,
                    CreatedAt = weight.CreatedAt,
                    BMI = Math.Round(bmi, 2)
                };

                return Ok(new
                {
                    success = true,
                    message = "Weight updated successfully.",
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

        //------------------------------------------------------
        // DELETE : Weight
        //------------------------------------------------------

        [HttpDelete("{id:guid}")]
        public async Task<IActionResult> DeleteWeight(Guid id)
        {
            try
            {
                //--------------------------------------------------
                // Get Logged In User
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
                // Find Weight Entry
                //--------------------------------------------------

                var weight = await _context.WeightEntries
                    .FirstOrDefaultAsync(x =>
                        x.Id == id &&
                        x.UserId == user.Id);

                if (weight == null)
                {
                    return NotFound(new
                    {
                        success = false,
                        message = "Weight entry not found."
                    });
                }

                //--------------------------------------------------
                // Delete
                //--------------------------------------------------

                _context.WeightEntries.Remove(weight);

                await _context.SaveChangesAsync();

                //--------------------------------------------------
                // Update User Current Weight
                //--------------------------------------------------

                var latestWeight = await _context.WeightEntries
                    .Where(x => x.UserId == user.Id)
                    .OrderByDescending(x => x.RecordedAt)
                    .FirstOrDefaultAsync();

                if (latestWeight != null)
                {
                    user.Weight = latestWeight.Weight;
                }

                await _context.SaveChangesAsync();

                return Ok(new
                {
                    success = true,
                    message = "Weight deleted successfully."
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