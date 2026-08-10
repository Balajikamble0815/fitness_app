using Fit_App.Models.Request.MealStep;
using Fit_App.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Fit_App.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    [Authorize]
    public class MealStepController : ControllerBase
    {
        private readonly IMealStepService _mealStepService;

        public MealStepController(
            IMealStepService mealStepService)
        {
            _mealStepService = mealStepService;
        }

        //----------------------------------------------------------
        // GET STEPS BY MEAL
        //----------------------------------------------------------

        [HttpGet("meal/{mealId:guid}")]
        public async Task<IActionResult> GetByMeal(Guid mealId)
        {
            try
            {
                var steps = await _mealStepService.GetByMealAsync(mealId);

                return Ok(new
                {
                    success = true,
                    data = steps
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
        // GET STEP BY ID
        //----------------------------------------------------------

        [HttpGet("{id:guid}")]
        public async Task<IActionResult> GetById(Guid id)
        {
            try
            {
                var step = await _mealStepService.GetByIdAsync(id);

                if (step == null)
                {
                    return NotFound(new
                    {
                        success = false,
                        message = "Meal step not found."
                    });
                }

                return Ok(new
                {
                    success = true,
                    data = step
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
        // ADD STEP
        //----------------------------------------------------------

        [HttpPost]
        public async Task<IActionResult> Create(
            [FromBody] CreateMealStepRequest request)
        {
            try
            {
                if (!ModelState.IsValid)
                    return BadRequest(ModelState);

                var step = await _mealStepService.CreateAsync(request);

                return Ok(new
                {
                    success = true,
                    message = "Meal step added successfully.",
                    data = step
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
        // UPDATE STEP
        //----------------------------------------------------------

        [HttpPut("{id:guid}")]
        public async Task<IActionResult> Update(
            Guid id,
            [FromBody] UpdateMealStepRequest request)
        {
            try
            {
                if (!ModelState.IsValid)
                    return BadRequest(ModelState);

                var updated = await _mealStepService.UpdateAsync(id, request);

                if (!updated)
                {
                    return NotFound(new
                    {
                        success = false,
                        message = "Meal step not found."
                    });
                }

                return Ok(new
                {
                    success = true,
                    message = "Meal step updated successfully."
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
        // DELETE STEP
        //----------------------------------------------------------

        [HttpDelete("{id:guid}")]
        public async Task<IActionResult> Delete(Guid id)
        {
            try
            {
                var deleted = await _mealStepService.DeleteAsync(id);

                if (!deleted)
                {
                    return NotFound(new
                    {
                        success = false,
                        message = "Meal step not found."
                    });
                }

                return Ok(new
                {
                    success = true,
                    message = "Meal step deleted successfully."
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