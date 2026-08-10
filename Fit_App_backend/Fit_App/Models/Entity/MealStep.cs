using System.ComponentModel.DataAnnotations;

namespace Fit_App.Models.Entity
{
    public class MealStep
    {
        [Key]
        public Guid Id { get; set; } = Guid.NewGuid();

        //------------------------------------------------------
        // Foreign Key
        //------------------------------------------------------

        public Guid MealId { get; set; }

        //------------------------------------------------------
        // Step Information
        //------------------------------------------------------

        public int StepNumber { get; set; }

        [Required]
        [StringLength(1000)]
        public string Instruction { get; set; } = string.Empty;

        [StringLength(500)]
        public string? ImageUrl { get; set; }

        //------------------------------------------------------
        // Audit
        //------------------------------------------------------

        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

        public DateTime? UpdatedAt { get; set; }

        //------------------------------------------------------
        // Navigation
        //------------------------------------------------------

        public Meal Meal { get; set; } = null!;
    }
}