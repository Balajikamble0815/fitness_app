using System.Security.Claims;
using Fit_App.Models.Request.DailyGoal;
using Fit_App.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Fit_App.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    [Authorize]
    public class DailyGoalController : ControllerBase
    {
        private readonly IDailyGoalService _dailyGoalService;

        public DailyGoalController(
            IDailyGoalService dailyGoalService)
        {
            _dailyGoalService = dailyGoalService;
        }

        //----------------------------------------------------------
        // Get Logged In User Id
        //----------------------------------------------------------

        private Guid GetUserId()
        {
            var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);

            if (string.IsNullOrEmpty(userId))
                throw new UnauthorizedAccessException("User not found.");

            return Guid.Parse(userId);
        }

        //----------------------------------------------------------
        // CREATE DAILY GOAL
        //----------------------------------------------------------

        [HttpPost]
        public async Task<IActionResult> Create(
            [FromBody] CreateDailyGoalRequest request)
        {
            try
            {
                if (!ModelState.IsValid)
                    return BadRequest(ModelState);

                var result = await _dailyGoalService.CreateAsync(
                    GetUserId(),
                    request);

                return Ok(new
                {
                    success = true,
                    message = "Daily goal created successfully.",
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
        // GET DAILY GOAL
        //----------------------------------------------------------

        [HttpGet]
        public async Task<IActionResult> Get()
        {
            try
            {
                var result = await _dailyGoalService.GetAsync(
                    GetUserId());

                if (result == null)
                {
                    return NotFound(new
                    {
                        success = false,
                        message = "Daily goal not found."
                    });
                }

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
        // UPDATE DAILY GOAL
        //----------------------------------------------------------

        [HttpPut]
        public async Task<IActionResult> Update(
            [FromBody] UpdateDailyGoalRequest request)
        {
            try
            {
                if (!ModelState.IsValid)
                    return BadRequest(ModelState);

                var updated = await _dailyGoalService.UpdateAsync(
                    GetUserId(),
                    request);

                if (!updated)
                {
                    return NotFound(new
                    {
                        success = false,
                        message = "Daily goal not found."
                    });
                }

                return Ok(new
                {
                    success = true,
                    message = "Daily goal updated successfully."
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
        // GET DAILY GOAL PROGRESS
        //----------------------------------------------------------

        [HttpGet("progress")]
        public async Task<IActionResult> GetProgress()
        {
            try
            {
                var result = await _dailyGoalService.GetProgressAsync(
                    GetUserId());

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
        // DELETE DAILY GOAL
        //----------------------------------------------------------

        [HttpDelete]
        public async Task<IActionResult> Delete()
        {
            try
            {
                var deleted = await _dailyGoalService.DeleteAsync(
                    GetUserId());

                if (!deleted)
                {
                    return NotFound(new
                    {
                        success = false,
                        message = "Daily goal not found."
                    });
                }

                return Ok(new
                {
                    success = true,
                    message = "Daily goal deleted successfully."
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