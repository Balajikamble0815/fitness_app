using Fit_App.Models.Request.Meal;
using Fit_App.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Fit_App.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    [Authorize]
    public class MealController : ControllerBase
    {
        private readonly IMealService _mealService;

        public MealController(IMealService mealService)
        {
            _mealService = mealService;
        }

        //----------------------------------------------------------
        // GET ALL MEALS
        //----------------------------------------------------------

        [HttpGet]
        public async Task<IActionResult> GetAll()
        {
            try
            {
                var meals = await _mealService.GetAllAsync();

                return Ok(new
                {
                    success = true,
                    message = "Meals fetched successfully.",
                    data = meals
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
        // GET MEAL BY ID
        //----------------------------------------------------------

        [HttpGet("{id:guid}")]
        public async Task<IActionResult> GetById(Guid id)
        {
            try
            {
                var meal = await _mealService.GetByIdAsync(id);

                if (meal == null)
                {
                    return NotFound(new
                    {
                        success = false,
                        message = "Meal not found."
                    });
                }

                return Ok(new
                {
                    success = true,
                    data = meal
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
        // GET MEALS BY CATEGORY
        //----------------------------------------------------------

        [HttpGet("category/{categoryId:int}")]
        public async Task<IActionResult> GetByCategory(int categoryId)
        {
            try
            {
                var meals = await _mealService.GetByCategoryAsync(categoryId);

                return Ok(new
                {
                    success = true,
                    data = meals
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
        // GET MEALS BY GOAL
        //----------------------------------------------------------

        [HttpGet("goal/{goalId:int}")]
        public async Task<IActionResult> GetByGoal(int goalId)
        {
            try
            {
                var meals = await _mealService.GetByGoalAsync(goalId);

                return Ok(new
                {
                    success = true,
                    data = meals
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
        // CREATE MEAL
        //----------------------------------------------------------

        [HttpPost]
        public async Task<IActionResult> Create(
            [FromBody] CreateMealRequest request)
        {
            try
            {
                if (!ModelState.IsValid)
                    return BadRequest(ModelState);

                var meal = await _mealService.CreateAsync(request);

                return Ok(new
                {
                    success = true,
                    message = "Meal created successfully.",
                    data = meal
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
        // UPDATE MEAL
        //----------------------------------------------------------

        [HttpPut("{id:guid}")]
        public async Task<IActionResult> Update(
            Guid id,
            [FromBody] UpdateMealRequest request)
        {
            try
            {
                if (!ModelState.IsValid)
                    return BadRequest(ModelState);

                var updated = await _mealService.UpdateAsync(id, request);

                if (!updated)
                {
                    return NotFound(new
                    {
                        success = false,
                        message = "Meal not found."
                    });
                }

                return Ok(new
                {
                    success = true,
                    message = "Meal updated successfully."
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
        // DELETE MEAL
        //----------------------------------------------------------

        [HttpDelete("{id:guid}")]
        public async Task<IActionResult> Delete(Guid id)
        {
            try
            {
                var deleted = await _mealService.DeleteAsync(id);

                if (!deleted)
                {
                    return NotFound(new
                    {
                        success = false,
                        message = "Meal not found."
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