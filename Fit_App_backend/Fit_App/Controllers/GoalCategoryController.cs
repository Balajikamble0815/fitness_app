using Fit_App.Models.Request.GoalCategory;
using Fit_App.Models.Request.MealCategory;
using Fit_App.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Fit_App.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    [Authorize]
    public class GoalCategoryController : ControllerBase
    {
        private readonly IGoalCategoryService _goalCategoryService;

        public GoalCategoryController(
            IGoalCategoryService goalCategoryService)
        {
            _goalCategoryService = goalCategoryService;
        }

        //----------------------------------------------------------
        // GET ALL GOAL CATEGORIES
        //----------------------------------------------------------

        [HttpGet]
        public async Task<IActionResult> GetAll()
        {
            try
            {
                var categories = await _goalCategoryService.GetAllAsync();

                return Ok(new
                {
                    success = true,
                    message = "Goal categories fetched successfully.",
                    data = categories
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
        // GET GOAL CATEGORY BY ID
        //----------------------------------------------------------

        [HttpGet("{id:int}")]
        public async Task<IActionResult> GetById(int id)
        {
            try
            {
                var category = await _goalCategoryService.GetByIdAsync(id);

                if (category == null)
                {
                    return NotFound(new
                    {
                        success = false,
                        message = "Goal category not found."
                    });
                }

                return Ok(new
                {
                    success = true,
                    data = category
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
        // CREATE GOAL CATEGORY
        //----------------------------------------------------------

        [HttpPost]
        public async Task<IActionResult> Create(
            [FromBody] CreateGoalCategoryRequest request)
        {
            try
            {
                if (!ModelState.IsValid)
                    return BadRequest(ModelState);

                var category =
                    await _goalCategoryService.CreateAsync(request);

                return Ok(new
                {
                    success = true,
                    message = "Goal category created successfully.",
                    data = category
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
        // UPDATE GOAL CATEGORY
        //----------------------------------------------------------

        [HttpPut("{id:int}")]
        public async Task<IActionResult> Update(
            int id,
            [FromBody] UpdateGoalCategoryRequest request)
        {
            try
            {
                if (!ModelState.IsValid)
                    return BadRequest(ModelState);

                var updated =
                    await _goalCategoryService.UpdateAsync(id, request);

                if (!updated)
                {
                    return NotFound(new
                    {
                        success = false,
                        message = "Goal category not found."
                    });
                }

                return Ok(new
                {
                    success = true,
                    message = "Goal category updated successfully."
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
        // DELETE GOAL CATEGORY
        //----------------------------------------------------------

        [HttpDelete("{id:int}")]
        public async Task<IActionResult> Delete(int id)
        {
            try
            {
                var deleted =
                    await _goalCategoryService.DeleteAsync(id);

                if (!deleted)
                {
                    return NotFound(new
                    {
                        success = false,
                        message = "Goal category not found."
                    });
                }

                return Ok(new
                {
                    success = true,
                    message = "Goal category deleted successfully."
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