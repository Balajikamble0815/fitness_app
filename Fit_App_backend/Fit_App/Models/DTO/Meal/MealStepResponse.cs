namespace Fit_App.Models.Response.MealStep
{
    public class MealStepResponse
    {
        public Guid Id { get; set; }

        public Guid MealId { get; set; }

        public int StepNumber { get; set; }

        public string Instruction { get; set; } = string.Empty;

        public string? ImageUrl { get; set; }
    }
}