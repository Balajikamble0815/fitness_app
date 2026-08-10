using System.ComponentModel.DataAnnotations;

namespace Fit_App.Models.Entity
{
    public class MealCategory
    {
        [Key]
        public int Id { get; set; }

        //------------------------------------------------------
        // Basic Information
        //------------------------------------------------------

        [Required]
        [StringLength(50)]
        public string Name { get; set; } = string.Empty;

        [StringLength(100)]
        public string? Icon { get; set; }

        public int DisplayOrder { get; set; }

        //------------------------------------------------------
        // Status
        //------------------------------------------------------

        public bool IsActive { get; set; } = true;

        //------------------------------------------------------
        // Audit
        //------------------------------------------------------

        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

        public DateTime? UpdatedAt { get; set; }

        //------------------------------------------------------
        // Navigation
        //------------------------------------------------------

        public ICollection<Meal> Meals { get; set; }
            = new List<Meal>();
    }
}