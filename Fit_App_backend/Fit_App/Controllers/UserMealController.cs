using Fit_App.Models.Request.UserMeal;
using Fit_App.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;

namespace Fit_App.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    [Authorize]
    public class UserMealController : ControllerBase
    {
        private readonly IUserMealService _userMealService;

        public UserMealController(IUserMealService userMealService)
        {
            _userMealService = userMealService;
        }

        //----------------------------------------------------------
        // LOG MEAL
        //----------------------------------------------------------

        [HttpPost]
        public async Task<IActionResult> LogMeal(
            [FromBody] CreateUserMealRequest request)
        {
            try
            {
                if (!ModelState.IsValid)
                    return BadRequest(ModelState);

                Guid userId = Guid.Parse(
                    User.FindFirstValue(ClaimTypes.NameIdentifier)!);

                var result = await _userMealService.LogMealAsync(
                    userId,
                    request);

                return Ok(new
                {
                    success = true,
                    message = "Meal logged successfully.",
                    data = result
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

        //----------------------------------------------------------
        // TODAY'S MEALS
        //----------------------------------------------------------

        [HttpGet("today")]
        public async Task<IActionResult> GetTodayMeals()
        {
            try
            {
                Guid userId = Guid.Parse(
                    User.FindFirstValue(ClaimTypes.NameIdentifier)!);

                var result =
                    await _userMealService.GetTodayMealsAsync(userId);

                return Ok(new
                {
                    success = true,
                    data = result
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

        //----------------------------------------------------------
        // MEAL HISTORY
        //----------------------------------------------------------

        [HttpGet("history")]
        public async Task<IActionResult> GetHistory()
        {
            try
            {
                Guid userId = Guid.Parse(
                    User.FindFirstValue(ClaimTypes.NameIdentifier)!);

                var result =
                    await _userMealService.GetHistoryAsync(userId);

                return Ok(new
                {
                    success = true,
                    data = result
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

        //----------------------------------------------------------
        // DAILY NUTRITION SUMMARY
        //----------------------------------------------------------

        [HttpGet("summary")]
        public async Task<IActionResult> GetDailySummary()
        {
            try
            {
                Guid userId = Guid.Parse(
                    User.FindFirstValue(ClaimTypes.NameIdentifier)!);

                var result =
                    await _userMealService.GetDailySummaryAsync(userId);

                return Ok(new
                {
                    success = true,
                    data = result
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

        //----------------------------------------------------------
        // DELETE LOGGED MEAL
        //----------------------------------------------------------

        [HttpDelete("{id:guid}")]
        public async Task<IActionResult> Delete(Guid id)
        {
            try
            {
                Guid userId = Guid.Parse(
                    User.FindFirstValue(ClaimTypes.NameIdentifier)!);

                bool deleted =
                    await _userMealService.DeleteAsync(id, userId);

                if (!deleted)
                {
                    return NotFound(new
                    {
                        success = false,
                        message = "Meal log not found."
                    });
                }

                return Ok(new
                {
                    success = true,
                    message = "Meal deleted successfully."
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