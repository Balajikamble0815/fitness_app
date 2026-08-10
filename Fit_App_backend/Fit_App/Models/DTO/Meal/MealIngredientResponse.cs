namespace Fit_App.Models.Response.MealIngredient
{
    public class MealIngredientResponse
    {
        public Guid Id { get; set; }

        public string IngredientName { get; set; } = string.Empty;

        public decimal Quantity { get; set; }

        public string Unit { get; set; } = string.Empty;

        public int DisplayOrder { get; set; }
    }
}