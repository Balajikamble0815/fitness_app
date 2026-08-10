using Fit_App.Models.Request.MealCategory;
using Fit_App.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Fit_App.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    [Authorize]
    public class MealCategoryController : ControllerBase
    {
        private readonly IMealCategoryService _mealCategoryService;

        public MealCategoryController(
            IMealCategoryService mealCategoryService)
        {
            _mealCategoryService = mealCategoryService;
        }

        //----------------------------------------------------------
        // GET ALL MEAL CATEGORIES
        //----------------------------------------------------------

        [HttpGet]
        public async Task<IActionResult> GetAll()
        {
            try
            {
                var categories =
                    await _mealCategoryService.GetAllAsync();

                return Ok(new
                {
                    success = true,
                    message = "Meal categories fetched successfully.",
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
        // GET MEAL CATEGORY BY ID
        //----------------------------------------------------------

        [HttpGet("{id:int}")]
        public async Task<IActionResult> GetById(int id)
        {
            try
            {
                var category =
                    await _mealCategoryService.GetByIdAsync(id);

                if (category == null)
                {
                    return NotFound(new
                    {
                        success = false,
                        message = "Meal category not found."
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
        // CREATE MEAL CATEGORY
        //----------------------------------------------------------

        [HttpPost]
        public async Task<IActionResult> Create(
            [FromBody] CreateMealCategoryRequest request)
        {
            try
            {
                if (!ModelState.IsValid)
                    return BadRequest(ModelState);

                var category =
                    await _mealCategoryService.CreateAsync(request);

                return Ok(new
                {
                    success = true,
                    message = "Meal category created successfully.",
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
        // UPDATE MEAL CATEGORY
        //----------------------------------------------------------

        [HttpPut("{id:int}")]
        public async Task<IActionResult> Update(
            int id,
            [FromBody] UpdateMealCategoryRequest request)
        {
            try
            {
                if (!ModelState.IsValid)
                    return BadRequest(ModelState);

                var updated =
                    await _mealCategoryService.UpdateAsync(id, request);

                if (!updated)
                {
                    return NotFound(new
                    {
                        success = false,
                        message = "Meal category not found."
                    });
                }

                return Ok(new
                {
                    success = true,
                    message = "Meal category updated successfully."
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
        // DELETE MEAL CATEGORY
        //----------------------------------------------------------

        [HttpDelete("{id:int}")]
        public async Task<IActionResult> Delete(int id)
        {
            try
            {
                var deleted =
                    await _mealCategoryService.DeleteAsync(id);

                if (!deleted)
                {
                    return NotFound(new
                    {
                        success = false,
                        message = "Meal category not found."
                    });
                }

                return Ok(new
                {
                    success = true,
                    message = "Meal category deleted successfully."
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