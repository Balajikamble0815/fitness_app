using System.ComponentModel.DataAnnotations;

namespace Fit_App.Models.Entity
{
    public class WorkoutCategory
    {
        [Key]
        public int Id { get; set; }

        [Required]
        [StringLength(100)]
        public string Name { get; set; } = string.Empty;

        [StringLength(500)]
        public string? Description { get; set; }

        [StringLength(500)]
        public string? ImageUrl { get; set; }

        [StringLength(20)]
        public string Color { get; set; } = "#4CAF50";

        public bool IsActive { get; set; } = true;

        public int DisplayOrder { get; set; }

        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

        public ICollection<Exercise> Exercises { get; set; } = new List<Exercise>();
    }
}
