using System.Security.Claims;
using Fit_App.Models.Request.Meditation;
using Fit_App.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Fit_App.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    [Authorize]
    public class MeditationController : ControllerBase
    {
        private readonly IMeditationService _meditationService;

        public MeditationController(
            IMeditationService meditationService)
        {
            _meditationService = meditationService;
        }

        //----------------------------------------------------------
        // Get Logged In User Id
        //----------------------------------------------------------

        private Guid GetUserId()
        {
            var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);

            if (string.IsNullOrWhiteSpace(userId))
                throw new UnauthorizedAccessException("User not found.");

            return Guid.Parse(userId);
        }

        //----------------------------------------------------------
        // START MEDITATION
        //----------------------------------------------------------

        [HttpPost("start")]
        public async Task<IActionResult> StartMeditation(
            [FromBody] StartMeditationRequest request)
        {
            try
            {
                if (!ModelState.IsValid)
                    return BadRequest(ModelState);

                var result = await _meditationService
                    .StartMeditationAsync(
                        GetUserId(),
                        request);

                return Ok(new
                {
                    success = true,
                    message = "Meditation session started successfully.",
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
        // FINISH MEDITATION
        //----------------------------------------------------------

        [HttpPost("finish")]
        public async Task<IActionResult> FinishMeditation(
            [FromBody] FinishMeditationRequest request)
        {
            try
            {
                if (!ModelState.IsValid)
                    return BadRequest(ModelState);

                var result = await _meditationService
                    .FinishMeditationAsync(
                        GetUserId(),
                        request);

                return Ok(new
                {
                    success = true,
                    message = "Meditation completed successfully.",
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
        // GET TODAY'S MEDITATION
        //----------------------------------------------------------

        [HttpGet("today")]
        public async Task<IActionResult> GetTodayMeditation()
        {
            try
            {
                var result = await _meditationService
                    .GetTodayMeditationAsync(GetUserId());

                if (result == null)
                {
                    return NotFound(new
                    {
                        success = false,
                        message = "No meditation session found for today."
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
        // GET MEDITATION HISTORY
        //----------------------------------------------------------

        [HttpGet("history")]
        public async Task<IActionResult> GetHistory()
        {
            try
            {
                var result = await _meditationService
                    .GetHistoryAsync(GetUserId());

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
        // GET MEDITATION STATISTICS
        //----------------------------------------------------------

        [HttpGet("stats")]
        public async Task<IActionResult> GetStatistics()
        {
            try
            {
                var result = await _meditationService
                    .GetStatisticsAsync(GetUserId());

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
        // DELETE MEDITATION SESSION
        //----------------------------------------------------------

        [HttpDelete("{sessionId:guid}")]
        public async Task<IActionResult> DeleteMeditation(
            Guid sessionId)
        {
            try
            {
                var deleted = await _meditationService
                    .DeleteMeditationAsync(
                        GetUserId(),
                        sessionId);

                if (!deleted)
                {
                    return NotFound(new
                    {
                        success = false,
                        message = "Meditation session not found."
                    });
                }

                return Ok(new
                {
                    success = true,
                    message = "Meditation session deleted successfully."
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