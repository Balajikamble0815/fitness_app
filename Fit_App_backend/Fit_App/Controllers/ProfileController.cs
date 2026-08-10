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
    public class ProfileController : ControllerBase
    {
        private readonly ApplicationDbContext _context;

        public ProfileController(ApplicationDbContext context)
        {
            _context = context;
        }

        //==========================================================
        // GET PROFILE
        //==========================================================

        [HttpGet]
        public async Task<IActionResult> GetProfile()
        {
            try
            {
                var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;

                if (string.IsNullOrEmpty(userId))
                {
                    return Unauthorized(new ApiResponse
                    {
                        Success = false,
                        Message = "Unauthorized user."
                    });
                }

                var user = await _context.Users
                    .FirstOrDefaultAsync(x => x.Id.ToString() == userId);

                if (user == null)
                {
                    return NotFound(new ApiResponse
                    {
                        Success = false,
                        Message = "User not found."
                    });
                }

                var response = new GetProfileResponse
                {
                    Id = user.Id,
                    FullName = user.FullName,
                    Email = user.Email,
                    Gender = user.Gender,
                    DateOfBirth = user.DateOfBirth,
                    Height = user.Height,
                    Weight = user.Weight,
                    TargetWeight = user.TargetWeight,
                    DailyStepGoal = user.DailyStepGoal,
                    DailyWaterGoal = user.DailyWaterGoal,
                    WeeklyWorkoutGoal = user.WeeklyWorkoutGoal,
                    DailyCalorieGoal = user.DailyCalorieGoal,
                    ActivityLevel = user.ActivityLevel,
                    ProfileImage = user.ProfileImage
                };

                return Ok(new ApiResponse
                {
                    Success = true,
                    Message = "Profile fetched successfully.",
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
        // UPDATE PROFILE
        //==========================================================

        [HttpPut]
        public async Task<IActionResult> UpdateProfile(UpdateProfileRequest request)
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

                var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;

                if (string.IsNullOrEmpty(userId))
                {
                    return Unauthorized(new ApiResponse
                    {
                        Success = false,
                        Message = "Unauthorized user."
                    });
                }

                var user = await _context.Users
                    .FirstOrDefaultAsync(x => x.Id.ToString() == userId);

                if (user == null)
                {
                    return NotFound(new ApiResponse
                    {
                        Success = false,
                        Message = "User not found."
                    });
                }

                user.FullName = request.FullName;
                user.Gender = request.Gender;
                user.DateOfBirth = request.DateOfBirth;
                user.Height = request.Height;
                user.Weight = request.Weight;
                user.TargetWeight = request.TargetWeight;
                user.DailyStepGoal = request.DailyStepGoal;
                user.DailyWaterGoal = request.DailyWaterGoal;
                user.WeeklyWorkoutGoal = request.WeeklyWorkoutGoal;
                user.DailyCalorieGoal = request.DailyCalorieGoal;
                user.ActivityLevel = request.ActivityLevel;
                user.ProfileImage = request.ProfileImage;
                user.UpdatedAt = DateTime.UtcNow;

                _context.Users.Update(user);

                await _context.SaveChangesAsync();

                return Ok(new ApiResponse
                {
                    Success = true,
                    Message = "Profile updated successfully."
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