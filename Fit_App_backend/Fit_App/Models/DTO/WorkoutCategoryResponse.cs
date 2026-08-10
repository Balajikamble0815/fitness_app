namespace Fit_App.Models.DTO
{
    public class WorkoutCategoryResponse
    {
        public int Id { get; set; }

        public string Name { get; set; } = string.Empty;

        public string? Description { get; set; }

        public string? ImageUrl { get; set; }

        public string Color { get; set; } = string.Empty;

        public bool IsActive { get; set; }

        public int DisplayOrder { get; set; }
    }
}