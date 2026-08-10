using Fit_App.Models.Request.MealIngredient;
using Fit_App.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Fit_App.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    [Authorize]
    public class MealIngredientController : ControllerBase
    {
        private readonly IMealIngredientService _mealIngredientService;

        public MealIngredientController(
            IMealIngredientService mealIngredientService)
        {
            _mealIngredientService = mealIngredientService;
        }

        //----------------------------------------------------------
        // GET INGREDIENTS BY MEAL
        //----------------------------------------------------------

        [HttpGet("meal/{mealId:guid}")]
        public async Task<IActionResult> GetByMeal(Guid mealId)
        {
            try
            {
                var ingredients =
                    await _mealIngredientService.GetByMealAsync(mealId);

                return Ok(new
                {
                    success = true,
                    data = ingredients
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
        // ADD INGREDIENT
        //----------------------------------------------------------

        [HttpPost]
        public async Task<IActionResult> Create(
            [FromBody] CreateMealIngredientRequest request)
        {
            try
            {
                if (!ModelState.IsValid)
                    return BadRequest(ModelState);

                var ingredient =
                    await _mealIngredientService.CreateAsync(request);

                return Ok(new
                {
                    success = true,
                    message = "Ingredient added successfully.",
                    data = ingredient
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
        // UPDATE INGREDIENT
        //----------------------------------------------------------

        [HttpPut("{id:guid}")]
        public async Task<IActionResult> Update(
            Guid id,
            [FromBody] UpdateMealIngredientRequest request)
        {
            try
            {
                if (!ModelState.IsValid)
                    return BadRequest(ModelState);

                var updated =
                    await _mealIngredientService.UpdateAsync(id, request);

                if (!updated)
                {
                    return NotFound(new
                    {
                        success = false,
                        message = "Ingredient not found."
                    });
                }

                return Ok(new
                {
                    success = true,
                    message = "Ingredient updated successfully."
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
        // DELETE INGREDIENT
        //----------------------------------------------------------

        [HttpDelete("{id:guid}")]
        public async Task<IActionResult> Delete(Guid id)
        {
            try
            {
                var deleted =
                    await _mealIngredientService.DeleteAsync(id);

                if (!deleted)
                {
                    return NotFound(new
                    {
                        success = false,
                        message = "Ingredient not found."
                    });
                }

                return Ok(new
                {
                    success = true,
                    message = "Ingredient deleted successfully."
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