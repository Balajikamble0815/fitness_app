namespace Fit_App.Models.Response.MealCategory
{
    public class MealCategoryResponse
    {
        public int Id { get; set; }

        public string Name { get; set; } = string.Empty;

        public string? Icon { get; set; }

        public int DisplayOrder { get; set; }

        public bool IsActive { get; set; }
    }
}